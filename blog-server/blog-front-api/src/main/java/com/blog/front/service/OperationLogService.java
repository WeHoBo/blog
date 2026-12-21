package com.blog.front.service;

import com.blog.common.dto.Result;
import com.blog.common.entity.ApplyQuestion;
import com.blog.common.entity.Article;
import com.blog.common.entity.ArticleSeries;
import com.blog.common.entity.Category;
import com.blog.common.entity.Comment;
import com.blog.common.entity.FriendLink;
import com.blog.common.entity.OperationLog;
import com.blog.common.entity.Tag;
import com.blog.common.mapper.OperationLogMapper;
import com.blog.front.config.ApiAccessLogFilter;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.AfterReturning;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Pointcut;
import org.slf4j.MDC;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.util.Map;

/**
 * 操作审计（写进 {@code operation_log} 表，不是文本日志 —— 文本日志会滚掉、没法查询）。
 *
 * <p><b>为什么用 {@code @Around} 而不是 {@code @AfterReturning}</b>：
 * 旧实现只在方法<b>成功返回</b>后写一行，失败的操作完全不留痕。可是审核制下最该查的
 * 恰恰是「谁试过但被拒绝了」—— 比如某个 author 反复去改别人的文章。
 * 改成环绕之后，成功/失败都记，还能顺手把耗时量出来。
 *
 * <p><b>为什么要记 {@code status}</b>：光有「操作名」看不出结果。
 * 同样是「删除文章」，成功和「这不是你的文章」在事后完全无法区分。
 *
 * <p><b>为什么要记 {@code requestId}</b>：后台看到一条失败审计后，能直接拿这个 id 去
 * {@code blog-api-access.log} / {@code blog-api-error.log} 里 grep，把当时那次请求
 * 的前后文（状态码、耗时、堆栈）全部捞出来。没有它，两条链路是断开的。
 *
 * <p><b>为什么删除日志必须跟着方法走完</b>：旧实现把删除挂在 {@code @Before}，
 * 于是「删除被拒绝」也会写一条「删除文章 id=123」—— 审计表会撒谎。
 *
 * <p><b>为什么写库失败只记 ERROR 不回滚业务</b>：审计是旁路。它挂了不该让人发不出文章。
 * 但必须打<b>带堆栈</b>的 ERROR —— 旧代码只打 {@code e.getMessage()}，
 * 等于「审计坏了但你不知道坏在哪行」。
 */
@Slf4j
@Aspect
@Component
@RequiredArgsConstructor
public class OperationLogService {

    private final OperationLogMapper operationLogMapper;

    public void recordSiteWrite(HttpServletRequest request, Long userId, int status, long costMs) {
        try {
            boolean upload = "/api/upload".equals(request.getRequestURI());
            boolean success = status >= 200 && status < 300;
            String action = upload ? "上传素材" : "保存站点设置";
            OperationLog row = new OperationLog();
            row.setUserId(userId);
            row.setAction(success ? action : action + "（HTTP " + status + "）");
            row.setTargetType(upload ? "upload" : "site_config");
            row.setStatus(success ? 1 : 0);
            row.setIp(ApiAccessLogFilter.clientIp(request));
            row.setRequestId((String) request.getAttribute(ApiAccessLogFilter.RID_ATTR));
            row.setCostMs(costMs);
            operationLogMapper.insert(row);
        } catch (Exception e) {
            log.error("站点操作审计写入失败 rid={}", request.getAttribute(ApiAccessLogFilter.RID_ATTR), e);
        }
    }

