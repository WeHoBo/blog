package com.blog.front.english;

import com.blog.common.dto.Result;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.util.List;

import static com.blog.front.english.EnglishModel.*;

/**
 * 防混淆词库（管理端）：单元词库的增删改 + 单词成员调整。
 * URL 位于 /api/english/admin/** 下，SecurityConfig 的 URL 规则与这里的 @PreAuthorize 双重限制为管理员。
 */
@RestController
@RequestMapping("/api/english/admin/units")
@RequiredArgsConstructor
public class EnglishConfusableController {
    private final EnglishConfusable confusable;

    @GetMapping
    @PreAuthorize("hasRole('admin')")
    public Result<List<ConfusableUnit>> units() {
        return Result.ok(confusable.units());
    }

    @PostMapping
    @PreAuthorize("hasRole('admin')")
    public Result<Long> create(@RequestBody UnitInput input) {
        return Result.ok(confusable.createUnit(input));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> rename(@PathVariable long id, @RequestBody UnitInput input) {
        confusable.renameUnit(id, input);
        return Result.ok();
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> delete(@PathVariable long id) {
        confusable.deleteUnit(id);
        return Result.ok();
    }

    @PostMapping("/{id}/members")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> members(@PathVariable long id, @RequestBody Membership input) {
        confusable.updateMembers(id, input);
        return Result.ok();
    }

    @ResponseStatus(HttpStatus.BAD_REQUEST)
    @ExceptionHandler({HttpMessageNotReadableException.class, MethodArgumentTypeMismatchException.class,
            MissingServletRequestParameterException.class})
    public Result<Void> badInput() {
        return Result.fail(400, "请检查单元词库参数及格式");
    }
}
