import { expect, it } from 'vitest'
import { ENGLISH_DEFAULT_SCOPE, englishQuery, englishScopes, searchHitName } from '../english'

it('englishScopes offers word / text / all and defaults to all', () => {
  expect(englishScopes.map((s) => s.value)).toEqual(['word', 'text', 'all'])
  expect(ENGLISH_DEFAULT_SCOPE).toBe('all')
})

it('englishQuery serializes scope like the backend Query.scope field', () => {
  expect(englishQuery({ q: 'contact', scope: 'text', page: 2 })).toBe('q=contact&scope=text&page=2')
  expect(englishQuery({ q: 'contact', scope: 'all' })).toBe('q=contact&scope=all')
  expect(englishQuery({ q: 'contact', scope: undefined })).toBe('q=contact')
})

it('searchHitName labels every hit field and falls back safely', () => {
  expect(searchHitName('spelling')).toBe('命中单词')
  expect(searchHitName('meaning')).toBe('命中译文')
  expect(searchHitName('example')).toBe('命中例句')
  expect(searchHitName('translation')).toBe('命中例句翻译')
  expect(searchHitName('other')).toBe('命中内容')
})

it('EnglishWord family fields are optional so older responses stay valid', () => {
  const word: import('../english').EnglishWord = {
    id: 1, content: { spelling: 'success', phonetic: '', pos: '', meaning: '', example: '', translation: '' },
    trunkIds: [1], branchIds: [], level: 0
  }
  expect(word.family).toBeUndefined()
  expect(word.familyWords).toBeUndefined()
})
