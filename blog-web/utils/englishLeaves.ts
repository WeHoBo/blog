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

/** 词库很多时，仍然直接画成单片叶子（可直达家族页）的家族数量 */
export const LEAF_DIRECT_MAX = 8
/** 超过这个数量后叶片缩小、排得更紧（9–20） */
export const LEAF_DENSE_FROM = 9
/** 超过这个数量开始出现叶簇（21+） */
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

type Slot =
  | { kind: 'leaf'; branch: EnglishBranch }
  | { kind: 'cluster'; branches: EnglishBranch[] }

/**
 * 把某个主干的枝干（家族词库）排布成叶片或叶簇。
 * - 0 词的枝干不画叶子（点了只会进空词库），仍保留在「全部词库」面板里标「待补充」；
 * - 词库多时按词数从多到少取前 8 个家族保持单片叶子可直达，其余每 8 个聚成一个叶簇；
 * - 坐标是树图容器的百分比，确定性算法（同一主干每次刷新位置一致，不依赖数据库坐标）。
 */
export function layoutLeaves(branches: EnglishBranch[], trunkId: number, trunkName: string): LeafLayout {
  const populated = branches.filter(branch => branch.total > 0)
  if (!populated.length) return { leaves: [], clusters: [] }
  const ranked = [...populated].sort((a, b) => b.total - a.total || a.id - b.id)
  const [cx, cy, rx, ry] = CROWN_ZONES[trunkId] ?? FALLBACK_ZONE
  const random = seeded(trunkId * 131 + ranked.length)
  const phase = random() * Math.PI * 2
  const golden = 2.399963229728653
  const dense = ranked.length >= LEAF_DENSE_FROM

  const slots: Slot[] = []
  if (ranked.length < LEAF_CLUSTER_FROM) {
    for (const branch of ranked) slots.push({ kind: 'leaf', branch })
  } else {
    for (const branch of ranked.slice(0, LEAF_DIRECT_MAX)) slots.push({ kind: 'leaf', branch })
    for (let i = LEAF_DIRECT_MAX; i < ranked.length; i += LEAF_CLUSTER_SIZE) {
      slots.push({ kind: 'cluster', branches: ranked.slice(i, i + LEAF_CLUSTER_SIZE) })
    }
  }

  const leaves: LeafNodeLayout[] = []
  const clusters: LeafClusterLayout[] = []
  slots.forEach((slot, index) => {
    // 所有节点（独立叶片 + 叶簇）共用一条黄金角螺旋：前 8 片叶在内圈，叶簇落在外圈
    const radius = Math.sqrt((index + 0.5) / slots.length)
    const angle = index * golden + phase
    const jitter = 0.9 + random() * 0.2
    const x = Math.round(clamp(cx + Math.cos(angle) * radius * rx * jitter, 4, 96) * 10) / 10
    const y = Math.round(clamp(cy + Math.sin(angle) * radius * ry * jitter, 6, 94) * 10) / 10
    if (slot.kind === 'leaf') {
      const seed = hash(slot.branch.name + ':' + slot.branch.id)
      leaves.push({
        branch: slot.branch,
        trunkId,
        trunkName,
        x,
        y,
        rotation: Math.round((seed % 72) - 36),
        size: dense ? 18 : 24,
        tone: (seed % 3) as 0 | 1 | 2
      })
    } else {
      clusters.push({
        key: `cluster-${trunkId}-${clusters.length}`,
        trunkId,
        trunkName,
        x,
        y,
        rotation: Math.round((random() - 0.5) * 30),
        branches: slot.branches
      })
    }
  })
  return { leaves, clusters }
}
