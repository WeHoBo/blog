<template>
  <div>
    <AdminPageHeader class="mb-6">
      <button @click="openDialog()" class="inline-flex items-center gap-1.5 px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 transition">
        <Plus :size="16" :stroke-width="2" aria-hidden="true" />添加标签
      </button>
    </AdminPageHeader>

    <!-- 标签库 + 紧凑列表（2026-12-20）：标签是关键词集合，不做树形，按使用次数排序 -->
    <div class="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-100 dark:border-gray-700">
      <div class="p-5 border-b border-gray-100 dark:border-gray-700 space-y-4 rounded-t-xl">
        <div class="grid grid-cols-3 gap-4">
          <div>
            <p class="text-xs text-gray-400">标签总数</p>
            <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ pending ? '—' : tags.length }}</p>
          </div>
          <div>
            <p class="text-xs text-gray-400">已使用</p>
            <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ pending ? '—' : usedCount }}</p>
          </div>
          <div>
            <p class="text-xs text-gray-400">关联文章</p>
            <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ pending ? '—' : relatedTotal }}</p>
          </div>
        </div>
        <div class="relative max-w-xs">
          <Search :size="15" :stroke-width="1.8" class="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none" aria-hidden="true" />
          <input v-model="keyword" type="search" placeholder="搜索标签名称或别名" aria-label="搜索标签名称或别名"
            class="w-full h-9 pl-9 pr-3 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
        </div>
      </div>

      <div class="flex items-center justify-between px-5 py-2.5 text-xs text-gray-400 bg-gray-50/70 dark:bg-gray-700/30 border-b border-gray-100 dark:border-gray-700">
        <span>全部标签</span>
        <span>按使用次数排序</span>
      </div>

      <div v-if="pending" class="py-10 text-center text-sm text-gray-400">加载中...</div>
      <div v-else-if="!visibleTags.length" class="py-10 text-center text-sm text-gray-400">
        {{ keyword ? '没有匹配的标签' : '还没有标签，点右上角「添加标签」开始' }}
      </div>
      <div v-else class="divide-y divide-gray-100 dark:divide-gray-700">
        <div v-for="t in visibleTags" :key="t.id"
          class="flex items-center justify-between gap-3 px-5 py-2.5 hover:bg-gray-50 dark:hover:bg-gray-700/30 transition-colors last:rounded-b-xl">
          <div class="flex items-center gap-2 min-w-0">
            <span class="shrink-0 px-2.5 py-1 rounded-lg bg-primary-50 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300 text-sm font-medium">{{ t.name }}</span>
            <span v-if="t.slug && t.slug !== t.name" class="truncate text-xs text-gray-400">/{{ t.slug }}</span>
          </div>
          <div class="flex items-center gap-2 shrink-0">
            <span class="text-sm text-gray-600 dark:text-gray-300 tabular-nums">{{ t.articleCount || 0 }} 篇文章</span>
            <div class="relative">
              <button type="button" @click.stop="openMenu(t.id)"
                class="inline-flex items-center justify-center w-8 h-8 rounded-lg text-gray-400 hover:text-gray-600 dark:hover:text-gray-200 hover:bg-gray-200/60 dark:hover:bg-gray-600/40 transition"
                :aria-label="`${t.name} 的更多操作`" aria-haspopup="menu" :aria-expanded="menuId === t.id">
                <MoreHorizontal :size="18" :stroke-width="1.8" aria-hidden="true" />
              </button>
              <div v-if="menuId === t.id" role="menu"
                class="absolute right-0 top-full mt-1 z-20 w-40 py-1 rounded-lg bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-600 shadow-lg text-sm">
                <NuxtLink v-if="(t.articleCount || 0) > 0" :to="`/tag/${encodeURIComponent(t.slug || t.id)}`" target="_blank" rel="noopener"
                  role="menuitem" class="px-3 py-1.5 text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 flex items-center gap-2"
                  @click="menuId = null">
                  <ExternalLink :size="14" :stroke-width="1.8" aria-hidden="true" />查看文章
                </NuxtLink>
                <span v-else class="px-3 py-1.5 text-gray-300 dark:text-gray-600 flex items-center gap-2 cursor-not-allowed" title="还没有文章使用这个标签">
                  <ExternalLink :size="14" :stroke-width="1.8" aria-hidden="true" />查看文章
                </span>
                <button type="button" role="menuitem" @click="openDialog(t)"
                  class="w-full px-3 py-1.5 text-left text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 flex items-center gap-2">
                  <Pencil :size="14" :stroke-width="1.8" aria-hidden="true" />编辑
                </button>
                <div class="my-1 border-t border-gray-100 dark:border-gray-700"></div>
                <button type="button" role="menuitem" @click="handleDelete(t)"
                  class="w-full px-3 py-1.5 text-left text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 flex items-center gap-2">
                  <Trash2 :size="14" :stroke-width="1.8" aria-hidden="true" />删除
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div class="px-5 py-3 border-t border-gray-100 dark:border-gray-700 text-xs text-gray-400 flex items-center justify-between flex-wrap gap-2">
        <span>共 {{ tags.length }} 个标签</span>
        <span>已使用 {{ usedCount }} 个 · 未使用 {{ tags.length - usedCount }} 个</span>
      </div>
    </div>

    <div v-if="menuId" class="fixed inset-0 z-10" aria-hidden="true" @click="menuId = null"></div>

    <!-- 标签新增/编辑用小弹窗（字段少，不需要抽屉） -->
    <div v-if="dialogVisible" class="fixed inset-0 bg-black/50 flex items-center justify-center z-50 px-4" role="dialog" aria-modal="true" aria-labelledby="tag-dialog-title" @click.self="dialogVisible = false">
      <div class="bg-white dark:bg-gray-800 rounded-xl shadow-lg p-5 w-full max-w-sm">
        <h2 id="tag-dialog-title" class="text-base font-bold mb-4">{{ editing ? '编辑标签' : '添加标签' }}</h2>
        <div class="space-y-3">
          <div>
            <label for="tag-name" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">标签名称</label>
            <input id="tag-name" v-model="dialogForm.name" autocomplete="off" placeholder="例如 AI" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </div>
          <div>
            <label for="tag-slug" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">标签别名（Slug）</label>
            <input id="tag-slug" v-model="dialogForm.slug" autocomplete="off" placeholder="例如 ai" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
            <p class="mt-1 text-[11px] text-gray-400">用于生成标签访问地址；留空则使用标签名称。</p>
          </div>
        </div>
        <div class="flex justify-end gap-2 mt-5">
          <button type="button" @click="dialogVisible = false" class="px-4 py-2 border rounded-lg text-sm dark:border-gray-600 hover:bg-gray-50 dark:hover:bg-gray-700 transition">取消</button>
          <button type="button" @click="handleSave" :disabled="saving" class="px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 disabled:opacity-50 transition">
            {{ saving ? '保存中…' : '保存标签' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ExternalLink, MoreHorizontal, Pencil, Plus, Search, Trash2 } from 'lucide-vue-next'

definePageMeta({ middleware: 'admin', layout: 'admin' })

const { get, post, put, del } = useApi()
const { toast, confirmDialog } = useFeedback()
const tags = ref<any[]>([])
const pending = ref(true)
const keyword = ref('')
const menuId = ref<number | null>(null)
const dialogVisible = ref(false)
const editing = ref(false)
const saving = ref(false)
const editId = ref<number | null>(null)
const dialogForm = reactive({ name: '', slug: '' })

const usedCount = computed(() => tags.value.filter((t: any) => (t.articleCount || 0) > 0).length)
const relatedTotal = computed(() => tags.value.reduce((sum: number, t: any) => sum + (t.articleCount || 0), 0))

const visibleTags = computed(() => {
  const kw = keyword.value.trim().toLowerCase()
  return tags.value
    .filter((t: any) => !kw || String(t.name || '').toLowerCase().includes(kw) || String(t.slug || '').toLowerCase().includes(kw))
    .slice()
    .sort((a: any, b: any) => (b.articleCount || 0) - (a.articleCount || 0) || String(a.name || '').localeCompare(String(b.name || ''), 'zh'))
})

function openMenu(id: number) {
  menuId.value = menuId.value === id ? null : id
}

async function fetchList() {
  pending.value = true
  try {
    const res = await get<any>('/tag/list')
    if (res.code === 200) tags.value = res.data || []
  } finally {
    pending.value = false
  }
}

function openDialog(row?: any) {
  menuId.value = null
  if (row) {
    editing.value = true; editId.value = row.id
    dialogForm.name = row.name; dialogForm.slug = row.slug || ''
  } else {
    editing.value = false; editId.value = null
    dialogForm.name = ''; dialogForm.slug = ''
  }
  dialogVisible.value = true
}

async function handleSave() {
  if (saving.value) return
  if (!dialogForm.name.trim()) {
    toast('标签名不能为空', 'error')
    return
  }
  saving.value = true
  try {
    // 后端业务失败是 HTTP 200 + body.code!=200，必须自判 code
    const res = editing.value
      ? await put<any>(`/tag/${editId.value}`, dialogForm)
      : await post<any>('/tag', dialogForm)
    if (res && res.code !== 200) {
      toast('保存失败: ' + (res.message || '未知错误'), 'error')
      return
    }
    dialogVisible.value = false
    toast('保存成功', 'success')
    fetchList()
  } catch (e: any) {
    toast('保存失败: ' + (e.message || '未知错误'), 'error')
  } finally {
    saving.value = false
  }
}

async function handleDelete(t: any) {
  menuId.value = null
  if (!(await confirmDialog(`确定删除标签「${t.name}」吗？文章上的该标签关联也会一并移除。`))) return
  try {
    const res = await del<any>(`/tag/${t.id}`)
    if (res && res.code !== 200) {
      toast(res.message || '删除失败', 'error')
      return
    }
    toast('删除成功', 'success')
    fetchList()
  } catch (e: any) {
    toast('删除失败: ' + (e.message || '未知错误'), 'error')
  }
}

function onKeydown(e: KeyboardEvent) {
  if (e.key !== 'Escape') return
  if (dialogVisible.value) dialogVisible.value = false
  else if (menuId.value) menuId.value = null
}

onMounted(() => window.addEventListener('keydown', onKeydown))
onBeforeUnmount(() => window.removeEventListener('keydown', onKeydown))

fetchList()
</script>
