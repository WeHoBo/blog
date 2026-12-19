package com.blog.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.blog.common.entity.ArticleSeries;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

@Mapper
public interface ArticleSeriesMapper extends BaseMapper<ArticleSeries> {

    /**
     * 只刷新更新时间。
     * <p>成员变动（批量加入/移出/排序）时调用，让「精品系列按更新时间倒序」能反映最近变化。
     * 不用 updateById：MyBatis-Plus 的 strictUpdateFill 看到实体里 updateTime 非空就不会覆盖。
     */
    @Update("UPDATE article_series SET update_time = CURRENT_TIMESTAMP WHERE id = #{id}")
    int touch(@Param("id") Long id);
}