    /**
     * 需要审计的写操作。
     *
     * <p>⚠️ 加新的写接口时记得往这里补切点，否则那条路径**完全不会留痕**。
     * 历史上就漏过 {@code AuthorController} —— 它是和 {@code ArticleController} 平行的
     * 第二条写入路径，漏掉之后作者写的每一篇文章都没有审计。
     */
    @Pointcut("execution(* com.blog.front.controller.ArticleController.create(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.update(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.delete(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.approve(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.reject(..)) || " +
            "execution(* com.blog.front.controller.AuthorController.create(..)) || " +
            "execution(* com.blog.front.controller.AuthorController.update(..)) || " +
            "execution(* com.blog.front.controller.AuthorController.delete(..)) || " +
            "execution(* com.blog.front.controller.CommentController.create(..)) || " +
            "execution(* com.blog.front.controller.CommentAdminController.delete(..)) || " +
            "execution(* com.blog.front.controller.CommentAdminController.handleReport(..)) || " +
            // 用户管理：改角色 = 提权、改密码 = 能冒用别人账号，这两件事必须留痕。
            // 之前这一整类都没进切点，等于「谁在什么时候把自己提成管理员」查不到。
            "execution(* com.blog.front.controller.AdminUserController.update(..)) || " +
            "execution(* com.blog.front.controller.AdminUserController.delete(..)) || " +
            // —— 第 1 组：文章危险动作（2026-12-16 补）—— 强制删除 / 批量删 / 版本恢复 / 导入
            "execution(* com.blog.front.controller.ArticleController.setFeatured(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.restoreRevision(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.restore(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.batchRestore(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.forceDelete(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.batchForceDelete(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.batchDelete(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.importMd(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.importWord(..)) || " +
            // —— 第 2 组：AI 模型/设置、申请设置（2026-12-16 补）——
            "execution(* com.blog.front.controller.AdminAiController.createModel(..)) || " +
            "execution(* com.blog.front.controller.AdminAiController.updateModel(..)) || " +
            "execution(* com.blog.front.controller.AdminAiController.deleteModel(..)) || " +
            "execution(* com.blog.front.controller.AdminAiController.setDefault(..)) || " +
            "execution(* com.blog.front.controller.AdminAiController.testModel(..)) || " +
            "execution(* com.blog.front.controller.AdminAiController.updateSetting(..)) || " +
            "execution(* com.blog.front.controller.AdminApplyController.save(..)) || " +
            "execution(* com.blog.front.controller.AdminApplyController.delete(..)) || " +
            "execution(* com.blog.front.controller.AdminApplyController.saveSetting(..)) || " +
            // —— 第 3 组：分类 / 标签 / 友链 CRUD（2026-12-16 补）——
            "execution(* com.blog.front.controller.CategoryController.create(..)) || " +
            "execution(* com.blog.front.controller.CategoryController.update(..)) || " +
            "execution(* com.blog.front.controller.CategoryController.delete(..)) || " +
            "execution(* com.blog.front.controller.TagController.create(..)) || " +
            "execution(* com.blog.front.controller.TagController.update(..)) || " +
            "execution(* com.blog.front.controller.TagController.delete(..)) || " +
            "execution(* com.blog.front.controller.FriendLinkController.create(..)) || " +
            "execution(* com.blog.front.controller.FriendLinkController.update(..)) || " +
            "execution(* com.blog.front.controller.FriendLinkController.delete(..)) || " +
            // —— 第 4 组：头像 / 评论举报 / 账号与个人资料（2026-12-16 补）——
            "execution(* com.blog.front.controller.UploadController.uploadAvatar(..)) || " +
            "execution(* com.blog.front.controller.CommentController.report(..)) || " +
            "execution(* com.blog.front.controller.AccountController.sendSms(..)) || " +
            "execution(* com.blog.front.controller.AccountController.register(..)) || " +
            "execution(* com.blog.front.controller.AccountController.login(..)) || " +
            "execution(* com.blog.front.controller.AccountController.loginBySms(..)) || " +
            "execution(* com.blog.front.controller.AccountController.resetPassword(..)) || " +
            "execution(* com.blog.front.controller.AccountController.changePassword(..)) || " +
            "execution(* com.blog.front.controller.AccountController.bindPhone(..)) || " +
            "execution(* com.blog.front.controller.AuthController.updateProfile(..)) || " +
            "execution(* com.blog.front.controller.OAuthController.exchange(..)) || " +
            // —— 第 5 组：系列管理 / 文章归属系列（2026-12-20 系列功能）——
            "execution(* com.blog.front.controller.AdminSeriesController.create(..)) || " +
            "execution(* com.blog.front.controller.AdminSeriesController.update(..)) || " +
            "execution(* com.blog.front.controller.AdminSeriesController.delete(..)) || " +
            "execution(* com.blog.front.controller.AdminSeriesController.setFeatured(..)) || " +
            "execution(* com.blog.front.controller.AdminSeriesController.order(..)) || " +
            "execution(* com.blog.front.controller.ArticleController.assignSeries(..)) || " +
            // —— 第 6 组：英语树词库管理（2026-12-21）。只记管理端写操作：
            // 学习进度 progress 是每个用户点一下就写一条，量级「词数 × 用户数」，
            // 记进来只会把审计表刷满，它不是安全事件。 ——
            "execution(* com.blog.front.english.EnglishController.createBranch(..)) || " +
            "execution(* com.blog.front.english.EnglishController.renameBranch(..)) || " +
            "execution(* com.blog.front.english.EnglishController.deleteBranch(..)) || " +
            "execution(* com.blog.front.english.EnglishController.members(..)) || " +
            "execution(* com.blog.front.english.EnglishController.createWord(..)) || " +
            "execution(* com.blog.front.english.EnglishController.editWord(..)) || " +
            "execution(* com.blog.front.english.EnglishController.related(..)) || " +
            "execution(* com.blog.front.english.EnglishController.deleteWord(..)) || " +
            "execution(* com.blog.front.english.EnglishController.upload(..)) || " +
            "execution(* com.blog.front.english.EnglishController.clearWords(..)) || " +
            // 防混淆词库（单元词库）写操作
            "execution(* com.blog.front.english.EnglishConfusableController.create(..)) || " +
            "execution(* com.blog.front.english.EnglishConfusableController.rename(..)) || " +
            "execution(* com.blog.front.english.EnglishConfusableController.delete(..)) || " +
            "execution(* com.blog.front.english.EnglishConfusableController.members(..))")
    public void writeOperations() {
    }

