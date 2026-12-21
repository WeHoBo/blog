package com.blog.front.english;

import java.util.List;

public final class EnglishModel {
    private EnglishModel() {}

    public record Branch(long id, int trunkId, String name, int total, int mastered) {}
    public record Trunk(int id, String name, int total, int mastered, List<Branch> branches) {}
    public record Tree(int total, int studied, int mastered, List<Trunk> trunks) {}

    public record Definition(String spelling, String phonetic, String pos, String meaning,
                             String example, String translation) {}
    public record Word(long id, Definition content, int level, List<Integer> trunkIds,
                       List<Long> branchIds) {}
    public record Page(List<Word> items, int total, int page, int size) {}
    public record Query(Integer trunkId, Long branchId, String q, Integer page, Integer size, Integer level) {}

    public record BranchInput(Integer trunkId, String name) {}
    public record WordInput(Definition content, List<Integer> trunkIds, List<Long> branchIds) {}
    public record Membership(List<Long> wordIds, boolean remove) {}
    public record Progress(Integer level) {}
    public record ImportResult(int count, int added, int duplicates, List<Definition> preview) {}
}
