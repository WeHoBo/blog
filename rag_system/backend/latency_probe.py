# -*- coding: utf-8 -*-
"""
latency_probe.py - 实测「思考模式」对出字速度的影响
------------------------------------------------
为什么要它：思考发生在模型内部，日志和前端都看不见，只能靠计时来量。
本脚本用**后台当前生效的那个模型**（含密钥，不需要手工填）分别以
「不传 thinking（厂商默认）」和「thinking=disabled」各流式问几遍同一个问题，对比：

    首个思考片段到达时间   —— 模型开始「想」了（前端此时什么都显示不出来）
    首个正文字符到达时间   —— 用户真正看到第一个字（这个才是体感）
    总耗时 / 输出 token 数

⚠️ 会真实调用模型，花少量 token（默认每种模式 2 次、每次最多 512 输出 token）。

用法（在服务器的 RAG backend 目录下）：
    cd /opt/blog/rag/backend
    .venv/bin/python latency_probe.py                      # 默认问题，各 2 次
    .venv/bin/python latency_probe.py "你的问题" 3           # 自定义问题、各 3 次

只测「决策段」之外的真实回答段（不带工具），问的又是站内问题，
所以数字反映的是「模型出字速度」，不包含检索耗时。
"""
import asyncio
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# 生产机的 sqlite 太老，import 任何重模块之前先替换（与 main.py 同样的顺序要求）
import sqlite_compat  # noqa: F401,E402

import config  # noqa: E402
import model_registry  # noqa: E402
from llm_client import LLMClient, _to_cfg, system_prompt  # noqa: E402

MAX_TOKENS = 512
DEFAULT_QUESTION = "这个博客里有哪些讲 RAG 的文章？简单说一下。"


def _resolve() -> dict:
    """与线上问答完全相同的模型解析顺序：后台注册表 → .env 兜底。"""
    row = model_registry.active_model()
    if row:
        return _to_cfg(row)
    return LLMClient().current()


async def _once(client, cfg: dict, question: str, extra_body: dict | None) -> dict:
    messages = [
        {"role": "system", "content": system_prompt(False)},
        {"role": "user", "content": question},
    ]
    kwargs = {
        "model": cfg["model"], "messages": messages, "stream": True,
        "temperature": cfg["temperature"], "max_tokens": MAX_TOKENS,
    }
    if extra_body:
        kwargs["extra_body"] = extra_body

    t0 = time.monotonic()
    r: dict = {"t_think": None, "t_content": None, "think_chars": 0, "content_chars": 0,
               "tokens": 0, "error": None}
    try:
        stream = await client.chat.completions.create(**kwargs)
        async for chunk in stream:
            now = time.monotonic() - t0
            usage = getattr(chunk, "usage", None)
            if usage is not None:
                r["tokens"] = (getattr(usage, "completion_tokens", 0) or 0)
            if not chunk.choices:
                continue
            delta = chunk.choices[0].delta
            reasoning = getattr(delta, "reasoning_content", None) or ""
            content = getattr(delta, "content", None) or ""
            if reasoning:
                if r["t_think"] is None:
                    r["t_think"] = now
                r["think_chars"] += len(reasoning)
            if content:
                if r["t_content"] is None:
                    r["t_content"] = now
                r["content_chars"] += len(content)
        r["t_total"] = time.monotonic() - t0
    except Exception as e:
        r["error"] = f"{type(e).__name__}: {e}"
        r["t_total"] = time.monotonic() - t0
    return r


def _fmt(v) -> str:
    return "  —  " if v is None else f"{v:5.2f}s"


async def main() -> None:
    question = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_QUESTION
    runs = max(1, int(sys.argv[2])) if len(sys.argv) > 2 else 2

    cfg = _resolve()
    host = cfg.get("base_url") or ""
    is_zhipu = "bigmodel.cn" in host or str(cfg.get("model", "")).lower().startswith("glm-")
    print(f"模型：{cfg['model']}  端点：{host or '(默认)'}")
    print(f"问题：{question}")
    print(f"LLM_THINKING（当前 .env 取值）：{config.LLM_THINKING}")
    print("-" * 72)
    if not is_zhipu:
        print("⚠️ 当前模型不是智谱 GLM：thinking 参数不会下发，两种模式结果应当几乎相同。")
    print(f"{'模式':<16}{'首个思考片段':>12}{'首个正文字':>12}{'总耗时':>10}"
          f"{'思考字数':>10}{'正文字数':>10}  输出token")
    print("-" * 72)

    from openai import AsyncOpenAI
    client = AsyncOpenAI(api_key=cfg["api_key"], base_url=host or None, timeout=120)

    modes = [("厂商默认(不传)", None), ("关闭思考", {"thinking": {"type": "disabled"}})]
    summary: dict[str, list] = {}
    for label, extra in modes:
        for i in range(runs):
            r = await _once(client, cfg, question, extra)
            if r["error"]:
                print(f"{label + f' #{i + 1}':<16}  失败：{r['error'][:90]}")
                continue
            summary.setdefault(label, []).append(r)
            print(f"{label + f' #{i + 1}':<16}{_fmt(r['t_think']):>12}{_fmt(r['t_content']):>12}"
                  f"{_fmt(r['t_total']):>10}{r['think_chars']:>10}{r['content_chars']:>10}{r['tokens']:>9}")

    print("-" * 72)
    if len(summary) == 2 and all(summary.values()) and not is_zhipu:
        print("两次请求参数完全相同（非智谱模型不下发 thinking），上面的差异只是网络波动，不说明任何问题。")
    elif len(summary) == 2 and all(summary.values()):
        a = summary["厂商默认(不传)"]
        b = summary["关闭思考"]
        avg = lambda rows, k: sum(x[k] or 0 for x in rows) / len(rows)
        ta, tb = avg(a, "t_content"), avg(b, "t_content")
        print(f"首个正文字平均：默认 {ta:.2f}s → 关闭思考 {tb:.2f}s"
              f"（{ta / tb:.1f} 倍，快 {ta - tb:.2f}s）")
        print(f"总耗时平均：  默认 {avg(a, 't_total'):.2f}s → 关闭思考 {avg(b, 't_total'):.2f}s")
    elif not summary:
        print("两种模式都失败了：看上面的错误信息（常见是密钥失效或模型名写错）。")


if __name__ == "__main__":
    asyncio.run(main())
