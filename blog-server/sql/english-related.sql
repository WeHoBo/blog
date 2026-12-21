-- 博观 · 单词的家族词汇（2026-12-21）。连接到已有博客数据库后执行，可重复执行。
-- 每个单词可挂一组「家族词汇」：只存单词之间的关联，展示时从 english_word 读取拼写、词性和汉语意思。
-- 与主干/枝干（分类）以及 english_family（分类家族）完全独立，删除任一单词自动解除关联。
CREATE TABLE IF NOT EXISTS english_word_related (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    word_id BIGINT NOT NULL,
    related_id BIGINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_word_related (word_id, related_id),
    KEY idx_related_word (related_id),
    CONSTRAINT fk_word_related_word FOREIGN KEY (word_id)
        REFERENCES english_word(id) ON DELETE CASCADE,
    CONSTRAINT fk_word_related_target FOREIGN KEY (related_id)
        REFERENCES english_word(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
