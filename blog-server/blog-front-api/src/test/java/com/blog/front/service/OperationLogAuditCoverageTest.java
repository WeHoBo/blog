package com.blog.front.service;

import com.blog.common.mapper.OperationLogMapper;
import org.aspectj.lang.annotation.Pointcut;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Method;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mock;

/**
 * 操作审计扩容（2026-12-16）：把「文章危险动作」「AI 配置 / 申请设置」补进切点与动作映射。
 * 这里只锁静态约定：切点包含这些方法；动作名/目标类型按「类名#方法」区分，同名方法不串台。
 */
class OperationLogAuditCoverageTest {

    private final OperationLogService service = new OperationLogService(mock(OperationLogMapper.class));

    @Test
    void pointcut_coversDangerousArticleActionsAndAiApplySettings() throws Exception {
        Method m = OperationLogService.class.getMethod("writeOperations");
        String p = m.getAnnotation(Pointcut.class).value();
        String[] required = {
                // 第 1 组：文章危险动作
                "ArticleController.forceDelete",
                "ArticleController.batchForceDelete",
                "ArticleController.batchDelete",
                "ArticleController.restoreRevision",
                "ArticleController.restore(",
                "ArticleController.batchRestore",
                "ArticleController.setFeatured",
                "ArticleController.importMd",
                "ArticleController.importWord",
                // 第 2 组：AI 配置 / 申请设置
                "AdminAiController.createModel",
                "AdminAiController.updateModel",
                "AdminAiController.deleteModel",
                "AdminAiController.setDefault",
                "AdminAiController.testModel",
                "AdminAiController.updateSetting",
                "AdminApplyController.save(",
                "AdminApplyController.delete(",
                "AdminApplyController.saveSetting",
                // 第 3 组：分类 / 标签 / 友链
                "CategoryController.create(",
                "CategoryController.update(",
                "CategoryController.delete(",
                "TagController.create(",
                "TagController.update(",
                "TagController.delete(",
                "FriendLinkController.create(",
                "FriendLinkController.update(",
                "FriendLinkController.delete(",
                // 第 4 组：头像 / 评论举报 / 账号与个人资料
                "UploadController.uploadAvatar",
                "CommentController.report",
                "AccountController.sendSms",
                "AccountController.register",
                "AccountController.login(",
                "AccountController.loginBySms",
                "AccountController.resetPassword",
                "AccountController.changePassword",
                "AccountController.bindPhone",
                "AuthController.updateProfile",
                "OAuthController.exchange",
                // 第 5 组：系列管理 / 文章归属系列（2026-12-20）
                "AdminSeriesController.create",
                "AdminSeriesController.update",
                "AdminSeriesController.delete",
                "AdminSeriesController.setFeatured",
                "AdminSeriesController.order",
                "ArticleController.assignSeries",
                // 第 6 组：英语树词库管理（2026-12-21）
                "EnglishController.createBranch",
                "EnglishController.renameBranch",
                "EnglishController.deleteBranch",
                "EnglishController.members",
                "EnglishController.createWord",
                "EnglishController.editWord",
                "EnglishController.deleteWord",
                "EnglishController.upload",
                "EnglishController.clearWords",
                // 防混淆词库（单元词库）
                "EnglishConfusableController.create",
                "EnglishConfusableController.rename",
                "EnglishConfusableController.delete",
                "EnglishConfusableController.members",
        };
        for (String sig : required) {
            assertTrue(p.contains(sig), "切点缺少: " + sig);
        }
    }

