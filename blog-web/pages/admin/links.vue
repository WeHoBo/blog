<template>
  <div>
    <AdminPageHeader class="mb-6">
      <button @click="openDialog()" class="inline-flex items-center gap-1.5 px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 transition">
        <Plus :size="16" :stroke-width="2" aria-hidden="true" />添加友链
      </button>
    </AdminPageHeader>

    <!-- 友链是「站点名片」：信息短、数量少，2026-12-20 从 6 列表格改成卡片墙 -->
    <div v-if="!links.length" class="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-100 dark:border-gray-700 py-12 text-center text-sm text-gray-400">
      还没有友链，点右上角「添加友链」开始
    </div>
    <div v-else class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-4">
      <article v-for="l in links" :key="l.id"
        class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-4 flex flex-col gap-3 hover:shadow-md transition-shadow">
        <div class="flex items-start gap-3 min-w-0">
          <span class="w-10 h-10 rounded-lg overflow-hidden shrink-0 bg-primary-50 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300 text-sm font-medium flex items-center justify-center" aria-hidden="true">
            <img v-if="l.avatar" :src="l.avatar" alt="" class="w-full h-full object-cover" loading="lazy" />
            <template v-else>{{ initialOf(l) }}</template>
          </span>
          <div class="min-w-0 flex-1">
            <div class="flex items-center gap-2">
              <h3 class="font-semibold text-gray-900 dark:text-gray-100 truncate">{{ l.name }}</h3>
              <span class="shrink-0 text-[11px] px-1.5 py-0.5 rounded"
                :class="l.status === 1 ? 'bg-green-50 dark:bg-green-900/30 text-green-600 dark:text-green-400' : 'bg-gray-100 dark:bg-gray-700 text-gray-500 dark:text-gray-400'">
                {{ l.status === 1 ? '显示' : '隐藏' }}
              </span>
            </div>
            <a :href="l.url" target="_blank" rel="noopener noreferrer"
              class="mt-0.5 flex items-center gap-1 text-xs text-gray-400 hover:text-primary-600 transition min-w-0">
              <span class="truncate">{{ l.url }}</span>
              <ExternalLink :size="11" :stroke-width="1.8" class="shrink-0" aria-hidden="true" />
            </a>
          </div>
        </div>
        <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed line-clamp-2 min-h-[2rem]">{{ l.description || '暂无描述' }}</p>
        <div class="mt-auto pt-2.5 border-t border-gray-100 dark:border-gray-700 flex items-center justify-between">
          <span class="text-[11px] text-gray-400 tabular-nums">排序 {{ l.sort ?? 0 }}</span>
          <div class="flex items-center gap-1">
            <button @click="openDialog(l)" class="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-xs text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700 transition">
              <Pencil :size="13" :stroke-width="1.8" aria-hidden="true" />编辑
            </button>
            <button @click="handleDelete(l.id)" class="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-xs text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 transition">
              <Trash2 :size="13" :stroke-width="1.8" aria-hidden="true" />删除
            </button>
          </div>
        </div>
      </article>
    </div>

    <div v-if="dialogVisible" class="fixed inset-0 bg-black/50 flex items-center justify-center z-50 px-4" role="dialog" aria-modal="true" aria-labelledby="link-dialog-title" @click.self="dialogVisible = false">
      <div class="bg-white dark:bg-gray-800 rounded-xl shadow-lg p-5 w-full max-w-md">
        <h2 id="link-dialog-title" class="text-base font-bold mb-4">{{ editing ? '编辑友链' : '添加友链' }}</h2>
        <div class="space-y-3">
          <div>
            <label for="link-name" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">名称 <span class="text-red-500">*</span></label>
            <input id="link-name" v-model="dialogForm.name" autocomplete="off" placeholder="站点名称" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </div>
          <div>
            <label for="link-url" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">链接 URL <span class="text-red-500">*</span></label>
            <input id="link-url" v-model="dialogForm.url" autocomplete="off" placeholder="https://example.com" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </div>
          <div>
            <label for="link-avatar" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">头像 URL（可选）</label>
            <input id="link-avatar" v-model="dialogForm.avatar" autocomplete="off" placeholder="https://..." class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </div>
          <div>
            <label for="link-desc" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">描述（可选）</label>
            <input id="link-desc" v-model="dialogForm.description" autocomplete="off" placeholder="一句话介绍" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </div>
          <div class="flex gap-3">
            <div class="flex-1">
              <label for="link-sort" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">排序</label>
              <input id="link-sort" v-model.number="dialogForm.sort" type="number" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
            </div>
            <div class="flex-1">
              <label for="link-status" class="block text-xs text-gray-500 dark:text-gray-400 mb-1">状态</label>
              <select id="link-status" v-model.number="dialogForm.status" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm">
                <option :value="1">显示</option>
                <option :value="0">隐藏</option>
              </select>
            </div>
          </div>
        </div>
        <div class="flex justify-end gap-2 mt-5">
          <button @click="dialogVisible = false" class="px-4 py-2 border rounded-lg text-sm dark:border-gray-600 hover:bg-gray-50 dark:hover:bg-gray-700 transition">取消</button>
          <button @click="handleSave" :disabled="saving" class="px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 disabled:opacity-50 transition">
            {{ saving ? '保存中…' : '保存友链' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ExternalLink, Pencil, Plus, Trash2 } from 'lucide-vue-next'

definePageMeta({ middleware: 'admin', layout: 'admin' })

const { get, post, put, del } = useApi()
const { toast, confirmDialog } = useFeedback()
const links = ref<any[]>([])
const dialogVisible = ref(false)
const editing = ref(false)
const saving = ref(false)
const editId = ref<number | null>(null)
const dialogForm = reactive({ name: '', url: '', avatar: '', description: '', sort: 0, status: 1 })

function initialOf(l: any) {
  return String(l.name || '?').trim().slice(0, 1).toUpperCase() || '?'
}

async function fetchList() {
  try {
    const res = await get<any>('/friend-link/admin/list')
    if (res.code !== 200) throw new Error(res.message || '读取友链失败')
    links.value = res.data || []
  } catch (e: any) {
    toast(e.message || '读取友链失败', 'error')
  }
}

function openDialog(row?: any) {
  if (row) {
    editing.value = true; editId.value = row.id
    dialogForm.name = row.name; dialogForm.url = row.url; dialogForm.avatar = row.avatar || ''
    dialogForm.description = row.description || ''; dialogForm.sort = row.sort; dialogForm.status = row.status
  } else {
    editing.value = false; editId.value = null
    dialogForm.name = ''; dialogForm.url = ''; dialogForm.avatar = ''; dialogForm.description = ''; dialogForm.sort = 0; dialogForm.status = 1
  }
  dialogVisible.value = true
}

async function handleSave() {
  if (saving.value) return
  if (!dialogForm.name.trim() || !dialogForm.url.trim()) {
    toast('名称与链接不能为空', 'error')
    return
  }
  saving.value = true
  try {
    const res = editing.value
      ? await put<any>(`/friend-link/${editId.value}`, dialogForm)
      : await post<any>('/friend-link', dialogForm)
    if (res.code !== 200) throw new Error(res.message || '保存失败')
    dialogVisible.value = false
    toast('保存成功', 'success')
    fetchList()
  } catch (e: any) {
    toast('保存失败: ' + (e.message || '未知错误'), 'error')
  } finally {
    saving.value = false
  }
}

async function handleDelete(id: number) {
  if (!(await confirmDialog('确定删除这条友链？'))) return
  try {
    const res = await del<any>(`/friend-link/${id}`)
    if (res.code !== 200) throw new Error(res.message || '删除失败')
    toast('删除成功', 'success')
    fetchList()
  } catch (e: any) {
    toast('删除失败: ' + (e.message || '未知错误'), 'error')
  }
}

function onKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape' && dialogVisible.value) dialogVisible.value = false
}
onMounted(() => window.addEventListener('keydown', onKeydown))
onBeforeUnmount(() => window.removeEventListener('keydown', onKeydown))

fetchList()
</script>
