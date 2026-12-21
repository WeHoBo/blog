package com.blog.front.english;

import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.server.ResponseStatusException;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.*;

/**
 * 单词的家族词汇（2026-12-21）：整组替换挂载的关联单词，去重、去自身、保序；只存关联不改单词内容。
 */
class EnglishRelatedTest {

    private static final String LOCK = "SELECT id FROM english_word WHERE id=? FOR UPDATE";
    private static final String FOUND = "SELECT id FROM english_word WHERE id IN (:ids)";
    private static final String DELETE = "DELETE FROM english_word_related WHERE word_id=?";
    private static final String INSERT = "INSERT INTO english_word_related (word_id,related_id) VALUES (?,?)";

    private final JdbcTemplate jdbc = mock(JdbcTemplate.class);
    private final NamedParameterJdbcTemplate db = mock(NamedParameterJdbcTemplate.class);
    private final EnglishEditor editor = new EnglishEditor(db, jdbc);

    @Test
    void 整组替换去重去自身并保持添加顺序() {
        when(jdbc.queryForList(LOCK, Long.class, 7L)).thenReturn(List.of(7L));
        when(db.queryForList(eq(FOUND), eq(Map.of("ids", java.util.Set.of(9L, 8L))), eq(Long.class)))
                .thenReturn(List.of(8L, 9L));

        editor.saveRelated(7L, Arrays.asList(9L, 7L, 8L, 9L));

        verify(jdbc).update(DELETE, 7L);
        @SuppressWarnings("unchecked")
        ArgumentCaptor<List<Object[]>> rows = ArgumentCaptor.forClass(List.class);
        verify(jdbc).batchUpdate(eq(INSERT), rows.capture());
        List<Object[]> saved = rows.getValue();
        assertEquals(2, saved.size());
        assertArrayEquals(new Object[]{7L, 9L}, saved.get(0));
        assertArrayEquals(new Object[]{7L, 8L}, saved.get(1));
    }

    @Test
    void 空列表清空家族词汇() {
        when(jdbc.queryForList(LOCK, Long.class, 7L)).thenReturn(List.of(7L));

        editor.saveRelated(7L, List.of());

        verify(jdbc).update(DELETE, 7L);
        verify(jdbc, never()).batchUpdate(anyString(), any(List.class));
        verifyNoInteractions(db);
    }

    @Test
    void 关联单词不存在返回404() {
        when(jdbc.queryForList(LOCK, Long.class, 7L)).thenReturn(List.of(7L));
        when(db.queryForList(eq(FOUND), any(Map.class), eq(Long.class))).thenReturn(List.of(8L));

        var error = assertThrows(ResponseStatusException.class, () -> editor.saveRelated(7L, List.of(8L, 99L)));
        assertEquals(HttpStatus.NOT_FOUND, error.getStatusCode());
        verify(jdbc, never()).update(DELETE, 7L);
        verify(jdbc, never()).batchUpdate(anyString(), any(List.class));
    }

    @Test
    void 单词不存在返回404() {
        when(jdbc.queryForList(LOCK, Long.class, 404L)).thenReturn(List.of());

        var error = assertThrows(ResponseStatusException.class, () -> editor.saveRelated(404L, List.of(8L)));
        assertEquals(HttpStatus.NOT_FOUND, error.getStatusCode());
        verify(jdbc, never()).update(DELETE, 404L);
        verifyNoInteractions(db);
    }

    @Test
    void 超出上限或编号非法返回400() {
        when(jdbc.queryForList(LOCK, Long.class, 7L)).thenReturn(List.of(7L));
        List<Long> tooMany = new ArrayList<>();
        for (long i = 1; i <= 101; i++) tooMany.add(i);
        var over = assertThrows(ResponseStatusException.class, () -> editor.saveRelated(7L, tooMany));
        assertEquals(HttpStatus.BAD_REQUEST, over.getStatusCode());
        var bad = assertThrows(ResponseStatusException.class, () -> editor.saveRelated(7L, Arrays.asList(8L, 0L)));
        assertEquals(HttpStatus.BAD_REQUEST, bad.getStatusCode());
        verify(jdbc, never()).update(DELETE, 7L);
    }
}
