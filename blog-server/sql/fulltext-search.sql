-- =====================================================================
-- 正文全文搜索（2026-12-15）
-- 为 article 建 ngram FULLTEXT 索引，让关键词能命中 content_md（正文）。
-- 幂等，可重复执行。
--
-- ⚠️ 部署顺序：**先跑这份 SQL，再换 jar**。
--    jar 启动时会探测索引 ft_article_search 是否存在：存在才在搜索里拼
--    MATCH ... AGAINST；不存在则自动退回原来的 LIKE，搜索不会 500，
--    但正文仍然搜不到。
-- 执行：mysql -uroot -p blog < fulltext-search.sql
-- =====================================================================

-- ---------- 1. FULLTEXT 索引 ----------
SET @idx_exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME   = 'article'
    AND INDEX_NAME   = 'ft_article_search'
);

SET @ddl := IF(
  @idx_exists = 0,
  'ALTER TABLE `article` ADD FULLTEXT INDEX `ft_article_search` (`title`, `summary`, `content_md`) WITH PARSER ngram',
  'SELECT ''ft_article_search 已存在，跳过'''
);

PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------- 2. 自检（只读） ----------
-- 应看到 Key_name = ft_article_search，Index_type = FULLTEXT
SHOW INDEX FROM `article` WHERE Key_name = 'ft_article_search';

-- 冒烟：搜“容器”应命中正文里出现这两个字的文章
-- SELECT id, title FROM article
--  WHERE status = 1 AND is_deleted = 0
--    AND MATCH(title, summary, content_md) AGAINST ('+"容器"' IN BOOLEAN MODE)
--  LIMIT 5;
