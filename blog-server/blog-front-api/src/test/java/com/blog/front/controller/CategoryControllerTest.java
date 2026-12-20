package com.blog.front.controller;

import com.blog.common.dto.Result;
import com.blog.common.entity.Category;
import com.blog.common.mapper.ArticleMapper;
import com.blog.common.mapper.CategoryMapper;
import com.blog.front.service.ArticleService;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 分类更新时的循环层级防护（2026-12-20）。
 *
 * <p>后台分类管理改成树形表格后，父分类下拉会禁用自身与子孙；但前端禁用只是提示，
 * 真正要拦住的是接口：把分类挂到自己或子孙下面会让分类树成环，遍历时整支丢失。
 */
class CategoryControllerTest {

    private final CategoryMapper categoryMapper = mock(CategoryMapper.class);
    private final ArticleMapper articleMapper = mock(ArticleMapper.class);
    private final ArticleService articleService = mock(ArticleService.class);

    private final CategoryController controller =
            new CategoryController(categoryMapper, articleMapper, articleService);

    private Category form(Long parentId) {
        Category c = new Category();
        c.setName("操作系统");
        c.setSlug("os");
        c.setParentId(parentId);
        c.setSort(1);
        return c;
    }

    @Test
    void 不能把分类挂到自己下面() {
        Result<Category> res = controller.update(1L, form(1L));
        assertEquals(400, res.getCode());
        verify(categoryMapper, never()).updateById(any(Category.class));
    }

    @Test
    void 不能把分类挂到自己的子孙下面() {
        when(categoryMapper.subtreeIds(1L)).thenReturn(List.of(1L, 2L, 3L));
        Result<Category> res = controller.update(1L, form(3L));
        assertEquals(400, res.getCode());
        verify(categoryMapper, never()).updateById(any(Category.class));
    }

    @Test
    void 挂到其它一级分类或升为顶级正常保存() {
        when(categoryMapper.subtreeIds(2L)).thenReturn(List.of(2L));
        Result<Category> res = controller.update(2L, form(1L));
        assertEquals(200, res.getCode());
        verify(categoryMapper).updateById(any(Category.class));

        Result<Category> top = controller.update(2L, form(0L));
        assertEquals(200, top.getCode());
    }
}
