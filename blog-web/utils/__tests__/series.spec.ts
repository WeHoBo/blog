import { expect, it } from 'vitest'
import { buildCarouselItems, featuredSeries, isFeaturedSeries, seriesKey, seriesPath } from '../series'

it('seriesPath prefers slug and falls back to id', () => {
  expect(seriesPath({ id: 3, name: '英语', slug: 'english' })).toBe('/series/english')
  expect(seriesPath({ id: 3, name: '英语', slug: '  ' })).toBe('/series/3')
  expect(seriesPath({ id: 3, name: '英语', slug: null })).toBe('/series/3')
  expect(seriesKey({ id: 3, name: '英语', slug: 'english' })).toBe('english')
})

it('isFeaturedSeries accepts backend 1/0 and boolean', () => {
  expect(isFeaturedSeries({ id: 1, name: 'A', isFeatured: 1 })).toBe(true)
  expect(isFeaturedSeries({ id: 1, name: 'A', isFeatured: true })).toBe(true)
  expect(isFeaturedSeries({ id: 1, name: 'A', isFeatured: 0 })).toBe(false)
  expect(isFeaturedSeries({ id: 1, name: 'A' })).toBe(false)
})

it('featuredSeries keeps backend order and filters non-featured', () => {
  const list = [
    { id: 1, name: 'A', isFeatured: 1 },
    { id: 2, name: 'B', isFeatured: 0 },
    { id: 3, name: 'C', isFeatured: 1 },
  ]
  expect(featuredSeries(list).map((s) => s.id)).toEqual([1, 3])
})

it('buildCarouselItems puts featured series before featured articles without a cap', () => {
  const series = [
    { id: 1, name: 'A', slug: 'a', isFeatured: 1 },
    { id: 2, name: 'B', slug: 'b', isFeatured: 0 },
    { id: 3, name: 'C', slug: 'c', isFeatured: 1 },
  ]
  const articles = Array.from({ length: 10 }, (_, i) => ({ id: i + 1, title: `T${i + 1}` }))
  const items = buildCarouselItems(series, articles)
  expect(items.map((it) => it.key)).toEqual([
    'series-1',
    'series-3',
    ...articles.map((a) => `article-${a.id}`),
  ])
  expect(items[0]).toMatchObject({ kind: 'series' })
  expect(items[2]).toMatchObject({ kind: 'article', article: { id: 1 } })
})

it('buildCarouselItems tolerates missing inputs', () => {
  expect(buildCarouselItems(null, null)).toEqual([])
  expect(buildCarouselItems(undefined, [{ id: 5 }])).toEqual([
    { key: 'article-5', kind: 'article', article: { id: 5 } },
  ])
})