    @Around("writeOperations()")
    public Object auditWrite(ProceedingJoinPoint pjp) throws Throwable {
        long start = System.currentTimeMillis();
        Object result = null;
        boolean success = true;
        try {
            result = pjp.proceed();
            return result;
        } catch (Throwable t) {
            success = false;
            throw t;
        } finally {
            try {
                write(pjp, result, success, System.currentTimeMillis() - start);
            } catch (Exception e) {
                // 旁路失败绝不影响业务，但必须留堆栈，否则"审计静默失效"没人发现
                log.error("审计写入失败（业务不受影响）: {}", pjp.getSignature().toShortString(), e);
            }
        }
    }

    /**
     * 答题通过、授予 author 角色。
     *
     * <p>只记「授予成功」的那一次：答错是正常业务结果，每次都记只会把审计表刷满噪音。
     * 但这条记录很重要 —— 它是一次<b>无人值守的提权</b>，必须能回答「这个人什么时候、
     * 靠哪套题拿到发布权限的」。
     */
    @AfterReturning(pointcut = "execution(* com.blog.front.service.ApplyService.submit(..))",
            returning = "ret")
    public void auditApplyGrant(JoinPoint jp, Object ret) {
        try {
            if (!(ret instanceof Map<?, ?> map)) {
                return;
            }
            if (!Boolean.TRUE.equals(map.get("passed"))) {
                return;
            }
            OperationLog row = base("授予作者权限（答题通过）", "user",
                    jp.getArgs().length > 0 && jp.getArgs()[0] instanceof Long id ? id : currentUserId());
            row.setStatus(1);
            operationLogMapper.insert(row);
        } catch (Exception e) {
            log.error("授予权限审计写入失败: {}", jp.getSignature().toShortString(), e);
        }
    }

    // =================================================================
    // 内部
    // =================================================================

    private void write(ProceedingJoinPoint pjp, Object result, boolean success, long costMs) {
        String method = pjp.getSignature().getName();
        String declaring = pjp.getSignature().getDeclaringType().getSimpleName();

        String targetType = targetTypeOf(declaring, method);
        String action = actionOf(declaring, method, targetType, success, pjp.getArgs());
        Long targetId = targetIdOf(result, pjp.getArgs());

        OperationLog row = base(action, targetType, currentUserId());
        row.setTargetId(targetId);
        row.setStatus(success ? 1 : 0);
        row.setCostMs(costMs);
        operationLogMapper.insert(row);
    }

    /**
     * 组装公共字段（用户、IP、链路 ID）。
     *
     * <p>IP 在这里存<b>原值</b>：审计是安全证据，打码就没法定位来源了。
     * 文本日志那侧才打码（见 {@link ApiAccessLogFilter#maskIp}）。
     */
    private OperationLog base(String action, String targetType, Long userId) {
        OperationLog row = new OperationLog();
        row.setUserId(userId);
        row.setAction(action);
        row.setTargetType(targetType);
        row.setIp(clientIp());
        row.setRequestId(requestId());
        return row;
    }

    String actionOf(String declaring, String method, String targetType, boolean success) {
        return actionOf(declaring, method, targetType, success, null);
    }

