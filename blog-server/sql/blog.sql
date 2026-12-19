CREATE DATABASE IF NOT EXISTS blog DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE blog;

DROP TABLE IF EXISTS operation_log;
DROP TABLE IF EXISTS article_tag;
DROP TABLE IF EXISTS article_revision;
DROP TABLE IF EXISTS upload_file;
DROP TABLE IF EXISTS comment;
DROP TABLE IF EXISTS article;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS tag;
DROP TABLE IF EXISTS friend_link;
DROP TABLE IF EXISTS site_config;
DROP TABLE IF EXISTS user;

-- 用户表
CREATE TABLE user (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    username    VARCHAR(50)  NOT NULL COMMENT '用户名',
    password    VARCHAR(255) NOT NULL COMMENT '密码',
    nickname    VARCHAR(50)  DEFAULT NULL COMMENT '昵称',
    avatar      VARCHAR(500) DEFAULT NULL COMMENT '头像',
    bio         VARCHAR(200) DEFAULT NULL COMMENT '个人简介，用户在个人中心自己写',
    email       VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    role        VARCHAR(20)  DEFAULT 'user' COMMENT '角色 admin/user',
    github_id   VARCHAR(50)  DEFAULT NULL COMMENT 'GitHub openId',
    gitee_id    VARCHAR(50)  DEFAULT NULL COMMENT 'Gitee openId',
    huawei_id   VARCHAR(100) DEFAULT NULL COMMENT '华为 openId',
    source      VARCHAR(20)  DEFAULT 'local' COMMENT '注册来源 local/github/gitee/huawei',
    status      TINYINT      DEFAULT 1 COMMENT '状态 0禁用 1启用',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username),
    -- 第三方账号唯一，防止并发回调为同一 openId 创建重复用户（MySQL 唯一索引允许多行 NULL）
    UNIQUE KEY uk_github_id (github_id),
    UNIQUE KEY uk_gitee_id (gitee_id),
    UNIQUE KEY uk_huawei_id (huawei_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 分类表
CREATE TABLE category (
    id            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    name          VARCHAR(50)  NOT NULL COMMENT '分类名',
    slug          VARCHAR(100) NOT NULL COMMENT '别名',
    parent_id     BIGINT       DEFAULT 0 COMMENT '父分类ID',
    sort          INT          DEFAULT 0 COMMENT '排序',
    article_count INT          DEFAULT 0 COMMENT '文章数量',
    create_time   DATETIME     DEFAULT CURRENT_TIMESTAMP,
    update_time   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分类表';

-- 标签表
CREATE TABLE tag (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    name        VARCHAR(50)  NOT NULL COMMENT '标签名',
    slug        VARCHAR(100) NOT NULL COMMENT '别名',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='标签表';

-- 文章表
CREATE TABLE article (
    id            BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
    title         VARCHAR(200)  NOT NULL COMMENT '标题',
    slug          VARCHAR(200)  NOT NULL COMMENT '别名',
    content_md    LONGTEXT      DEFAULT NULL COMMENT 'Markdown内容',
    content_html  LONGTEXT      DEFAULT NULL COMMENT 'HTML内容',
    summary       VARCHAR(500)  DEFAULT NULL COMMENT '摘要',
    cover         VARCHAR(500)  DEFAULT NULL COMMENT '封面图',
    status        TINYINT       DEFAULT 0 COMMENT '状态 0草稿 1已发布 2回收站',
    publish_at    DATETIME      DEFAULT NULL COMMENT '定时发布时间，到期由后端定时任务自动转为已发布',
    user_id       BIGINT        NOT NULL COMMENT '作者ID',
    category_id   BIGINT        DEFAULT NULL COMMENT '分类ID',
    series        VARCHAR(100)  DEFAULT NULL COMMENT '文章系列名',
    series_order  INT           DEFAULT NULL COMMENT '系列内手动排序（NULL 按发布时间升序）',
    is_top        TINYINT       DEFAULT 0 COMMENT '是否置顶',
    view_count    INT           DEFAULT 0 COMMENT '浏览量',
    comment_count INT           DEFAULT 0 COMMENT '评论数',
    like_count    INT           DEFAULT 0 COMMENT '点赞数',
    word_count    INT           DEFAULT 0 COMMENT '字数',
    is_deleted    TINYINT       DEFAULT 0 COMMENT '逻辑删除 0否 1是',
    create_time   DATETIME      DEFAULT CURRENT_TIMESTAMP,
    update_time   DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_slug (slug),
    KEY idx_category (category_id),
    KEY idx_user (user_id),
    KEY idx_create_time (create_time),
    -- 后台文章列表按置顶和创建时间排序
    KEY idx_list (status, is_deleted, is_top, create_time),
    -- 公开列表和相邻文章使用相同的排序列，兼容历史文章没有 publish_at 的情况。
    KEY idx_article_public_order (status, is_deleted, (COALESCE(is_top,0)), (COALESCE(publish_at,create_time)), id),
    -- 定时发布任务：固定条件 status + publish_at，且 publish_at 非空
    KEY idx_publish_at (status, publish_at),
    -- 系列成员查询 / 列表排除系列文章
    KEY idx_article_series (status, is_deleted, series)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章表';

-- 文章系列表（元信息；与 article.series 字符串关联）
CREATE TABLE article_series (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    name        VARCHAR(100) NOT NULL COMMENT '系列名（与 article.series 对应）',
    slug        VARCHAR(120) DEFAULT NULL COMMENT 'URL 别名，留空时应用生成 series-<id>',
    description VARCHAR(500) DEFAULT NULL COMMENT '系列简介',
    cover       VARCHAR(500) DEFAULT NULL COMMENT '系列封面图',
    is_featured TINYINT      NOT NULL DEFAULT 0 COMMENT '是否精品系列（仅超管可设）',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_series_name (name),
    UNIQUE KEY uk_series_slug (slug),
    KEY idx_series_featured (is_featured, update_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章系列';

-- 文章版本快照表
-- 每次「保存」前把被覆盖的那一版写进来，用于 diff 与回滚。
-- 故意不存 is_deleted / view_count 等运行期字段，只存内容相关的快照。
CREATE TABLE article_revision (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    article_id  BIGINT       NOT NULL COMMENT '文章ID',
    title       VARCHAR(200) DEFAULT NULL COMMENT '标题快照',
    slug        VARCHAR(200) DEFAULT NULL COMMENT '别名快照',
    content_md  LONGTEXT     DEFAULT NULL COMMENT '正文快照',
    summary     VARCHAR(500) DEFAULT NULL COMMENT '摘要快照',
    cover       VARCHAR(500) DEFAULT NULL COMMENT '封面快照',
    category_id BIGINT       DEFAULT NULL COMMENT '分类快照',
    series      VARCHAR(100) DEFAULT NULL COMMENT '系列快照',
    status      TINYINT      DEFAULT NULL COMMENT '保存时的发布状态',
    word_count  INT          DEFAULT 0 COMMENT '字数快照',
    editor_id   BIGINT       DEFAULT NULL COMMENT '本次修改人',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '快照时间',
    PRIMARY KEY (id),
    KEY idx_article_time (article_id, create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章版本快照';

-- 上传文件记录表（素材库）
-- 只记录元信息，实际文件仍由 FileStorage 落盘/上云。
CREATE TABLE upload_file (
    id            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    url           VARCHAR(500) NOT NULL COMMENT '访问地址',
    original_name VARCHAR(255) DEFAULT NULL COMMENT '原始文件名',
    ext           VARCHAR(20)  DEFAULT NULL COMMENT '扩展名（小写）',
    content_type  VARCHAR(100) DEFAULT NULL COMMENT 'Content-Type',
    file_size     BIGINT       DEFAULT 0 COMMENT '字节数',
    uploader_id   BIGINT       DEFAULT NULL COMMENT '上传人ID',
    create_time   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    PRIMARY KEY (id),
    KEY idx_create_time (create_time),
    KEY idx_uploader (uploader_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='上传文件记录';

-- 文章标签关联表
CREATE TABLE article_tag (
    article_id BIGINT NOT NULL,
    tag_id     BIGINT NOT NULL,
    PRIMARY KEY (article_id, tag_id),
    -- 主键最左前缀是 article_id，按 tag_id 反查文章需要单列索引
    KEY idx_tag (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章标签关联表';

-- 评论表
CREATE TABLE comment (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    article_id  BIGINT       NOT NULL COMMENT '文章ID',
    parent_id   BIGINT       DEFAULT 0 COMMENT '父评论ID',
    user_id     BIGINT       NOT NULL COMMENT '评论用户ID',
    content     TEXT         NOT NULL COMMENT '评论内容',
    status      TINYINT      DEFAULT 1 COMMENT '状态 0待审核 1通过 2拒绝',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_article (article_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论表';

-- 站点配置表
CREATE TABLE site_config (
    id           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    config_key   VARCHAR(100) NOT NULL COMMENT '配置键',
    config_value TEXT         DEFAULT NULL COMMENT '配置值',
    description  VARCHAR(255) DEFAULT NULL COMMENT '描述',
    create_time  DATETIME     DEFAULT CURRENT_TIMESTAMP,
    update_time  DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='站点配置表';

-- 友链表
CREATE TABLE friend_link (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    name        VARCHAR(50)  NOT NULL COMMENT '名称',
    url         VARCHAR(500) NOT NULL COMMENT '链接',
    avatar      VARCHAR(500) DEFAULT NULL COMMENT '头像',
    description VARCHAR(200) DEFAULT NULL COMMENT '描述',
    sort        INT          DEFAULT 0 COMMENT '排序',
    status      TINYINT      DEFAULT 1 COMMENT '状态 0隐藏 1显示',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='友链表';

-- 操作日志表
CREATE TABLE operation_log (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id     BIGINT       DEFAULT NULL COMMENT '操作人ID',
    action      VARCHAR(255) DEFAULT NULL COMMENT '操作内容',
    target_id   BIGINT       DEFAULT NULL COMMENT '目标ID',
    target_type VARCHAR(50)  DEFAULT NULL COMMENT '目标类型',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志';
