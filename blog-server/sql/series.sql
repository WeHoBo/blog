-- ============================================================
-- 系列功能（2026-12-20）
-- ------------------------------------------------------------
-- 设计口径：
--   - 新建 article_series 表保存系列元信息（简介 / 封面 / 精品标记 / 别名）；
--   - 文章与系列的归属**继续用 article.series 字符串关联**（已有列，零迁移），
--     后台改名时由应用在一个事务里同步 UPDATE article SET series = 新名；
--   - article.series_order 为系列内手动排序（NULL = 按发布时间升序，排在手动排序之后）。
--
-- 幂等：可重复执行（建表 IF NOT EXISTS、列/索引先查 information_schema、回填 INSERT IGNORE）。
-- 顺序：**必须先执行本脚本、再换新 jar**（新实体列不存在会让所有文章读写报错）。
-- ============================================================

USE blog;

CREATE TABLE IF NOT EXISTS article_series (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    name        VARCHAR(100) NOT NULL COMMENT '系列名（与 article.series 对应）',
    slug        VARCHAR(120) DEFAULT NULL COMMENT 'URL 别名，后台留空时由应用生成 series-<id>',
    description VARCHAR(500) DEFAULT NULL COMMENT '系列简介',
    cover       VARCHAR(500) DEFAULT NULL COMMENT '系列封面图',
    is_featured TINYINT      NOT NULL DEFAULT 0 COMMENT '是否精品系列（仅超管可设，进入首页轮播）',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_series_name (name),
    UNIQUE KEY uk_series_slug (slug),
    KEY idx_series_featured (is_featured, update_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章系列';

-- 1) article.series_order：系列内手动排序（NULL = 按发布时间升序）
SET @col_exists := (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'article'
      AND COLUMN_NAME = 'series_order'
);
SET @ddl := IF(
    @col_exists = 0,
    'ALTER TABLE `article` ADD COLUMN `series_order` INT DEFAULT NULL COMMENT ''系列内手动排序（NULL 按发布时间升序）'' AFTER `series`',
    'SELECT ''article.series_order 已存在，跳过'''
);
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2) 系列成员查询 / 列表排除系列文章用的复合索引
SET @idx_exists := (
    SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'article'
      AND INDEX_NAME = 'idx_article_series'
);
SET @ddl_idx := IF(
    @idx_exists = 0,
    'ALTER TABLE `article` ADD INDEX `idx_article_series` (`status`, `is_deleted`, `series`)',
    'SELECT ''idx_article_series 已存在，跳过'''
);
PREPARE stmt2 FROM @ddl_idx;
EXECUTE stmt2;
DEALLOCATE PREPARE stmt2;

-- 3) 存量回填：把 article.series 里已经写过的名字建成系列行。
--    slug 先留 NULL（唯一索引允许多个 NULL），再统一补成 series-<id>，与后台留空时的规则一致。
INSERT IGNORE INTO article_series (name, slug, is_featured, create_time, update_time)
SELECT TRIM(a.series), NULL, 0, NOW(), NOW()
FROM article a
WHERE a.series IS NOT NULL AND TRIM(a.series) <> ''
GROUP BY TRIM(a.series);

UPDATE article_series
SET slug = CONCAT('series-', id)
WHERE slug IS NULL OR slug = '';

-- 核对：当前系列与已发布成员数
SELECT s.id, s.name, s.slug, s.is_featured,
       (SELECT COUNT(*) FROM article a
         WHERE a.series = s.name AND a.status = 1 AND a.is_deleted = 0) AS published_count
FROM article_series s
ORDER BY s.is_featured DESC, s.update_time DESC;
