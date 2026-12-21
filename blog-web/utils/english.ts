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
export type EnglishScope = 'word' | 'text' | 'all'
export interface EnglishSearchHit {
  field: 'spelling' | 'meaning' | 'example' | 'translation'
  /** 例句 / 例句翻译命中时的上下文片段；单词与译文命中为 null */
  text?: string | null
}
export interface FamilyWord {
  id: number
  spelling: string
  phonetic: string
  pos: string
  meaning: string
}
/** 家族词汇：挂在某个单词下面一起展示的关联单词（只有拼写、词性和汉语意思） */
export interface RelatedWord {
  id: number
  spelling: string
  pos: string
  meaning: string
}
export interface EnglishWord {
  id: number
  content: Definition
  trunkIds: number[]
  branchIds: number[]
  level: number
  hits?: EnglishSearchHit[]
  /** 所属家族名称（已含「家族」后缀，如 succeed 家族）；无家族为 null。仅后台分类展示 */
  family?: string | null
  /** 同家族的全部单词（含当前词），按录入顺序 */
  familyWords?: FamilyWord[]
  /** 挂在当前单词下面的家族词汇（拼写、词性、汉语意思），按添加顺序 */
  related?: RelatedWord[]
}
export interface EnglishPage { items: EnglishWord[], total: number, page: number, size: number }
export interface EnglishQuery { trunkId?: number, branchId?: number, q?: string, page?: number, size?: number, level?: number, scope?: EnglishScope }
export interface ConfusableWord { id: number, spelling: string, phonetic: string, pos: string, meaning: string }
export interface ConfusableUnit { id: number, name: string, words: ConfusableWord[] }
export interface UnitInput { name: string, wordIds?: number[] }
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
/** 检索范围：仅单词 / 单词+译文 / 全部（含例句与例句翻译） */
export const englishScopes = [
  { value: 'word', name: '仅单词' },
  { value: 'text', name: '单词 + 译文' },
  { value: 'all', name: '全部（含例句）' }
] as const
/** 默认检索范围（后台默认也读它；想收紧默认范围只改这一处） */
export const ENGLISH_DEFAULT_SCOPE: EnglishScope = 'all'
export const searchHitNames: Record<EnglishSearchHit['field'], string> = {
  spelling: '命中单词',
  meaning: '命中译文',
  example: '命中例句',
  translation: '命中例句翻译'
}
export function searchHitName(field: string) {
  return searchHitNames[field as EnglishSearchHit['field']] || '命中内容'
}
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
