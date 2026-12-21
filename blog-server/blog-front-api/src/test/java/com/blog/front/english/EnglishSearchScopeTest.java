package com.blog.front.english;

import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

import static com.blog.front.english.EnglishModel.Definition;
import static org.junit.jupiter.api.Assertions.*;

/** 检索范围（word / text / all）与命中来源标注：解释「为什么搜 contact 会出现 infect」。 */
class EnglishSearchScopeTest {

    private final Definition infect = new Definition("infect", "/ɪnˈfekt/", "v.", "感染；传染",
            "The disease can infect anyone who comes into close contact with a sick person.", "这种病会传染给与病人密切接触的人。");

    @Test
    void scopeDefaultsToAllAndRejectsUnknownValues() {
        assertEquals("all", EnglishSearch.normalizeScope(null));
        assertEquals("all", EnglishSearch.normalizeScope("  "));
        assertEquals("word", EnglishSearch.normalizeScope(" WORD "));
        assertEquals("text", EnglishSearch.normalizeScope("text"));
        var err = assertThrows(ResponseStatusException.class, () -> EnglishSearch.normalizeScope("example"));
        assertTrue(err.getReason().contains("检索范围无效"));
    }

    @Test
    void fieldsOpenUpByScope() {
        assertEquals(List.of("spelling"), EnglishSearch.fields("word"));
        assertEquals(List.of("spelling", "meaning"), EnglishSearch.fields("text"));
        assertEquals(List.of("spelling", "meaning", "example", "translation"), EnglishSearch.fields("all"));
    }

    @Test
    void exampleHitCarriesSnippetExplainingContactToInfect() {
        var hits = EnglishSearch.hits(infect, List.of("contact"), "all");
        assertEquals(1, hits.size());
        assertEquals("example", hits.get(0).field());
        assertNotNull(hits.get(0).text());
        assertTrue(hits.get(0).text().contains("contact"), hits.get(0).text());
        // 片段有界（前 24 字符 + 命中词 + 后 44 字符），不能把整段长例句原样塞给前端
        assertTrue(hits.get(0).text().length() <= 100, hits.get(0).text());
    }

    @Test
    void hitsRespectScope() {
        var example = new Definition("contact", "/k/", "n.", "contact 接触", "Please contact me.", "请联系 contact。");
        var all = EnglishSearch.hits(example, List.of("contact"), "all");
        assertEquals(List.of("spelling", "meaning", "example", "translation"), all.stream().map(h -> h.field()).toList());
        assertNull(all.get(0).text(), "单词命中不需要片段");
        assertNull(all.get(1).text(), "译文命中不需要片段");
        assertEquals(List.of("spelling"), EnglishSearch.hits(example, List.of("contact"), "word").stream().map(h -> h.field()).toList());
        assertEquals(List.of("spelling", "meaning"), EnglishSearch.hits(example, List.of("contact"), "text").stream().map(h -> h.field()).toList());
        assertTrue(EnglishSearch.hits(infect, List.of("contact"), "word").isEmpty());
        assertTrue(EnglishSearch.hits(infect, List.of("contact"), "text").isEmpty());
    }

    @Test
    void tokensSplitAcrossFieldsStillReportHitSources() {
        var word = new Definition("adapt", "/x/", "v.", "适应", "She adapts quickly.", "");
        var hits = EnglishSearch.hits(word, List.of("adapt", "适应"), "all");
        // 「adapt」在单词与例句，「适应」在译文 —— 没有单个字段包含全部词项时退回包含任一词项的字段
        assertTrue(hits.stream().anyMatch(h -> "spelling".equals(h.field())));
        assertTrue(hits.stream().anyMatch(h -> "meaning".equals(h.field())));
    }

    @Test
    void snippetAddsEllipsisAndSquashesWhitespace() {
        String longText = "one two three four five six seven eight nine ten eleven twelve thirteen fourteen contact fifteen sixteen";
        String snippet = EnglishSearch.snippet(longText, List.of("contact"));
        assertTrue(snippet.startsWith("…"), snippet);
        assertTrue(snippet.contains("contact"), snippet);
        assertEquals("a b c", EnglishSearch.snippet("a\n  b\tc", List.of("b")));
    }

    @Test
    void noTokensMeansNoHits() {
        assertTrue(EnglishSearch.hits(infect, List.of(), "all").isEmpty());
        assertTrue(EnglishSearch.hits(null, List.of("contact"), "all").isEmpty());
    }
}
