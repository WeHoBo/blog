<template>
  <div>
    <AdminPageHeader class="mb-6">
      <button @click="openCreate()" class="inline-flex items-center gap-1.5 px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 transition">
        <Plus :size="16" :stroke-width="2" aria-hidden="true" />新建分类
      </button>
    </AdminPageHeader>

    <!-- 面板不设 overflow-hidden：行内「⋯」菜单是绝对定位下拉，会被 overflow-hidden 裁掉 -->
    <div class="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-100 dark:border-gray-700">
      <!-- 概览 + 搜索（2026-12-20：多张独立卡片改统一树形表格） -->
      <div class="p-5 border-b border-gray-100 dark:border-gray-700 space-y-4 rounded-t-xl">
        <div class="grid grid-cols-3 gap-4">
          <div>
            <p class="text-xs text-gray-400">分类总数</p>
            <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ pending ? '—' : categories.length }}</p>
          </div>
          <div>
            <p class="text-xs text-gray-400">父分类</p>
            <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ pending ? '—' : topCategories.length }}</p>
          </div>
          <div>
            <p class="text-xs text-gray-400">关联文章</p>
            <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ pending ? '—' : relatedTotal }}</p>
          </div>
        </div>
        <div class="flex flex-wrap items-center gap-2">
          <div class="relative flex-1 min-w-[180px] max-w-xs">
            <Search :size="15" :stroke-width="1.8" class="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none" aria-hidden="true" />
            <input v-model="keyword" type="search" placeholder="搜索分类名称或别名" aria-label="搜索分类名称或别名"
              class="w-full h-9 pl-9 pr-3 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </div>
          <button v-if="collapsibleCount > 0" type="button" @click="toggleAll"
            class="h-9 px-3 rounded-lg border border-gray-200 dark:border-gray-600 text-xs text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700/50 transition">
            {{ allCollapsed ? '展开全部' : '收起全部' }}
          </button>
        </div>
      </div>

      <!-- 表头 -->
      <div class="flex items-center justify-between px-5 py-2.5 text-xs text-gray-400 bg-gray-50/70 dark:bg-gray-700/30 border-b border-gray-100 dark:border-gray-700">
        <span>分类名称</span>
        <span>文章数量 / 操作</span>
      </div>

      <div v-if="pending" class="py-10 text-center text-sm text-gray-400">加载中...</div>
      <div v-else-if="!visibleRows.length" class="py-10 text-center text-sm text-gray-400">
        {{ keyword ? '没有匹配的分类' : '还没有分类，点右上角「新建分类」开始' }}
      </div>
      <div v-else class="divide-y divide-gray-100 dark:divide-gray-700">
        <div v-for="row in visibleRows" :key="row.id"
          class="flex items-center gap-2 px-5 py-2.5 transition-colors last:rounded-b-xl"
          :class="row.parentId ? 'hover:bg-gray-50 dark:hover:bg-gray-700/30' : 'bg-gray-50/60 dark:bg-gray-700/20 hover:bg-gray-100/70 dark:hover:bg-gray-700/40'">
          <div class="flex items-center gap-2 min-w-0 flex-1" :style="{ paddingLeft: row.depth * 24 + 'px' }">
            <button v-if="row.childCount > 0" type="button" @click="toggle(row.id)"
              class="inline-flex items-center justify-center w-6 h-6 shrink-0 rounded text-gray-400 hover:text-gray-600 dark:hover:text-gray-200 hover:bg-gray-200/60 dark:hover:bg-gray-600/40 transition"
              :aria-label="collapsed.has(row.id) ? `展开 ${row.name}` : `收起 ${row.name}`" :aria-expanded="!collapsed.has(row.id)">
              <component :is="collapsed.has(row.id) ? ChevronRight : ChevronDown" :size="15" :stroke-width="1.8" aria-hidden="true" />
            </button>
            <span v-else class="w-6 shrink-0" aria-hidden="true"></span>
            <component :is="row.childCount > 0 && !collapsed.has(row.id) ? FolderOpen : Folder" :size="16" :stroke-width="1.8"
              class="shrink-0" :class="row.parentId ? 'text-gray-400' : 'text-primary-500'" aria-hidden="true" />
            <span class="truncate" :class="row.parentId ? 'text-gray-700 dark:text-gray-200' : 'font-semibold text-gray-900 dark:text-gray-100'">{{ row.name }}</span>
            <span v-if="!row.parentId" class="shrink-0 text-[10px] px-1.5 py-0.5 rounded bg-primary-50 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300">父分类</span>
            <span v-if="row.slug && row.slug !== row.name" class="shrink-0 max-w-[160px] truncate text-xs text-gray-400">/{{ row.slug }}</span>
          </div>

          <div class="flex items-center gap-2 shrink-0">
            <div class="text-right leading-tight">
              <p class="text-sm text-gray-700 dark:text-gray-200 tabular-nums">{{ row.articleCount || 0 }} 篇</p>
              <p v-if="row.childCount > 0" class="text-[11px] text-gray-400 tabular-nums">本分类 {{ row.directArticleCount || 0 }} 篇</p>
            </div>
            <div class="relative">
              <button type="button" @click.stop="openMenu(row.id)"
                class="inline-flex items-center justify-center w-8 h-8 rounded-lg text-gray-400 hover:text-gray-600 dark:hover:text-gray-200 hover:bg-gray-200/60 dark:hover:bg-gray-600/40 transition"
                :aria-label="`${row.name} 的更多操作`" aria-haspopup="menu" :aria-expanded="menuId === row.id">
                <MoreHorizontal :size="18" :stroke-width="1.8" aria-hidden="true" />
              </button>
              <div v-if="menuId === row.id" role="menu"
                class="absolute right-0 top-full mt-1 z-20 w-40 py-1 rounded-lg bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-600 shadow-lg text-sm">
                <button v-if="row.depth === 0" type="button" role="menuitem" @click="openCreate(row.id)"
                  class="w-full px-3 py-1.5 text-left text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 flex items-center gap-2">
                  <FolderPlus :size="14" :stroke-width="1.8" aria-hidden="true" />添加子分类
                </button>
                <button type="button" role="menuitem" @click="openEdit(row)"
                  class="w-full px-3 py-1.5 text-left text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 flex items-center gap-2">
                  <Pencil :size="14" :stroke-width="1.8" aria-hidden="true" />编辑
                </button>
                <button type="button" role="menuitem" :disabled="!canMove(row, -1)" @click="moveSibling(row, -1)"
                  class="w-full px-3 py-1.5 text-left text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 flex items-center gap-2 disabled:opacity-40 disabled:cursor-not-allowed">
                  <ArrowUp :size="14" :stroke-width="1.8" aria-hidden="true" />上移
                </button>
                <button type="button" role="menuitem" :disabled="!canMove(row, 1)" @click="moveSibling(row, 1)"
                  class="w-full px-3 py-1.5 text-left text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 flex items-center gap-2 disabled:opacity-40 disabled:cursor-not-allowed">
                  <ArrowDown :size="14" :stroke-width="1.8" aria-hidden="true" />下移
                </button>
                <div class="my-1 border-t border-gray-100 dark:border-gray-700"></div>
                <button type="button" role="menuitem" @click="handleDelete(row)"
                  class="w-full px-3 py-1.5 text-left text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 flex items-center gap-2">
                  <Trash2 :size="14" :stroke-width="1.8" aria-hidden="true" />删除
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div class="px-5 py-3 border-t border-gray-100 dark:border-gray-700 text-xs text-gray-400 flex items-center justify-between flex-wrap gap-2">
        <span>共 {{ categories.length }} 个分类</span>
        <span>父分类 {{ topCategories.length }} 个 · 子分类 {{ categories.length - topCategories.length }} 个</span>
      </div>
    </div>

    <!-- 点空白处关闭行内菜单 -->
    <div v-if="menuId" class="fixed inset-0 z-10" aria-hidden="true" @click="menuId = null"></div>

    <!-- 新建/编辑抽屉（右侧滑出，2026-12-20 取代原来居中的浏览器风格弹窗） -->
    <div v-if="drawerOpen" class="fixed inset-0 z-50" role="dialog" aria-modal="true" aria-labelledby="cat-drawer-title">
      <div class="absolute inset-0 bg-black/40" @click="drawerOpen = false"></div>
      <aside class="absolute right-0 top-0 h-full w-full max-w-md bg-white dark:bg-gray-800 shadow-xl flex flex-col">
        <div class="flex items-center justify-between px-5 h-14 border-b border-gray-200 dark:border-gray-700 shrink-0">
          <h2 id="cat-drawer-title" class="text-base font-bold text-gray-900 dark:text-gray-100">
            {{ editing ? '编辑分类' : (form.parentId > 0 ? '添加子分类' : '新建分类') }}
          </h2>
          <button type="button" @click="drawerOpen = false" aria-label="关闭"
            class="inline-flex items-center justify-center w-9 h-9 rounded-lg text-gray-500 hover:bg-gray-100 dark:hover:bg-gray-700 transition">
            <X :size="18" :stroke-width="1.8" aria-hidden="true" />
          </button>
        </div>
        <div class="flex-1 overflow-y-auto px-5 py-4 space-y-4">
          <div>
            <label for="cat-name" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">分类名称</label>
            <input id="cat-name" v-model="form.name" autocomplete="off" placeholder="请输入分类名称"
              class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </div>
          <div>
            <label for="cat-slug" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">分类别名（Slug）</label>
            <input id="cat-slug" v-model="form.slug" autocomplete="off" placeholder="例如 linux"
              class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
            <p class="mt-1 text-[11px] text-gray-400 leading-relaxed">用于生成分类访问地址；留空则使用分类名称。</p>
          </div>
          <div>
            <label for="cat-parent" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">上级分类</label>
            <select id="cat-parent" v-model.number="form.parentId"
              class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm">
              <option :value="0">无（顶级分类）</option>
              <option v-for="c in parentOptions" :key="c.id" :value="c.id">{{ c.name }}</option>
            </select>
            <p v-if="editing && blockedParentCount > 0" class="mt-1 text-[11px] text-gray-400 leading-relaxed">
              已禁用自身{{ blockedParentCount > 1 ? '及其子分类' : '' }}，避免出现循环层级。
            </p>
          </div>
          <div>
            <label for="cat-sort" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">排序权重</label>
            <input id="cat-sort" v-model.number="form.sort" type="number"
              class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
            <p class="mt-1 text-[11px] text-gray-400 leading-relaxed">数字越小越靠前；也可以在列表的「⋯」菜单里直接上移/下移。</p>
          </div>
        </div>
        <div class="px-5 py-3 border-t border-gray-200 dark:border-gray-700 flex justify-end gap-2 shrink-0">
          <button type="button" @click="drawerOpen = false" class="px-4 py-2 border rounded-lg text-sm dark:border-gray-600 hover:bg-gray-50 dark:hover:bg-gray-700 transition">取消</button>
          <button type="button" @click="handleSave" :disabled="saving"
            class="px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 disabled:opacity-50 transition">
            {{ saving ? '保存中…' : '保存分类' }}
          </button>
        </div>
      </aside>
    </div>
  </div>
