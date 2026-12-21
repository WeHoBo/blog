package com.blog.front.english;

import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.*;

/**
 * 清空词库（2026-12-21）：只 DELETE english_word，进度/归属/索引由外键 ON DELETE CASCADE 清理。
 * 这里锁住「不逐表删、不 TRUNCATE、不碰主干和枝干」，避免将来有人改成删枝干导致结构丢失。
 */
class EnglishClearTest {

    @Test
    void 清空只删词表且保留主干枝干() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        NamedParameterJdbcTemplate db = mock(NamedParameterJdbcTemplate.class);
        when(jdbc.update("DELETE FROM english_word")).thenReturn(5492);

        EnglishEditor editor = new EnglishEditor(db, jdbc);
        assertEquals(5492, editor.clearWords());

        verify(jdbc).update("DELETE FROM english_word");
        verify(jdbc).update("DELETE FROM english_family");
        verify(jdbc, never()).update("DELETE FROM english_branch");
        verify(jdbc, never()).update("DELETE FROM english_trunk");
        verifyNoInteractions(db);
    }
}
