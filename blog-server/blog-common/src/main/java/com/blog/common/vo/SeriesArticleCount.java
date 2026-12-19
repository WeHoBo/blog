package com.blog.common.vo;

import lombok.Data;

/**
 * 按系列名统计「已发布文章数」的聚合结果（供系列列表 / 首页轮播使用）。
 */
@Data
public class SeriesArticleCount {

    private String series;

    private Long cnt;
}