</template>

<script setup lang="ts">
import {
  ArrowDown, ArrowUp, ChevronDown, ChevronRight, Folder, FolderOpen,
  FolderPlus, MoreHorizontal, Pencil, Plus, Search, Trash2, X
} from 'lucide-vue-next'

definePageMeta({ middleware: 'admin', layout: 'admin' })

const { get, post, put, del } = useApi()
const { toast, confirmDialog } = useFeedback()

const categories = ref<any[]>([])
const pending = ref(true)
const keyword = ref('')
/** 折叠的父分类 id 集合（默认全部展开） */
const collapsed = ref<Set<number>>(new Set())
const menuId = ref<number | null>(null)

const drawerOpen = ref(false)
const editing = ref(false)
const saving = ref(false)
const editId = ref<number | null>(null)
const form = reactive({ name: '', slug: '', sort: 0, parentId: 0 as number })

const topCategories = computed(() => categories.value.filter((c: any) => !c.parentId || c.parentId === 0))

const childrenMap = computed(() => {
  const map = new Map<number, any[]>()
  for (const c of categories.value) {
    const pid = c.parentId || 0
    if (!pid) continue
    if (!map.has(pid)) map.set(pid, [])
    map.get(pid)!.push(c)
  }
  for (const list of map.values()) list.sort((a, b) => (a.sort ?? 0) - (b.sort ?? 0) || a.id - b.id)
  return map
})

