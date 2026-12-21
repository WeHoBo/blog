-- 博观 · 英语树。连接到已有博客数据库后执行。可以重复执行，不导入示例词汇。
CREATE TABLE IF NOT EXISTS english_trunk (
    id TINYINT NOT NULL PRIMARY KEY,
    name VARCHAR(24) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO english_trunk (id, name) VALUES (1, '考研词汇'), (2, '四级词汇'), (3, '六级词汇')
ON DUPLICATE KEY UPDATE name = VALUES(name);

CREATE TABLE IF NOT EXISTS english_branch (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    trunk_id TINYINT NOT NULL,
    name VARCHAR(32) NOT NULL,
    UNIQUE KEY uk_branch_name (trunk_id, name),
    UNIQUE KEY uk_branch_origin (id, trunk_id),
    CONSTRAINT fk_english_branch_origin FOREIGN KEY (trunk_id) REFERENCES english_trunk(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS english_word (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    spelling VARCHAR(100) NOT NULL,
    phonetic VARCHAR(160) NOT NULL,
    pos VARCHAR(80) NOT NULL,
    meaning VARCHAR(1000) NOT NULL,
    example VARCHAR(1000) NOT NULL,
    translation VARCHAR(1000) NOT NULL DEFAULT '',
    UNIQUE KEY uk_english_spelling (spelling)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS english_word_trunk (
    word_id BIGINT NOT NULL,
    trunk_id TINYINT NOT NULL,
    PRIMARY KEY (word_id, trunk_id),
    KEY idx_trunk_words (trunk_id, word_id),
    CONSTRAINT fk_english_member_word FOREIGN KEY (word_id) REFERENCES english_word(id) ON DELETE CASCADE,
    CONSTRAINT fk_english_member_origin FOREIGN KEY (trunk_id) REFERENCES english_trunk(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 两个复合外键保证：所属主干必须含有该词，目标枝干也必须属于这个主干。
CREATE TABLE IF NOT EXISTS english_word_branch (
    word_id BIGINT NOT NULL,
    trunk_id TINYINT NOT NULL,
    branch_id BIGINT NOT NULL,
    PRIMARY KEY (word_id, branch_id),
    KEY idx_branch_words (branch_id, trunk_id, word_id),
    CONSTRAINT fk_english_source FOREIGN KEY (word_id, trunk_id)
        REFERENCES english_word_trunk(word_id, trunk_id) ON DELETE CASCADE,
    CONSTRAINT fk_english_destination FOREIGN KEY (branch_id, trunk_id)
        REFERENCES english_branch(id, trunk_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 词项 → 单词。英文按词、中文按单字及相邻双字索引，短词也能检索。
CREATE TABLE IF NOT EXISTS english_term (
    term VARCHAR(100) NOT NULL,
    word_id BIGINT NOT NULL,
    PRIMARY KEY (term, word_id),
    KEY idx_term_word (word_id),
    CONSTRAINT fk_english_term_word FOREIGN KEY (word_id) REFERENCES english_word(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- 没有记录表示尚未学习。不同主干共享同一用户的单词进度。
CREATE TABLE IF NOT EXISTS english_progress (
    user_id BIGINT NOT NULL,
    word_id BIGINT NOT NULL,
    level TINYINT NOT NULL,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, word_id),
    KEY idx_user_level (user_id, level, word_id),
    CONSTRAINT chk_english_level CHECK (level BETWEEN 1 AND 5),
    CONSTRAINT fk_english_progress_word FOREIGN KEY (word_id) REFERENCES english_word(id) ON DELETE CASCADE,
    CONSTRAINT fk_english_progress_user FOREIGN KEY (user_id) REFERENCES `user`(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
