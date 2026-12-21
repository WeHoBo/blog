package com.blog.front.english;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import static com.blog.front.english.EnglishModel.Definition;
import static com.blog.front.english.EnglishModel.SearchHit;
import static com.blog.front.english.EnglishTerms.invalid;

/** MySQL LIKE 模式构造：统一转义，避免关键词里的 % / _ / ! 变成通配符。 */
final class EnglishSearch {
    static final String SCOPE_WORD = "word";
    static final String SCOPE_TEXT = "text";
    static final String SCOPE_ALL = "all";
    private EnglishSearch() {}

    /** ESCAPE '!' 下必须先转义 !，再转义 % 和 _。 */
    static String escape(String raw) {
        return raw.replace("!", "!!").replace("%", "!%").replace("_", "!_");
    }

    /** 子串匹配：用户输 don 也要命中 abandon。 */
    static String contains(String raw) {
        return "%" + escape(raw) + "%";
    }

    /** 前缀匹配：仍保留，用于排序（前缀结果排在普通子串结果前面）。 */
    static String startsWith(String raw) {
        return escape(raw) + "%";
    }

    /** 检索范围：默认 all（保持旧行为，搜单词/译文/例句/例句翻译）；非法值直接 400。 */
    static String normalizeScope(String raw) {
        String scope = raw == null || raw.isBlank() ? SCOPE_ALL : raw.strip().toLowerCase(Locale.ROOT);
        if (!SCOPE_WORD.equals(scope) && !SCOPE_TEXT.equals(scope) && !SCOPE_ALL.equals(scope)) {
            throw invalid("检索范围无效");
        }
        return scope;
    }

    /** 每个范围检索哪些字段，顺序即命中标签展示顺序。 */
    static List<String> fields(String scope) {
        return switch (normalizeScope(scope)) {
            case SCOPE_WORD -> List.of("spelling");
            case SCOPE_TEXT -> List.of("spelling", "meaning");
            default -> List.of("spelling", "meaning", "example", "translation");
        };
    }

    /**
     * 命中来源标注：字段包含全部词项才算该字段命中；若词项分散在不同字段（跨字段 AND 命中），
     * 则退回「包含任一词项」的字段，避免返回了单词却一个标签都没有。
     * 例句 / 例句翻译命中时附带围绕命中词的短片段，解释「为什么搜 contact 会出现 infect」。
     */
    static List<SearchHit> hits(Definition word, List<String> tokens, String scope) {
        if (word == null || tokens == null || tokens.isEmpty()) return List.of();
        List<String> fields = fields(scope);
        List<SearchHit> hits = new ArrayList<>();
        for (String field : fields) {
            String text = textOf(word, field);
            if (containsAll(text, tokens)) hits.add(hit(field, text, tokens));
        }
        if (hits.isEmpty()) {
            for (String field : fields) {
                String text = textOf(word, field);
                if (containsAny(text, tokens)) hits.add(hit(field, text, tokens));
            }
        }
        return hits;
    }

    private static SearchHit hit(String field, String text, List<String> tokens) {
        boolean sentence = "example".equals(field) || "translation".equals(field);
        return new SearchHit(field, sentence ? snippet(text, tokens) : null);
    }

    static String textOf(Definition word, String field) {
        return switch (field) {
            case "spelling" -> word.spelling();
            case "meaning" -> word.meaning();
            case "example" -> word.example();
            case "translation" -> word.translation();
            default -> "";
        };
    }

    static boolean containsAll(String text, List<String> tokens) {
        if (text == null || text.isEmpty()) return false;
        String lower = text.toLowerCase(Locale.ROOT);
        for (String token : tokens) {
            if (!lower.contains(token)) return false;
        }
        return true;
    }

    static boolean containsAny(String text, List<String> tokens) {
        if (text == null || text.isEmpty()) return false;
        String lower = text.toLowerCase(Locale.ROOT);
        for (String token : tokens) {
            if (lower.contains(token)) return true;
        }
        return false;
    }

    /** 围绕最早出现的词项截取短片段，过长时加省略号并压缩空白。 */
    static String snippet(String text, List<String> tokens) {
        if (text == null || text.isEmpty()) return "";
        String lower = text.toLowerCase(Locale.ROOT);
        int at = -1;
        int length = 0;
        for (String token : tokens) {
            int i = lower.indexOf(token);
            if (i >= 0 && (at < 0 || i < at)) {
                at = i;
                length = token.length();
            }
        }
        if (at < 0) at = 0;
        int start = Math.max(0, at - 24);
        int end = Math.min(text.length(), at + length + 44);
        String cut = text.substring(start, end).replaceAll("\\s+", " ").strip();
        return (start > 0 ? "…" : "") + cut + (end < text.length() ? "…" : "");
    }
}
