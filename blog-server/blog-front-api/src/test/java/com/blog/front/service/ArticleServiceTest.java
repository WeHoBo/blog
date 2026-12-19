package com.blog.front.service;

import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.conditions.AbstractWrapper;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.blog.common.dto.ArticleDTO;
import com.blog.common.dto.AuthorArticleDTO;
import com.blog.common.entity.Article;
import com.blog.common.entity.ArticleRevision;
import com.blog.common.entity.ArticleTag;
import com.blog.common.entity.Category;
import com.blog.common.entity.Tag;
import com.blog.common.exception.BusinessException;
import com.blog.common.mapper.ArticleMapper;
import com.blog.common.mapper.ArticleRevisionMapper;
import com.blog.common.mapper.ArticleTagMapper;
import com.blog.common.mapper.CategoryMapper;
import com.blog.common.mapper.TagMapper;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;

import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class ArticleServiceTest {

    private final ArticleMapper articleMapper = mock(ArticleMapper.class);
    private final CategoryMapper categoryMapper = mock(CategoryMapper.class);
    private final TagMapper tagMapper = mock(TagMapper.class);
    private final ArticleTagMapper articleTagMapper = mock(ArticleTagMapper.class);
    private final ArticleRevisionMapper articleRevisionMapper = mock(ArticleRevisionMapper.class);
    @SuppressWarnings("unchecked")
    private final RedisTemplate<String, Object> redisTemplate = mock(RedisTemplate.class);
    /** 知识库向量清理：只关心「什么时候该调用它」，不关心它内部怎么发 HTTP */
    private final RagIndexClient ragIndexClient = mock(RagIndexClient.class);
    /** 系列登记：只验证「什么时候调用 ensureExists」，内部逻辑在 SeriesServiceTest 里测 */
    private final SeriesService seriesService = mock(SeriesService.class);

    /**
     * LambdaQueryWrapper.select(方法引用...) 会立即解析列名，依赖 MyBatis-Plus 的
     * TableInfo 缓存。这里全部 mapper 都是 mock，没有 Spring/MyBatis 启动过程，
     * 缓存为空会抛 "can not find lambda cache for this entity"，故手动初始化。
     */
    @BeforeAll
    static void initTableInfo() {
        MapperBuilderAssistant assistant = new MapperBuilderAssistant(new MybatisConfiguration(), "");
        for (Class<?> entity : List.of(Article.class, ArticleRevision.class, ArticleTag.class,
                Tag.class, Category.class)) {
            TableInfoHelper.initTableInfo(assistant, entity);
        }
    }

    private ArticleService service() {
        return new ArticleService(articleMapper, categoryMapper, tagMapper,
                articleTagMapper, articleRevisionMapper, redisTemplate, ragIndexClient, seriesService);
    }

    private Article article(Long id, int status) {
        Article article = new Article();
        article.setId(id);
        article.setStatus(status);
        return article;
    }

    // ---------------- 列表 / 详情（既有行为） ----------------

    @Test
    void page_timeSort_usesPublishedDateWithStableId() {
        ArticleService s = service();
        s.page(1, 10, null, null, null, null, "time");
        ArgumentCaptor<Wrapper<Article>> query = ArgumentCaptor.forClass(Wrapper.class);
        verify(articleMapper).selectPage(any(), query.capture());
        assertTrue(query.getValue().getSqlSegment().contains("COALESCE(publish_at, create_time) DESC, id DESC"));
    }

    @Test
    void page_titleSort_doesNotThrow() {
        ArticleService s = service();
        assertDoesNotThrow(() -> s.page(1, 10, null, null, null, null, "title"));
    }

    @Test
    void page_withCategoryAndKeyword_doesNotThrow() {
        ArticleService s = service();
        assertDoesNotThrow(() -> s.page(1, 10, 3L, null, "Spring", null, "title"));
    }

    @Test
    void page_withTag_doesNotThrow() {
        ArticleService s = service();
        assertDoesNotThrow(() -> s.page(1, 10, null, 5L, null, null, "time"));
    }

    @Test
    void getPublicById_throwsWhenMissing() {
        ArticleService s = service();
        assertThrows(BusinessException.class, () -> s.getPublicById(999L));
    }

    @Test
    void getPublicById_throwsWhenDraft() {
        when(articleMapper.selectById(1L)).thenReturn(article(1L, 0));
        ArticleService s = service();
        assertThrows(BusinessException.class, () -> s.getPublicById(1L));
    }

    // ---------------- 阅读数：服务端渲染与浏览器打点 ----------------

    @Test
    void getPublicById_ssrRequest_doesNotCountView() {
        Article published = article(1L, 1);
        published.setViewCount(10);
        when(articleMapper.selectById(1L)).thenReturn(published);
        ArticleService s = service();

        Article out = s.getPublicById(1L, false);

        assertEquals(10, out.getViewCount(), "SSR 渲染不应把阅读数算进去");
        verify(articleMapper, never()).incrementPublicViews(any());
    }

    @Test
    void getPublicById_browserRequest_countsView() {
        // 真实 Redis 的 increment 返回自增后的值（从 1 开始），这里如实模拟
        when(articleMapper.incrementPublicViews(1L)).thenReturn(1);
        when(articleMapper.publishedViewCount(1L)).thenReturn(11);
        Article published = article(1L, 1);
        published.setViewCount(10);
        when(articleMapper.selectById(1L)).thenReturn(published);
        ArticleService s = service();

        Article out = s.getPublicById(1L, true);

        assertEquals(11, out.getViewCount(), "基准 10 + 本次增量 1");
        verify(articleMapper).incrementPublicViews(1L);
    }

    @Test
    void incrementViewCount_returnsLatestCount() {
        when(articleMapper.incrementPublicViews(2L)).thenReturn(1);
        when(articleMapper.publishedViewCount(2L)).thenReturn(1);
        ArticleService s = service();

        assertEquals(1, s.incrementViewCount(2L), "阅读数为空时应从 0 开始算");
        verify(articleMapper).incrementPublicViews(2L);
    }

    @Test
    void incrementViewCount_draft_throws404() {
        ArticleService s = service();
        BusinessException ex = assertThrows(BusinessException.class, () -> s.incrementViewCount(3L));
        assertEquals(404, ex.getCode());
        verify(articleMapper, never()).publishedViewCount(any());
    }

    @Test
    void getAdminById_returnsDraft() {
        Article draft = article(1L, 0);
        when(articleMapper.selectById(1L)).thenReturn(draft);
        ArticleService s = service();
        assertEquals(draft, s.getAdminById(1L));
    }

    @SuppressWarnings("unchecked")
    @Test
    void page_selectsOnlyListColumns_excludesArticleBody() {
        ArticleService s = service();
        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        when(articleMapper.selectPage(any(), captor.capture())).thenReturn(new Page<>());

        s.page(1, 10, null, null, null, null, "time");

        String select = captor.getValue().getSqlSelect();
        assertNotNull(select, "列表查询应显式指定返回列");
        assertTrue(select.contains("title"));
        assertTrue(select.contains("word_count"));
        assertFalse(select.contains("content_md"), "列表不应读取正文 Markdown");
        assertFalse(select.contains("content_html"), "列表不应读取正文 HTML");
    }

    @SuppressWarnings("unchecked")
    @Test
    void adminPage_selectsOnlyListColumns_excludesBodyAndPassword() {        ArticleService s = service();
        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        when(articleMapper.selectPage(any(), captor.capture())).thenReturn(new Page<>());

        s.adminPage(1, 10, null, null, null);

        String select = captor.getValue().getSqlSelect();
        assertNotNull(select, "后台列表查询应显式指定返回列");
        assertFalse(select.contains("content_md"));
        assertFalse(select.contains("content_html"));
        assertFalse(select.contains("password"), "后台列表不应下发密码字段");
    }

    // ---------------- 关键词搜索范围 ----------------

    @SuppressWarnings("unchecked")
    @Test
    void page_keyword_matchesTitleSummaryTagAndCategory() {
        ArticleService s = service();
        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        when(articleMapper.selectPage(any(), captor.capture())).thenReturn(new Page<>());

        s.page(1, 10, null, null, "Java", null, "time");

        String sql = captor.getValue().getSqlSegment();
        assertTrue(sql.contains("title"), "标题仍应参与匹配");
        assertTrue(sql.contains("summary"), "摘要也应参与匹配（正文太长，不进 LIKE）");
        assertTrue(sql.contains("category_id"), "分类名命中应并入查询");
        assertTrue(sql.contains("JOIN tag") && sql.contains("t.name LIKE"), "标签查询应在数据库中完成，避免截断");
    }

    @SuppressWarnings("unchecked")
    @Test
    void page_keyword_withoutFulltextIndex_keepsLikeOnly() {
        ArticleService s = service(); // 没调 detectFulltextIndex → fulltextReady=false
        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        when(articleMapper.selectPage(any(), captor.capture())).thenReturn(new Page<>());

        s.page(1, 10, null, null, "Java", null, "time");

        String sql = captor.getValue().getSqlSegment();
        assertFalse(sql.contains("MATCH("), "索引未就绪时不能拼 MATCH，否则 Can't find FULLTEXT index 直接 500");
    }

    @SuppressWarnings("unchecked")
    @Test
    void page_keyword_withFulltextIndex_addsBodyMatch() {
        ArticleService s = service();
        when(articleMapper.countFulltextIndex()).thenReturn(1);
        s.detectFulltextIndex();
        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        when(articleMapper.selectPage(any(), captor.capture())).thenReturn(new Page<>());

        s.page(1, 10, null, null, "容器 部署", null, "time");

        AbstractWrapper<?, ?, ?> aw = (AbstractWrapper<?, ?, ?>) captor.getValue();
        String sql = aw.getSqlSegment();
        assertTrue(sql.contains("MATCH(title, summary, content_md) AGAINST"), "正文应通过 ngram 全文索引参与匹配");
        assertTrue(aw.getParamNameValuePairs().values().stream()
                        .anyMatch(v -> "+\"容器\" +\"部署\"".equals(String.valueOf(v))),
                "关键词应转成布尔短语查询，词间 AND");
    }

    @Test
    void toBooleanQuery_stripsBooleanOperators() {
        assertEquals("+\"容器\" +\"部署\"", ArticleService.toBooleanQuery("容器  部署"));
        assertEquals("+\"docker\"", ArticleService.toBooleanQuery("-docker* (\""));
        assertNull(ArticleService.toBooleanQuery("+++ ( ) *"), "全是操作符时返回 null，不拼 MATCH");
    }

    @Test
    void page_keyword_withFulltextIndex_attachesBodySnippetsForMatchedRecords() {
        ArticleService s = service();
        when(articleMapper.countFulltextIndex()).thenReturn(1);
        s.detectFulltextIndex();

        Article hit = new Article();
        hit.setId(5L);
        hit.setTitle("Docker 实验");
        hit.setSummary("摘要里没有关键词");
        Article miss = new Article();
        miss.setId(6L);
        miss.setTitle("操作系统引论");
        Page<Article> page = new Page<>();
        page.setRecords(new ArrayList<>(List.of(hit, miss)));
        when(articleMapper.selectPage(any(), any())).thenReturn(page);

        Article row = new Article();
        row.setId(5L);
        row.setSnippet("见 [文档](https://x) 里的 ## 容器\n部署 `docker run` 说明");
        when(articleMapper.selectContentSnippets(anyList(), eq("容器"))).thenReturn(List.of(row));

        Page<Article> out = s.page(1, 10, null, null, "容器 部署", null, "time");

        assertEquals("…见 文档 里的 容器 部署 docker run 说明…", out.getRecords().get(0).getSnippet());
        assertNull(out.getRecords().get(1).getSnippet(), "正文没命中的记录不回填，前端回落摘要");
        verify(articleMapper).selectContentSnippets(anyList(), eq("容器"));
    }

    @Test
    void page_keyword_withoutFulltext_neverQueriesSnippets() {
        ArticleService s = service();
        when(articleMapper.selectPage(any(), any())).thenReturn(new Page<>());
        s.page(1, 10, null, null, "容器", null, "time");
        verify(articleMapper, never()).selectContentSnippets(anyList(), anyString());
    }

    @Test
    void page_keyword_singleChar_skipsContentSnippets() {
        ArticleService s = service();
        when(articleMapper.countFulltextIndex()).thenReturn(1);
        s.detectFulltextIndex();
        Article a = new Article();
        a.setId(1L);
        Page<Article> page = new Page<>();
        page.setRecords(new ArrayList<>(List.of(a)));
        when(articleMapper.selectPage(any(), any())).thenReturn(page);

        s.page(1, 10, null, null, "容", null, "time");

        verify(articleMapper, never()).selectContentSnippets(anyList(), anyString());
    }

    @Test
    void cleanSnippet_stripsMarkdownToReadableText() {
        assertEquals("…见 文档 里的 容器 部署 说明…",
                ArticleService.cleanSnippet("见 [文档](https://x) 里的 ![图](a.png)## 容器\n部署 `说明`"));
        assertEquals("", ArticleService.cleanSnippet(null));
        String longText = ArticleService.cleanSnippet("x".repeat(120));
        assertTrue(longText.endsWith("…"));
        assertEquals(99, longText.length(), "96 字 + 省略号 + 头尾包装");
    }

    @SuppressWarnings("unchecked")
    @Test
    void page_keyword_keepsStatusAndDeletedOutsideOrGroup() {
        ArticleService s = service();
        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        when(articleMapper.selectPage(any(), captor.capture())).thenReturn(new Page<>());

        s.page(1, 10, null, null, "Spring", null, "time");

        // 标签 / 分类都没命中时，关键词只剩标题 + 摘要
        String sql = captor.getValue().getSqlSegment();
        assertTrue(sql.contains("EXISTS"), "分类和标签用参数化子查询参与匹配");
        assertTrue(sql.contains("summary"));

        // 关键结构：status / is_deleted 必须在关键词分组之前。
        // 若把 OR 平铺在外层，SQL 会变成 status=1 AND is_deleted=0 AND title LIKE ? OR ...，
        // 草稿与已删除文章会直接漏进前台搜索结果。
        int groupStart = sql.indexOf("AND (");
        assertTrue(groupStart > 0, "关键词条件必须用 AND (...) 包成一组");
        assertTrue(sql.indexOf("status") < groupStart, "status 必须留在关键词分组之外");
        assertTrue(sql.indexOf("is_deleted") < groupStart, "is_deleted 必须留在关键词分组之外");
    }

    // ---------------- 空草稿 & 发布校验 ----------------

    @Test
    void create_draftWithoutContent_isAllowed() {
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("只写了一半的草稿");
        dto.setStatus(0);
        ArticleService s = service();
        assertDoesNotThrow(() -> s.create(dto, 1L), "草稿必须允许只有标题");
    }

    @Test
    void create_publishWithoutContent_isRejected() {
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("空文章");
        dto.setStatus(1);
        dto.setContentMd("   ");
        ArticleService s = service();
        BusinessException ex = assertThrows(BusinessException.class, () -> s.create(dto, 1L));
        assertEquals(400, ex.getCode());
        assertTrue(ex.getMessage().contains("正文"));
    }

    // ---------------- slug 冲突 ----------------

    @Test
    void create_duplicateSlug_returns400InsteadOf500() {
        when(articleMapper.countBySlugIncludingDeleted("taken-url", null)).thenReturn(1L);
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("标题");
        dto.setSlug("taken-url");
        dto.setStatus(0);
        ArticleService s = service();
        BusinessException ex = assertThrows(BusinessException.class, () -> s.create(dto, 1L));
        assertEquals(400, ex.getCode(), "slug 冲突应当是 400 而不是兜底的 500");
        assertTrue(ex.getMessage().contains("已被占用"));
    }

    @Test
    void slugAvailable_blankOrTaken_returnsFalse() {
        ArticleService s = service();
        assertFalse(s.slugAvailable("  ", null));
        assertFalse(s.slugAvailable(null, null));
        when(articleMapper.countBySlugIncludingDeleted("free-url", null)).thenReturn(0L);
        assertTrue(s.slugAvailable("free-url", null));
    }

    // ---------------- slug 稳定性 ----------------

    @Test
    void update_publishedArticleChangingTitle_keepsSlug() {
        Article existing = new Article();
        existing.setId(5L);
        existing.setStatus(1);
        existing.setTitle("旧标题");
        existing.setSlug("old-slug");
        existing.setContentMd("正文");
        when(articleMapper.lockForEdit(5L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("新标题");
        dto.setSlug("");
        dto.setStatus(1);
        dto.setContentMd("正文");

        ArticleService s = service();
        s.update(5L, dto, 9L, false);

        Article updated = capturedUpdate();
        assertEquals("old-slug", updated.getSlug(), "已发布文章的 URL 不能因改标题而变，否则外链全 404");
    }

    @Test
    void update_draftChangingTitle_regeneratesSlug() {
        Article existing = new Article();
        existing.setId(6L);
        existing.setStatus(0);
        existing.setTitle("旧标题");
        existing.setSlug("old-slug");
        existing.setContentMd("正文");
        when(articleMapper.lockForEdit(6L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("新标题");
        dto.setSlug("");
        dto.setStatus(0);
        dto.setContentMd("正文");

        ArticleService s = service();
        s.update(6L, dto, 9L, false);

        assertNotEquals("old-slug", capturedUpdate().getSlug(), "草稿改标题应跟随生成新 slug");
    }

    private Article capturedUpdate() {
        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).saveEditedFields(captor.capture());
        return captor.getValue();
    }

    // ---------------- 版本快照 ----------------

    @Test
    void update_contentUnchanged_doesNotWriteRevision() {
        Article existing = new Article();
        existing.setId(7L);
        existing.setStatus(0);
        existing.setTitle("标题");
        existing.setSlug("s");
        existing.setContentMd("内容没变");
        when(articleMapper.lockForEdit(7L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("标题");
        dto.setSlug("s");
        dto.setStatus(0);
        dto.setContentMd("内容没变");

        ArticleService s = service();
        s.update(7L, dto, 1L, false);

        verify(articleRevisionMapper, org.mockito.Mockito.never()).insert(any(ArticleRevision.class));
    }

    @Test
    void update_autosave_withinThrottleWindow_doesNotWriteRevision() {
        Article existing = new Article();
        existing.setId(8L);
        existing.setStatus(0);
        existing.setTitle("标题");
        existing.setSlug("s");
        existing.setContentMd("旧内容");
        when(articleMapper.lockForEdit(8L)).thenReturn(existing);
        // 刚刚才存过快照 → 自动保存应当被节流住
        when(articleRevisionMapper.selectLatestTime(8L)).thenReturn(LocalDateTime.now().minusMinutes(1));

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("标题");
        dto.setSlug("s");
        dto.setStatus(0);
        dto.setContentMd("新内容");

        ArticleService s = service();
        s.update(8L, dto, 1L, true);

        verify(articleRevisionMapper, org.mockito.Mockito.never()).insert(any(ArticleRevision.class));
    }

    @Test
    void update_manualSave_writesRevisionSnapshot() {
        Article existing = new Article();
        existing.setId(9L);
        existing.setStatus(0);
        existing.setTitle("标题");
        existing.setSlug("s");
        existing.setContentMd("旧内容");
        when(articleMapper.lockForEdit(9L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("标题");
        dto.setSlug("s");
        dto.setStatus(0);
        dto.setContentMd("新内容");

        ArticleService s = service();
        s.update(9L, dto, 1L, false);

        ArgumentCaptor<ArticleRevision> captor = ArgumentCaptor.forClass(ArticleRevision.class);
        verify(articleRevisionMapper).insert(captor.capture());
        ArticleRevision snapshot = captor.getValue();
        assertEquals("旧内容", snapshot.getContentMd(), "快照存的应是「被覆盖掉的那一版」");
        assertEquals(9L, snapshot.getArticleId());
        assertEquals(1L, snapshot.getEditorId());
    }

    // ---------------- 回收站 ----------------

    @Test
    void trashPage_paginatesAndCounts() {
        when(articleMapper.countTrash(null)).thenReturn(12L);
        when(articleMapper.selectTrashPage(null, 0, 10)).thenReturn(List.of(article(1L, 0)));

        ArticleService s = service();
        Map<String, Object> result = s.trashPage(1, 10, null);

        assertEquals(12L, result.get("total"));
        assertEquals(2L, result.get("pages"));
        assertEquals(1, result.get("current"));
    }

    @Test
    void restoreFromTrash_notInTrash_throws404() {
        when(articleMapper.restoreById(3L)).thenReturn(0);
        ArticleService s = service();
        BusinessException ex = assertThrows(BusinessException.class, () -> s.restoreFromTrash(3L));
        assertEquals(404, ex.getCode());
    }

    // ---------------- 定时发布 ----------------

    @Test
    void promoteScheduledArticles_nothingDue_returnsZero() {
        when(articleMapper.selectList(any())).thenReturn(List.of());
        ArticleService s = service();
        assertEquals(0, s.promoteScheduledArticles());
    }

    @Test
    void create_scheduledInFuture_keepsDraftStatus() {
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("明天早上发");
        dto.setStatus(0);
        dto.setContentMd("正文");
        dto.setPublishAt(LocalDateTime.now().plusDays(1));

        ArticleService s = service();
        s.create(dto, 1L);

        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).insert(captor.capture());
        assertEquals(0, captor.getValue().getStatus(), "未来的定时时间应保持草稿状态");
        assertNotNull(captor.getValue().getPublishAt());
    }

    /**
     * ⚠️ 这条以前叫 create_scheduledInPast_publishesImmediately，断言
     * 「过去时间 + status=0 ⇒ 立即发布」—— 那正是 2026-11-23 修的 P0 事故本身：
     * 编辑器默认把发布时间预填成「此刻」，提交时那一刻必然已过，
     * 于是「保存草稿」会把没写完的文章直接公开给访客。
     * <p>
     * 现在的语义：过去时间 + status=0 ⇒ 纯草稿，并且清空 publishAt。
     * 清空不是顺手做的 —— ScheduledPublishJob 只扫 publish_at 非空的记录，
     * 不清空的话它会在 60 秒内把这篇草稿又翻成已发布，等于补了前门漏后门。
     * <p>
     * 「补发一篇旧文」的合法场景不受影响：那时 status=1，见
     * {@link #create_publishWithPastTime_keepsChosenTime()}。
     */
    @Test
    void create_draftWithPastTime_staysDraft() {
        LocalDateTime chosen = LocalDateTime.now().minusHours(1);
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("时间已过");
        dto.setStatus(0);
        dto.setContentMd("正文");
        dto.setPublishAt(chosen);

        ArticleService s = service();
        s.create(dto, 1L);

        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).insert(captor.capture());
        assertEquals(0, captor.getValue().getStatus(),
                "过去时间 + 草稿状态必须仍然是草稿，不能自动发布");
        assertNull(captor.getValue().getPublishAt(),
                "草稿要清空 publishAt，否则 ScheduledPublishJob 一分钟后会把它翻成已发布");
    }

    @Test
    void create_publishWithPastTime_keepsChosenTime() {
        LocalDateTime chosen = LocalDateTime.now().minusDays(3);
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("补发旧文");
        dto.setStatus(1);
        dto.setContentMd("正文");
        dto.setPublishAt(chosen);

        ArticleService s = service();
        s.create(dto, 1L);

        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).insert(captor.capture());
        assertEquals(1, captor.getValue().getStatus(), "status=1 就是立即发布");
        assertEquals(chosen, captor.getValue().getPublishAt(),
                "补发旧文必须保留用户选的过去时间，别被草稿规则误伤");
    }

    @Test
    void create_publishedWithoutTime_usesNow() {
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("直接发布");
        dto.setStatus(1);
        dto.setContentMd("正文");
        // 没传 publishAt：发布时间必填，但前端已默认预填；后端也要兜底成当前时间，
        // 不能留 NULL，否则热力图上这篇会退回 create_time、和卡片显示的日期不一致。
        LocalDateTime before = LocalDateTime.now().minusSeconds(2);
        ArticleService s = service();
        s.create(dto, 1L);

        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).insert(captor.capture());
        LocalDateTime at = captor.getValue().getPublishAt();
        assertNotNull(at, "立即发布必须落一个发布时间");
        assertTrue(!at.isBefore(before) && !at.isAfter(LocalDateTime.now().plusSeconds(2)),
                "未指定时间时应取当前时间，实际 " + at);
    }

    // ---------------- 系列过滤 / 归属（2026-12-20） ----------------

    @SuppressWarnings("unchecked")
    @Test
    void page_seriesExcluded_filtersNullAndBlankSeries() {
        service().page(1, 10, null, null, null, null, "time", null, null, 0);

        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        verify(articleMapper).selectPage(any(), captor.capture());
        String sql = captor.getValue().getSqlSegment();
        assertTrue(sql.contains("series IS NULL"), "series=0 要包含没有系列的文章，实际：" + sql);
        assertTrue(sql.contains("series ="), "series=0 还要排除空串系列，实际：" + sql);
    }

    @SuppressWarnings("unchecked")
    @Test
    void page_seriesOnly_filtersNonNullSeries() {
        service().page(1, 10, null, null, null, null, "time", null, null, 1);

        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        verify(articleMapper).selectPage(any(), captor.capture());
        String sql = captor.getValue().getSqlSegment();
        assertTrue(sql.contains("series IS NOT NULL"), "series=1 只取系列文章，实际：" + sql);
        assertTrue(sql.contains("series <>" ), "series=1 还要排除空串，实际：" + sql);
    }

    @Test
    void page_withoutSeriesFilter_hasNoSeriesCondition() {
        service().page(1, 10, null, null, null, null, "time");

        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        verify(articleMapper).selectPage(any(), captor.capture());
        assertFalse(captor.getValue().getSqlSegment().contains("series"),
                "不传 series 时不应加系列条件（分类/标签/搜索页仍单独显示系列文章）");
    }

    @Test
    void create_blankSeries_normalizedToNullAndNotRegistered() {
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("系列名为空白");
        dto.setStatus(0);
        dto.setSeries("   ");
        service().create(dto, 1L);

        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).insert(captor.capture());
        assertNull(captor.getValue().getSeries(), "空串系列统一存 NULL，避免出现第二种「没有系列」的表示");
        verify(seriesService, never()).ensureExists(anyString());
    }

    @Test
    void create_withSeries_registersSeriesRow() {
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("带系列的文章");
        dto.setStatus(0);
        dto.setSeries(" 英语学习 ");
        service().create(dto, 1L);

        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).insert(captor.capture());
        assertEquals("英语学习", captor.getValue().getSeries(), "系列名要去首尾空白");
        verify(seriesService).ensureExists("英语学习");
    }

    @Test
    void update_seriesChanged_resetsManualOrderAndRegistersNewSeries() {
        Article existing = new Article();
        existing.setId(11L);
        existing.setStatus(1);
        existing.setTitle("原标题");
        existing.setSlug("series-post");
        existing.setContentMd("正文");
        existing.setSeries("旧系列");
        existing.setSeriesOrder(3);
        when(articleMapper.lockForEdit(11L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("原标题");
        dto.setSlug("series-post");
        dto.setStatus(1);
        dto.setContentMd("正文");
        dto.setSeries("新系列");
        service().update(11L, dto, 1L, false);

        Article updated = capturedUpdate();
        assertEquals("新系列", updated.getSeries());
        assertNull(updated.getSeriesOrder(), "换系列后旧的系列内手动顺序必须清空");
        verify(seriesService).ensureExists("新系列");
    }

    @Test
    void update_seriesNotSent_keepsExistingSeriesAndOrder() {
        Article existing = new Article();
        existing.setId(12L);
        existing.setStatus(1);
        existing.setTitle("原标题");
        existing.setSlug("keep-series");
        existing.setContentMd("正文");
        existing.setSeries("旧系列");
        existing.setSeriesOrder(2);
        when(articleMapper.lockForEdit(12L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("原标题");
        dto.setSlug("keep-series");
        dto.setStatus(1);
        dto.setContentMd("正文");
        // dto.series = null → 不传即不改
        service().update(12L, dto, 1L, false);

        Article updated = capturedUpdate();
        assertEquals("旧系列", updated.getSeries());
        assertEquals(2, updated.getSeriesOrder(), "未改系列时不能把手动顺序抹掉");
        verify(seriesService, never()).ensureExists(anyString());
    }

    // ---------------- 导入 / 导出 ----------------

    @Test
    void exportMarkdown_writesFrontMatterAndTags() {
        Article a = new Article();
        a.setId(1L);
        a.setTitle("导出测试");
        a.setSlug("export-test");
        a.setStatus(1);
        a.setContentMd("# 正文标题");
        a.setCreateTime(LocalDateTime.of(2026, 9, 11, 10, 30));
        when(articleMapper.selectById(1L)).thenReturn(a);

        ArticleTag at = new ArticleTag();
        at.setArticleId(1L);
        at.setTagId(7L);
        when(articleTagMapper.selectList(any())).thenReturn(List.of(at));
        Tag tag = new Tag();
        tag.setId(7L);
        tag.setName("Java");
        when(tagMapper.selectBatchIds(any())).thenReturn(List.of(tag));

        String md = service().exportMarkdown(1L);

        assertTrue(md.startsWith("---\n"), "导出应带 front matter");
        assertTrue(md.contains("title: 导出测试"));
        assertTrue(md.contains("tags: Java"));
        assertTrue(md.contains("status: published"));
        assertTrue(md.endsWith("# 正文标题"), "front matter 之后应当就是正文");
    }

    @Test
    void importMd_parsesFrontMatter() throws Exception {
        String content = "---\n"
                + "title: 带元信息的文章\n"
                + "slug: imported-post\n"
                + "series: 迁移记录\n"
                + "tags: Java, Spring\n"
                + "---\n\n"
                + "正文第一行";
        MockMultipartFile file = new MockMultipartFile(
                "file", "whatever.md", "text/markdown", content.getBytes(StandardCharsets.UTF_8));

        Article saved = service().importMd(file, 1L);

        assertEquals("带元信息的文章", saved.getTitle(), "标题应取自 front matter 而不是文件名");
        assertEquals("imported-post", saved.getSlug());
        assertEquals("迁移记录", saved.getSeries());
        assertEquals("正文第一行", saved.getContentMd(), "front matter 不应混进正文");
    }

    @Test
    void importMd_withoutFrontMatter_fallsBackToFilename() throws Exception {
        String content = "# 普通 Markdown\n\n没有任何 front matter";
        MockMultipartFile file = new MockMultipartFile(
                "file", "我的旧文章.md", "text/markdown", content.getBytes(StandardCharsets.UTF_8));

        Article saved = service().importMd(file, 1L);

        assertEquals("我的旧文章", saved.getTitle());
        assertTrue(saved.getContentMd().startsWith("# 普通 Markdown"), "无 front matter 时全文都是正文");
    }

    // ---------------- 精品（is_featured） ----------------

    /** 以指定角色“登录”，用于验证精品字段的授权闸门 */
    private void loginAs(String authority) {
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken(
                        1L, null, List.of(new SimpleGrantedAuthority(authority))));
    }

    @AfterEach
    void clearAuth() {
        SecurityContextHolder.clearContext();
    }

    @Test
    @SuppressWarnings("unchecked")
    void page_withFeaturedFilter_addsColumnCondition() {
        service().page(1, 6, null, null, null, null, "time", 1);

        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        verify(articleMapper).selectPage(any(), captor.capture());
        String sql = captor.getValue().getSqlSegment();
        assertTrue(sql.contains("is_featured"),
                "传 featured 时必须往 WHERE 里加 is_featured 条件，实际片段：" + sql);
    }

    @Test
    @SuppressWarnings("unchecked")
    void page_withoutFeaturedFilter_hasNoColumnCondition() {
        service().page(1, 6, null, null, null, null, "time");

        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        verify(articleMapper).selectPage(any(), captor.capture());
        String sql = captor.getValue().getSqlSegment();
        assertFalse(sql.contains("is_featured"),
                "不传 featured 时不能凭空过滤，否则归档/分类页会丢文章，实际片段：" + sql);
    }

    @Test
    void setFeatured_byAdmin_isRejected() {
        loginAs("ROLE_admin");
        BusinessException e = assertThrows(BusinessException.class, () -> service().setFeatured(7L, 1));
        assertEquals(403, e.getCode(), "普通管理员（即使伪造请求）不能设置精品");
    }

    /**
     * 首页中间那栏靠 top=1 取数、右侧「全部文章」靠 top=0 排除置顶。
     * 断言里刻意找 `is_top =`（带等号）而不是 `is_top` ——
     * ORDER BY 里本来就有 `is_top DESC`，只匹配列名会永远通过。
     */
    @Test
    @SuppressWarnings("unchecked")
    void page_withTopFilter_addsIsTopCondition() {
        service().page(1, 50, null, null, null, null, "time", null, 1);

        ArgumentCaptor<Wrapper<Article>> captor = ArgumentCaptor.forClass(Wrapper.class);
        verify(articleMapper).selectPage(any(), captor.capture());
        String sql = captor.getValue().getSqlSegment();
        assertTrue(sql.contains("is_top ="),
                "传 top 时必须往 WHERE 里加 is_top 条件，实际片段：" + sql);
    }

    @Test
    void setFeatured_bySuper_updatesOnlyFeaturedFlag() {
        loginAs("ROLE_super");
        Article row = article(7L, 1);
        row.setIsDeleted(0);
        row.setContentMd("正文不该被这次操作碰到");
        when(articleMapper.selectById(7L)).thenReturn(row);

        Article updated = service().setFeatured(7L, 1);

        assertEquals(1, updated.getIsFeatured());
        ArgumentCaptor<Article> captor = ArgumentCaptor.forClass(Article.class);
        verify(articleMapper).updateById(captor.capture());
        assertEquals(1, captor.getValue().getIsFeatured());
        assertNull(captor.getValue().getContentMd(),
                "只应更新精品标记；把正文一起写回去会覆盖别人正在编辑的内容");
    }

    @Test
    void create_byAdmin_cannotSetFeatured() {
        loginAs("ROLE_admin");
        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("普通管理员想自己设精品");
        dto.setStatus(1);
        dto.setContentMd("有正文");
        dto.setIsFeatured(1);

        Article saved = service().create(dto, 2L);

        assertEquals(0, saved.getIsFeatured(),
                "非超管传上来的 isFeatured=1 必须被丢弃，落库恒为 0");
    }

    // ---------------- 作者投稿路径（author） ----------------
    //
    // 这一组守的是「审核制」的三条底线：
    //   1) 作者提交的文章必须落在待审状态，且没有 publishAt（否则定时任务会自动发布）
    //   2) 只能碰自己的文章
    //   3) 已发布的文章被编辑时，状态与发布日期都不能变

    @Test
    void createForAuthor_submit_forcesPendingAndNoPublishAt() {
        AuthorArticleDTO dto = new AuthorArticleDTO();
        dto.setTitle("投稿");
        dto.setContentMd("正文");

        Article saved = service().createForAuthor(dto, 9L, true);

        assertEquals(ArticleService.STATUS_PENDING, saved.getStatus());
        assertEquals(9L, saved.getUserId(), "归属必须是当前登录用户，不能由前端决定");
        assertNull(saved.getPublishAt(),
                "publish_at 必须为 null：定时发布任务只看 status=0 + publish_at 到期，"
                        + "给了时间就等于给了一条绕过审核的路");
        assertEquals(0, saved.getIsTop());
        assertEquals(0, saved.getIsFeatured());
    }

    @Test
    void createForAuthor_submitWithoutContent_isRejected() {
        AuthorArticleDTO dto = new AuthorArticleDTO();
        dto.setTitle("空投稿");
        dto.setContentMd("   ");

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service().createForAuthor(dto, 9L, true));
        assertEquals(400, ex.getCode());
    }

    @Test
    void updateForAuthor_notOwner_isRejected() {
        Article existing = new Article();
        existing.setId(5L);
        existing.setUserId(1L);
        existing.setStatus(ArticleService.STATUS_DRAFT);
        when(articleMapper.lockForEdit(5L)).thenReturn(existing);

        AuthorArticleDTO dto = new AuthorArticleDTO();
        dto.setTitle("改别人的文章");

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service().updateForAuthor(5L, dto, 9L, false));
        assertEquals(403, ex.getCode(), "不是自己的文章必须 403，否则投稿系统等于开放编辑");
    }

    @Test
    void updateForAuthor_published_keepsStatusAndPublishAt() {
        LocalDateTime publishedAt = LocalDateTime.of(2026, 1, 2, 3, 4);
        Article existing = new Article();
        existing.setId(5L);
        existing.setUserId(9L);
        existing.setStatus(ArticleService.STATUS_PUBLISHED);
        existing.setPublishAt(publishedAt);
        existing.setSlug("keep-me");
        existing.setTitle("老标题");
        when(articleMapper.lockForEdit(5L)).thenReturn(existing);
        // 正文变了会先留一版快照，这里让"查已有版本"返回空列表
        when(articleRevisionMapper.selectMetaList(any(), anyInt())).thenReturn(List.of());

        AuthorArticleDTO dto = new AuthorArticleDTO();
        dto.setTitle("新标题");
        dto.setContentMd("新正文");

        Article updated = service().updateForAuthor(5L, dto, 9L, false);

        assertEquals(ArticleService.STATUS_PUBLISHED, updated.getStatus(),
                "已发布的文章改完仍然已发布（审核只管第一次上屏）");
        assertEquals(publishedAt, updated.getPublishAt(),
                "编辑不能刷新发布时间，否则卡片日期和热力图会漂");
        assertEquals("keep-me", updated.getSlug(), "已发布文章的 URL 不能悄悄变");
    }

    @Test
    void updateForAuthor_draftSubmit_becomesPending() {
        Article existing = new Article();
        existing.setId(5L);
        existing.setUserId(9L);
        existing.setStatus(ArticleService.STATUS_REJECTED);
        existing.setSlug("mine");
        existing.setTitle("标题");
        existing.setRejectReason("图挂了");
        when(articleMapper.lockForEdit(5L)).thenReturn(existing);
        when(articleRevisionMapper.selectMetaList(any(), anyInt())).thenReturn(List.of());

        AuthorArticleDTO dto = new AuthorArticleDTO();
        dto.setTitle("标题");
        dto.setContentMd("正文");

        Article updated = service().updateForAuthor(5L, dto, 9L, true);

        assertEquals(ArticleService.STATUS_PENDING, updated.getStatus(),
                "驳回后重新提交必须回到待审");
        assertEquals("", updated.getRejectReason(), "重新提交后旧理由要清掉");
    }

    @Test
    void deleteForAuthor_published_isRejected() {
        Article existing = new Article();
        existing.setId(5L);
        existing.setUserId(9L);
        existing.setStatus(ArticleService.STATUS_PUBLISHED);
        when(articleMapper.lockForEdit(5L)).thenReturn(existing);

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service().deleteForAuthor(5L, 9L));
        assertEquals(400, ex.getCode(), "已发布的文章作者不能自己删，只能找超管");
    }

    @Test
    void approve_onNonPending_isRejected() {
        Article existing = new Article();
        existing.setId(5L);
        existing.setStatus(ArticleService.STATUS_DRAFT);
        when(articleMapper.selectById(5L)).thenReturn(existing);

        BusinessException ex = assertThrows(BusinessException.class, () -> service().approve(5L));
        assertEquals(400, ex.getCode());
    }

    @Test
    void reject_withoutReason_isRejected() {
        Article existing = new Article();
        existing.setId(5L);
        existing.setStatus(ArticleService.STATUS_PENDING);
        when(articleMapper.selectById(5L)).thenReturn(existing);

        BusinessException ex = assertThrows(BusinessException.class,
                () -> service().reject(5L, "   "));
        assertEquals(400, ex.getCode(), "驳回必须写理由，否则作者只会反复重交同一篇");
    }

    // ---------------- 撤下 / 取消定时：publishAt 必须真的写进库 ----------------

    /**
     * 撤下文章时实体里的 publishAt 会被置 null，但 MyBatis-Plus 默认更新策略是
     * NOT_NULL —— 为 null 的字段根本不进 SET 子句。所以「发布 → 撤下」如果只靠
     * updateById，库里 publish_at 还留着旧时间，而 ScheduledPublishJob 的扫描条件
     * 正是「status=0 且 publish_at <= now()」，下一分钟就会把它重新公开。
     * 必须另有一条显式 SQL 置空（这正是本测试要锁住的东西）。
     */
    @Test
    @SuppressWarnings("unchecked")
    void update_publishToDraft_clearsPublishAtExplicitly() {
        Article existing = new Article();
        existing.setId(7L);
        existing.setStatus(ArticleService.STATUS_PUBLISHED);
        existing.setTitle("已发布");
        existing.setSlug("live-post");
        existing.setContentMd("正文");
        existing.setPublishAt(LocalDateTime.now().minusDays(1));
        when(articleMapper.lockForEdit(7L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("已发布");
        dto.setSlug("live-post");
        dto.setStatus(ArticleService.STATUS_DRAFT);
        dto.setContentMd("正文");
        dto.setPublishAt(LocalDateTime.now().minusDays(1));

        service().update(7L, dto, 9L, false);

        assertNull(capturedUpdate().getPublishAt(), "撤下后实体里的 publishAt 必须为空");
        verify(articleMapper, never()).update(isNull(), any(Wrapper.class));
    }

    // ---------------- 审核状态不能被通用编辑器破坏 ----------------

    @Test
    void update_pendingArticle_keepsPendingStatus() {
        Article existing = new Article();
        existing.setId(8L);
        existing.setStatus(ArticleService.STATUS_PENDING);
        existing.setTitle("投稿");
        existing.setSlug("submission");
        existing.setContentMd("正文");
        when(articleMapper.lockForEdit(8L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("投稿");
        dto.setSlug("submission");
        dto.setStatus(ArticleService.STATUS_PENDING);   // 编辑器把原状态带回来（自动保存也走这条）
        dto.setContentMd("正文");

        loginAs("ROLE_admin");
        service().update(8L, dto, 9L, true);

        Article updated = capturedUpdate();
        assertEquals(ArticleService.STATUS_PENDING, updated.getStatus(),
                "编辑待审稿不能把它打成草稿 —— 否则稿子从审核队列里凭空消失");
        assertNull(updated.getPublishAt(), "审核态的稿件不允许带定时时间，否则到点就自动上线");
    }

    @Test
    void update_pendingToPublished_byPlainAdmin_isRejected() {
        Article existing = new Article();
        existing.setId(10L);
        existing.setStatus(ArticleService.STATUS_PENDING);
        existing.setTitle("投稿");
        existing.setSlug("submission");
        existing.setContentMd("正文");
        when(articleMapper.lockForEdit(10L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("投稿");
        dto.setSlug("submission");
        dto.setStatus(ArticleService.STATUS_PUBLISHED);  // 在通用编辑器点「发布」
        dto.setContentMd("正文");

        loginAs("ROLE_admin");
        BusinessException ex = assertThrows(BusinessException.class,
                () -> service().update(10L, dto, 9L, false));
        assertEquals(403, ex.getCode(),
                "待审稿的上线只能走 approve（hasRole('super')），普通管理员用 PUT 不能绕过");
        verify(articleMapper, never()).saveEditedFields(any(Article.class));
    }

    @Test
    void update_pendingToPublished_bySuper_isAllowed() {
        Article existing = new Article();
        existing.setId(12L);
        existing.setStatus(ArticleService.STATUS_PENDING);
        existing.setTitle("投稿");
        existing.setSlug("submission");
        existing.setContentMd("正文");
        when(articleMapper.lockForEdit(12L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("投稿");
        dto.setSlug("submission");
        dto.setStatus(ArticleService.STATUS_PUBLISHED);
        dto.setContentMd("正文");

        loginAs("ROLE_super");
        service().update(12L, dto, 9L, false);

        assertEquals(ArticleService.STATUS_PUBLISHED, capturedUpdate().getStatus(),
                "超管在通用编辑器点发布应当生效（等价于 approve）");
    }

    // ---------------- 下架时清理知识库向量 ----------------

    @Test
    void update_publishedToDraft_evictsKnowledgeBaseVector() {
        Article existing = new Article();
        existing.setId(15L);
        existing.setStatus(ArticleService.STATUS_PUBLISHED);
        existing.setTitle("已发布");
        existing.setSlug("live-post-2");
        existing.setContentMd("正文");
        existing.setPublishAt(LocalDateTime.now().minusDays(1));
        when(articleMapper.lockForEdit(15L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("已发布");
        dto.setSlug("live-post-2");
        dto.setStatus(ArticleService.STATUS_DRAFT);   // 撤下
        dto.setContentMd("正文");

        service().update(15L, dto, 9L, false);

        verify(ragIndexClient).evictArticle(15L);
    }

    @Test
    void update_draftAutosave_doesNotTouchKnowledgeBase() {
        // 草稿本来就不该在知识库里，每 5 秒一次的自动保存更不该去打 RAG
        Article existing = new Article();
        existing.setId(16L);
        existing.setStatus(ArticleService.STATUS_DRAFT);
        existing.setTitle("草稿");
        existing.setSlug("draft-post");
        existing.setContentMd("正文");
        when(articleMapper.lockForEdit(16L)).thenReturn(existing);

        ArticleDTO dto = new ArticleDTO();
        dto.setTitle("草稿");
        dto.setSlug("draft-post");
        dto.setStatus(ArticleService.STATUS_DRAFT);
        dto.setContentMd("正文");

        service().update(16L, dto, 9L, true);

        verify(ragIndexClient, never()).evictArticle(any());
    }

    // ---------------- 回收站并发 ----------------

    @Test
    void forceDelete_alreadyRestored_throwsConflict() {
        // 物理删除只删「还在回收站」的行：受影响 0 行说明它已被恢复（或已被别人删掉）
        when(articleMapper.forceDeleteById(11L)).thenReturn(0);
        Article restored = new Article();
        restored.setId(11L);
        restored.setIsDeleted(0);
        when(articleMapper.selectById(11L)).thenReturn(restored);

        BusinessException ex = assertThrows(BusinessException.class, () -> service().forceDelete(11L));
        assertEquals(409, ex.getCode(), "已经不存在的删除应当报冲突，而不是假装成功");
        verify(articleTagMapper, never()).delete(any());
    }

    @Test
    void discardedScheduleDoesNotCountAsPublished() {
        Article due = article(5L, 0);
        due.setPublishAt(LocalDateTime.now().minusMinutes(1));
        when(articleMapper.selectList(any())).thenReturn(List.of(due));
        ArgumentCaptor<Wrapper<Article>> update = ArgumentCaptor.forClass(Wrapper.class);
        when(articleMapper.update(isNull(), update.capture())).thenReturn(0);
        assertEquals(0, service().promoteScheduledArticles());
        String sql = update.getValue().getSqlSegment();
        assertTrue(sql.contains("publish_at") && sql.contains("status") && sql.contains("is_deleted"));
        verify(redisTemplate, never()).delete(any(java.util.Collection.class));
    }

    @Test
    void staleReviewReturnsConflict() {
        when(articleMapper.selectById(5L)).thenReturn(article(5L, ArticleService.STATUS_PENDING));
        BusinessException ex = assertThrows(BusinessException.class, () -> service().approve(5L));
        assertEquals(409, ex.getCode());
    }

    @Test
    void editVersionIgnoresViewsButRejectsStaleContent() {
        ArticleService s = service();
        Article current = article(5L, 0);
        current.setTitle("Original");
        when(articleMapper.lockForEdit(5L)).thenReturn(current);
        s.attachEditVersion(current, List.of());
        String version = current.getEditVersion();
        current.setViewCount(123);
        s.attachEditVersion(current, List.of());
        assertEquals(version, current.getEditVersion());
        current.setTitle("Updated by another editor");
        ArticleDTO dto = new ArticleDTO();
        dto.setEditVersion(version);
        BusinessException ex = assertThrows(BusinessException.class, () -> s.update(5L, dto, 1L, false));
        assertEquals(409, ex.getCode());
        verify(articleMapper, never()).saveEditedFields(any());
    }
}
