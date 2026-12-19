package com.blog.front.service;

import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.conditions.AbstractWrapper;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.blog.common.dto.SeriesDTO;
import com.blog.common.entity.Article;
import com.blog.common.entity.ArticleSeries;
import com.blog.common.entity.Category;
import com.blog.common.exception.BusinessException;
import com.blog.common.mapper.ArticleMapper;
import com.blog.common.mapper.ArticleSeriesMapper;
import com.blog.common.mapper.CategoryMapper;
import com.blog.common.vo.SeriesArticleCount;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class SeriesServiceTest {

    private final ArticleSeriesMapper seriesMapper = mock(ArticleSeriesMapper.class);
    private final ArticleMapper articleMapper = mock(ArticleMapper.class);
    private final CategoryMapper categoryMapper = mock(CategoryMapper.class);

    @BeforeAll
    static void initTableInfo() {
        MapperBuilderAssistant assistant = new MapperBuilderAssistant(new MybatisConfiguration(), "");
        for (Class<?> entity : List.of(ArticleSeries.class, Article.class, Category.class)) {
            TableInfoHelper.initTableInfo(assistant, entity);
        }
    }

    @AfterEach
    void clearAuth() {
        SecurityContextHolder.clearContext();
    }

    private SeriesService service() {
        return new SeriesService(seriesMapper, articleMapper, categoryMapper);
    }

    private void loginAs(String authority) {
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken(
                        1L, null, List.of(new SimpleGrantedAuthority(authority))));
    }

    private ArticleSeries series(Long id, String name, int featured, LocalDateTime updated) {
        ArticleSeries s = new ArticleSeries();
        s.setId(id);
        s.setName(name);
        s.setSlug("series-" + id);
        s.setIsFeatured(featured);
        s.setUpdateTime(updated);
        return s;
    }

    private SeriesArticleCount count(String series, long cnt) {
        SeriesArticleCount row = new SeriesArticleCount();
        row.setSeries(series);
        row.setCnt(cnt);
        return row;
    }

    private Article member(Long id, String title, Integer order, LocalDateTime publishAt) {
        Article a = new Article();
        a.setId(id);
        a.setTitle(title);
        a.setSlug("post-" + id);
        a.setStatus(1);
        a.setSeries("英语");
        a.setSeriesOrder(order);
        a.setPublishAt(publishAt);
        return a;
    }

    // ---------------- 公开列表 ----------------

    @Test
    void publicList_filtersEmptySeriesAndSortsFeaturedFirstThenUpdatedDesc() {
        LocalDateTime t = LocalDateTime.of(2026, 12, 1, 10, 0);
        when(seriesMapper.selectList(any())).thenReturn(List.of(
                series(1L, "普通", 0, t.plusDays(3)),
                series(2L, "精品旧", 1, t.plusDays(1)),
                series(3L, "精品新", 1, t.plusDays(2)),
                series(4L, "空系列", 1, t.plusDays(5))));
        when(articleMapper.countPublishedBySeries()).thenReturn(List.of(
                count("普通", 1), count("精品旧", 2), count("精品新", 3)));

        List<Map<String, Object>> list = service().publicList();

        assertEquals(3, list.size(), "没有已发布成员的系列不应出现在公开列表");
        assertEquals("精品新", list.get(0).get("name"), "精品系列在前，按系列更新时间倒序");
        assertEquals("精品旧", list.get(1).get("name"));
        assertEquals("普通", list.get(2).get("name"));
        assertEquals(3L, list.get(0).get("count"));
    }

    @Test
    void publicList_redisCacheNotInvolved() {
        // 缓存由 Controller 负责；这里只确认空数据时返回空列表而不是 null
        when(seriesMapper.selectList(any())).thenReturn(List.of());
        when(articleMapper.countPublishedBySeries()).thenReturn(List.of());
        assertTrue(service().publicList().isEmpty());
    }

    // ---------------- 公开详情 / 排序 ----------------

    @Test
    void publicDetail_manualOrderFirstThenTimelineAsc() {
        LocalDateTime t = LocalDateTime.of(2026, 12, 1, 10, 0);
        ArticleSeries s = series(5L, "英语", 1, t);
        when(seriesMapper.selectOne(any())).thenReturn(s);
        // 故意乱序返回：手动顺序 2、手动顺序 1、未手动排序（发布时间最晚）
        when(articleMapper.selectList(any())).thenReturn(List.of(
                member(101L, "第二篇", 2, t.plusDays(1)),
                member(102L, "第一篇", 1, t.plusDays(2)),
                member(103L, "未排序", null, t.plusDays(3))));
        when(categoryMapper.selectBatchIds(any())).thenReturn(List.of());

        Map<String, Object> detail = service().publicDetail("english");

        assertEquals("英语", detail.get("name"));
        assertEquals(3L, detail.get("count"));
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> articles = (List<Map<String, Object>>) detail.get("articles");
        assertEquals(102L, articles.get(0).get("id"), "手动顺序 1 排第一");
        assertEquals(101L, articles.get(1).get("id"), "手动顺序 2 排第二");
        assertEquals(103L, articles.get(2).get("id"), "未手动排序的排在后面");
        assertEquals("未建档文章", articles.get(0).get("categoryName"), "无分类文章沿用默认分类名");
    }

    @Test
    void publicDetail_missingSeries_throws404() {
        when(seriesMapper.selectOne(any())).thenReturn(null);
        BusinessException ex = assertThrows(BusinessException.class, () -> service().publicDetail("nope"));
        assertEquals(404, ex.getCode());
    }

    @Test
    void detailByName_includesSlugAndSorts() {
        LocalDateTime t = LocalDateTime.of(2026, 12, 1, 10, 0);
        when(articleMapper.selectList(any())).thenReturn(List.of(
                member(2L, "后发", null, t.plusDays(2)),
                member(1L, "先发", null, t.plusDays(1))));
        when(seriesMapper.selectOne(any())).thenReturn(series(7L, "英语", 0, t));

        Map<String, Object> detail = service().detailByName("英语");

        assertEquals("英语", detail.get("name"));
        assertEquals("series-7", detail.get("slug"), "详情页要靠 slug 链到系列页");
        @SuppressWarnings("unchecked")
        List<Article> articles = (List<Article>) detail.get("articles");
        assertEquals(1L, articles.get(0).getId(), "未手动排序时按发布时间升序");
    }

    // ---------------- 创建 / 改名 / 删除 ----------------

    @Test
    void create_blankSlug_generatesSeriesIdSlug() {
        when(seriesMapper.selectOne(any())).thenReturn(null);
        doAnswer(inv -> {
            ArticleSeries s = inv.getArgument(0);
            s.setId(9L);
            return 1;
        }).when(seriesMapper).insert(any(ArticleSeries.class));

        SeriesDTO dto = new SeriesDTO();
        dto.setName("  英语学习  ");
        dto.setDescription(" 从零开始 ");
        ArticleSeries created = service().create(dto);

        assertEquals("英语学习", created.getName(), "系列名去首尾空白");
        assertEquals("series-9", created.getSlug(), "留空自动 series-<id>");
        assertEquals(0, created.getIsFeatured());
        assertEquals("从零开始", created.getDescription());
        // 第二次 update 补 slug
        verify(seriesMapper).update(isNull(), any(Wrapper.class));
    }

    @Test
    void create_duplicateName_rejected400() {
        when(seriesMapper.selectOne(any())).thenReturn(series(1L, "英语", 0, null));
        SeriesDTO dto = new SeriesDTO();
        dto.setName("英语");
        BusinessException ex = assertThrows(BusinessException.class, () -> service().create(dto));
        assertEquals(400, ex.getCode());
        assertTrue(ex.getMessage().contains("已存在"));
    }

    @Test
    void create_invalidSlug_rejected400() {
        when(seriesMapper.selectOne(any())).thenReturn(null);
        SeriesDTO dto = new SeriesDTO();
        dto.setName("英语");
        dto.setSlug("有 空格/斜杠");
        BusinessException ex = assertThrows(BusinessException.class, () -> service().create(dto));
        assertEquals(400, ex.getCode());
        assertTrue(ex.getMessage().contains("别名"));
    }

    @Test
    void create_nonSuperCannotSetFeatured() {
        loginAs("ROLE_admin");
        when(seriesMapper.selectOne(any())).thenReturn(null);
        SeriesDTO dto = new SeriesDTO();
        dto.setName("英语");
        dto.setIsFeatured(1);
        ArticleSeries created = service().create(dto);
        assertEquals(0, created.getIsFeatured(), "非超管的精品系列设置应被静默丢弃");
    }

    @Test
    void update_rename_cascadesToArticles() {
        ArticleSeries existing = series(3L, "旧名", 0, LocalDateTime.of(2026, 12, 1, 10, 0));
        when(seriesMapper.selectById(3L)).thenReturn(existing);
        when(seriesMapper.selectOne(any())).thenReturn(null);

        SeriesDTO dto = new SeriesDTO();
        dto.setName("新名");
        ArticleSeries updated = service().update(3L, dto);

        assertEquals("新名", updated.getName());
        verify(articleMapper).updateSeriesName("旧名", "新名");
        verify(seriesMapper).updateById(existing);
    }

    @Test
    void delete_clearsMembersButKeepsArticles() {
        when(seriesMapper.selectById(4L)).thenReturn(series(4L, "英语", 0, null));

        service().delete(4L);

        verify(articleMapper).clearSeriesByName("英语");
        verify(articleMapper, never()).delete(any());
        verify(seriesMapper).deleteById(4L);
    }

    // ---------------- 批量归属 / 手动排序 ----------------

    @Test
    void assign_toNewSeries_autoCreatesSeriesRow() {
        when(seriesMapper.selectOne(any())).thenReturn(null);
        doAnswer(inv -> {
            ArticleSeries s = inv.getArgument(0);
            s.setId(12L);
            return 1;
        }).when(seriesMapper).insert(any(ArticleSeries.class));
        when(articleMapper.assignSeries(anyList(), eq("英语"))).thenReturn(2);

        int changed = service().assign(List.of(1L, 2L, 2L), " 英语 ");

        assertEquals(2, changed);
        verify(seriesMapper).insert(any(ArticleSeries.class));
        verify(articleMapper).assignSeries(eq(List.of(1L, 2L)), eq("英语"));
        verify(seriesMapper).touch(12L);
    }

    @Test
    void assign_blankSeries_removesFromSeries() {
        int changed = service().assign(List.of(1L), "  ");

        assertEquals(0, changed);
        verify(articleMapper).assignSeries(eq(List.of(1L)), isNull());
        verify(seriesMapper, never()).insert(any(ArticleSeries.class));
    }

    @Test
    void assign_emptyIds_rejected400() {
        BusinessException ex = assertThrows(BusinessException.class,
                () -> service().assign(List.of(), "英语"));
        assertEquals(400, ex.getCode());
    }

    @Test
    void reorder_writesSequentialOrdersAndClearsOldOnes() {
        when(seriesMapper.selectById(6L)).thenReturn(series(6L, "英语", 0, null));

        int count = service().reorder(6L, List.of(30L, 10L, 20L));

        assertEquals(3, count);
        verify(articleMapper).clearSeriesOrder("英语");
        verify(articleMapper).setSeriesOrder(30L, "英语", 1);
        verify(articleMapper).setSeriesOrder(10L, "英语", 2);
        verify(articleMapper).setSeriesOrder(20L, "英语", 3);
        verify(seriesMapper).touch(6L);
    }

    // ---------------- 精品系列授权 ----------------

    @Test
    void setFeatured_nonSuper_throws403() {
        loginAs("ROLE_admin");
        BusinessException ex = assertThrows(BusinessException.class, () -> service().setFeatured(1L, 1));
        assertEquals(403, ex.getCode());
        verify(seriesMapper, never()).updateById(any(ArticleSeries.class));
    }

    @Test
    void setFeatured_super_updatesFlag() {
        loginAs("ROLE_super");
        ArticleSeries s = series(1L, "英语", 0, null);
        when(seriesMapper.selectById(1L)).thenReturn(s);

        ArticleSeries updated = service().setFeatured(1L, 1);

        assertEquals(1, updated.getIsFeatured());
        verify(seriesMapper).updateById(s);
    }

    // ---------------- 后台详情 ----------------

    @Test
    void adminDetail_listsAllNonDeletedMembersInSeriesOrder() {
        when(seriesMapper.selectById(8L)).thenReturn(series(8L, "英语", 1, null));
        Article draft = member(50L, "草稿成员", null, null);
        draft.setStatus(0);
        Article first = member(51L, "排序一", 1, LocalDateTime.of(2026, 12, 2, 0, 0));
        when(articleMapper.selectList(any())).thenReturn(List.of(draft, first));

        Map<String, Object> detail = service().adminDetail(8L);

        assertEquals(1L, detail.get("count"), "count 只算已发布成员");
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> members = (List<Map<String, Object>>) detail.get("members");
        assertEquals(2, members.size());
        assertEquals(51L, members.get(0).get("id"), "手动排序成员在前");
        assertEquals(50L, members.get(1).get("id"), "草稿成员也应在后台详情里可见");
    }

    @Test
    void normalizeName_trimsAndNullsBlank() {
        assertNull(SeriesService.normalizeName("   "));
        assertNull(SeriesService.normalizeName(null));
        assertEquals("英语", SeriesService.normalizeName(" 英语 "));
    }

    @Test
    void ensureExists_existingSeries_returnsWithoutInsert() {
        ArticleSeries existing = series(2L, "英语", 0, null);
        when(seriesMapper.selectOne(any())).thenReturn(existing);

        ArticleSeries out = service().ensureExists(" 英语 ");

        assertNotNull(out);
        assertEquals(2L, out.getId());
        verify(seriesMapper, never()).insert(any(ArticleSeries.class));
    }
}