function childrenOf(id: number): any[] {
  return childrenMap.value.get(id) || []
}

/** 关联文章 = 各分类「直属」已发布文章数之和（不含重复统计子分类） */
const relatedTotal = computed(() => {
  if (categories.value.every((c: any) => c.directArticleCount === undefined || c.directArticleCount === null)) {
    // 兼容旧后端：没有直属数时退回父分类的含子分类总数，避免显示 0
    return topCategories.value.reduce((sum: number, c: any) => sum + (c.articleCount || 0), 0)
  }
  return categories.value.reduce((sum: number, c: any) => sum + (c.directArticleCount || 0), 0)
})

/** 展平后的可见行：父分类 + 未折叠时的子分类（支持任意层级，按 depth 缩进） */
const visibleRows = computed(() => {
  const kw = keyword.value.trim().toLowerCase()
  const match = (c: any) => String(c.name || '').toLowerCase().includes(kw) || String(c.slug || '').toLowerCase().includes(kw)

  /**
   * 返回该节点及其可见子孙的行数组；整支都不该出现时返回 null。
   * force = 祖先已命中（搜索时父级命中则整支展示）；搜索态下一律展开，避免命中的子分类被折叠藏起来。
   */
  const build = (node: any, depth: number, force: boolean): any[] | null => {
    const selfMatch = !kw || match(node)
    const children = childrenOf(node.id)
    const childForce = force || (!!kw && selfMatch)
    const childRows: any[] = []
    let anyChildVisible = false
    for (const child of children) {
      const sub = build(child, depth + 1, childForce)
      if (sub) { anyChildVisible = true; childRows.push(...sub) }
    }
    if (!force && !selfMatch && !anyChildVisible) return null
    const expanded = kw ? true : !collapsed.value.has(node.id)
    const self = { ...node, depth, childCount: children.length }
    return expanded ? [self, ...childRows] : [self]
  }

  const rows: any[] = []
  for (const top of topCategories.value) {
    const sub = build(top, 0, false)
    if (sub) rows.push(...sub)
  }
  return rows
})

