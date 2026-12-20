package com.blog.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.blog.common.entity.OperationLog;
import com.blog.common.vo.OperationLogStats;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDateTime;

@Mapper
public interface OperationLogMapper extends BaseMapper<OperationLog> {

    /**
     * 后台操作日志顶部统计（全部 / 今日 / 今日失败 / 今日活跃用户），一条 SQL 出四个数。
     * 列别名用驼峰，直接映射到 {@link OperationLogStats} 的同名字段。
     */
    @Select("SELECT COUNT(*) AS total, "
            + "COALESCE(SUM(CASE WHEN create_time >= #{from} THEN 1 ELSE 0 END), 0) AS todayTotal, "
            + "COALESCE(SUM(CASE WHEN create_time >= #{from} AND status = 0 THEN 1 ELSE 0 END), 0) AS todayFailed, "
            + "COUNT(DISTINCT CASE WHEN create_time >= #{from} THEN user_id END) AS activeUsers "
            + "FROM operation_log")
    OperationLogStats statsSince(@Param("from") LocalDateTime from);
}
