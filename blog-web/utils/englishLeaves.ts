import type { EnglishBranch } from './english'

export interface LeafNodeLayout {
  branch: EnglishBranch
  trunkId: number
  trunkName: string
  x: number
  y: number
  rotation: number
  size: number
  tone: 0 | 1 | 2
}

export interface LeafClusterLayout {
  key: string
  trunkId: number
  trunkName: string
  x: number
  y: number
  rotation: number
  branches: EnglishBranch[]
}

export interface LeafLayout {
  leaves: LeafNodeLayout[]
  clusters: LeafClusterLayout[]
}

/** 超过这个数量后叶片缩小、排得更紧（9–20） */
export const LEAF_DENSE_FROM = 9
/** 超过这个数量不再逐片绘制，改为叶簇聚合（21+） */
export const LEAF_CLUSTER_FROM = 21
/** 每个叶簇最多包含的词库数量 */
export const LEAF_CLUSTER_SIZE = 8

// 三个主干在树冠上的分布区域：[中心 x, 中心 y, 水平半径, 垂直半径]，单位是树图容器的百分比。
// 位置避开主干卡片（31%/50%/69%, 60%/44%/60%）和底部树根入口，分别落在左冠、顶部树冠、右冠。
const CROWN_ZONES: Record<number, readonly [number, number, number, number]> = {
  1: [22, 34, 11, 15],
  2: [50, 18, 16, 12],
  3: [78, 34, 11, 15]
}
const FALLBACK_ZONE = [50, 32, 16, 16] as const

function clamp(value: number, min: number, max: number) {
  return Math.min(max, Math.max(min, value))
}

function hash(text: string) {
  let h = 2166136261
  for (let i = 0; i < text.length; i++) {
    h ^= text.charCodeAt(i)
    h = Math.imul(h, 16777619)
  }
  return h >>> 0
}

function seeded(seed: number) {
  let a = seed >>> 0
  return () => {
    a = (a + 0x6D2B79F5) >>> 0
    let t = a
    t = Math.imul(t ^ (t >>> 15), t | 1)
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

/**
 * 把某个主干的枝干（词库）排布成叶片或叶簇。
 * 坐标是树图容器的百分比，确定性算法（同一主干每次刷新位置一致，不依赖数据库坐标）。
 */
export function layoutLeaves(branches: EnglishBranch[], trunkId: number, trunkName: string): LeafLayout {
  if (!branches.length) return { leaves: [], clusters: [] }
  const [cx, cy, rx, ry] = CROWN_ZONES[trunkId] ?? FALLBACK_ZONE
  const random = seeded(trunkId * 131 + branches.length)
  const phase = random() * Math.PI * 2
  const golden = 2.399963229728653

  if (branches.length < LEAF_CLUSTER_FROM) {
    const dense = branches.length >= LEAF_DENSE_FROM
    const leaves: LeafNodeLayout[] = branches.map((branch, index) => {
      const radius = Math.sqrt((index + 0.5) / branches.length)
      const angle = index * golden + phase
      const jitter = 0.88 + random() * 0.24
      const seed = hash(branch.name + ':' + branch.id)
      return {
        branch,
        trunkId,
        trunkName,
        x: Math.round(clamp(cx + Math.cos(angle) * radius * rx * jitter, 4, 96) * 10) / 10,
        y: Math.round(clamp(cy + Math.sin(angle) * radius * ry * jitter, 6, 94) * 10) / 10,
        rotation: Math.round((seed % 72) - 36),
        size: dense ? 18 : 24,
        tone: (seed % 3) as 0 | 1 | 2
      }
    })
    return { leaves, clusters: [] }
  }

  const clusters: LeafClusterLayout[] = []
  const total = Math.ceil(branches.length / LEAF_CLUSTER_SIZE)
  for (let i = 0; i < branches.length; i += LEAF_CLUSTER_SIZE) {
    const group = branches.slice(i, i + LEAF_CLUSTER_SIZE)
    const index = clusters.length
    const radius = Math.sqrt((index + 0.5) / total)
    const angle = index * golden + phase
    clusters.push({
      key: `cluster-${trunkId}-${index}`,
      trunkId,
      trunkName,
      x: Math.round(clamp(cx + Math.cos(angle) * radius * rx, 5, 95) * 10) / 10,
      y: Math.round(clamp(cy + Math.sin(angle) * radius * ry, 7, 93) * 10) / 10,
      rotation: Math.round((random() - 0.5) * 30),
      branches: group
    })
  }
  return { leaves: [], clusters }
}
