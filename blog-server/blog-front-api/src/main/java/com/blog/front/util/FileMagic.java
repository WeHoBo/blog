package com.blog.front.util;

import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

/**
 * 上传文件的「真实内容」校验（魔数 / 文件头，2026-12-15）。
 *
 * <p>之前只查扩展名 + 客户端给的 Content-Type，两样都能伪造：把任意文件改名成 .png、
 * 再带个 image/png 就能落盘拿到公网 URL。这里按字节头判断真实格式，并要求与声明的扩展名一致。
 *
 * <p>支持范围与 {@code UploadController.ALLOWED_EXT} 一致：
 * jpg/jpeg、png、gif、webp、bmp、ico、avif、pdf，
 * 以及附件 txt/csv/md（纯文本）、zip、docx、xlsx、pptx（OOXML，ZIP 容器 + 内部目录标记）。
 * avif 是 ISO BMFF 容器（offset 4 的 ftyp 盒），品牌字段为 avif / avis。
 *
 * <p>⚠️ 附件也走这里的魔数校验：扩展名和 Content-Type 都能伪造，
 * 尤其是 txt/csv/md 这类无签名的文本，必须逐字节排除二进制与 HTML/JS 内容，
 * 否则攻击者可以把 html 改名 .txt 上传到公网 OSS 造成存储型 XSS。
 */
public final class FileMagic {
    private FileMagic() {
    }

    /** 只读前 4KB：PNG 签名 8 字节、webp 需 offset 8、avif ftyp 到 offset 12；
     *  OOXML 的 word/ / xl/ / ppt/ 与 [Content_Types].xml 标记在 ZIP 前几项，4KB 足够判定。 */
    public static final int HEAD_BYTES = 4096;

    /**
     * 扩展名（不含点、大小写不限）与文件头是否一致。未知扩展名、空数据一律 false。
     */
    public static boolean matches(String ext, byte[] head) {
        if (ext == null || head == null) {
            return false;
        }
        switch (ext.toLowerCase(Locale.ROOT)) {
            case "jpg":
            case "jpeg":
                return startsWith(head, 0xFF, 0xD8, 0xFF);
            case "png":
                return startsWith(head, 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A);
            case "gif":
                return ascii(head, 0, "GIF87a") || ascii(head, 0, "GIF89a");
            case "webp":
                return ascii(head, 0, "RIFF") && ascii(head, 8, "WEBP");
            case "bmp":
                return startsWith(head, 0x42, 0x4D);
            case "ico":
                return startsWith(head, 0x00, 0x00, 0x01, 0x00);
            case "avif":
                return ascii(head, 4, "ftyp") && (ascii(head, 8, "avif") || ascii(head, 8, "avis"));
            case "pdf":
                return ascii(head, 0, "%PDF-");
            case "txt":
            case "csv":
            case "md":
                return isSafePlainText(head);
            case "zip":
                return isZip(head);
            case "docx":
                return isZip(head) && containsAscii(head, "[Content_Types].xml") && containsAscii(head, "word/");
            case "xlsx":
                return isZip(head) && containsAscii(head, "[Content_Types].xml") && containsAscii(head, "xl/");
            case "pptx":
                return isZip(head) && containsAscii(head, "[Content_Types].xml") && containsAscii(head, "ppt/");
            default:
                return false;
        }
    }

    private static boolean isZip(byte[] b) {
        return startsWith(b, 0x50, 0x4B, 0x03, 0x04) || startsWith(b, 0x50, 0x4B, 0x05, 0x06);
    }

    /**
     * 纯文本附件：无 NUL / 控制字符（允许 tab / 换行 / 回车），且不能是 HTML / 脚本 / PHP。
     * 这里只看文件头 4KB —— 危险标记几乎总在开头，后续内容由扩展名 + 上传大小上限兜底。
     */
    private static boolean isSafePlainText(byte[] b) {
        if (b.length == 0) return false;
        // 必须是合法 UTF-8（末尾 3 字节可能是截断的多字节字符，先排除）
        try {
            int safe = Math.max(0, b.length - 3);
            StandardCharsets.UTF_8.newDecoder()
                    .onMalformedInput(CodingErrorAction.REPORT)
                    .onUnmappableCharacter(CodingErrorAction.REPORT)
                    .decode(ByteBuffer.wrap(b, 0, safe));
        } catch (CharacterCodingException e) {
            return false;
        }
        StringBuilder sb = new StringBuilder(b.length);
        for (byte value : b) {
            int c = value & 0xFF;
            if (c == 0x00 || (c < 0x20 && c != '\t' && c != '\n' && c != '\r')) return false;
            sb.append((char) c);
        }
        String head = sb.toString().toLowerCase(Locale.ROOT);
        for (String bad : new String[]{"<script", "<html", "<!doctype", "<svg", "<iframe", "<?php", "<meta", "<body"}) {
            if (head.contains(bad)) return false;
        }
        return true;
    }

    private static boolean startsWith(byte[] b, int... sig) {
        if (b.length < sig.length) {
            return false;
        }
        for (int i = 0; i < sig.length; i++) {
            if ((b[i] & 0xFF) != sig[i]) {
                return false;
            }
        }
        return true;
    }

    private static boolean ascii(byte[] b, int offset, String text) {
        if (b.length < offset + text.length()) {
            return false;
        }
        for (int i = 0; i < text.length(); i++) {
            if ((b[offset + i] & 0xFF) != text.charAt(i)) {
                return false;
            }
        }
        return true;
    }

    /** 在前若干字节里找 ASCII 子串（ZIP 目录项名 / OOXML 标记） */
    private static boolean containsAscii(byte[] b, String text) {
        if (b.length < text.length()) return false;
        for (int i = 0; i <= b.length - text.length(); i++) {
            if (ascii(b, i, text)) return true;
        }
        return false;
    }
}
