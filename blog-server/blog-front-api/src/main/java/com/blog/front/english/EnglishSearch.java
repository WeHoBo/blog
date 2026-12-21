package com.blog.front.english;

/** MySQL LIKE 模式构造：统一转义，避免关键词里的 % / _ / ! 变成通配符。 */
final class EnglishSearch {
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
}