/** 有子分类的父分类数量（决定是否显示「展开全部/收起全部」） */
const collapsibleCount = computed(() => topCategories.value.filter((c: any) => childrenOf(c.id).length > 0).length)
const allCollapsed = computed(() => collapsibleCount.value > 0
  && topCategories.value.every((c: any) => !childrenOf(c.id).length || collapsed.value.has(c.id)))

function toggle(id: number) {
  const next = new Set(collapsed.value)
  if (next.has(id)) next.delete(id)
  else next.add(id)
  collapsed.value = next
}

function toggleAll() {
  if (allCollapsed.value) {
    collapsed.value = new Set()
    return
  }
  collapsed.value = new Set(topCategories.value.filter((c: any) => childrenOf(c.id).length > 0).map((c: any) => c.id))
}

function openMenu(id: number) {
  menuId.value = menuId.value === id ? null : id
}

function siblingsOf(row: any): any[] {
  return (row.parentId ? childrenOf(row.parentId) : topCategories.value)
    .slice()
    .sort((a: any, b: any) => (a.sort ?? 0) - (b.sort ?? 0) || a.id - b.id)
}

function canMove(row: any, dir: -1 | 1): boolean {
  const sibs = siblingsOf(row)
  const idx = sibs.findIndex((s: any) => s.id === row.id)
  return idx >= 0 && idx + dir >= 0 && idx + dir < sibs.length
}

