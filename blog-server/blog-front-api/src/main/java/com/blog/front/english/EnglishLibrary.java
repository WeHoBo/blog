package com.blog.front.english;

import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.*;

import static com.blog.front.english.EnglishModel.*;
import static com.blog.front.english.EnglishTerms.invalid;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EnglishLibrary {
    private final NamedParameterJdbcTemplate db;

    public Tree tree(Long userId) {
        var params = new MapSqlParameterSource("uid", userId);
        Map<Integer, List<Branch>> groups = new HashMap<>();
        db.query("""
            SELECT b.id, b.trunk_id, b.name, COUNT(m.word_id) AS total, COUNT(p.word_id) AS mastered
            FROM english_branch b LEFT JOIN english_word_branch m ON m.branch_id=b.id
            LEFT JOIN english_progress p ON p.word_id=m.word_id AND p.user_id=:uid AND p.level=5
            GROUP BY b.id, b.trunk_id, b.name ORDER BY b.id
            """, params, rs -> {
            int origin = rs.getInt("trunk_id");
            groups.computeIfAbsent(origin, k -> new ArrayList<>()).add(new Branch(
                    rs.getLong("id"), origin, rs.getString("name"), rs.getInt("total"), rs.getInt("mastered")));
        });
        List<Trunk> trunks = db.query("""
            SELECT t.id, t.name, COUNT(m.word_id) AS total, COUNT(p.word_id) AS mastered
            FROM english_trunk t LEFT JOIN english_word_trunk m ON m.trunk_id=t.id
            LEFT JOIN english_progress p ON p.word_id=m.word_id AND p.user_id=:uid AND p.level=5
            GROUP BY t.id, t.name ORDER BY t.id
            """, params, (rs, n) -> new Trunk(rs.getInt("id"), rs.getString("name"), rs.getInt("total"),
                rs.getInt("mastered"), groups.getOrDefault(rs.getInt("id"), List.of())));
        return db.queryForObject("""
            SELECT COUNT(*) AS total, COUNT(p.word_id) AS studied, COUNT(CASE WHEN p.level=5 THEN 1 END) AS mastered
            FROM english_word w LEFT JOIN english_progress p ON p.word_id=w.id AND p.user_id=:uid
            """, params, (rs, n) -> new Tree(rs.getInt("total"), rs.getInt("studied"), rs.getInt("mastered"), trunks));
    }

    public Page words(Query filter, Long userId) {
        int page = filter.page() == null ? 1 : filter.page();
        int size = filter.size() == null ? 20 : filter.size();
        if (page < 1 || page > 1_000_000 || size < 1 || size > 100) throw invalid("分页参数超出范围");
        String scope = EnglishSearch.normalizeScope(filter.scope());
        var params = new MapSqlParameterSource("uid", userId)
                .addValue("limit", size).addValue("offset", (page - 1) * size);
        String from = """
            FROM english_word w LEFT JOIN english_progress p ON p.word_id=w.id AND p.user_id=:uid
            LEFT JOIN english_family f ON f.id=w.family_id
            WHERE 1=1
            """;
        if (filter.trunkId() != null) {
            if (filter.trunkId() < 1 || filter.trunkId() > 3) throw invalid("主干不存在");
            params.addValue("trunk", filter.trunkId());
            from += " AND w.id IN (SELECT word_id FROM english_word_trunk WHERE trunk_id=:trunk)";
        }
        if (filter.branchId() != null) {
            params.addValue("branch", filter.branchId());
            var origins = db.queryForList("SELECT trunk_id FROM english_branch WHERE id=:branch", params, Integer.class);
            if (origins.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "该枝干已不存在");
            if (filter.trunkId() != null && !origins.contains(filter.trunkId())) throw invalid("枝干与所选主干不匹配");
            from += " AND w.id IN (SELECT word_id FROM english_word_branch WHERE branch_id=:branch)";
        }
        if (filter.level() != null) {
            if (filter.level() < 0 || filter.level() > 5) throw invalid("熟练度范围为 0 至 5");
            params.addValue("level", filter.level());
            from += filter.level() == 0 ? " AND p.word_id IS NULL" : " AND p.level=:level";
        }
        String order = " ORDER BY w.spelling, w.id";
        List<String> searchTokens = new ArrayList<>();
        if (filter.q() != null && !filter.q().isBlank()) {
            String q = EnglishTerms.clean(filter.q().replace('’', '\''), "关键词", 100);
            var terms = EnglishTerms.search(q);
            searchTokens.addAll(terms);
            params.addValue("exact", q).addValue("prefix", EnglishSearch.startsWith(q))
                    .addValue("wholeSub", EnglishSearch.contains(q));
            // 按范围逐字段匹配：每个词项必须落在任一允许字段里（子串，如 don → abandon），
            // 多个词项仍是 AND。范围只在单词 / 译文 / 例句 / 例句翻译中逐步放开。
            List<String> fields = EnglishSearch.fields(scope);
            StringBuilder match = new StringBuilder(" AND (w.spelling LIKE :prefix ESCAPE '!' OR (");
            int i = 0;
            for (String term : terms) {
                if (i > 0) match.append(" AND ");
                String key = Integer.toString(i++);
                params.addValue("sub" + key, EnglishSearch.contains(term));
                match.append('(');
                for (int f = 0; f < fields.size(); f++) {
                    if (f > 0) match.append(" OR ");
                    match.append("w.").append(fields.get(f)).append(" LIKE :sub").append(key).append(" ESCAPE '!'");
                }
                match.append(')');
            }
            from += match.append("))");
            order = " ORDER BY (w.spelling=:exact) DESC, (w.spelling LIKE :prefix ESCAPE '!') DESC, "
                    + "(w.spelling LIKE :wholeSub ESCAPE '!') DESC, w.spelling, w.id";
        }

        int total = db.queryForObject("SELECT COUNT(*) " + from, params, Integer.class);
        if (total == 0) return new Page(List.of(), 0, 1, size);
        page = Math.min(page, (total - 1) / size + 1);
        params.addValue("offset", (page - 1) * size);
        Map<Long, Long> wordFamilies = new HashMap<>();
        List<Word> words = db.query("SELECT w.*, COALESCE(p.level,0) AS mastery, f.name AS family_name " + from + order
                        + " LIMIT :limit OFFSET :offset",
                params, (rs, n) -> {
                    Definition definition = new Definition(rs.getString("spelling"),
                            rs.getString("phonetic"), rs.getString("pos"), rs.getString("meaning"),
                            rs.getString("example"), rs.getString("translation"));
                    long wordId = rs.getLong("id");
                    long famId = rs.getLong("family_id");
                    boolean hasFamily = !rs.wasNull();
                    String family = rs.getString("family_name");
                    if (hasFamily && family != null) wordFamilies.put(wordId, famId);
                    return new Word(wordId, definition, rs.getInt("mastery"),
                            new ArrayList<>(), new ArrayList<>(),
                            EnglishSearch.hits(definition, searchTokens, scope),
                            family != null ? family : null, new ArrayList<>(), new ArrayList<>());
                });
        // 只对当前页批量补齐全部归属，不能把上面的 scope 条件带到这里。
        Map<Long, Word> byId = new HashMap<>();
        words.forEach(word -> byId.put(word.id(), word));
        if (!byId.isEmpty()) {
            db.query("""
                SELECT t.word_id, t.trunk_id, b.branch_id
                FROM english_word_trunk t LEFT JOIN english_word_branch b
                    ON b.word_id=t.word_id AND b.trunk_id=t.trunk_id
                WHERE t.word_id IN (:ids) ORDER BY t.word_id, t.trunk_id, b.branch_id
                """, Map.of("ids", byId.keySet()), rs -> {
                Word word = byId.get(rs.getLong("word_id"));
                int trunkId = rs.getInt("trunk_id");
                if (!word.trunkIds().contains(trunkId)) word.trunkIds().add(trunkId);
                long branchId = rs.getLong("branch_id");
                if (!rs.wasNull()) word.branchIds().add(branchId);
            });
        }
        // 家族词汇：连同当前词一起返回同 family_id 的全部单词，按录入顺序（id）稳定展示。
        if (!wordFamilies.isEmpty()) {
            Map<Long, List<FamilyWord>> byFamily = new HashMap<>();
            db.query("""
                SELECT family_id, id, spelling, phonetic, pos, meaning
                FROM english_word WHERE family_id IN (:ids) ORDER BY family_id, id
                """, Map.of("ids", new HashSet<>(wordFamilies.values())), rs -> {
                byFamily.computeIfAbsent(rs.getLong("family_id"), k -> new ArrayList<>())
                        .add(new FamilyWord(rs.getLong("id"), rs.getString("spelling"), rs.getString("phonetic"),
                                rs.getString("pos"), rs.getString("meaning")));
            });
            words.forEach(word -> {
                Long familyId = wordFamilies.get(word.id());
                if (familyId != null) word.familyWords().addAll(byFamily.getOrDefault(familyId, List.of()));
            });
        }
        // 家族词汇：当前单词挂载的关联单词（按添加顺序），只返回拼写、词性与汉语意思。
        if (!byId.isEmpty()) {
            Map<Long, List<RelatedWord>> byWord = new HashMap<>();
            db.query("""
                SELECT r.word_id, w.id, w.spelling, w.pos, w.meaning
                FROM english_word_related r JOIN english_word w ON w.id=r.related_id
                WHERE r.word_id IN (:ids) ORDER BY r.word_id, r.id
                """, Map.of("ids", byId.keySet()), rs -> {
                byWord.computeIfAbsent(rs.getLong(1), k -> new ArrayList<>())
                        .add(new RelatedWord(rs.getLong(2), rs.getString(3), rs.getString(4), rs.getString(5)));
            });
            words.forEach(word -> word.related().addAll(byWord.getOrDefault(word.id(), List.of())));
        }
        return new Page(words, total, page, size);
    }
}
