package com.blog.common.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 文章系列（元信息表）。
 *
 * <p>系列与文章的归属**仍由 {@code article.series} 字符串维护**（与 2026-11 的
 * 存量数据零迁移兼容）。本表只存系列自身的展示信息与「精品系列」标记；
 * 成员数量在查询时按已发布文章实时聚合。
 *
 * <p>⚠️ 系列改名必须同时把 {@code article.series} 改成新名（见 SeriesService#update），
 * 否则文章会挂在一个不存在的系列名上。
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("article_series")
public class ArticleSeries extends BaseEntity {

    @NotBlank(message = "系列名不能为空")
    @Size(max = 100, message = "系列名不能超过 100 字")
    private String name;

    /** URL 别名；后台留空时由服务层生成 {@code series-<id>} */
    @Size(max = 120, message = "系列别名不能超过 120 字")
    private String slug;

    @Size(max = 500, message = "系列简介不能超过 500 字")
    private String description;

    @Size(max = 500, message = "系列封面地址不能超过 500 字")
    private String cover;

    /** 是否精品系列（仅超管可设；首页轮播里排在精品文章前面） */
    private Integer isFeatured;
}
