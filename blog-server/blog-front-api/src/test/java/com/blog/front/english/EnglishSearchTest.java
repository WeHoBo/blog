package com.blog.front.english;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * 子串检索的模式构造（2026-12-21）：don 必须能命中 abandon。
 * 这里锁转义顺序——ESCAPE '!' 下先转 !，再转 % 和 _，否则用户输入会变成通配符。
 */
class EnglishSearchTest {

    @Test
    void 子串模式前后都加百分号() {
        assertEquals("%don%", EnglishSearch.contains("don"));
        assertEquals("%aban%", EnglishSearch.contains("aban"));
    }

    @Test
    void 前缀模式只加尾部百分号_用于排序() {
        assertEquals("aban%", EnglishSearch.startsWith("aban"));
    }

    @Test
    void 先转义感叹号再转义通配符() {
        assertEquals("a!!b!%!_", EnglishSearch.escape("a!b%_"));
        assertEquals("%a!!b!%!_%", EnglishSearch.contains("a!b%_"));
    }
}
