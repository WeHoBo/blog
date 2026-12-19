package com.blog.front.cache;

import java.time.Duration;

/**
 * 文章相关缓存 key 与 TTL 的唯一出处。
 * <p>
 * 之前这些字符串散落在 Controller 与 Service 里，定时发布任务也需要在同一套 key 上失效，
 * 三处各写一遍字面量迟早会写歪，故集中到这里。
 */
public final class ArticleCacheKeys {

    private ArticleCacheKeys() {
    }

    /** 归档聚合结果 */
    public static final String ARCHIVE = "article:archive:published";

    /** 系列聚合结果（旧接口 /api/article/series，保留兼容） */
    public static final String SERIES = "article:series";

    /** 系列列表（新接口 /api/series/list，含简介/封面/精品标记/成员数） */
    public static final String SERIES_LIST = "article:series:list";

    /** 聚合缓存存活时间 */
    public static final Duration AGG_TTL = Duration.ofMinutes(10);
}
