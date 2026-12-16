package com.blog.front.util;

import java.util.Locale;

/**
 * 上传文件的「真实内容」校验（魔数 / 文件头，2026-12-15）。
 *
 * <p>之前只查扩展名 + 客户端给的 Content-Type，两样都能伪造：把任意文件改名成 .png、
 * 再带个 image/png 就能落盘拿到公网 URL。这里按字节头判断真实格式，并要求与声明的扩展名一致。
 *
 * <p>支持范围与 {@code UploadController.ALLOWED_EXT} 一致：
 * jpg/jpeg、png、gif、webp、bmp、ico、avif、pdf。
 * avif 是 ISO BMFF 容器（offset 4 的 ftyp 盒），品牌字段为 avif / avis。
 */
public final class FileMagic {
    private FileMagic() {
    }

    /** 每种格式读前 16 字节即可判定（PNG 签名 8 字节、webp 需 offset 8、avif ftyp 到 offset 12）。 */
    public static final int HEAD_BYTES = 16;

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
            default:
                return false;
        }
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
}
