package com.blog.front.english;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/** 导入互斥：并发导入/预览立即 409，不能等 50 秒 InnoDB 锁超时才报错。 */
class EnglishControllerTest {

    @Test
    void secondImportFailsFastWhileFirstIsRunning() throws Exception {
        EnglishEditor editor = mock(EnglishEditor.class);
        CountDownLatch started = new CountDownLatch(1);
        CountDownLatch release = new CountDownLatch(1);
        when(editor.importWords(anyList(), anyInt(), any(), anyBoolean())).thenAnswer(inv -> {
            started.countDown();
            assertTrue(release.await(5, TimeUnit.SECONDS));
            return new EnglishModel.ImportResult(1, 1, 0, List.of());
        });
        var controller = new EnglishController(mock(EnglishLibrary.class), editor);
        var file = new MockMultipartFile("file", "words.csv", "text/csv",
                "单词,音标,词性,译文,例句\napple,/ˈæpl/,n.,苹果,An apple.\n".getBytes(StandardCharsets.UTF_8));

        var pool = Executors.newFixedThreadPool(2);
        try {
            var first = pool.submit(() -> controller.upload(file, 1, null, false));
            assertTrue(started.await(3, TimeUnit.SECONDS), "第一次导入应已进入事务");

            var err = assertThrows(ResponseStatusException.class, () -> controller.upload(file, 1, null, true));
            assertEquals(HttpStatus.CONFLICT, err.getStatusCode());
            assertTrue(err.getReason().contains("正在导入"), err.getReason());

            release.countDown();
            assertEquals(200, first.get(3, TimeUnit.SECONDS).getCode());
        } finally {
            release.countDown();
            pool.shutdownNow();
        }
        verify(editor, times(1)).importWords(anyList(), anyInt(), any(), anyBoolean());
    }
}