    String actionOf(String declaring, String method, String targetType, boolean success, Object[] args) {
        // 英语树导入接口同时承担“预览”和“确认导入”：预览不写库，不能记成导入成功。
        if ("EnglishController".equals(declaring) && "upload".equals(method)
                && args != null && args.length > 3 && Boolean.TRUE.equals(args[3])) {
            return success ? "预览英语词库" : "预览英语词库（失败）";
        }
        // 先按「类名#方法名」精确匹配：不同控制器的同名方法（save / delete / update）动作完全不同，
        // 只按方法名猜会把「删除申请题目」写成「删除文章」——错的审计比没有审计更危险。
        String action = switch (declaring + "#" + method) {
            // 原有白名单
            case "ArticleController#create" -> "新增文章";
            case "ArticleController#update" -> "修改文章";
            case "ArticleController#delete" -> "删除文章";
            case "ArticleController#approve" -> "审核通过";
            case "ArticleController#reject" -> "审核驳回";
            case "AuthorController#create" -> "作者提交文章";
            case "AuthorController#update" -> "作者修改文章";
            case "AuthorController#delete" -> "作者删除文章";
            case "CommentController#create" -> "发表评论";
            case "CommentAdminController#delete" -> "删除评论";
            case "AdminUserController#update" -> "修改用户";
            case "AdminUserController#delete" -> "删除用户";
            // 第 1 组：文章危险动作
            case "ArticleController#setFeatured" -> "设置精品";
            case "ArticleController#restoreRevision" -> "恢复历史版本";
            case "ArticleController#restore" -> "恢复文章";
            case "ArticleController#batchRestore" -> "批量恢复文章";
            case "ArticleController#forceDelete" -> "彻底删除文章";
            case "ArticleController#batchForceDelete" -> "批量彻底删除文章";
            case "ArticleController#batchDelete" -> "批量删除文章";
            case "ArticleController#importMd" -> "导入 Markdown 文章";
            case "ArticleController#importWord" -> "导入 Word 文章";
            // 第 2 组：AI 模型 / 设置、申请设置
            case "AdminAiController#createModel" -> "新增 AI 模型";
            case "AdminAiController#updateModel" -> "修改 AI 模型";
            case "AdminAiController#deleteModel" -> "删除 AI 模型";
            case "AdminAiController#setDefault" -> "设为默认 AI 模型";
            case "AdminAiController#testModel" -> "测试 AI 模型";
            case "AdminAiController#updateSetting" -> "保存 AI 设置";
            case "AdminApplyController#save" -> "新增/修改申请题目";
            case "AdminApplyController#delete" -> "删除申请题目";
            case "AdminApplyController#saveSetting" -> "保存申请设置";
            // 第 3 组：分类 / 标签 / 友链
            case "CategoryController#create" -> "新增分类";
            case "CategoryController#update" -> "修改分类";
            case "CategoryController#delete" -> "删除分类";
            case "TagController#create" -> "新增标签";
            case "TagController#update" -> "修改标签";
            case "TagController#delete" -> "删除标签";
            case "FriendLinkController#create" -> "新增友链";
            case "FriendLinkController#update" -> "修改友链";
            case "FriendLinkController#delete" -> "删除友链";
            // 第 4 组：头像 / 评论举报 / 账号与个人资料
            case "UploadController#uploadAvatar" -> "上传头像";
            case "CommentController#report" -> "举报评论";
            case "AccountController#sendSms" -> "发送短信验证码";
            case "AccountController#register" -> "用户注册";
            case "AccountController#login" -> "密码登录";
            case "AccountController#loginBySms" -> "验证码登录";
            case "AccountController#resetPassword" -> "重置密码";
            case "AccountController#changePassword" -> "修改密码";
            case "AccountController#bindPhone" -> "绑定手机号";
            case "AuthController#updateProfile" -> "修改个人资料";
            case "OAuthController#exchange" -> "第三方登录";
            // 第 5 组：系列
            case "AdminSeriesController#create" -> "新增系列";
            case "AdminSeriesController#update" -> "修改系列";
            case "AdminSeriesController#delete" -> "删除系列";
            case "AdminSeriesController#setFeatured" -> "设置精品系列";
            case "AdminSeriesController#order" -> "调整系列文章顺序";
            case "ArticleController#assignSeries" -> "批量设置文章系列";
            // 第 6 组：英语树词库管理
            case "EnglishController#createBranch" -> "新增英语枝干";
            case "EnglishController#renameBranch" -> "修改英语枝干";
            case "EnglishController#deleteBranch" -> "删除英语枝干";
            case "EnglishController#members" -> "调整英语枝干成员";
            case "EnglishController#createWord" -> "新增英语单词";
            case "EnglishController#editWord" -> "修改英语单词";
            case "EnglishController#related" -> "调整单词家族词汇";
            case "EnglishController#deleteWord" -> "删除英语单词";
            case "EnglishController#upload" -> "导入英语词库";
            case "EnglishController#clearWords" -> "清空英语词库";
            // 防混淆词库（单元词库）
            case "EnglishConfusableController#create" -> "新增防混淆单元词库";
            case "EnglishConfusableController#rename" -> "重命名防混淆单元词库";
            case "EnglishConfusableController#delete" -> "删除防混淆单元词库";
            case "EnglishConfusableController#members" -> "调整防混淆单元词库单词";
            default -> {
                // 新增切点但忘了写动作名时，至少落到可读的通用名，不绝写错类
                if ("CommentAdminController".equals(declaring) && "handleReport".equals(method)) {
                    yield "处理举报";
                }
                yield "其他写操作";
            }
        };
        // 失败时在动作后面标一下，后台列表一眼能看出来
        return success ? action : action + "（失败）";
    }

