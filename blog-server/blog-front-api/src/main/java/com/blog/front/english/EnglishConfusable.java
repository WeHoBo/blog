package com.blog.front.english;

import lombok.RequiredArgsConstructor;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.*;

import static com.blog.front.english.EnglishModel.*;
import static com.blog.front.english.EnglishTerms.clean;
import static com.blog.front.english.EnglishTerms.invalid;

/**
 * 防混淆词库（2026-12-21）：按「单元词库」分组记录容易记混的单词。
 * 单元词库之间完全独立，删除词库只解散分组，不删除单词本身。
 */
@Service
@RequiredArgsConstructor
@Transactional
public class EnglishConfusable {
    private final NamedParameterJdbcTemplate db;
    private final JdbcTemplate jdbc;

    @Transactional(readOnly = true)
    public List<ConfusableUnit> units() {
        Map<Long, String> names = new LinkedHashMap<>();
        Map<Long, List<ConfusableWord>> members = new HashMap<>();
        db.query("""
            SELECT u.id AS unit_id, u.name AS unit_name, w.id AS word_id,
                   w.spelling, w.phonetic, w.pos, w.meaning
            FROM english_confusable_unit u
            LEFT JOIN english_confusable_member m ON m.unit_id=u.id
            LEFT JOIN english_word w ON w.id=m.word_id
            ORDER BY u.id, w.spelling, w.id
            """, rs -> {
            long unitId = rs.getLong("unit_id");
            names.putIfAbsent(unitId, rs.getString("unit_name"));
            long wordId = rs.getLong("word_id");
            if (rs.wasNull()) return;
            members.computeIfAbsent(unitId, k -> new ArrayList<>()).add(new ConfusableWord(
                    wordId, rs.getString("spelling"), rs.getString("phonetic"),
                    rs.getString("pos"), rs.getString("meaning")));
        });
        List<ConfusableUnit> result = new ArrayList<>();
        names.forEach((id, name) -> result.add(new ConfusableUnit(id, name, members.getOrDefault(id, List.of()))));
        return result;
    }

    public long createUnit(UnitInput input) {
        String name = clean(input == null ? null : input.name(), "单元词库名称", 48);
        List<Long> ids = wordIds(input == null ? null : input.wordIds());
        if (!ids.isEmpty()) lockWords(ids);
        long id;
        try {
            var key = new GeneratedKeyHolder();
            db.update("INSERT INTO english_confusable_unit (name) VALUES (:name)",
                    new MapSqlParameterSource("name", name), key, new String[]{"id"});
            id = Objects.requireNonNull(key.getKey()).longValue();
        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "已存在同名单元词库");
        }
        insertMembers(id, ids);
        return id;
    }

    public void renameUnit(long id, UnitInput input) {
        String name = clean(input == null ? null : input.name(), "单元词库名称", 48);
        lockUnit(id);
        try {
            jdbc.update("UPDATE english_confusable_unit SET name=? WHERE id=?", name, id);
        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "已存在同名单元词库");
        }
    }

    public void deleteUnit(long id) {
        if (jdbc.update("DELETE FROM english_confusable_unit WHERE id=?", id) == 0)
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "单元词库已不存在");
    }

    public void updateMembers(long unitId, Membership input) {
        List<Long> ids = wordIds(input == null ? null : input.wordIds());
        if (ids.isEmpty()) throw invalid("每次请选择 1 至 200 个单词");
        lockUnit(unitId);
        if (input.remove()) {
            db.update("DELETE FROM english_confusable_member WHERE unit_id=:unit AND word_id IN (:ids)",
                    Map.of("unit", unitId, "ids", ids));
            return;
        }
        lockWords(ids);
        insertMembers(unitId, ids);
    }

    private void lockUnit(long id) {
        if (jdbc.queryForList("SELECT id FROM english_confusable_unit WHERE id=? FOR UPDATE", Long.class, id).isEmpty())
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "单元词库已不存在");
    }

    private void lockWords(Collection<Long> ids) {
        var found = db.queryForList("SELECT id FROM english_word WHERE id IN (:ids) ORDER BY id FOR UPDATE",
                Map.of("ids", ids), Long.class);
        if (found.size() != ids.size()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "部分单词已不存在，请刷新词库");
    }

    private void insertMembers(long unitId, List<Long> ids) {
        if (ids.isEmpty()) return;
        List<Object[]> rows = ids.stream().map(wordId -> new Object[]{unitId, wordId}).toList();
        jdbc.batchUpdate("""
            INSERT INTO english_confusable_member (unit_id, word_id) VALUES (?,?)
            ON DUPLICATE KEY UPDATE word_id=VALUES(word_id)
            """, rows);
    }

    /** 每次 1 至 200 个单词 id；去重并保持稳定顺序，非法值直接 400。 */
    private static List<Long> wordIds(List<Long> raw) {
        if (raw == null) return List.of();
        if (raw.size() > 200 || raw.stream().anyMatch(i -> i == null || i < 1))
            throw invalid("每次请选择 1 至 200 个单词");
        return new ArrayList<>(new TreeSet<>(raw));
    }
}
