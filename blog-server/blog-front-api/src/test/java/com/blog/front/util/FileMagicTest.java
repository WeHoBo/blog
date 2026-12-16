package com.blog.front.util;

import org.junit.jupiter.api.Test;

import java.nio.charset.StandardCharsets;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class FileMagicTest {

    private static byte[] a(int... vals) {
        byte[] b = new byte[vals.length];
        for (int i = 0; i < vals.length; i++) {
            b[i] = (byte) vals[i];
        }
        return b;
    }

    @Test
    void recognisesEveryAllowedFormat() {
        assertTrue(FileMagic.matches("jpg", a(0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10)));
        assertTrue(FileMagic.matches("JPEG", a(0xFF, 0xD8, 0xFF, 0xDB)));
        assertTrue(FileMagic.matches("png", a(0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00)));
        assertTrue(FileMagic.matches("gif", "GIF89a\u0001\u0000".getBytes(StandardCharsets.ISO_8859_1)));
        assertTrue(FileMagic.matches("gif", "GIF87a....".getBytes(StandardCharsets.ISO_8859_1)));
        assertTrue(FileMagic.matches("webp", "RIFF\u0024\u0000\u0000\u0000WEBPVP8 ".getBytes(StandardCharsets.ISO_8859_1)));
        assertTrue(FileMagic.matches("bmp", a(0x42, 0x4D, 0x36, 0x00)));
        assertTrue(FileMagic.matches("ico", a(0x00, 0x00, 0x01, 0x00, 0x02, 0x00)));
        assertTrue(FileMagic.matches("avif", "\u0000\u0000\u0000\u001cftypavif\u0000\u0000".getBytes(StandardCharsets.ISO_8859_1)));
        assertTrue(FileMagic.matches("avif", "\u0000\u0000\u0000\u001cftypavis\u0000\u0000".getBytes(StandardCharsets.ISO_8859_1)));
        assertTrue(FileMagic.matches("pdf", "%PDF-1.7\n".getBytes(StandardCharsets.ISO_8859_1)));
    }

    @Test
    void rejectsSpoofedOrMismatchedContent() {
        byte[] html = "<script>alert(1)</script>".getBytes(StandardCharsets.UTF_8);
        assertFalse(FileMagic.matches("png", html), "文本冒充 png 必须拒绝");
        assertFalse(FileMagic.matches("jpg", html));
        assertFalse(FileMagic.matches("pdf", "hello world".getBytes(StandardCharsets.UTF_8)));

        byte[] png = a(0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00);
        assertFalse(FileMagic.matches("jpg", png), "png 字节改名 .jpg 必须拒绝");
        assertFalse(FileMagic.matches("pdf", png));

        // RIFF 容器但不是 WEBP（如 WAVE）
        assertFalse(FileMagic.matches("webp", "RIFF\u0024\u0000\u0000\u0000WAVEfmt ".getBytes(StandardCharsets.ISO_8859_1)));
        // ISO BMFF 但是 heic 品牌，不是 avif
        assertFalse(FileMagic.matches("avif", "\u0000\u0000\u0000\u001cftypheic\u0000\u0000".getBytes(StandardCharsets.ISO_8859_1)));
    }

    @Test
    void handlesShortEmptyAndUnknownInputs() {
        assertFalse(FileMagic.matches("png", new byte[0]));
        assertFalse(FileMagic.matches("png", a(0x89, 0x50)), "不足签名的短数组不能误判");
        assertFalse(FileMagic.matches(null, a(1, 2, 3)));
        assertFalse(FileMagic.matches("png", null));
        assertFalse(FileMagic.matches("exe", a(0x4D, 0x5A, 0x90, 0x00)), "不在白名单的扩展名一律 false");
        assertFalse(FileMagic.matches("svg", "<svg></svg>".getBytes(StandardCharsets.UTF_8)));
    }
}
