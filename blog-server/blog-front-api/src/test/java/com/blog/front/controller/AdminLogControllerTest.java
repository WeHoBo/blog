package com.blog.front.controller;

import com.blog.common.dto.Result;
import com.blog.common.mapper.OperationLogMapper;
import com.blog.common.mapper.UserMapper;
import com.blog.common.vo.OperationLogStats;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import java.time.LocalDate;
import java.time.LocalDateTime;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 操作日志顶部统计（2026-12-20）：只测「起点是今天 00:00」与「四个数原样透传」，
 * SQL 本身的正确性靠线上实测（后台日志页四格数字与列表总数对照）。
 */
class AdminLogControllerTest {

    private final OperationLogMapper logMapper = mock(OperationLogMapper.class);
    private final UserMapper userMapper = mock(UserMapper.class);
    private final AdminLogController controller = new AdminLogController(logMapper, userMapper);

    @Test
    void 统计从今天零点起算并原样返回四个数() {
        OperationLogStats stats = new OperationLogStats();
        stats.setTotal(100L);
        stats.setTodayTotal(8L);
        stats.setTodayFailed(2L);
        stats.setActiveUsers(3L);
        when(logMapper.statsSince(any())).thenReturn(stats);

        Result<OperationLogStats> res = controller.stats();
        assertEquals(200, res.getCode());
        assertEquals(100L, res.getData().getTotal());
        assertEquals(8L, res.getData().getTodayTotal());
        assertEquals(2L, res.getData().getTodayFailed());
        assertEquals(3L, res.getData().getActiveUsers());

        ArgumentCaptor<LocalDateTime> captor = ArgumentCaptor.forClass(LocalDateTime.class);
        verify(logMapper).statsSince(captor.capture());
        assertEquals(LocalDate.now().atStartOfDay(), captor.getValue());
    }
}
