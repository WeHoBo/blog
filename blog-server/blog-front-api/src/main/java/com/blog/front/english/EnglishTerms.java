package com.blog.front.english;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.text.Normalizer;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static com.blog.front.english.EnglishModel.Definition;

/** 搜索和建索引共用一种分词。保留中文单字及双字，避免数据库停用词吞掉短词。 */
final class EnglishTerms {
    private static final Pattern TOKENS = Pattern.compile("\\p{IsHan}+|[a-z0-9]+");
    private static final Pattern SPELLING = Pattern.compile("[a-zA-Z][a-zA-Z0-9.' /-]*");
    private EnglishTerms() {}

    static ResponseStatusException invalid(String reason) {
        return new ResponseStatusException(HttpStatus.BAD_REQUEST, reason);
    }

    static String clean(String value, String label, int limit) {
        String text = value == null ? "" : value.strip();
        if (text.isEmpty()) throw invalid("请填写" + label);
        if (text.length() > limit) throw invalid(label + "不能超过 " + limit + " 个字符");
        return text;
    }

    static String spelling(String raw) {
        String word = Normalizer.normalize(raw == null ? "" : raw, Normalizer.Form.NFKC)
                .replace('’', '\'').replaceAll("\\s+", " ");
        word = clean(word, "单词", 100);
        if (!SPELLING.matcher(word).matches()) throw invalid("单词应以英文字母开头，可包含空格、数字和常用英文标点");
        return word;
    }

    static Definition validate(Definition word) {
        if (word == null) throw invalid("缺少单词内容");
        String translation = word.translation() == null ? "" : word.translation().strip();
        if (translation.length() > 1000) throw invalid("例句翻译不能超过 1000 个字符");
        return new Definition(spelling(word.spelling()), clean(word.phonetic(), "音标", 160),
                clean(word.pos(), "词性", 80), clean(word.meaning(), "译文", 1000),
                clean(word.example(), "例句", 1000), translation);
    }

    /** 家族名称：收敛空白；没写「家族」后缀时自动补上，CSV 第 7 列写 succeed 或 succeed 家族都归到同一家族。 */
    static String family(String raw) {
        if (raw == null || raw.isBlank()) return null;
        String name = clean(raw.replaceAll("\\s+", " "), "家族名称", 48);
        return name.endsWith("家族") ? name : name + " 家族";
    }

    static Set<String> index(Definition word) {
        return terms(String.join(" ", word.spelling(), word.meaning(), word.example(), word.translation()), true);
    }

    static Set<String> search(String query) {
        Set<String> terms = terms(query, false);
        if (terms.isEmpty()) throw invalid("请输入英文、数字或中文关键词");
        if (terms.size() > 24) throw invalid("请缩短检索关键词");
        return terms;
    }

    private static Set<String> terms(String text, boolean indexing) {
        Set<String> result = new LinkedHashSet<>();
        Matcher matcher = TOKENS.matcher(Normalizer.normalize(text, Normalizer.Form.NFKC).toLowerCase(Locale.ROOT));
        while (matcher.find()) {
            String token = matcher.group();
            if (Character.UnicodeScript.of(token.codePointAt(0)) != Character.UnicodeScript.HAN) {
                result.add(token.substring(0, Math.min(100, token.length())));
                continue;
            }
            int[] points = token.codePoints().toArray();
            for (int i = 0; i < points.length; i++) {
                if (indexing || points.length == 1) result.add(new String(points, i, 1));
                if (i > 0) result.add(new String(points, i - 1, 2));
            }
        }
        return result;
    }
}
