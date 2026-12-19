package com.blog.common.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.blog.common.entity.Article;
import com.blog.common.vo.CategoryArticleCount;
import com.blog.common.vo.SeriesArticleCount;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Mapper
public interface ArticleMapper extends BaseMapper<Article> {

    String PUBLICATION_TIME = "COALESCE(publish_at, create_time)";

    /**
     * 全文索引是否已建（见 sql/fulltext-search.sql）。
     * 搜索据此决定是否拼 MATCH ... AGAINST：没建索引时退回 LIKE，避免 "Can't find FULLTEXT index" 直接 500。
     */
    @Select("SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() "
            + "AND TABLE_NAME = 'article' AND INDEX_NAME = 'ft_article_search'")
    int countFulltextIndex();

    /**
     * 搜索命中正文时的上下文片段：关键词首次出现位置前约 24 字起取 96 字。
     * 只在「全文索引就绪 + 关键词 ≥2 字」时调用；正文没命中该词返回 NULL，前端回落摘要。
     */
    @Select("<script>"
            + "SELECT id, CASE WHEN LOCATE(#{term}, content_md) &gt; 0 "
            + "THEN SUBSTRING(content_md, GREATEST(1, LOCATE(#{term}, content_md) - 24), 96) "
            + "ELSE NULL END AS snippet "
            + "FROM article WHERE id IN "
            + "<foreach collection='ids' item='id' open='(' separator=',' close=')'>#{id}</foreach>"
            + "</script>")
    List<Article> selectContentSnippets(@Param("ids") List<Long> ids, @Param("term") String term);

    /** 先锁定文章再比较编辑版本和保存快照，避免两个编辑会话互相覆盖。 */
    @Select("SELECT * FROM article WHERE id = #{id} AND is_deleted = 0 FOR UPDATE")
    Article lockForEdit(@Param("id") Long id);

    /** 仅写编辑字段，浏览量、点赞和评论各自独立更新。 */
    @Update("""
            UPDATE article SET title=#{title}, slug=#{slug}, content_md=#{contentMd}, content_html=#{contentHtml},
                summary=#{summary}, cover=#{cover}, status=#{status}, publish_at=#{publishAt}, category_id=#{categoryId},
                series=#{series}, series_order=#{seriesOrder}, is_top=#{isTop}, is_featured=#{isFeatured}, reject_reason=#{rejectReason},
                word_count=#{wordCount}, update_time=CURRENT_TIMESTAMP
            WHERE id=#{id} AND is_deleted=0
            """)
    int saveEditedFields(Article article);

    @Select("SELECT view_count FROM article WHERE id=#{id} AND status=1 AND is_deleted=0")
    Integer publishedViewCount(@Param("id") Long id);

    @Update("UPDATE article SET view_count=COALESCE(view_count, 0)+1, update_time=update_time "
            + "WHERE id=#{id} AND status=1 AND is_deleted=0")
    int incrementPublicViews(@Param("id") Long id);

    @Select("SELECT id FROM article WHERE status=1 AND is_deleted=0 "
            + "AND id=(SELECT article_id FROM comment WHERE id=#{commentId}) FOR UPDATE")
    Long lockPublicArticleForReport(@Param("commentId") Long commentId);

    @Select("SELECT id FROM article WHERE id=#{id} FOR UPDATE")
    Long lockForCommentRemoval(@Param("id") Long id);

    @Update("UPDATE article SET comment_count=(SELECT COUNT(*) FROM comment WHERE article_id=#{id} AND status=1), "
            + "update_time=update_time WHERE id=#{id}")
    int refreshCommentCount(@Param("id") Long id);

    @Delete("DELETE r FROM comment_report r JOIN comment c ON c.id=r.comment_id WHERE c.article_id=#{id}")
    int deleteCommentReports(@Param("id") Long id);

    @Delete("DELETE FROM comment WHERE article_id=#{id}")
    int deleteComments(@Param("id") Long id);

    /**
     * 一条 SQL 统计各分类「直属」的已发布文章数，替代逐个分类 selectCount 的 N+1 查询。
     * 子孙分类的汇总在应用层做一次记忆化递归即可（分类数量很小）。
     */
    @Select("SELECT category_id AS category_id, COUNT(*) AS cnt FROM article "
            + "WHERE status = 1 AND is_deleted = 0 AND category_id IS NOT NULL "
            + "GROUP BY category_id")
    List<CategoryArticleCount> countPublishedByCategory();

    /** 一条 SQL 统计各系列「已发布」成员数（系列列表 / 首页轮播用，避免逐个系列 selectCount） */
    @Select("SELECT series AS series, COUNT(*) AS cnt FROM article "
            + "WHERE status = 1 AND is_deleted = 0 AND series IS NOT NULL AND series <> '' "
            + "GROUP BY series")
    List<SeriesArticleCount> countPublishedBySeries();

    /** 系列改名时同步所有文章（含回收站，恢复后仍归属新名） */
    @Update("UPDATE article SET series = #{newName} WHERE series = #{oldName}")
    int updateSeriesName(@Param("oldName") String oldName, @Param("newName") String newName);

    /** 删除系列：成员保留但脱离系列（series 与 series_order 一起清空） */
    @Update("UPDATE article SET series = NULL, series_order = NULL WHERE series = #{series}")
    int clearSeriesByName(@Param("series") String series);

    /** 批量加入 / 移出系列；换系列后旧的系列内排序作废（series=null 即移出） */
    @Update("<script>UPDATE article SET series = #{series}, series_order = NULL "
            + "WHERE is_deleted = 0 AND id IN "
            + "<foreach collection='ids' item='id' open='(' separator=',' close=')'>#{id}</foreach>"
            + "</script>")
    int assignSeries(@Param("ids") List<Long> ids, @Param("series") String series);