    @Test
    void actionOf_mapsNewActionsByDeclaringClass() {
        assertEquals("彻底删除文章", service.actionOf("ArticleController", "forceDelete", "article", true));
        assertEquals("彻底删除文章（失败）", service.actionOf("ArticleController", "forceDelete", "article", false));
        assertEquals("恢复历史版本", service.actionOf("ArticleController", "restoreRevision", "article", true));
        assertEquals("批量彻底删除文章", service.actionOf("ArticleController", "batchForceDelete", "article", true));
        assertEquals("设置精品", service.actionOf("ArticleController", "setFeatured", "article", true));
        assertEquals("导入 Word 文章", service.actionOf("ArticleController", "importWord", "article", true));
        assertEquals("删除 AI 模型", service.actionOf("AdminAiController", "deleteModel", "ai", true));
        assertEquals("保存 AI 设置", service.actionOf("AdminAiController", "updateSetting", "ai", true));
        assertEquals("删除申请题目", service.actionOf("AdminApplyController", "delete", "apply", true));
        assertEquals("保存申请设置", service.actionOf("AdminApplyController", "saveSetting", "apply", true));

        // 同名方法在不同控制器不能串台
        assertEquals("删除文章", service.actionOf("ArticleController", "delete", "article", true));
        assertEquals("删除用户", service.actionOf("AdminUserController", "delete", "user", true));
        assertEquals("删除评论", service.actionOf("CommentAdminController", "delete", "comment", true));
        assertEquals("处理举报", service.actionOf("CommentAdminController", "handleReport", "comment_report", true));
        assertEquals("新增文章", service.actionOf("ArticleController", "create", "article", true));
        assertEquals("作者提交文章", service.actionOf("AuthorController", "create", "article", true));
        assertEquals("发表评论", service.actionOf("CommentController", "create", "comment", true));
    }

    @Test
    void actionOf_mapsGroup3AndGroup4Actions() {
        assertEquals("新增分类", service.actionOf("CategoryController", "create", "category", true));
        assertEquals("修改分类", service.actionOf("CategoryController", "update", "category", true));
        assertEquals("删除分类（失败）", service.actionOf("CategoryController", "delete", "category", false));
        assertEquals("新增标签", service.actionOf("TagController", "create", "tag", true));
        assertEquals("修改标签", service.actionOf("TagController", "update", "tag", true));
        assertEquals("删除标签", service.actionOf("TagController", "delete", "tag", true));
        assertEquals("新增友链", service.actionOf("FriendLinkController", "create", "friend_link", true));
        assertEquals("修改友链", service.actionOf("FriendLinkController", "update", "friend_link", true));
        assertEquals("删除友链", service.actionOf("FriendLinkController", "delete", "friend_link", true));

        assertEquals("上传头像", service.actionOf("UploadController", "uploadAvatar", "upload", true));
        assertEquals("举报评论", service.actionOf("CommentController", "report", "comment_report", true));
        assertEquals("发送短信验证码", service.actionOf("AccountController", "sendSms", "user", true));
        assertEquals("用户注册", service.actionOf("AccountController", "register", "user", true));
        assertEquals("密码登录", service.actionOf("AccountController", "login", "user", true));
        assertEquals("验证码登录", service.actionOf("AccountController", "loginBySms", "user", true));
        assertEquals("重置密码", service.actionOf("AccountController", "resetPassword", "user", true));
        assertEquals("修改密码", service.actionOf("AccountController", "changePassword", "user", true));
        assertEquals("绑定手机号", service.actionOf("AccountController", "bindPhone", "user", true));
        assertEquals("修改个人资料", service.actionOf("AuthController", "updateProfile", "user", true));
        assertEquals("第三方登录", service.actionOf("OAuthController", "exchange", "user", true));

        // 同名 create/update/delete 不串台（分类 / 标签 / 友链 / 文章各归各的）
        assertEquals("新增文章", service.actionOf("ArticleController", "create", "article", true));
        assertEquals("修改友链", service.actionOf("FriendLinkController", "update", "friend_link", true));
    }

    @Test
    void targetTypeOf_distinguishesGroup3AndGroup4Types() {
        assertEquals("category", service.targetTypeOf("CategoryController", "create"));
        assertEquals("tag", service.targetTypeOf("TagController", "delete"));
        assertEquals("friend_link", service.targetTypeOf("FriendLinkController", "update"));
        assertEquals("upload", service.targetTypeOf("UploadController", "uploadAvatar"));
        assertEquals("comment_report", service.targetTypeOf("CommentController", "report"));
        assertEquals("comment", service.targetTypeOf("CommentController", "create"));
        assertEquals("user", service.targetTypeOf("AccountController", "login"));
        assertEquals("user", service.targetTypeOf("AuthController", "updateProfile"));
        assertEquals("user", service.targetTypeOf("OAuthController", "exchange"));
    }

