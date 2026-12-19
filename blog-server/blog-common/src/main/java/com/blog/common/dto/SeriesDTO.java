package com.blog.common.dto;

import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 后台新建 / 修改系列的表单。
 *
 * <p>{@code isFeatured} 只是「想设为精品系列」的请求：服务层会再判一次角色，
 * 非超管传上来的值一律忽略（与文章精品字段同一套闸门）。
 */
@Data
public class SeriesDTO {

    @Size(max = 100, message = "系列名不能超过 100 字")
    private String name;

    @Size(max = 120, message = "系列别名不能超过 120 字")
    private String slug;

    @Size(max = 500, message = "系列简介不能超过 500 字")
    private String description;

    @Size(max = 500, message = "系列封面地址不能超过 500 字")
    private String cover;

    private Integer isFeatured;
}
