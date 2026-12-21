/**
 * 后台导航的唯一数据源（2026-12-20）。
 *
 * 侧栏菜单、移动端抽屉、当前路由高亮、页头面包屑/标题/描述都从这里读，
 * 不要再在 layout 或页面里各写一份菜单名称 —— 改一处全站生效。
 *
 * 图标全部来自 lucide-vue-next，只用线性图标（stroke-width 1.8），
 * 颜色交给组件统一控制（普通灰 / 选中主题色），不要在这里写颜色。
 */
import type { Component } from 'vue'
import {
  ChartColumn,
  ClipboardList,
  Cpu,
  FileText,
  FolderTree,
  LayoutDashboard,
  Library,
  Link2,
  MessageSquare,
  ScrollText,
  Settings,
  Tags,
  TreeDeciduous,
  Trash2,
  Users
} from 'lucide-vue-next'

export type AdminGroupId = 'workspace' | 'content' | 'interaction' | 'access' | 'ai' | 'system'

export interface AdminNavItem {
  /** 路由地址，同时作为菜单 key */
  to: string
  /** 菜单名 / 页头标题（两处必须一致） */
  label: string
  group: AdminGroupId
  icon: Component
  /** 页头一句话描述 */
  desc: string
  /** 仅超管可见（后端对应接口也是 hasRole('super')）；这里只藏入口，不是权限校验 */
  superOnly?: boolean
}

export interface AdminNavGroup {
  id: AdminGroupId
  label: string
  items: AdminNavItem[]
}

export const ADMIN_GROUP_ORDER: AdminGroupId[] = [
  'workspace', 'content', 'interaction', 'access', 'ai', 'system'
]

export const ADMIN_GROUP_LABELS: Record<AdminGroupId, string> = {
  workspace: '工作空间',
  content: '内容管理',
  interaction: '互动管理',
  access: '用户与权限',
  ai: 'AI 服务',
  system: '系统管理'
}

/**
 * 菜单项顺序即侧栏展示顺序。
 *
 * ⚠️ 「申请设置」保留原名：该页实际是配置申请题目/通过题数（pages/admin/apply.vue），
 * 没有「审核申请」功能，改成「申请审核」会误导。
 */
export const ADMIN_NAV: AdminNavItem[] = [
  { to: '/admin', label: '工作台', group: 'workspace', icon: LayoutDashboard, desc: '文章、评论与站点的运营概览' },
  { to: '/admin/articles', label: '文章管理', group: 'content', icon: FileText, desc: '管理文章、发布状态与内容' },
  { to: '/admin/categories', label: '分类管理', group: 'content', icon: FolderTree, desc: '管理文章分类' },
  { to: '/admin/tags', label: '标签管理', group: 'content', icon: Tags, desc: '管理文章标签' },
  { to: '/admin/series', label: '系列管理', group: 'content', icon: Library, desc: '管理系列、封面与成员排序' },
  { to: '/admin/english', label: '英语树', group: 'content', icon: TreeDeciduous, desc: '管理词库、枝干和单词归属，批量导入新词' },
  { to: '/admin/articles/trash', label: '回收站', group: 'content', icon: Trash2, desc: '已删除文章的恢复与彻底删除' },
  { to: '/admin/comments', label: '评论管理', group: 'interaction', icon: MessageSquare, desc: '审核评论与处理举报' },
  { to: '/admin/links', label: '友链管理', group: 'interaction', icon: Link2, desc: '管理友情链接' },
  { to: '/admin/users', label: '用户管理', group: 'access', icon: Users, desc: '管理用户账号与角色', superOnly: true },
  { to: '/admin/apply', label: '申请设置', group: 'access', icon: ClipboardList, desc: '配置作者申请题目与通过条件', superOnly: true },
  { to: '/admin/ai/models', label: 'AI 模型', group: 'ai', icon: Cpu, desc: '配置 AI 模型与服务商', superOnly: true },
  { to: '/admin/ai/usage', label: 'AI 用量', group: 'ai', icon: ChartColumn, desc: '查看 Token 用量与调用费用' },
  { to: '/admin/logs', label: '操作日志', group: 'system', icon: ScrollText, desc: '查看后台操作记录' },
  { to: '/admin/settings', label: '系统设置', group: 'system', icon: Settings, desc: '站点信息、外观与系统配置' }
]

/**
 * 当前路径命中的菜单项：最长前缀匹配。
 *
 * 不能只看 startsWith：`/admin/articles` 会把 `/admin/articles/trash` 也点亮。
 * 另外 `/admin`（工作台）只做精确匹配，避免 `/admin/background-preview`
 * 这类不在菜单里的页面被误判成工作台。
 */
export function findAdminNavItem(path: string): AdminNavItem | null {
  const p = (path || '').replace(/\/+$/, '') || '/'
  let best: AdminNavItem | null = null
  for (const item of ADMIN_NAV) {
    const hit = item.to === '/admin'
      ? p === '/admin'
      : (p === item.to || p.startsWith(item.to + '/'))
    if (hit && (!best || item.to.length > best.to.length)) best = item
  }
  return best
}

/** 按固定顺序分组，空组直接丢掉（比如普通管理员看不到「用户与权限」时不出现空标题） */
export function adminNavGroups(items: AdminNavItem[] = ADMIN_NAV): AdminNavGroup[] {
  return ADMIN_GROUP_ORDER
    .map((id) => ({
      id,
      label: ADMIN_GROUP_LABELS[id],
      items: items.filter((i) => i.group === id)
    }))
    .filter((g) => g.items.length > 0)
}

/** 面包屑：分组名 + 当前菜单项；未命中的后台页面返回 null */
export function adminBreadcrumb(path: string): { group: string; item: AdminNavItem } | null {
  const item = findAdminNavItem(path)
  if (!item) return null
  return { group: ADMIN_GROUP_LABELS[item.group], item }
}
