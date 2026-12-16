package com.blog.front.controller;

import com.blog.common.dto.Result;
import com.blog.common.entity.UploadFile;
import com.blog.common.file.FileStorage;
import com.blog.common.mapper.UploadFileMapper;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.web.server.ResponseStatusException;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

/**
 * 上传「魔数校验」：扩展名与 Content-Type 都能伪造，只有文件头是真的。
 * 伪装成 png/jpg 的文本必须在落盘前被 415 拒绝，真实图片正常放行。
 */
class UploadControllerMagicTest {

    private final FileStorage storage = mock(FileStorage.class);
    private final UploadFileMapper mapper = mock(UploadFileMapper.class);
    private final UploadController controller = new UploadController(storage, mapper);

    private static byte[] image(String format) throws Exception {
        BufferedImage img = new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        ImageIO.write(img, format, out);
        return out.toByteArray();
    }

    @Test
    void upload_rejectsSpoofedPngBeforeStoring() {
        MockMultipartFile evil = new MockMultipartFile("file", "evil.png", "image/png",
                "<script>alert(1)</script>".getBytes(StandardCharsets.UTF_8));

        ResponseStatusException ex = assertThrows(ResponseStatusException.class, () -> controller.upload(evil));

        assertEquals(415, ex.getStatusCode().value());
        verifyNoInteractions(storage, mapper);
    }

    @Test
    void upload_rejectsPngBytesRenamedAsJpg() throws Exception {
        MockMultipartFile mismatched = new MockMultipartFile("file", "fake.jpg", "image/jpeg", image("png"));

        ResponseStatusException ex = assertThrows(ResponseStatusException.class, () -> controller.upload(mismatched));

        assertEquals(415, ex.getStatusCode().value());
        verifyNoInteractions(storage);
    }

    @Test
    void upload_acceptsRealPng() throws Exception {
        when(storage.upload(any())).thenReturn("/uploads/a.png");
        MockMultipartFile ok = new MockMultipartFile("file", "a.png", "image/png", image("png"));

        Result<String> r = controller.upload(ok);

        assertEquals("/uploads/a.png", r.getData());
        verify(storage).upload(ok);
        verify(mapper).insert(any(UploadFile.class));
    }

    @Test
    void avatar_rejectsSpoofedJpeg() {
        MockMultipartFile evil = new MockMultipartFile("file", "me.jpg", "image/jpeg",
                "not really a jpeg".getBytes(StandardCharsets.UTF_8));

        ResponseStatusException ex = assertThrows(ResponseStatusException.class, () -> controller.uploadAvatar(evil));

        assertEquals(415, ex.getStatusCode().value());
        verifyNoInteractions(storage);
    }

    @Test
    void avatar_acceptsRealJpeg() throws Exception {
        when(storage.upload(any())).thenReturn("/uploads/me.jpg");
        MockMultipartFile ok = new MockMultipartFile("file", "me.jpg", "image/jpeg", image("jpg"));

        Result<String> r = controller.uploadAvatar(ok);

        assertEquals("/uploads/me.jpg", r.getData());
        verify(storage).upload(ok);
    }
}
