import { expect, it } from 'vitest'
import type { EnglishBranch } from '../english'
import { LEAF_CLUSTER_FROM, LEAF_CLUSTER_SIZE, layoutLeaves } from '../englishLeaves'

function branches(count: number): EnglishBranch[] {
  return Array.from({ length: count }, (_, i) => ({
    id: i + 1,
    trunkId: 1,
    name: '词库 ' + (i + 1),
    total: 10 + i,
    mastered: 0
  }))
}

it('returns nothing for an empty trunk', () => {
  expect(layoutLeaves([], 1, '考研词汇')).toEqual({ leaves: [], clusters: [] })
})

it('draws up to 8 branches as independent full-size leaves', () => {
  const { leaves, clusters } = layoutLeaves(branches(8), 1, '考研词汇')
  expect(clusters).toEqual([])
  expect(leaves).toHaveLength(8)
  for (const leaf of leaves) {
    expect(leaf.size).toBe(24)
    expect(leaf.x).toBeGreaterThanOrEqual(4)
    expect(leaf.x).toBeLessThanOrEqual(96)
    expect(leaf.y).toBeGreaterThanOrEqual(6)
    expect(leaf.y).toBeLessThanOrEqual(94)
    expect(leaf.trunkName).toBe('考研词汇')
  }
})

it('shrinks leaves for 9–20 branches but keeps them independent', () => {
  const { leaves, clusters } = layoutLeaves(branches(20), 2, '四级词汇')
  expect(clusters).toEqual([])
  expect(leaves).toHaveLength(20)
  expect(leaves.every(l => l.size === 18)).toBe(true)
})

it('clusters branches above the threshold and covers every branch', () => {
  const input = branches(LEAF_CLUSTER_FROM)
  const { leaves, clusters } = layoutLeaves(input, 3, '六级词汇')
  expect(leaves).toEqual([])
  expect(clusters).toHaveLength(Math.ceil(input.length / LEAF_CLUSTER_SIZE))
  expect(clusters.every(c => c.branches.length <= LEAF_CLUSTER_SIZE)).toBe(true)
  const ids = clusters.flatMap(c => c.branches.map(b => b.id)).sort((a, b) => a - b)
  expect(ids).toEqual(input.map(b => b.id))
  for (const cluster of clusters) {
    expect(cluster.x).toBeGreaterThanOrEqual(5)
    expect(cluster.x).toBeLessThanOrEqual(95)
    expect(cluster.y).toBeGreaterThanOrEqual(7)
    expect(cluster.y).toBeLessThanOrEqual(93)
  }
})

it('is deterministic and separates trunks into different crown zones', () => {
  const input = branches(6)
  const first = layoutLeaves(input, 1, '考研词汇')
  const second = layoutLeaves(input, 1, '考研词汇')
  expect(second).toEqual(first)

  const left = layoutLeaves(input, 1, '考研词汇').leaves
  const right = layoutLeaves(input, 3, '六级词汇').leaves
  const avgX = (list: typeof left) => list.reduce((n, l) => n + l.x, 0) / list.length
  expect(avgX(left)).toBeLessThan(35)
  expect(avgX(right)).toBeGreaterThan(65)
})
