package com.blog.front.english;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

/** 家族名称归一（CSV 第 7 列 / 后台填写）：写 succeed 或 succeed 家族都归到「succeed 家族」。 */
class EnglishFamilyTest {

    @Test
    void familyNameIsTrimmedAndGetsSuffix() {
        assertEquals("succeed 家族", EnglishTerms.family("succeed"));
        assertEquals("succeed 家族", EnglishTerms.family("  succeed  家族 "));
        assertEquals("act / ag 家族", EnglishTerms.family("act / ag"));
        assertNull(EnglishTerms.family(null));
        assertNull(EnglishTerms.family("   "));
    }

    @Test
    void familyNameTooLongIsRejected() {
        var err = assertThrows(org.springframework.web.server.ResponseStatusException.class,
                () -> EnglishTerms.family("a".repeat(49)));
        assertEquals(400, err.getStatusCode().value());
    }
}
