package com.blog.front.controller;

import com.blog.common.dto.Result;
import com.blog.common.dto.SeriesDTO;
import com.blog.common.entity.ArticleSeries;
import com.blog.front.cache.ArticleCacheKeys;
import com.blog.front.service.SeriesService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 后台系列管理。
 *
 * <p>类级 {@code hasRole('admin')} 兜住全部 CRUD；「精品系列」开关单独挂
 * {@code hasRole('super')}（且服务层还会再判一次角色）。每个写接口都会清聚合缓存，
 * 并在 {@code OperationLogService.writeOperations()} 里补了审计切点。
 */
@RestController
@RequestMapping("/api/admin/series")
@PreAuthorize("hasRole('admin')")
@RequiredArgsConstructor
public class AdminSeriesController {

    private final SeriesService seriesService;
    private final RedisTemplate<String, Object> redisTemplate;

    @GetMapping
    public Result<List<Map<String, Object>>> list() {
        return Result.ok(seriesService.adminList());
    }

    /** 系列详情 + 全部成员（含草稿 / 待审），给「调整顺序 / 移出系列」弹窗用 */
    @GetMapping("/{id:\\d+}")
    public Result<Map<String, Object>> detail(@PathVariable Long id) {
        return Result.ok(seriesService.adminDetail(id));
    }

    @PostMapping
    public Result<ArticleSeries> create(@Valid @RequestBody SeriesDTO dto) {
        ArticleSeries created = seriesService.create(dto);
        evictAggCache();
        return Result.ok(created);
    }

    @PutMapping("/{id:\\d+}")
    public Result<ArticleSeries> update(@PathVariable Long id, @Valid @RequestBody SeriesDTO dto) {
        ArticleSeries updated = seriesService.update(id, dto);
        evictAggCache();
        return Result.ok(updated);
    }

    @DeleteMapping("/{id:\\d+}")
    public Result<?> delete(@PathVariable Long id) {
        seriesService.delete(id);
        evictAggCache();
        return Result.ok();
    }

    @PreAuthorize("hasRole('super')")
    @PutMapping("/{id:\\d+}/featured")
    public Result<ArticleSeries> setFeatured(@PathVariable Long id,
                                             @RequestBody(required = false) Map<String, Object> body) {
        Object raw = body == null ? null : body.get("featured");
        int featured = (raw instanceof Boolean b) ? (b ? 1 : 0)
                : (raw != null && "1".equals(String.valueOf(raw))) ? 1 : 0;
        ArticleSeries updated = seriesService.setFeatured(id, featured);
        evictAggCache();
        return Result.ok(updated);
    }

    /** 保存系列内手动顺序：body.articleIds 按目标顺序排列 */
    @PostMapping("/{id:\\d+}/order")
    public Result<Map<String, Object>> order(@PathVariable Long id,
                                             @RequestBody(required = false) Map<String, Object> body) {
        List<Long> ids = new ArrayList<>();
        Object raw = body == null ? null : body.get("articleIds");
        if (raw instanceof List<?> list) {
            for (Object item : list) {
                if (item != null) {
                    ids.add(Long.valueOf(String.valueOf(item)));
                }
            }
        }
        int count = seriesService.reorder(id, ids);
        evictAggCache();
        Map<String, Object> data = new HashMap<>();
        data.put("count", count);
        return Result.ok(data);
    }

    /** 文章归属 / 系列元信息变化后，让归档、旧系列聚合、新系列列表三份缓存一起失效 */
    private void evictAggCache() {
        try {
            redisTemplate.delete(List.of(ArticleCacheKeys.ARCHIVE,
                    ArticleCacheKeys.SERIES, ArticleCacheKeys.SERIES_LIST));
        } catch (Exception ignored) {
            // 缓存失效失败时等待 TTL 自然过期
        }
    }
}