    /** 重排前把该系列所有成员的手动顺序清空 */
    @Update("UPDATE article SET series_order = NULL WHERE series = #{series}")
    int clearSeriesOrder(@Param("series") String series);

    /** 写单篇的系列内顺序（只改确实属于该系列的文章） */
    @Update("UPDATE article SET series_order = #{order} WHERE id = #{id} AND series = #{series}")
    int setSeriesOrder(@Param("id") Long id, @Param("series") String series, @Param("order") Integer order);

    /**
     * 按天统计「已经发出去的文章数」，供首页的发布热力图使用。
     * <p>
     * 日期取值 = {@code COALESCE(publish_at, create_time)}：
     * 新流程下立即发布也保留用户选的发布时间（见 ArticleService#applyPublishSchedule），
     * 而历史文章 publish_at 是 NULL，就自然回落到 create_time ——
     * 这样「原有文章」不需要补数据也会被动态算进去。
     * <p>
     * 只统计 status=1 且未删除：草稿和回收站里的文章不该出现在热力图里。
     */
    @Select("SELECT DATE_FORMAT(COALESCE(publish_at, create_time), '%Y-%m-%d') AS day, "
            + "COUNT(*) AS cnt FROM article "
            + "WHERE status = 1 AND is_deleted = 0 "
            + "AND COALESCE(publish_at, create_time) >= #{from} "
            + "AND COALESCE(publish_at, create_time) < #{to} "
            + "GROUP BY day")
    List<Map<String, Object>> countPublishedByDay(@Param("from") LocalDateTime from,
                                                  @Param("to") LocalDateTime to);

    /**
     * 把「还没有分类」的文章统一归属到默认分类（「未建档文章」）。
     * 走原生 UPDATE，不受 MyBatis-Plus 逻辑删除插件影响 —— 回收站里的历史文章也一并补齐，
     * 这样从回收站恢复出来的文章同样带着分类。幂等：第一次执行后就没有 category_id IS NULL 的行了。
     */
    @Update("UPDATE article SET category_id = #{categoryId} WHERE category_id IS NULL")
    int assignNullCategory(@Param("categoryId") Long categoryId);

    /**
     * 级联删除分类时调用：把被删分类（含其子孙）下的文章统一改挂到默认分类。
     * 走原生 SQL 以覆盖回收站里的文章；不采用「先置 NULL、等下次启动回填」，
     * 因为分类页文章数按 category_id 聚合，留 NULL 会让这批文章在「未建档文章」里数不到。
     */
    @Update("<script>UPDATE article SET category_id = #{categoryId} WHERE category_id IN "
            + "<foreach collection='categoryIds' item='cid' open='(' separator=',' close=')'>#{cid}</foreach>"
            + "</script>")
    int reassignCategories(@Param("categoryIds") List<Long> categoryIds, @Param("categoryId") Long categoryId);

    // ---------------------------------------------------------------
    // 以下方法用于「回收站」。逻辑删除由 MyBatis-Plus 在自动生成的 SQL 上注入
    // is_deleted = 0，因此常规 BaseMapper 方法根本查不到已删除的行，
    // 这里用原生 SQL 显式绕过（项目约定零 XML，故全部走注解）。
    // ---------------------------------------------------------------

    /** 回收站分页（只取展示字段，不读 content_md / content_html） */
    @Select("<script>"
            + "SELECT id, title, slug, status, user_id, category_id, series, is_top, "
            + "view_count, comment_count, like_count, word_count, create_time, update_time "
            + "FROM article WHERE is_deleted = 1 "
            + "<if test='keyword != null and keyword != \"\"'> AND title LIKE CONCAT('%', #{keyword}, '%') </if>"
            + "ORDER BY update_time DESC LIMIT #{offset}, #{size}"
            + "</script>")
    List<Article> selectTrashPage(@Param("keyword") String keyword,
                                  @Param("offset") int offset,
                                  @Param("size") int size);

    /** 回收站总数 */
    @Select("<script>"
            + "SELECT COUNT(*) FROM article WHERE is_deleted = 1 "
            + "<if test='keyword != null and keyword != \"\"'> AND title LIKE CONCAT('%', #{keyword}, '%') </if>"
            + "</script>")
    long countTrash(@Param("keyword") String keyword);

    /** 从回收站恢复 */
    @Update("UPDATE article SET is_deleted = 0 WHERE id = #{id} AND is_deleted = 1")
    int restoreById(@Param("id") Long id);

    /**
     * 彻底删除（物理删除，绕过逻辑删除）。
     *
     * <p>⚠️ {@code AND is_deleted = 1} 不能省：恢复操作是按 id + 回收站状态做的，
     * 物理删除却一度只按 id 匹配。两位管理员同时处理时，一人刚点了「恢复」，
     * 另一人用旧列表点「彻底删除」，恢复回来的正文照样被物理删掉、且返回成功。
     * 带上这个条件后，那种情况会 0 行受影响，服务层据此返回冲突而不是假装成功。
     */
    @Delete("DELETE FROM article WHERE id = #{id} AND is_deleted = 1")
    int forceDeleteById(@Param("id") Long id);

    /**
     * slug 占用检查。
     * 注意：逻辑删除的行仍然占着 uk_slug 唯一索引，所以这里**不过滤 is_deleted**，
     * 否则会给出「可用」的假信号，等真正插入时才报唯一键冲突。
     */
    @Select("<script>"
            + "SELECT COUNT(*) FROM article WHERE slug = #{slug} "
            + "<if test='excludeId != null'> AND id &lt;&gt; #{excludeId} </if>"
            + "</script>")
    long countBySlugIncludingDeleted(@Param("slug") String slug, @Param("excludeId") Long excludeId);
}
