import { expect, it } from 'vitest'
import { ADMIN_NAV, adminBreadcrumb, adminNavGroups, findAdminNavItem } from '../adminNav'

it('findAdminNavItem uses longest prefix match', () => {
  expect(findAdminNavItem('/admin')?.label).toBe('工作台')
  expect(findAdminNavItem('/admin/articles')?.label).toBe('文章管理')
  expect(findAdminNavItem('/admin/articles/create')?.label).toBe('文章管理')
  expect(findAdminNavItem('/admin/articles/12')?.label).toBe('文章管理')
  expect(findAdminNavItem('/admin/articles/revisions/3')?.label).toBe('文章管理')
  expect(findAdminNavItem('/admin/articles/trash')?.label).toBe('回收站')
  expect(findAdminNavItem('/admin/series')?.label).toBe('系列管理')
  expect(findAdminNavItem('/admin/ai/usage')?.label).toBe('AI 用量')
  // 防混淆词库挂在英语树下的子路由，侧栏仍高亮「英语树」
  expect(findAdminNavItem('/admin/english')?.label).toBe('英语树')
  expect(findAdminNavItem('/admin/english/confusable')?.label).toBe('英语树')
})

it('findAdminNavItem does not map unknown admin paths to 工作台', () => {
  expect(findAdminNavItem('/admin/background-preview')).toBeNull()
  expect(findAdminNavItem('/')).toBeNull()
})

it('adminNavGroups keeps order and drops empty groups', () => {
  const groups = adminNavGroups(ADMIN_NAV.filter((i) => !i.superOnly))
  expect(groups.map((g) => g.label)).toEqual(['工作空间', '内容管理', '互动管理', 'AI 服务', '系统管理'])
  expect(groups.find((g) => g.label === '用户与权限')).toBeUndefined()
})

it('adminBreadcrumb returns group label + current item', () => {
  const bc = adminBreadcrumb('/admin/articles/trash')
  expect(bc?.group).toBe('内容管理')
  expect(bc?.item.label).toBe('回收站')
  expect(adminBreadcrumb('/admin/background-preview')).toBeNull()
})
