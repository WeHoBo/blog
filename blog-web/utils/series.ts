/**
 * 系列（series）前端公共工具。
 *
 * 口径：
 *   - 链接走 `/series/<slug>`，没有 slug 的老数据退回 `/series/<id>`；
 *     后端 `/api/series/{key}` 按 id → slug → name 容错匹配，所以三种形态都能打开。
 *   - 首页「精选」轮播 = 精品系列在前（按系列更新时间倒序，顺序由 `/series/list` 给出）
 *     + 精品文章在后，不设上限。
 */

export interface SeriesLike {
  id: number | string
  name: string
  slug?: string | null
  description?: string | null
  cover?: string | null
  isFeatured?: number | boolean | null
  count?: number | null
  updatedAt?: string | null
  createTime?: string | null
}

export type CarouselItem =
  | { key: string; kind: 'series'; series: any }
  | { key: string; kind: 'article'; article: any }

/** 系列的 URL key：slug 优先，空则退回 id */
export function seriesKey(s: SeriesLike | null | undefined): string {
  if (!s) return ''
  const slug = typeof s.slug === 'string' ? s.slug.trim() : ''
  return slug || String(s.id ?? '')
}

/** 系列落地页路径（slug 优先 / id 兜底） */
export function seriesPath(s: SeriesLike | null | undefined): string {
  const key = seriesKey(s)
  return key ? `/series/${encodeURIComponent(key)}` : '/?view=articles'
}

/** 是否「精品系列」（后端返回 1/0，兼容布尔） */
export function isFeaturedSeries(s: SeriesLike | null | undefined): boolean {
  return s?.isFeatured === 1 || s?.isFeatured === true
}

/** 从 /series/list 里挑出精品系列，保持原顺序（精品在前、更新时间倒序） */
export function featuredSeries(list: SeriesLike[] | null | undefined): any[] {
  return (list || []).filter((s) => isFeaturedSeries(s))
}

/** 组装首页轮播条目：精品系列在前，精品文章在后 */
export function buildCarouselItems(
  seriesList: SeriesLike[] | null | undefined,
  articles: any[] | null | undefined
): CarouselItem[] {
  const seriesItems: CarouselItem[] = featuredSeries(seriesList).map((s) => ({
    key: `series-${s.id}`,
    kind: 'series',
    series: s,
  }))
  const articleItems: CarouselItem[] = (articles || []).map((a) => ({
    key: `article-${a.id}`,
    kind: 'article',
    article: a,
  }))
  return [...seriesItems, ...articleItems]
}
