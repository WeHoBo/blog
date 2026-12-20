package com.blog.front.controller;

import cn.hutool.core.util.StrUtil;
import com.blog.common.dto.Result;
import com.blog.common.entity.Tag;
import com.blog.common.mapper.TagMapper;
import com.blog.front.service.ArticleService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/tag")
@RequiredArgsConstructor
public class TagController {

    private final TagMapper tagMapper;
    private final ArticleService articleService;

    /**
     * 标签列表带 articleCount（已发布文章数，按 article_tag 聚合）。
     *
     * <p>复用 {@link ArticleService#listTags()} 的聚合统计：后台标签库要按使用次数排序、
     * 显示「已使用 / 未使用」，原来这里直接 selectList 全为 null，前端只能当 0 处理。
     */
    @GetMapping("/list")
    public Result<List<Tag>> list() {
        return Result.ok(articleService.listTags());
    }

    @PreAuthorize("hasRole('admin')")
    @PostMapping
    public Result<Tag> create(@Valid @RequestBody Tag tag) {
        if (StrUtil.isBlank(tag.getSlug())) {
            tag.setSlug(tag.getName());
        }
        tagMapper.insert(tag);
        return Result.ok(tag);
    }

    @PreAuthorize("hasRole('admin')")
    @PutMapping("/{id}")
    public Result<Tag> update(@PathVariable Long id, @Valid @RequestBody Tag tag) {
        tag.setId(id);
        tagMapper.updateById(tag);
        return Result.ok(tag);
    }

    @PreAuthorize("hasRole('admin')")
    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        tagMapper.deleteById(id);
        return Result.ok();
    }
}
