package com.blog.common.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("category")
public class Category extends BaseEntity {

    @NotBlank(message = "分类名不能为空")
    @Size(max = 50, message = "分类名不能超过 50 字")
    private String name;

    @Size(max = 100, message = "分类别名不能超过 100 字")
    private String slug;

    private Long parentId;

    private Integer sort;

    private Integer articleCount;

    /**
     * 直属本分类的已发布文章数（不含子分类），仅接口聚合返回、不落库。
     *
     * <p>articleCount 是「含子孙分类」的总数：后台分类树要同时显示「本分类 2 篇」和
     * 「含子分类共 16 篇」，否则父分类 16 篇与子分类合计 14 篇看起来像数据错了。
     */
    @TableField(exist = false)
    private Integer directArticleCount;
}
