package com.blog.front.english;

import com.blog.common.dto.Result;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.util.concurrent.locks.ReentrantLock;

import static com.blog.front.english.EnglishModel.*;

@RestController
@RequestMapping("/api/english")
@RequiredArgsConstructor
public class EnglishController {
    private final EnglishLibrary library;
    private final EnglishEditor editor;
    /** 同一时间只允许一个导入/预览任务：并发请求立即 409，而不是等 50 秒 InnoDB 锁超时。 */
    private final ReentrantLock importLock = new ReentrantLock();

    @GetMapping("/tree")
    public Result<Tree> tree(@AuthenticationPrincipal Long userId) {
        return Result.ok(library.tree(userId));
    }

    // 参数直接绑定到同一个对象，权限检查与实际查询共用同一个 level 值。
    @GetMapping("/words")
    @PreAuthorize("#query.level() == null or hasRole('super')")
    public Result<Page> words(@ModelAttribute Query query, @AuthenticationPrincipal Long userId) {
        return Result.ok(library.words(query, userId));
    }

    @PutMapping("/words/{id}/level")
    @PreAuthorize("isAuthenticated()")
    public Result<Void> progress(@AuthenticationPrincipal Long userId, @PathVariable long id,
                                 @RequestBody Progress input) {
        editor.progress(userId, id, input.level());
        return Result.ok();
    }

    @PostMapping("/admin/branches")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> createBranch(@RequestBody BranchInput input) {
        editor.saveBranch(null, input);
        return Result.ok();
    }

    @PutMapping("/admin/branches/{id}")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> renameBranch(@PathVariable long id, @RequestBody BranchInput input) {
        editor.saveBranch(id, input);
        return Result.ok();
    }

    @DeleteMapping("/admin/branches/{id}")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> deleteBranch(@PathVariable long id) {
        editor.deleteBranch(id);
        return Result.ok();
    }

    @PostMapping("/admin/branches/{id}/members")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> members(@PathVariable long id, @RequestBody Membership input) {
        editor.updateMembers(id, input);
        return Result.ok();
    }

    @PostMapping("/admin/words")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> createWord(@RequestBody WordInput input) {
        editor.saveWord(null, input);
        return Result.ok();
    }

    @PutMapping("/admin/words/{id}")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> editWord(@PathVariable long id, @RequestBody WordInput input) {
        editor.saveWord(id, input);
        return Result.ok();
    }

    /** 设置单词的家族词汇：整组替换为 wordIds 指向的单词（顺序即展示顺序），只存关联。 */
    @PutMapping("/admin/words/{id}/related")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> related(@PathVariable long id, @RequestBody RelatedInput input) {
        editor.saveRelated(id, input.wordIds());
        return Result.ok();
    }

    @DeleteMapping("/admin/words/{id}")
    @PreAuthorize("hasRole('admin')")
    public Result<Void> deleteWord(@PathVariable long id) {
        editor.deleteWord(id);
        return Result.ok();
    }

    /** 清空所有词汇：只超管可用。外键级联清掉进度/归属/索引，主干与枝干保留。 */
    @PostMapping("/admin/vocabulary/clear")
    @PreAuthorize("hasRole('super')")
    public Result<Integer> clearWords() {
        return Result.ok(editor.clearWords());
    }

    @PostMapping("/admin/import")
    @PreAuthorize("hasRole('admin')")
    public Result<ImportResult> upload(@RequestParam MultipartFile file, @RequestParam int trunkId,
            @RequestParam(required = false) Long branchId, @RequestParam(defaultValue = "true") boolean preview) {
        // 锁放在 Controller：editor.importWords 返回时事务已提交，再释放锁，避免“锁放了但事务没提交”的窗口
        if (!importLock.tryLock()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "词库正在导入中，请稍候再试");
        }
        try {
            return Result.ok(editor.importWords(EnglishImport.parse(file), trunkId, branchId, preview));
        } finally {
            importLock.unlock();
        }
    }

    @ResponseStatus(HttpStatus.BAD_REQUEST)
    @ExceptionHandler({HttpMessageNotReadableException.class, MethodArgumentTypeMismatchException.class,
            MissingServletRequestParameterException.class})
    public Result<Void> badInput() {
        return Result.fail(400, "请检查词库参数及格式");
    }
}
