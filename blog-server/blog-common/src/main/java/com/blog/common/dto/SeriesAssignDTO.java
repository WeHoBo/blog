package com.blog.common.dto;

import jakarta.validation.constraints.NotEmpty;
import lombok.Data;

import java.util.List;

/**
 * 批量把文章加入 / 移出系列。
 *
 * <p>{@code seriesName} 为空（null / 空串）= 移出系列（article.series 置 NULL）。
 * 非空时若系列不存在会自动建一条（与保存文章时自动建系列同一口径）。
 */
@Data
public class SeriesAssignDTO {

    @NotEmpty(message = "请先选择文章")
    private List<Long> articleIds;

    private String seriesName;
}