    @Test
    void actionOf_mapsSeriesActions() {
        assertEquals("新增系列", service.actionOf("AdminSeriesController", "create", "series", true));
        assertEquals("修改系列", service.actionOf("AdminSeriesController", "update", "series", true));
        assertEquals("删除系列（失败）", service.actionOf("AdminSeriesController", "delete", "series", false));
        assertEquals("设置精品系列", service.actionOf("AdminSeriesController", "setFeatured", "series", true));
        assertEquals("调整系列文章顺序", service.actionOf("AdminSeriesController", "order", "series", true));
        assertEquals("批量设置文章系列", service.actionOf("ArticleController", "assignSeries", "article", true));
        assertEquals("series", service.targetTypeOf("AdminSeriesController", "delete"));
        assertEquals("article", service.targetTypeOf("ArticleController", "assignSeries"));
    }

    @Test
    void actionOf_mapsEnglishTreeActions() {
        assertEquals("新增英语枝干", service.actionOf("EnglishController", "createBranch", "english", true));
        assertEquals("修改英语枝干", service.actionOf("EnglishController", "renameBranch", "english", true));
        assertEquals("删除英语枝干（失败）", service.actionOf("EnglishController", "deleteBranch", "english", false));
        assertEquals("调整英语枝干成员", service.actionOf("EnglishController", "members", "english", true));
        assertEquals("新增英语单词", service.actionOf("EnglishController", "createWord", "english", true));
        assertEquals("修改英语单词", service.actionOf("EnglishController", "editWord", "english", true));
        assertEquals("删除英语单词", service.actionOf("EnglishController", "deleteWord", "english", true));
        assertEquals("导入英语词库", service.actionOf("EnglishController", "upload", "english", true));
        assertEquals("预览英语词库", service.actionOf("EnglishController", "upload", "english", true,
                new Object[]{null, 1, null, true}));
        assertEquals("预览英语词库（失败）", service.actionOf("EnglishController", "upload", "english", false,
                new Object[]{null, 1, null, true}));
        assertEquals("导入英语词库", service.actionOf("EnglishController", "upload", "english", true,
                new Object[]{null, 1, null, false}));
        assertEquals("清空英语词库", service.actionOf("EnglishController", "clearWords", "english", true));
        assertEquals("english", service.targetTypeOf("EnglishController", "clearWords"));
        // 防混淆词库（单元词库）
        assertEquals("新增防混淆单元词库", service.actionOf("EnglishConfusableController", "create", "english", true));
        assertEquals("重命名防混淆单元词库", service.actionOf("EnglishConfusableController", "rename", "english", true));
        assertEquals("删除防混淆单元词库（失败）", service.actionOf("EnglishConfusableController", "delete", "english", false));
        assertEquals("调整防混淆单元词库单词", service.actionOf("EnglishConfusableController", "members", "english", true));
        assertEquals("english", service.targetTypeOf("EnglishConfusableController", "members"));
        // 同名 create/update 不能串到文章上
        assertEquals("新增文章", service.actionOf("ArticleController", "create", "article", true));
    }

    @Test
    void targetTypeOf_distinguishesAiApplyUserComment() {
        assertEquals("ai", service.targetTypeOf("AdminAiController", "createModel"));
        assertEquals("apply", service.targetTypeOf("AdminApplyController", "save"));
        assertEquals("user", service.targetTypeOf("AdminUserController", "update"));
        assertEquals("comment", service.targetTypeOf("CommentAdminController", "delete"));
        assertEquals("comment_report", service.targetTypeOf("CommentAdminController", "handleReport"));
        assertEquals("article", service.targetTypeOf("ArticleController", "forceDelete"));
        assertEquals("article", service.targetTypeOf("AuthorController", "create"));
    }
}