/** 上移/下移：与相邻同级分类交换 sort，两次 PUT（复用既有更新接口，不新增写接口） */
async function moveSibling(row: any, dir: -1 | 1) {
  menuId.value = null
  if (!canMove(row, dir)) return
  const sibs = siblingsOf(row)
  const idx = sibs.findIndex((s: any) => s.id === row.id)
  const other = sibs[idx + dir]
  const a = row.sort ?? 0
  const b = other.sort ?? 0
  // 同级 sort 相同时不能直接互换（换完还是相等），给当前行一个比相邻更靠前/靠后的值
  const nextA = a === b ? b + dir : b
  const nextB = a === b ? b : a
  try {
    const payload = (c: any, sort: number) => ({ name: c.name, slug: c.slug, parentId: c.parentId || 0, sort })
    const r1 = await put<any>(`/category/${row.id}`, payload(row, nextA))
    if (r1 && r1.code !== 200) { toast(r1.message || '排序失败', 'error'); return }
    if (a !== b) {
      const r2 = await put<any>(`/category/${other.id}`, payload(other, nextB))
      if (r2 && r2.code !== 200) { toast(r2.message || '排序失败', 'error'); return }
    }
    await fetchList()
  } catch (e: any) {
    toast('排序失败: ' + (e.message || '未知错误'), 'error')
  }
}

async function fetchList() {
  pending.value = true
  try {
    const res = await get<any>('/category/list')
    if (res.code === 200) categories.value = res.data || []
  } finally {
    pending.value = false
  }
}

/** 编辑时不能把上级选成自己或自己的子孙（后端也会再校验一次） */
const descendantIds = computed<Set<number>>(() => {
  const ids = new Set<number>()
  if (!editing.value || editId.value == null) return ids
  const stack = [editId.value]
  while (stack.length) {
    const cur = stack.pop() as number
    if (ids.has(cur)) continue
    ids.add(cur)
    for (const child of childrenOf(cur)) stack.push(child.id)
  }
  return ids
})
const parentOptions = computed(() => topCategories.value.filter((c: any) => !descendantIds.value.has(c.id)))
const blockedParentCount = computed(() => (editing.value ? descendantIds.value.size : 0))

function openCreate(parentId = 0) {
  menuId.value = null
  editing.value = false
  editId.value = null
  form.name = ''
  form.slug = ''
  form.sort = 0
  form.parentId = parentId
  drawerOpen.value = true
}

function openEdit(row: any) {
  menuId.value = null
  editing.value = true
  editId.value = row.id
  form.name = row.name
  form.slug = row.slug || ''
  form.sort = row.sort ?? 0
  form.parentId = row.parentId || 0
  drawerOpen.value = true
}

async function handleSave() {
  if (saving.value) return
  if (!form.name.trim()) {
    toast('分类名不能为空', 'error')
    return
  }
  saving.value = true
  try {
    // 同样要判 body.code：后端业务失败是 HTTP 200 + code!=200，不判就会误报「保存成功」
    const res = editing.value
      ? await put<any>(`/category/${editId.value}`, form)
      : await post<any>('/category', form)
    if (res && res.code !== 200) {
      toast('保存失败: ' + (res.message || '未知错误'), 'error')
      return
    }
    drawerOpen.value = false
    toast('保存成功', 'success')
    fetchList()
  } catch (e: any) {
    toast('保存失败: ' + (e.message || '未知错误'), 'error')
  } finally {
    saving.value = false
  }
}

async function handleDelete(row: any) {
  menuId.value = null
  const ok = await confirmDialog(`确定删除分类「${row.name}」吗？其下【所有子分类会一并级联删除】，这些分类下的文章会变为「未建档文章」。此操作不可撤销。`)
  if (!ok) return
  try {
    // 注意：后端业务失败返回的是 HTTP 200 + body.code !== 200（useApi 只对 HTTP 错误抛异常），
    // 所以这里必须自己判 code —— 否则「内置分类不可删除」会被误报成「删除成功」。
    const res = await del<any>(`/category/${row.id}`)
    if (res && res.code !== 200) {
      toast(res.message || '删除失败', 'error')
      return
    }
    const removed = typeof res?.data === 'number' ? res.data : 1
    toast(removed > 1 ? `删除成功（含 ${removed - 1} 个子分类）` : '删除成功', 'success')
    fetchList()
  } catch (e: any) {
    toast('删除失败: ' + (e.message || '未知错误'), 'error')
  }
}

function onKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape') {
    if (drawerOpen.value) drawerOpen.value = false
    else if (menuId.value) menuId.value = null
  }
}

onMounted(() => window.addEventListener('keydown', onKeydown))
onBeforeUnmount(() => window.removeEventListener('keydown', onKeydown))

fetchList()
</script>
