import { englishQuery, type ConfusableUnit, type EnglishPage, type EnglishQuery, type EnglishTree, type ImportResult, type UnitInput } from '~/utils/english'

interface Envelope<T> { code: number, message: string, data: T }

export function useEnglish() {
  const api = useApi()
  async function unwrap<T>(req: Promise<Envelope<T>>) {
    const response = await req
    if (response.code !== 200) throw new Error(response.message || '操作失败')
    return response.data
  }
  const admin = '/english/admin/'
  return {
    tree: () => unwrap(api.get<Envelope<EnglishTree>>('/english/tree')),
    words: (filters: EnglishQuery) => unwrap(api.get<Envelope<EnglishPage>>('/english/words?' + englishQuery(filters))),
    mark: (id: number, level: number) => unwrap(api.put<Envelope<void>>('/english/words/' + id + '/level', { level })),
    save: (kind: 'words' | 'branches', id: number | undefined, body: object) => id
      ? unwrap(api.put<Envelope<void>>(admin + kind + '/' + id, body))
      : unwrap(api.post<Envelope<void>>(admin + kind, body)),
    remove: (kind: 'words' | 'branches', id: number) => unwrap(api.del<Envelope<void>>(admin + kind + '/' + id)),
    related: (wordId: number, wordIds: number[]) =>
      unwrap(api.put<Envelope<void>>(admin + 'words/' + wordId + '/related', { wordIds })),
    clear: () => unwrap(api.post<Envelope<number>>(admin + 'vocabulary/clear')),
    members: (branchId: number, wordIds: number[], remove: boolean) =>
      unwrap(api.post<Envelope<void>>(admin + 'branches/' + branchId + '/members', { wordIds, remove })),
    upload: (file: File, trunk: number, branch: number | undefined, preview: boolean) => {
      const form = new FormData()
      form.append('file', file)
      form.append('trunkId', String(trunk))
      if (branch) form.append('branchId', String(branch))
      form.append('preview', String(preview))
      return unwrap(api.post<Envelope<ImportResult>>(admin + 'import', form))
    },
    // 防混淆词库（单元词库）
    units: () => unwrap(api.get<Envelope<ConfusableUnit[]>>(admin + 'units')),
    saveUnit: (id: number | undefined, body: UnitInput) => id
      ? unwrap(api.put<Envelope<void>>(admin + 'units/' + id, body))
      : unwrap(api.post<Envelope<number>>(admin + 'units', body)),
    removeUnit: (id: number) => unwrap(api.del<Envelope<void>>(admin + 'units/' + id)),
    unitMembers: (unitId: number, wordIds: number[], remove: boolean) =>
      unwrap(api.post<Envelope<void>>(admin + 'units/' + unitId + '/members', { wordIds, remove }))
  }
}
