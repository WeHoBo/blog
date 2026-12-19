package com.blog.front.service;

import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.blog.common.constant.CategoryConstants;
import com.blog.common.dto.SeriesDTO;
import com.blog.common.entity.Article;
import com.blog.common.entity.ArticleSeries;
import com.blog.common.entity.Category;
import com.blog.common.exception.BusinessException;
import com.blog.common.mapper.ArticleMapper;
import com.blog.common.mapper.ArticleSeriesMapper;
import com.blog.common.mapper.CategoryMapper;
import com.blog.common.vo.SeriesArticleCount;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

/**
 * 文章系列（2026-12-20）。
 *
 * <p>数据模型：系列元信息在 {@code article_series}，文章归属仍用 {@code article.series}
 * 字符串（存量数据零迁移）。两条硬约定：
 * <ul>
 *   <li><b>改名必须同步文章</b>：{@link #update} 在一个事务里先
 *       {@code UPDATE article SET series=新名 WHERE series=旧名}，再改系列行；</li>
 *   <li><b>删除系列不删文章</b>：{@link #delete} 只把成员的 series / series_order 清空，
 *       文章重新回到「所有文章」列表。</li>
 * </ul>
 *
 * <p>系列内顺序：先按 {@code article.series_order}（后台手动排序，1 起），
 * 未手动排序的成员排在后面，按发布时间升序（{@code publish_at} 为空回落 {@code create_time}）。
 * ⚠️ 排序放在 Java 侧：MySQL 的 ASC 会把 NULL 排最前，历史文章 publish_at 多为 NULL。
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class SeriesService {

    /** 系列别名只允许字母 / 数字开头，后接字母数字 - _ .（要直接拼进 /series/<slug>） */
    private static final Pattern SLUG_PATTERN = Pattern.compile("^[A-Za-z0-9][A-Za-z0-9._-]{0,119}$");

    /** 系列内顺序：手动排序优先（非空在前，按数值升序），其余按发布时间升序、id 升序 */
    private static final Comparator<Article> SERIES_ORDER = Comparator
            .comparingInt((Article a) -> a.getSeriesOrder() == null ? 1 : 0)
            .thenComparingInt(a -> a.getSeriesOrder() == null ? 0 : a.getSeriesOrder())
            .thenComparing(a -> a.getPublishAt() != null ? a.getPublishAt() : a.getCreateTime(),
                    Comparator.nullsLast(Comparator.naturalOrder()))
            .thenComparing(Article::getId, Comparator.nullsLast(Comparator.naturalOrder()));

    private final ArticleSeriesMapper seriesMapper;
    private final ArticleMapper articleMapper;
    private final CategoryMapper categoryMapper;

    // =================================================================
    // 公开接口
    // =================================================================

    /** 公开系列列表：只含有已发布文章的系列；精品在前，按系列更新时间倒序 */
    public List<Map<String, Object>> publicList() {
        List<ArticleSeries> rows = mutable(seriesMapper.selectList(null));
        sortForList(rows);
        Map<String, Long> counts = publishedCounts();
        List<Map<String, Object>> result = new ArrayList<>();
        for (ArticleSeries s : rows) {
            long cnt = counts.getOrDefault(s.getName(), 0L);
            if (cnt <= 0) {
                continue;
            }
            result.add(toPublicMap(s, cnt));
        }
        return result;
    }

    /** 公开系列详情：按 id / slug / 名称容错匹配（与分类、标签页的 matchTaxonomy 口径一致） */
    public Map<String, Object> publicDetail(String key) {
        ArticleSeries series = resolvePublic(key);
        List<Article> articles = mutable(articleMapper.selectList(new LambdaQueryWrapper<Article>()
                .eq(Article::getStatus, 1)
                .eq(Article::getIsDeleted, 0)
                .eq(Article::getSeries, series.getName())
                .select(Article::getId, Article::getTitle, Article::getSlug, Article::getSummary,
                        Article::getCover, Article::getViewCount, Article::getCommentCount,
                        Article::getIsTop, Article::getIsFeatured, Article::getCategoryId,
                        Article::getCreateTime, Article::getWordCount, Article::getPublishAt,
                        Article::getSeries, Article::getSeriesOrder)));
        articles.sort(SERIES_ORDER);
        Map<String, Object> result = toPublicMap(series, (long) articles.size());
        result.put("articles", toListItems(articles));
        return result;
    }

    /** 旧接口 {@code /api/article/series/detail?name=} 的实现（详情页系列条 / 系列下一篇用） */
    public Map<String, Object> detailByName(String rawName) {
        String name = normalizeName(rawName);
        if (name == null) {
            throw new BusinessException(400, "系列名不能为空");
        }
        List<Article> articles = mutable(articleMapper.selectList(new LambdaQueryWrapper<Article>()
                .eq(Article::getStatus, 1)
                .eq(Article::getIsDeleted, 0)
                .eq(Article::getSeries, name)
                .select(Article::getId, Article::getTitle, Article::getSlug, Article::getCover,
                        Article::getSummary, Article::getWordCount, Article::getPublishAt,
                        Article::getCreateTime, Article::getSeriesOrder)));
        articles.sort(SERIES_ORDER);
        ArticleSeries series = findByName(name);
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("name", name);
        result.put("slug", series != null ? series.getSlug() : null);
        result.put("count", articles.size());
        result.put("articles", articles);
        return result;
    }

    // =================================================================
    // 后台管理
    // =================================================================

    /** 后台列表：包含还没有已发布文章的系列（草稿成员 / 空系列也要能管理） */
    public List<Map<String, Object>> adminList() {
        List<ArticleSeries> rows = mutable(seriesMapper.selectList(null));
        sortForList(rows);
        Map<String, Long> counts = publishedCounts();
        List<Map<String, Object>> result = new ArrayList<>();
        for (ArticleSeries s : rows) {
            result.add(toPublicMap(s, counts.getOrDefault(s.getName(), 0L)));
        }
        return result;
    }

    /** 后台系列详情：全部未删除成员（含草稿 / 待审），按系列顺序给排序弹窗用 */
    public Map<String, Object> adminDetail(Long id) {
        ArticleSeries series = require(id);
        List<Article> members = mutable(articleMapper.selectList(new LambdaQueryWrapper<Article>()
                .eq(Article::getIsDeleted, 0)
                .eq(Article::getSeries, series.getName())
                .select(Article::getId, Article::getTitle, Article::getSlug, Article::getStatus,
                        Article::getPublishAt, Article::getCreateTime, Article::getSeries,
                        Article::getSeriesOrder, Article::getIsFeatured, Article::getCover,
                        Article::getWordCount)));
        members.sort(SERIES_ORDER);
        long published = members.stream().filter(a -> Integer.valueOf(1).equals(a.getStatus())).count();
        Map<String, Object> result = toPublicMap(series, published);
        List<Map<String, Object>> items = new ArrayList<>();
        for (Article a : members) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", a.getId());
            item.put("title", a.getTitle());
            item.put("slug", a.getSlug());
            item.put("status", a.getStatus());
            item.put("publishAt", a.getPublishAt());
            item.put("createTime", a.getCreateTime());
            item.put("seriesOrder", a.getSeriesOrder());
            item.put("isFeatured", a.getIsFeatured());
            item.put("cover", a.getCover());
            item.put("wordCount", a.getWordCount());
            items.add(item);
        }
        result.put("members", items);
        return result;
    }

    @Transactional
    public ArticleSeries create(SeriesDTO dto) {
        String name = normalizeName(dto == null ? null : dto.getName());
        if (name == null) {
            throw new BusinessException(400, "系列名不能为空");
        }
        if (name.length() > 100) {
            throw new BusinessException(400, "系列名不能超过 100 字");
        }
        if (findByName(name) != null) {
            throw new BusinessException(400, "系列「" + name + "」已存在");
        }
        ArticleSeries series = new ArticleSeries();
        series.setName(name);
        series.setDescription(trimToNull(dto.getDescription()));
        series.setCover(trimToNull(dto.getCover()));
        Integer featured = gateFeatured(dto.getIsFeatured());
        series.setIsFeatured(Integer.valueOf(1).equals(featured) ? 1 : 0);
        String slug = normalizeSlug(dto.getSlug());
        if (slug != null) {
            ensureSlugAvailable(slug, null);
            series.setSlug(slug);
        }
        try {
            seriesMapper.insert(series);
        } catch (DuplicateKeyException e) {
            throw new BusinessException(400, "系列名或别名已被占用，请换一个");
        }
        if (slug == null) {
            // 留空自动 series-<id>：先拿到自增 id 再补
            String auto = "series-" + series.getId();
            series.setSlug(auto);
            seriesMapper.update(null, new LambdaUpdateWrapper<ArticleSeries>()
                    .eq(ArticleSeries::getId, series.getId())
                    .set(ArticleSeries::getSlug, auto));
        }
        return series;
    }

    @Transactional
    public ArticleSeries update(Long id, SeriesDTO dto) {
        ArticleSeries series = require(id);
        String oldName = series.getName();
        String name = normalizeName(dto == null ? null : dto.getName());
        if (name == null) {
            throw new BusinessException(400, "系列名不能为空");
        }
        if (name.length() > 100) {
            throw new BusinessException(400, "系列名不能超过 100 字");
        }
        if (!name.equals(oldName)) {
            ArticleSeries dup = findByName(name);
            if (dup != null && !Objects.equals(dup.getId(), id)) {
                throw new BusinessException(400, "系列「" + name + "」已存在");
            }
            // 改名必须与文章归属同步，否则成员全部掉队
            articleMapper.updateSeriesName(oldName, name);
            series.setName(name);
        }
        if (dto.getDescription() != null) {
            series.setDescription(trimToNull(dto.getDescription()));
        }
        if (dto.getCover() != null) {
            series.setCover(trimToNull(dto.getCover()));
        }
        String slug = normalizeSlug(dto.getSlug());
        if (slug != null && !slug.equals(series.getSlug())) {
            ensureSlugAvailable(slug, id);
            series.setSlug(slug);
        } else if (StrUtil.isBlank(series.getSlug())) {
            series.setSlug("series-" + id);
        }
        if (dto.getIsFeatured() != null) {
            Integer featured = gateFeatured(dto.getIsFeatured());
            if (featured != null) {
                series.setIsFeatured(featured);
            }
        }
        series.setUpdateTime(LocalDateTime.now());
        try {
            seriesMapper.updateById(series);
        } catch (DuplicateKeyException e) {
            throw new BusinessException(400, "系列名或别名已被占用，请换一个");
        }
        return series;
    }

    /** 删除系列：成员保留、脱离系列（重新出现在所有文章列表），不删任何文章 */
    @Transactional
    public void delete(Long id) {
        ArticleSeries series = require(id);
        articleMapper.clearSeriesByName(series.getName());
        seriesMapper.deleteById(id);
    }

    /** 设为 / 取消精品系列（仅超管；服务层再判一次角色，前端隐藏按钮不算权限） */
    @Transactional
    public ArticleSeries setFeatured(Long id, Integer featured) {
        if (!isSuper()) {
            throw new BusinessException(403, "只有超级管理员可以设置精品系列");
        }
        ArticleSeries series = require(id);
        series.setIsFeatured(Integer.valueOf(1).equals(featured) ? 1 : 0);
        series.setUpdateTime(LocalDateTime.now());
        seriesMapper.updateById(series);
        return series;
    }

    /**
     * 批量把文章加入 / 移出系列。
     *
     * @param seriesName 为空 = 移出系列；非空且系列不存在时自动建一条
     * @return 实际更新的文章数（只动未删除的文章）
     */
    @Transactional
    public int assign(List<Long> articleIds, String seriesName) {
        List<Long> ids = articleIds == null ? List.of() : articleIds.stream()
                .filter(Objects::nonNull).distinct().toList();
        if (ids.isEmpty()) {
            throw new BusinessException(400, "请先选择文章");
        }
        String name = normalizeName(seriesName);
        if (name == null) {
            return articleMapper.assignSeries(ids, null);
        }
        if (name.length() > 100) {
            throw new BusinessException(400, "系列名不能超过 100 字");
        }
        ArticleSeries series = ensureExists(name);
        int changed = articleMapper.assignSeries(ids, name);
        if (series != null) {
            seriesMapper.touch(series.getId());
        }
        return changed;
    }

    /** 系列内手动排序：按传入的 articleIds 顺序写 1..n，其余成员清空顺序（回落到发布时间） */
    @Transactional
    public int reorder(Long id, List<Long> articleIds) {
        ArticleSeries series = require(id);
        if (articleIds == null) {
            throw new BusinessException(400, "缺少排序列表");
        }
        articleMapper.clearSeriesOrder(series.getName());
        int order = 0;
        for (Long articleId : articleIds) {
            if (articleId == null) {
                continue;
            }
            order++;
            articleMapper.setSeriesOrder(articleId, series.getName(), order);
        }
        seriesMapper.touch(id);
        return order;
    }

    // =================================================================
    // 供 ArticleService 调用
    // =================================================================

    /**
     * 确保系列行存在（保存文章 / 修订恢复 / front matter 导入 / 批量加入时调用）。
     * 名字为空返回 null；不存在则自动建行（slug 自动 series-&lt;id&gt;）。
     */
    @Transactional
    public ArticleSeries ensureExists(String rawName) {
        String name = normalizeName(rawName);
        if (name == null) {
            return null;
        }
        if (name.length() > 100) {
            throw new BusinessException(400, "系列名不能超过 100 字");
        }
        ArticleSeries existing = findByName(name);
        if (existing != null) {
            return existing;
        }
        ArticleSeries created = new ArticleSeries();
        created.setName(name);
        created.setIsFeatured(0);
        try {
            seriesMapper.insert(created);
        } catch (DuplicateKeyException e) {
            ArticleSeries again = findByName(name);
            if (again != null) {
                return again;
            }
            throw new BusinessException(400, "系列名「" + name + "」已存在");
        }
        String auto = "series-" + created.getId();
        created.setSlug(auto);
        seriesMapper.update(null, new LambdaUpdateWrapper<ArticleSeries>()
                .eq(ArticleSeries::getId, created.getId())
                .set(ArticleSeries::getSlug, auto));
        return created;
    }

    /** 把系列名规范化：去首尾空白，空串 / 纯空白 → null（库里统一存 NULL 而不是空串） */
    public static String normalizeName(String raw) {
        return StrUtil.isBlank(raw) ? null : raw.trim();
    }

    // =================================================================
    // 内部
    // =================================================================

    private ArticleSeries resolvePublic(String key) {
        if (StrUtil.isBlank(key)) {
            throw new BusinessException(404, "系列不存在");
        }
        String raw = key.trim();
        ArticleSeries series = null;
        if (raw.matches("\\d+")) {
            try {
                series = seriesMapper.selectById(Long.valueOf(raw));
            } catch (NumberFormatException ignored) {
                series = null;
            }
        }
        if (series == null) {
            series = seriesMapper.selectOne(new LambdaQueryWrapper<ArticleSeries>()
                    .eq(ArticleSeries::getSlug, raw).last("LIMIT 1"));
        }
        if (series == null) {
            series = findByName(raw);
        }
        if (series == null) {
            throw new BusinessException(404, "系列不存在");
        }
        return series;
    }

    private ArticleSeries require(Long id) {
        ArticleSeries series = id == null ? null : seriesMapper.selectById(id);
        if (series == null) {
            throw new BusinessException(404, "系列不存在");
        }
        return series;
    }

    private ArticleSeries findByName(String name) {
        return seriesMapper.selectOne(new LambdaQueryWrapper<ArticleSeries>()
                .eq(ArticleSeries::getName, name).last("LIMIT 1"));
    }

    private Map<String, Long> publishedCounts() {
        Map<String, Long> counts = new HashMap<>();
        List<SeriesArticleCount> rows = articleMapper.countPublishedBySeries();
        if (rows == null) {
            return counts;
        }
        for (SeriesArticleCount row : rows) {
            if (row.getSeries() != null) {
                counts.put(row.getSeries(), row.getCnt() == null ? 0L : row.getCnt());
            }
        }
        return counts;
    }

    /** MyBatis / mock 可能返回不可变集合，统一拷成可变 List 再排序 */
    private static <T> List<T> mutable(List<T> src) {
        return src == null ? new ArrayList<>() : new ArrayList<>(src);
    }

    /** 精品系列在前，其余按更新时间（为空回落创建时间）倒序 */
    private void sortForList(List<ArticleSeries> rows) {
        rows.sort(Comparator
                .comparingInt((ArticleSeries s) -> Integer.valueOf(1).equals(s.getIsFeatured()) ? 0 : 1)
                .thenComparing(s -> s.getUpdateTime() != null ? s.getUpdateTime() : s.getCreateTime(),
                        Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(ArticleSeries::getId, Comparator.nullsLast(Comparator.reverseOrder())));
    }

    private Map<String, Object> toPublicMap(ArticleSeries s, long count) {
        Map<String, Object> item = new LinkedHashMap<>();
        item.put("id", s.getId());
        item.put("name", s.getName());
        item.put("slug", s.getSlug());
        item.put("description", s.getDescription());
        item.put("cover", s.getCover());
        item.put("isFeatured", Integer.valueOf(1).equals(s.getIsFeatured()) ? 1 : 0);
        item.put("count", count);
        item.put("updatedAt", s.getUpdateTime());
        item.put("createTime", s.getCreateTime());
        return item;
    }

    /** 成员列表项字段与 {@code /api/article/list} 的 item 对齐，前端可直接复用文章卡片 / 行组件 */
    private List<Map<String, Object>> toListItems(List<Article> articles) {
        List<Long> categoryIds = articles.stream().map(Article::getCategoryId)
                .filter(Objects::nonNull).distinct().toList();
        Map<Long, String> categoryNames = categoryIds.isEmpty() ? Map.of()
                : categoryMapper.selectBatchIds(categoryIds).stream()
                .collect(Collectors.toMap(Category::getId, Category::getName, (a, b) -> a));
        List<Map<String, Object>> items = new ArrayList<>();
        for (Article a : articles) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", a.getId());
            item.put("title", a.getTitle());
            item.put("slug", a.getSlug());
            item.put("summary", a.getSummary());
            item.put("cover", a.getCover());
            item.put("viewCount", a.getViewCount());
            item.put("commentCount", a.getCommentCount());
            item.put("isTop", a.getIsTop());
            item.put("isFeatured", a.getIsFeatured());
            item.put("categoryId", a.getCategoryId());
            item.put("categoryName", a.getCategoryId() != null
                    ? categoryNames.getOrDefault(a.getCategoryId(), CategoryConstants.DEFAULT_CATEGORY_NAME)
                    : CategoryConstants.DEFAULT_CATEGORY_NAME);
            item.put("publishAt", a.getPublishAt());
            item.put("createTime", a.getCreateTime());
            item.put("wordCount", a.getWordCount() != null ? a.getWordCount() : 0);
            item.put("series", a.getSeries());
            item.put("seriesOrder", a.getSeriesOrder());
            items.add(item);
        }
        return items;
    }

    private String normalizeSlug(String raw) {
        if (StrUtil.isBlank(raw)) {
            return null;
        }
        String slug = raw.trim();
        if (!SLUG_PATTERN.matcher(slug).matches()) {
            throw new BusinessException(400, "系列别名只能包含字母、数字、-、_ 和 .，且以字母或数字开头");
        }
        return slug;
    }

    private void ensureSlugAvailable(String slug, Long excludeId) {
        LambdaQueryWrapper<ArticleSeries> wrapper = new LambdaQueryWrapper<ArticleSeries>()
                .eq(ArticleSeries::getSlug, slug);
        if (excludeId != null) {
            wrapper.ne(ArticleSeries::getId, excludeId);
        }
        Long count = seriesMapper.selectCount(wrapper);
        if (count != null && count > 0) {
            throw new BusinessException(400, "别名「" + slug + "」已被占用，请换一个");
        }
    }

    private String trimToNull(String raw) {
        return StrUtil.isBlank(raw) ? null : raw.trim();
    }

    private boolean isSuper() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || auth.getAuthorities() == null) {
            return false;
        }
        return auth.getAuthorities().stream()
                .anyMatch(a -> "ROLE_super".equals(a.getAuthority()));
    }

    /** 精品系列字段的授权闸门：非超管传入时静默丢弃（与文章精品字段同一口径） */
    private Integer gateFeatured(Integer requested) {
        if (requested == null) {
            return null;
        }
        if (!isSuper()) {
            log.warn("非超管尝试设置精品系列，已忽略：requested={}", requested);
            return null;
        }
        return Integer.valueOf(1).equals(requested) ? 1 : 0;
    }
}
