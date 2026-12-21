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
import static com.blog.front.english.EnglishTerms.*;

@Service
@RequiredArgsConstructor
@Transactional
public class EnglishEditor {
    private final NamedParameterJdbcTemplate db;
    private final JdbcTemplate jdbc;

    private static void requireTrunk(Integer id) {
        if (id == null || id < 1 || id > 3) throw invalid("请选择有效主干");
    }

    private int lockBranch(long id) {
        var origins = jdbc.queryForList("SELECT trunk_id FROM english_branch WHERE id=? FOR UPDATE", Integer.class, id);
        if (origins.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "枝干已不存在");
        return origins.get(0);
    }

    private void lockWords(Collection<Long> ids) {
        var found = db.queryForList("SELECT id FROM english_word WHERE id IN (:ids) ORDER BY id FOR UPDATE",
                Map.of("ids", ids), Long.class);
        if (found.size() != ids.size()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "部分单词已不存在，请刷新词库");
    }

    public void saveBranch(Long id, BranchInput input) {
        requireTrunk(input.trunkId());
        String name = clean(input.name(), "枝干名称", 32);
        try {
            if (id == null) {
                jdbc.update("INSERT INTO english_branch (trunk_id, name) VALUES (?,?)", input.trunkId(), name);
            } else {
                if (lockBranch(id) != input.trunkId()) throw invalid("已有枝干不能更换主干");
                jdbc.update("UPDATE english_branch SET name=? WHERE id=?", name, id);
            }
        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "该主干下已存在同名枝干");
        }
    }

    public void deleteBranch(long id) {
        if (jdbc.update("DELETE FROM english_branch WHERE id=?", id) == 0)
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "枝干已不存在");
    }

    public void updateMembers(long branchId, Membership input) {
        List<Long> ids = input.wordIds();
        if (ids == null || ids.isEmpty() || ids.size() > 200 || ids.stream().anyMatch(i -> i == null || i < 1))
            throw invalid("每次请选择 1 至 200 个单词");
        int trunk = lockBranch(branchId);
        var unique = new TreeSet<>(ids);
        lockWords(unique);
        var params = Map.of("ids", unique, "trunk", trunk, "branch", branchId);
        if (input.remove()) {
            db.update("DELETE FROM english_word_branch WHERE branch_id=:branch AND word_id IN (:ids)", params);
            return;
        }
        int count = db.queryForObject("SELECT COUNT(*) FROM english_word_trunk WHERE trunk_id=:trunk AND word_id IN (:ids)",
                params, Integer.class);
        if (count != unique.size()) throw invalid("只能从枝干所属的主干中选词，部分单词不属于该主干");
        db.update("""
            INSERT INTO english_word_branch (word_id,trunk_id,branch_id)
            SELECT word_id,trunk_id,:branch FROM english_word_trunk WHERE trunk_id=:trunk AND word_id IN (:ids)
            ON DUPLICATE KEY UPDATE branch_id=:branch
            """, params);
    }

    public void saveWord(Long id, WordInput input) {
        Definition definition = validate(input.content());
        String familyName = family(input.family());
        if (input.trunkIds() == null || input.trunkIds().isEmpty() || input.trunkIds().size() > 3)
            throw invalid("单词至少需要一个来源主干");
        input.trunkIds().forEach(EnglishEditor::requireTrunk);
        var trunks = new TreeSet<>(input.trunkIds());
        List<Long> branches = input.branchIds() == null ? List.of() : input.branchIds();
        if (branches.stream().anyMatch(i -> i == null || i < 1)) throw invalid("枝干编号无效");
        Map<Long, Integer> origins = new TreeMap<>();
        if (!branches.isEmpty()) {
            db.query("SELECT id, trunk_id FROM english_branch WHERE id IN (:ids) ORDER BY id FOR UPDATE",
                    Map.of("ids", branches), rs -> { origins.put(rs.getLong(1), rs.getInt(2)); });
            if (!origins.keySet().containsAll(branches) || !trunks.containsAll(origins.values()))
                throw invalid("枝干已删除或与来源主干不匹配");
        }
        try {
            long wordId;
            if (id == null) {
                wordId = insert(definition, familyId(familyName));
            } else {
                wordId = id;
                lockWords(List.of(id));
                jdbc.update("UPDATE english_word SET spelling=?,phonetic=?,pos=?,meaning=?,example=?,translation=?,family_id=? WHERE id=?",
                        definition.spelling(), definition.phonetic(), definition.pos(), definition.meaning(),
                        definition.example(), definition.translation(), familyId(familyName), id);
                jdbc.update("DELETE FROM english_term WHERE word_id=?", id);
                jdbc.update("DELETE FROM english_word_trunk WHERE word_id=?", id);
            }
            for (int trunk : trunks) jdbc.update("INSERT INTO english_word_trunk (word_id,trunk_id) VALUES (?,?)", wordId, trunk);
            origins.forEach((branch, trunk) -> jdbc.update(
                    "INSERT INTO english_word_branch (word_id,trunk_id,branch_id) VALUES (?,?,?)", wordId, trunk, branch));
            indexWords(Map.of(wordId, definition));
        } catch (DuplicateKeyException e) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "单词已存在，请编辑原词并勾选其他主干或枝干");
        }
    }

    private long insert(Definition word, Long familyId) {
        var key = new GeneratedKeyHolder();
        var params = new MapSqlParameterSource("spelling", word.spelling()).addValue("phonetic", word.phonetic())
                .addValue("pos", word.pos()).addValue("meaning", word.meaning())
                .addValue("example", word.example()).addValue("translation", word.translation())
                .addValue("familyId", familyId);
        db.update("""
            INSERT INTO english_word (spelling,phonetic,pos,meaning,example,translation,family_id)
            VALUES (:spelling,:phonetic,:pos,:meaning,:example,:translation,:familyId)
            """, params, key, new String[]{"id"});
        return Objects.requireNonNull(key.getKey()).longValue();
    }

    /** 设置单词的「家族词汇」：整组替换，只保存单词之间的关联（展示取拼写/词性/汉语意思），自动去重并去掉自身。 */
    public void saveRelated(long wordId, List<Long> wordIds) {
        if (jdbc.queryForList("SELECT id FROM english_word WHERE id=? FOR UPDATE", Long.class, wordId).isEmpty())
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "单词已不存在");
        List<Long> ids = wordIds == null ? List.of() : wordIds;
        if (ids.size() > 100) throw invalid("家族词汇一次最多 100 个");
        if (ids.stream().anyMatch(i -> i == null || i < 1)) throw invalid("家族词汇编号无效");
        LinkedHashSet<Long> unique = new LinkedHashSet<>(ids);
        unique.remove(wordId);
        if (!unique.isEmpty()) {
            var found = db.queryForList("SELECT id FROM english_word WHERE id IN (:ids)", Map.of("ids", unique), Long.class);
            if (found.size() != unique.size())
                throw new ResponseStatusException(HttpStatus.NOT_FOUND, "部分家族词汇已不存在，请刷新词库");
        }
        jdbc.update("DELETE FROM english_word_related WHERE word_id=?", wordId);
        if (!unique.isEmpty()) {
            jdbc.batchUpdate("INSERT INTO english_word_related (word_id,related_id) VALUES (?,?)",
                    unique.stream().map(rid -> new Object[]{wordId, rid}).toList());
        }
    }

    /** 家族名称按需创建（同名唯一，写入用 INSERT IGNORE 防并发重名）。 */
    private Map<String, Long> ensureFamilies(Collection<String> names) {
        if (names == null || names.isEmpty()) return Map.of();
        List<String> list = new ArrayList<>(new LinkedHashSet<>(names));
        Map<String, Long> ids = new HashMap<>();
        for (int i = 0; i < list.size(); i += 200) {
            List<String> chunk = list.subList(i, Math.min(i + 200, list.size()));
            jdbc.batchUpdate("INSERT IGNORE INTO english_family (name) VALUES (?)",
                    chunk.stream().map(name -> new Object[]{name}).toList());
            db.query("SELECT id, name FROM english_family WHERE name IN (:names)", Map.of("names", chunk),
                    rs -> { ids.put(rs.getString(2), rs.getLong(1)); });
        }
        return ids;
    }

    private Long familyId(String familyName) {
        if (familyName == null) return null;
        Long id = ensureFamilies(List.of(familyName)).get(familyName);
        if (id == null) throw invalid("家族保存失败，请重试");
        return id;
    }

    private void indexWords(Map<Long, Definition> words) {
        List<Object[]> rows = new ArrayList<>();
        words.forEach((id, word) -> index(word).forEach(term -> rows.add(new Object[]{term, id})));
        if (!rows.isEmpty()) jdbc.batchUpdate("INSERT INTO english_term (term,word_id) VALUES (?,?)", rows);
    }

    public void deleteWord(long id) {
        if (jdbc.update("DELETE FROM english_word WHERE id=?", id) == 0)
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "单词已不存在");
    }

    /** 清空全部单词。外键级联会同步清掉进度、主干/枝干/家族归属与检索索引；主干和枝干结构保留。 */
    public int clearWords() {
        int removed = jdbc.update("DELETE FROM english_word");
        jdbc.update("DELETE FROM english_family");
        return removed;
    }

    public void progress(long userId, long wordId, Integer level) {
        if (level == null || level < 1 || level > 5) throw invalid("请选择有效的熟练度");
        if (jdbc.queryForList("SELECT id FROM english_word WHERE id=? FOR SHARE", Long.class, wordId).isEmpty())
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "单词已不存在");
        jdbc.update("""
            INSERT INTO english_progress (user_id,word_id,level) VALUES (?,?,?)
            ON DUPLICATE KEY UPDATE level=?,updated_at=CURRENT_TIMESTAMP
            """, userId, wordId, level, level);
    }

    /** 先预览，再用同一文件确认。已存在的词保留原释义与进度，只补归属（主干/枝干）和 CSV 第 7 列家族。 */
    public ImportResult importWords(List<ImportRow> rows, int trunk, Long branch, boolean preview) {
        requireTrunk(trunk);
        if (branch != null && lockBranch(branch) != trunk) throw invalid("导入枝干不属于所选主干");
        Map<String, ImportRow> unique = new LinkedHashMap<>();
        for (ImportRow row : rows) unique.putIfAbsent(row.word().spelling().toLowerCase(Locale.ROOT), row);
        List<ImportRow> words = new ArrayList<>(unique.values());
        Map<String, Long> familyIds = Map.of();
        if (!preview) {
            Set<String> names = new LinkedHashSet<>();
            for (ImportRow row : words) if (row.family() != null) names.add(row.family());
            familyIds = ensureFamilies(names);
        }
        Map<String, Long> existing = new HashMap<>();
        Map<Long, Long> existingFamilies = new HashMap<>();
        int added = 0;
        for (int i = 0; i < words.size(); i += 200) {
            List<ImportRow> batch = words.subList(i, Math.min(i + 200, words.size()));
            String lookup = "SELECT id, spelling, family_id FROM english_word WHERE spelling IN (:words)";
            db.query(lookup + (preview ? "" : " ORDER BY id FOR UPDATE"),
                    Map.of("words", batch.stream().map(row -> row.word().spelling()).toList()),
                    rs -> {
                        long wordId = rs.getLong(1);
                        existing.put(rs.getString(2).toLowerCase(Locale.ROOT), wordId);
                        long familyId = rs.getLong(3);
                        if (!rs.wasNull()) existingFamilies.put(wordId, familyId);
                    });
            Map<Long, Definition> created = new LinkedHashMap<>();
            List<Object[]> members = new ArrayList<>();
            List<Object[]> familyUpdates = new ArrayList<>();
            for (ImportRow row : batch) {
                Definition word = row.word();
                Long id = existing.get(word.spelling().toLowerCase(Locale.ROOT));
                if (id == null) added++;
                if (preview) continue;
                Long familyId = row.family() == null ? null : familyIds.get(row.family());
                if (id == null) {
                    try {
                        id = insert(word, familyId);
                    } catch (DuplicateKeyException e) {
                        throw new ResponseStatusException(HttpStatus.CONFLICT, "词库有变化，请重新预览后导入");
                    }
                    created.put(id, word);
                } else if (familyId != null && !familyId.equals(existingFamilies.get(id))) {
                    familyUpdates.add(new Object[]{familyId, id});
                    existingFamilies.put(id, familyId);
                }
                members.add(new Object[]{id, trunk});
            }
            if (preview) continue;
            jdbc.batchUpdate("""
                INSERT INTO english_word_trunk (word_id,trunk_id) VALUES (?,?)
                ON DUPLICATE KEY UPDATE trunk_id=VALUES(trunk_id)
                """, members);
            if (branch != null) {
                jdbc.batchUpdate("""
                    INSERT INTO english_word_branch (word_id,trunk_id,branch_id) VALUES (?,?,?)
                    ON DUPLICATE KEY UPDATE branch_id=VALUES(branch_id)
                    """, members.stream().map(pair -> new Object[]{pair[0], trunk, branch}).toList());
            }
            if (!familyUpdates.isEmpty()) {
                jdbc.batchUpdate("UPDATE english_word SET family_id=? WHERE id=?", familyUpdates);
            }
            indexWords(created);
        }
        return new ImportResult(rows.size(), added, rows.size() - added,
                words.stream().map(ImportRow::word).limit(8).toList());
    }
}
