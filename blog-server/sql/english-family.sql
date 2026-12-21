-- 博观 · 英语树「家族词汇」（2026-12-21）。连接到已有博客数据库后执行，可重复执行。
-- 家族独立于主干/枝干：一个词最多属于一个家族（如「succeed 家族」），同 family_id 的词在单词页一起展示。
CREATE TABLE IF NOT EXISTS english_family (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(64) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_family_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- MySQL 8 不支持 ADD COLUMN / ADD INDEX / ADD CONSTRAINT IF NOT EXISTS，用 information_schema 判断后再执行。
SET @col_exists := (
  SELECT COUNT(*) FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'english_word' AND COLUMN_NAME = 'family_id'
);
SET @ddl := IF(
  @col_exists = 0,
  'ALTER TABLE `english_word` ADD COLUMN `family_id` BIGINT NULL DEFAULT NULL COMMENT ''所属家族（english_family.id），NULL 表示未归类'' AFTER `translation`',
  'SELECT ''english_word.family_id 已存在，跳过'''
);
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idx_exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'english_word' AND INDEX_NAME = 'idx_english_word_family'
);
SET @ddl_idx := IF(
  @idx_exists = 0,
  'ALTER TABLE `english_word` ADD KEY `idx_english_word_family` (`family_id`)',
  'SELECT ''idx_english_word_family 已存在，跳过'''
);
PREPARE stmt_idx FROM @ddl_idx;
EXECUTE stmt_idx;
DEALLOCATE PREPARE stmt_idx;

-- 删除家族时把单词的 family_id 置空（不删词）；清空词库时先删词再删家族。
SET @fk_exists := (
  SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
  WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'english_word'
    AND CONSTRAINT_NAME = 'fk_english_word_family' AND CONSTRAINT_TYPE = 'FOREIGN KEY'
);
SET @ddl_fk := IF(
  @fk_exists = 0,
  'ALTER TABLE `english_word` ADD CONSTRAINT `fk_english_word_family` FOREIGN KEY (`family_id`) REFERENCES `english_family`(`id`) ON DELETE SET NULL',
  'SELECT ''fk_english_word_family 已存在，跳过'''
);
PREPARE stmt_fk FROM @ddl_fk;
EXECUTE stmt_fk;
DEALLOCATE PREPARE stmt_fk;
