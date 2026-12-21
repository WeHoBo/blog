package com.blog.front.english;

import java.util.List;

public final class EnglishModel {
    private EnglishModel() {}

    public record Branch(long id, int trunkId, String name, int total, int mastered) {}
    public record Trunk(int id, String name, int total, int mastered, List<Branch> branches) {}
    public record Tree(int total, int studied, int mastered, List<Trunk> trunks) {}

    public record Definition(String spelling, String phonetic, String pos, String meaning,
                             String example, String translation) {}
    /** 检索命中位置：field 为 spelling / meaning / example / translation；例句类命中附带上下文片段。 */
    public record SearchHit(String field, String text) {}
    /** 家族词汇条目（同 family_id 的全部单词）。 */
    public record FamilyWord(long id, String spelling, String phonetic, String pos, String meaning) {}
    /** 挂在某个单词下面一起展示的家族词汇：只有拼写、词性和汉语意思。 */
    public record RelatedWord(long id, String spelling, String pos, String meaning) {}
    public record Word(long id, Definition content, int level, List<Integer> trunkIds,
                       List<Long> branchIds, List<SearchHit> hits, String family,
                       List<FamilyWord> familyWords, List<RelatedWord> related) {}
    public record Page(List<Word> items, int total, int page, int size) {}
    /** scope：word=仅单词；text=单词+译文；all=全部（含例句与例句翻译）；null/空按 all。 */
    public record Query(Integer trunkId, Long branchId, String q, Integer page, Integer size, Integer level,
                        String scope) {}

    public record BranchInput(Integer trunkId, String name) {}
    /** family 为可选的家族名称（写 succeed 或 succeed 家族都会归一为「succeed 家族」）。 */
    public record WordInput(Definition content, List<Integer> trunkIds, List<Long> branchIds, String family) {}
    /** 单词的家族词汇：整组替换为 wordIds 指向的单词（顺序即展示顺序）。 */
    public record RelatedInput(List<Long> wordIds) {}
    public record Membership(List<Long> wordIds, boolean remove) {}
    public record Progress(Integer level) {}
    /** 导入的一行：word 是六列单词内容，family 为可选的第 7 列家族名称。 */
    public record ImportRow(Definition word, String family) {}
    public record ImportResult(int count, int added, int duplicates, List<Definition> preview) {}

    /** 防混淆词库：每个单元词库独立存放一组容易记混的单词。 */
    public record ConfusableWord(long id, String spelling, String phonetic, String pos, String meaning) {}
    public record ConfusableUnit(long id, String name, List<ConfusableWord> words) {}
    public record UnitInput(String name, List<Long> wordIds) {}
}
