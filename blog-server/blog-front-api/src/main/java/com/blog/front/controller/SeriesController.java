package com.blog.front.controller;

import com.blog.common.dto.Result;
import com.blog.front.cache.ArticleCacheKeys;
import com.blog.front.service.SeriesService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/**
 * 公开系列接口（无需登录）。
 *
 * <p>⚠️ 需要在 {@code SecurityConfig} 里显式 permitAll {@code GET /api/series/**}：
 * 兜底规则是 {@code /api/**} 需要登录，漏了这一行访客打开系列页会直接 403。
 */
@RestController
@RequestMapping("/api/series")
@RequiredArgsConstructor
public class SeriesController {

    private final SeriesService seriesService;
    private final RedisTemplate<String, Object> redisTemplate;

    /**
     * 系列列表（首页轮播 / 系列模块用）。
     * 缓存与归档聚合同一套 TTL；Redis 故障时静默降级为直查，不影响首页可用性。
     */
    @GetMapping("/list")
    public Result<List<Map<String, Object>>> list() {
        try {
            Object cached = redisTemplate.opsForValue().get(ArticleCacheKeys.SERIES_LIST);
            if (cached instanceof List<?>) {
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> data = (List<Map<String, Object>>) cached;
                return Result.ok(data);
            }
        } catch (Exception ignored) {
            // 读缓存失败按无缓存处理
        }
        List<Map<String, Object>> data = seriesService.publicList();
        try {
            redisTemplate.opsForValue().set(ArticleCacheKeys.SERIES_LIST, data, ArticleCacheKeys.AGG_TTL);
        } catch (Exception ignored) {
            // 写缓存失败不影响返回
        }
        return Result.ok(data);
    }

    /** 系列详情：按 id / slug / 名称容错匹配，返回系列信息 + 已发布成员（按系列顺序） */
    @GetMapping("/{key}")
    public Result<Map<String, Object>> detail(@PathVariable String key) {
        return Result.ok(seriesService.publicDetail(key));
    }
}
