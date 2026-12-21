export interface EnglishBranch {
  id: number
  trunkId: number
  name: string
  total: number
  mastered: number
}
export interface EnglishTrunk extends Omit<EnglishBranch, 'trunkId'> {
  branches: EnglishBranch[]
}
export interface EnglishTree {
  total: number
  studied: number
  mastered: number
  trunks: EnglishTrunk[]
}
export interface Definition {
  spelling: string
  phonetic: string
  pos: string
  meaning: string
  example: string
  translation: string
}
export interface EnglishWord {
  id: number
  content: Definition
  trunkIds: number[]
  branchIds: number[]
  level: number
}
export interface EnglishPage { items: EnglishWord[], total: number, page: number, size: number }
export interface EnglishQuery { trunkId?: number, branchId?: number, q?: string, page?: number, size?: number, level?: number }
export interface ImportResult { count: number, added: number, duplicates: number, preview: Definition[] }
export const englishFields = [
  { key: 'spelling', name: '单词', limit: 100 },
  { key: 'phonetic', name: '音标', limit: 160 },
  { key: 'pos', name: '词性', limit: 80 },
  { key: 'meaning', name: '译文', limit: 1000 },
  { key: 'example', name: '例句', limit: 1000 },
  { key: 'translation', name: '例句翻译', limit: 1000 }
] as const
export const englishLevels = ['尚未学习', '不认识', '模糊', '认识', '熟练', '已掌握']
export const trunkCodes = ['ROOT', 'GRAD', 'CET-4', 'CET-6']
export const wordUrl = (trunkId?: number, branchId?: number) => ({
  path: '/english/words', query: { trunk: trunkId, branch: branchId }
})
export function englishScope(tree: EnglishTree | undefined, trunkId?: number, branchId?: number) {
  const trunk = tree?.trunks.find(t => t.id === trunkId)
  const branch = trunk?.branches.find(b => b.id === branchId)
  return { trunk, branch, invalid: !!tree && ((trunkId !== undefined && !trunk) || (branchId !== undefined && !branch)) }
}
export function wordOrigins(tree: EnglishTree, word: EnglishWord) {
  return tree.trunks.filter(t => word.trunkIds.includes(t.id)).map(trunk => ({
    ...trunk, branches: trunk.branches.filter(b => word.branchIds.includes(b.id))
  }))
}
export function englishQuery(query: EnglishQuery) {
  const params = new URLSearchParams()
  for (const [k,v] of Object.entries(query)) {
    if (v !== undefined && v !== null && v !== '') params.set(k, String(v))
  }
  return params.toString()
}
export function englishError(e: unknown) {
  return e instanceof Error ? e.message : '词库读取失败，请稍后重试'
}
