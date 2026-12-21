package com.blog.front.english;

import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

import static com.blog.front.english.EnglishModel.Membership;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/** 防混淆词库：空选择直接 400，删除不存在的单元词库 404；删除只删单元词库本身（成员靠外键级联）。 */
class EnglishConfusableTest {

    private final NamedParameterJdbcTemplate db = mock(NamedParameterJdbcTemplate.class);
    private final JdbcTemplate jdbc = mock(JdbcTemplate.class);
    private final EnglishConfusable confusable = new EnglishConfusable(db, jdbc);

    @Test
    void updateMembersRejectsEmptyOrInvalidSelection() {
        var empty = assertThrows(ResponseStatusException.class,
                () -> confusable.updateMembers(1, new Membership(List.of(), false)));
        assertEquals(400, empty.getStatusCode().value());
        var tooMany = assertThrows(ResponseStatusException.class,
                () -> confusable.updateMembers(1, new Membership(java.util.Collections.nCopies(201, 1L), false)));
        assertEquals(400, tooMany.getStatusCode().value());
        verifyNoInteractions(jdbc, db);
    }

    @Test
    void deleteUnitOnlyDeletesUnitAndMissingIs404() {
        when(jdbc.update("DELETE FROM english_confusable_unit WHERE id=?", 9L)).thenReturn(0);
        var err = assertThrows(ResponseStatusException.class, () -> confusable.deleteUnit(9L));
        assertEquals(404, err.getStatusCode().value());
        verify(jdbc, never()).update("DELETE FROM english_word");
    }

    @Test
    void createRejectsBlankNameBeforeTouchingDatabase() {
        var err = assertThrows(ResponseStatusException.class, () -> confusable.createUnit(new EnglishModel.UnitInput("  ", null)));
        assertEquals(400, err.getStatusCode().value());
        verifyNoInteractions(jdbc, db);
    }
}
