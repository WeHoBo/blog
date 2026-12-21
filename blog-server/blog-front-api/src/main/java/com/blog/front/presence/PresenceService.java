package com.blog.front.presence;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.LongSupplier;

/**
 * 实时在线人数（2026-12-21）。
 *
 * 浏览器打开任意页面就带访客标识来打一次心跳，窗口内出现过的心跳算在线。
 * 只放内存、不落库：在线人数是瞬时状态，重启归零可以接受；写库反而每个访客每 30 秒一行。
 */
@Service
public class PresenceService {

    /** 心跳窗口：前端每 30 秒一次；后台标签页被节流到 1 分钟也不会掉线。 */
    static final long WINDOW_MS = 90_000L;

    /** 内存上限：防止伪造随机标识把 Map 撑爆。满了只拒绝新访客，不影响已有访客。 */
    static final int MAX_VISITORS = 20_000;

    private final LongSupplier clock;
    private final int maxVisitors;
    private final ConcurrentHashMap<String, Long> seen = new ConcurrentHashMap<>();

    public PresenceService() {
        this(System::currentTimeMillis, MAX_VISITORS);
    }

    PresenceService(LongSupplier clock, int maxVisitors) {
        this.clock = clock;
        this.maxVisitors = maxVisitors;
    }

    /** 记一次心跳，返回当前在线人数 */
    public int touch(String visitor) {
        String id = normalize(visitor);
        long now = clock.getAsLong();
        prune(now);
        if (seen.containsKey(id) || seen.size() < maxVisitors) seen.put(id, now);
        return seen.size();
    }

    /** 当前在线人数（顺手清掉过期心跳） */
    public int online() {
        prune(clock.getAsLong());
        return seen.size();
    }

    private void prune(long now) {
        long deadline = now - WINDOW_MS;
        for (Iterator<Map.Entry<String, Long>> it = seen.entrySet().iterator(); it.hasNext(); ) {
            if (it.next().getValue() < deadline) it.remove();
        }
    }

    /** 访客标识由浏览器生成并存在 localStorage：只接受字母数字下划线连字符，长度 8–64。 */
    static String normalize(String visitor) {
        String id = visitor == null ? "" : visitor.strip();
        if (id.length() < 8 || id.length() > 64 || !id.matches("[A-Za-z0-9_-]+")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "访客标识不合法");
        }
        return id;
    }
}
