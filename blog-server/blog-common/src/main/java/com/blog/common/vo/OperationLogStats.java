package com.blog.common.vo;

import lombok.Data;

/**
 * 操作日志顶部统计（2026-12-20）。
 *
 * <p>一条 SQL 出四个数，避免后台日志页为了「今日 / 失败 / 活跃用户」再发三次全表 count：
 * total = 全部日志条数；todayTotal = 今日操作数；todayFailed = 今日失败数；
 * activeUsers = 今日有操作的去重用户数（系统操作 user_id 为空不计入）。
 */
@Data
public class OperationLogStats {

    private Long total;

    private Long todayTotal;

    private Long todayFailed;

    private Long activeUsers;
}
