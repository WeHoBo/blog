-- 博观 · 防混淆词库（2026-12-21）。连接到已有博客数据库后执行，可重复执行。
-- 单元词库：把长得像、容易记混的一组单词单独收在一起；多个单元词库彼此独立。
CREATE TABLE IF NOT EXISTS english_confusable_unit (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(48) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_confusable_unit_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 成员表：删除单元词库只级联清成员，不删除 english_word；删除单词则自动从各单元词库移除。
CREATE TABLE IF NOT EXISTS english_confusable_member (
    unit_id BIGINT NOT NULL,
    word_id BIGINT NOT NULL,
    added_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (unit_id, word_id),
    KEY idx_confusable_word (word_id),
    CONSTRAINT fk_confusable_member_unit FOREIGN KEY (unit_id)
        REFERENCES english_confusable_unit(id) ON DELETE CASCADE,
    CONSTRAINT fk_confusable_member_word FOREIGN KEY (word_id)
        REFERENCES english_word(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