    String targetTypeOf(String declaring, String method) {
        // 用户管理必须单独归一类：混进 article 的话，审计表会写成「删除文章 target_id=8」，
        // 而实际删的是一个用户 —— 错的审计比没有审计更危险。
        if ("AdminUserController".equals(declaring)) {
            return "user";
        }
        if ("CommentController".equals(declaring) || "CommentAdminController".equals(declaring)) {
            // 举报（用户提交 / 管理员处理）归 comment_report；其它评论动作归 comment
            return ("handleReport".equals(method) || "report".equals(method)) ? "comment_report" : "comment";
        }
        if ("AdminAiController".equals(declaring)) {
            return "ai";
        }
        if ("AdminApplyController".equals(declaring)) {
            return "apply";
        }
        if ("CategoryController".equals(declaring)) {
            return "category";
        }
        if ("TagController".equals(declaring)) {
            return "tag";
        }
        if ("FriendLinkController".equals(declaring)) {
            return "friend_link";
        }
        if ("UploadController".equals(declaring)) {
            return "upload";
        }
        if ("AccountController".equals(declaring) || "AuthController".equals(declaring)
                || "OAuthController".equals(declaring)) {
            return "user";
        }
        if ("AdminSeriesController".equals(declaring)) {
            return "series";
        }
        if ("EnglishController".equals(declaring) || "EnglishConfusableController".equals(declaring)) {
            return "english";
        }
        return "article";
    }

    /**
     * 目标 ID：优先从返回值里取（新增类接口只能这样拿到新 ID），
     * 其次取第一个 Long 入参（update/delete/approve 的第一个参数都是 id）。
     */
    private Long targetIdOf(Object result, Object[] args) {
        if (result instanceof Result<?> r) {
            if (r.getData() instanceof Article article) {
                return article.getId();
            }
            if (r.getData() instanceof Comment comment) {
                return comment.getId();
            }
            if (r.getData() instanceof Category category) {
                return category.getId();
            }
            if (r.getData() instanceof Tag tag) {
                return tag.getId();
            }
            if (r.getData() instanceof FriendLink link) {
                return link.getId();
            }
            if (r.getData() instanceof ApplyQuestion question) {
                return question.getId();
            }
            if (r.getData() instanceof ArticleSeries series) {
                return series.getId();
            }
        }
        for (Object arg : args) {
            if (arg instanceof Long id) {
                return id;
            }
        }
        return null;
    }

    private Long currentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !(authentication.getPrincipal() instanceof Long userId)) {
            return null;
        }
        return userId;
    }

    private String requestId() {
        String rid = MDC.get("rid");
        if (rid != null && !rid.isBlank()) {
            return rid;
        }
        ServletRequestAttributes attrs = requestAttributes();
        if (attrs != null && attrs.getResponse() != null) {
            return attrs.getResponse().getHeader(ApiAccessLogFilter.RID_HEADER);
        }
        return null;
    }

    private String clientIp() {
        ServletRequestAttributes attrs = requestAttributes();
        if (attrs == null || attrs.getRequest() == null) {
            return null;
        }
        HttpServletRequest request = attrs.getRequest();
        return ApiAccessLogFilter.clientIp(request);
    }

    private ServletRequestAttributes requestAttributes() {
        return RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes sra ? sra : null;
    }
}
