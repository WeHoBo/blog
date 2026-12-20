<template>
  <div>
    <AdminPageHeader class="mb-4">
      <button @click="openDialog()" class="px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 transition">
        新建系列
      </button>
    </AdminPageHeader>

    <p class="text-xs text-gray-500 dark:text-gray-400 mb-4 leading-relaxed">
      系列只负责把已发布的文章归组：删掉系列只会解散分组，文章本身不会被删除。
      「精品系列」会出现在首页精选轮播里（仅超级管理员可设置）。
      给文章分配系列可在「文章管理」里勾选后批量设置，或在编辑器里选择。
    </p>

    <div v-if="pending" class="text-center py-10 text-gray-400">加载中...</div>

    <div v-else-if="loadError" class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-8 text-center text-sm text-gray-500">
      {{ loadError }}
      <button class="underline ml-2 text-primary-600" @click="refresh()">重试</button>
    </div>

    <!-- 系列是「内容合集」：封面 + 简介 + 篇数更像专辑，2026-12-20 从表格改成卡片 -->
    <div v-else-if="!series.length" class="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-100 dark:border-gray-700 py-12 text-center text-sm text-gray-400">
      还没有系列，点右上角「新建系列」或去文章管理批量加入
    </div>
    <div v-else class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-4">
      <article v-for="s in series" :key="s.id"
        class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm overflow-hidden flex flex-col hover:shadow-md transition-shadow">
        <div class="relative aspect-[16/9] bg-gray-100 dark:bg-gray-700">
          <img v-if="s.cover" :src="ossImage(s.cover, { w: 480 })" :alt="s.name" class="w-full h-full object-cover" loading="lazy" />
          <div v-else class="w-full h-full flex items-center justify-center text-gray-300 dark:text-gray-600" aria-hidden="true">
            <Library :size="30" :stroke-width="1.5" />
          </div>
          <span v-if="isFeatured(s)" class="absolute left-2 top-2 px-2 py-0.5 rounded-md bg-primary-600/90 text-white text-[11px]">精品系列</span>
        </div>
        <div class="p-4 flex flex-col gap-2 flex-1">
          <div class="flex items-start justify-between gap-2">
            <NuxtLink v-if="s.count > 0" :to="seriesPath(s)" class="font-semibold text-gray-900 dark:text-gray-100 hover:text-primary-600 transition truncate">{{ s.name }}</NuxtLink>
            <span v-else class="font-semibold text-gray-900 dark:text-gray-100 truncate">{{ s.name }}</span>
            <span class="shrink-0 text-xs text-gray-500 dark:text-gray-400 tabular-nums">{{ s.count || 0 }} 篇</span>
          </div>
          <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed line-clamp-2 min-h-[2rem]">{{ s.description || '暂无简介' }}</p>
          <p class="text-[11px] text-gray-400 truncate">/series/{{ s.slug || s.id }} · 更新 {{ (s.updatedAt || s.createTime || '').substring(0, 10) }}</p>
          <div class="mt-auto pt-2.5 border-t border-gray-100 dark:border-gray-700 flex items-center gap-1 flex-wrap">
            <button @click="openMembers(s)" class="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-xs text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700 transition">
              <ListOrdered :size="13" :stroke-width="1.8" aria-hidden="true" />文章/排序
            </button>
            <button @click="openDialog(s)" class="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-xs text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700 transition">
              <Pencil :size="13" :stroke-width="1.8" aria-hidden="true" />编辑
            </button>
            <button @click="handleDelete(s)" class="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-xs text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 transition">
              <Trash2 :size="13" :stroke-width="1.8" aria-hidden="true" />删除
            </button>
            <button v-if="isSuper" type="button" @click="toggleFeatured(s)"
              class="ml-auto text-xs hover:underline"
              :class="isFeatured(s) ? 'text-primary-600 dark:text-primary-400' : 'text-gray-400'">
              {{ isFeatured(s) ? '取消精品' : '设为精品' }}
            </button>
            <span v-else-if="isFeatured(s)" class="ml-auto text-[11px] text-primary-600 dark:text-primary-400">精品</span>
          </div>
        </div>
      </article>
    </div>

    <!-- 系列成员 / 手动排序：不点「保存顺序」就只改本地，不落库 -->
    <div v-if="membersVisible" class="fixed inset-0 bg-black/50 flex items-center justify-center z-50 px-4" @click.self="membersVisible = false">
      <div class="bg-white dark:bg-gray-800 rounded-xl shadow-lg p-6 w-full max-w-xl max-h-[85vh] flex flex-col">
        <div class="flex items-start justify-between gap-3 mb-1">
          <h2 class="text-lg font-bold">系列成员 · {{ membersTarget?.name }}</h2>
          <button type="button" @click="membersVisible = false" class="text-gray-400 hover:text-gray-600 text-sm" aria-label="关闭">✕</button>
        </div>
        <p class="text-xs text-gray-500 mb-3 leading-relaxed">
          上下移动调整系列内顺序（保存后优先于发布时间排序）；没参与排序的文章按发布时间升序排在后面。
          移出系列不会删除文章。
        </p>
        <div class="flex-1 overflow-y-auto border rounded dark:border-gray-700 divide-y dark:divide-gray-700">
          <p v-if="membersLoading" class="px-4 py-8 text-center text-sm text-gray-400">加载中...</p>
          <p v-else-if="membersError" class="px-4 py-8 text-center text-sm text-gray-500">
            {{ membersError }} <button class="underline text-primary-600" @click="membersTarget && loadMembers(membersTarget.id)">重试</button>
          </p>
          <p v-else-if="!members.length" class="px-4 py-8 text-center text-sm text-gray-400">这个系列还没有文章，去「文章管理」勾选后批量加入</p>
          <template v-else>
            <div v-for="(m, i) in members" :key="m.id" class="flex items-center gap-2 px-3 py-2 text-sm">
              <span class="w-6 flex-shrink-0 text-xs text-gray-400 tabular-nums">{{ i + 1 }}</span>
              <span class="flex-1 min-w-0">
                <span class="block truncate">{{ m.title }}</span>
                <span class="block text-[11px] text-gray-400">{{ statusLabel(m.status) }}<template v-if="m.seriesOrder != null"> · 已手动排序 #{{ m.seriesOrder }}</template></span>
              </span>
              <button type="button" @click="moveMember(i, -1)" :disabled="i === 0" aria-label="上移"
                class="px-1.5 py-1 border rounded text-xs disabled:opacity-30 dark:border-gray-600">↑</button>
              <button type="button" @click="moveMember(i, 1)" :disabled="i === members.length - 1" aria-label="下移"
                class="px-1.5 py-1 border rounded text-xs disabled:opacity-30 dark:border-gray-600">↓</button>
              <button type="button" @click="removeMember(m)" class="text-red-500 hover:underline text-xs">移出</button>
            </div>
          </template>
        </div>
        <div class="flex justify-end gap-2 mt-4">
          <button @click="membersVisible = false" class="px-4 py-2 border rounded text-sm dark:border-gray-600">关闭</button>
          <button @click="saveOrder" :disabled="membersSaving || membersLoading || !members.length"
            class="px-4 py-2 bg-primary-600 text-white rounded text-sm hover:bg-primary-700 disabled:opacity-50 transition">
            {{ membersSaving ? '保存中…' : '保存顺序' }}
          </button>
        </div>
      </div>
    </div>

    <div v-if="dialogVisible" class="fixed inset-0 bg-black/50 flex items-center justify-center z-50 px-4" @click.self="dialogVisible = false">
      <div class="bg-white dark:bg-gray-800 rounded-xl shadow-lg p-6 w-full max-w-md">
        <h2 class="text-lg font-bold mb-4">{{ editing ? '编辑系列' : '新建系列' }}</h2>
        <div class="space-y-3">
          <label class="block">
            <span class="text-xs text-gray-500">名称 <span class="text-red-500">*</span></span>
            <input v-model="dialogForm.name" placeholder="例如：英语系列" aria-label="系列名称"
              class="mt-1 w-full px-3 py-2 border rounded dark:bg-gray-700 dark:border-gray-600" />
          </label>
          <label class="block">
            <span class="text-xs text-gray-500">别名（URL 用，留空自动生成 series-&lt;id&gt;）</span>
            <input v-model="dialogForm.slug" placeholder="例如：english" aria-label="系列别名"
              class="mt-1 w-full px-3 py-2 border rounded dark:bg-gray-700 dark:border-gray-600" />
            <span class="block mt-1 text-[11px] text-gray-400">只能用字母、数字、点、下划线、短横线，系列页地址为 /series/别名</span>
          </label>
          <label class="block">
            <span class="text-xs text-gray-500">简介</span>
            <textarea v-model="dialogForm.description" rows="3" placeholder="这个系列讲什么（可选）" aria-label="系列简介"
              class="mt-1 w-full px-3 py-2 border rounded dark:bg-gray-700 dark:border-gray-600 text-sm" />
          </label>
          <label class="block">
            <span class="text-xs text-gray-500">封面图（可选，可从本地电脑选择图片上传）</span>
            <div class="mt-1 flex gap-2">
              <input v-model="dialogForm.cover" placeholder="https://... 或点右侧选择本地图片" aria-label="系列封面"
                class="flex-1 min-w-0 px-3 py-2 border rounded dark:bg-gray-700 dark:border-gray-600 text-sm" />
              <label class="px-3 py-2 border-2 border-dashed rounded-lg text-xs cursor-pointer hover:border-primary-500 hover:text-primary-500 whitespace-nowrap flex items-center">
                <input type="file" accept="image/*" class="hidden" @change="uploadCover" :disabled="coverUploading" />
                {{ coverUploading ? '上传中…' : '选择图片' }}
              </label>
            </div>
            <img v-if="dialogForm.cover" :src="ossImage(dialogForm.cover, { w: 480 })" alt="系列封面预览"
              class="mt-2 h-28 w-full object-cover rounded-lg border dark:border-gray-700" />
          </label>
        </div>
        <div class="flex justify-end gap-2 mt-5">
          <button @click="dialogVisible = false" class="px-4 py-2 border rounded text-sm dark:border-gray-600">取消</button>
          <button @click="handleSave" :disabled="saving" class="px-4 py-2 bg-primary-600 text-white rounded text-sm hover:bg-primary-700 disabled:opacity-50 transition">
            {{ saving ? '保存中…' : '保存' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { Library, ListOrdered, Pencil, Trash2 } from 'lucide-vue-next'
import { seriesPath } from '~/utils/series'
import { ossImage } from '~/utils/image'

definePageMeta({ middleware: 'admin', layout: 'admin' })

const { get, post, put, del } = useApi()
const { toast, confirmDialog } = useFeedback()
const { uploadWithProgress, compressImage } = useUpload()
const isSuper = useIsSuper()
const purgeCache = usePurgeCache()

const { data, pending, error, refresh } = await useAsyncData('admin-series-list', async () => {
  const res = await get<any>('/admin/series')
  if (res?.code !== 200) throw new Error(res?.message || '读取系列失败')
  return (res.data || []) as any[]
})
const series = computed<any[]>(() => data.value || [])
const loadError = computed(() => (error.value ? '系列读取失败，请稍后重试。' : ''))

function isFeatured(s: any) {
  return s?.isFeatured === 1 || s?.isFeatured === true
}

async function purgeQuietly() {
  try { await purgeCache() } catch { /* 清缓存失败不影响本次操作结果 */ }
}

/* ---------------- 新建 / 编辑 ---------------- */
const dialogVisible = ref(false)
const editing = ref(false)
const saving = ref(false)
const editId = ref<number | null>(null)
const dialogForm = reactive({ name: '', slug: '', description: '', cover: '' })
const coverUploading = ref(false)

/** 本地选图 → 压缩（超过 1MB 才压）→ 走既有 /api/upload 上传到 OSS → 回填封面地址 */
async function uploadCover(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return
  if (!file.type.startsWith('image/')) {
    toast('请选择图片文件', 'error')
    input.value = ''
    return
  }
  coverUploading.value = true
  try {
    const compressed = await compressImage(file)
    dialogForm.cover = await uploadWithProgress(compressed)
    toast('封面上传成功', 'success')
  } catch (err: any) {
    toast('封面上传失败: ' + (err.message || '未知错误'), 'error')
  } finally {
    coverUploading.value = false
    input.value = ''
  }
}

function openDialog(row?: any) {
  if (row) {
    editing.value = true
    editId.value = row.id
    dialogForm.name = row.name || ''
    dialogForm.slug = row.slug || ''
    dialogForm.description = row.description || ''
    dialogForm.cover = row.cover || ''
  } else {
    editing.value = false
    editId.value = null
    dialogForm.name = ''
    dialogForm.slug = ''
    dialogForm.description = ''
    dialogForm.cover = ''
  }
  dialogVisible.value = true
}

async function handleSave() {
  if (saving.value) return
  if (coverUploading.value) {
    toast('封面正在上传，请稍候再保存', 'info')
    return
  }
  const name = dialogForm.name.trim()
  if (!name) {
    toast('系列名称不能为空', 'error')
    return
  }
  saving.value = true
  try {
    const body = {
      name,
      slug: dialogForm.slug.trim(),
      description: dialogForm.description.trim(),
      cover: dialogForm.cover.trim()
    }
    const res: any = editing.value
      ? await put(`/admin/series/${editId.value}`, body)
      : await post('/admin/series', body)
    // 业务异常是 HTTP 200 + body.code=400（重名 / 别名被占用等），必须自判 code
    if (res?.code !== 200) {
      toast(res?.message || '保存失败', 'error')
      return
    }
    dialogVisible.value = false
    toast('保存成功', 'success')
    await refresh()
    await purgeQuietly()
  } catch (e: any) {
    toast('保存失败: ' + (e.message || '未知错误'), 'error')
  } finally {
    saving.value = false
  }
}

/* ---------------- 删除 ---------------- */
async function handleDelete(s: any) {
  if (!(await confirmDialog(`确定删除系列「${s.name}」？只会解散分组，系列里的 ${s.count || 0} 篇已发布文章不会被删除。`, '删除系列', 'danger'))) return
  try {
    const res: any = await del(`/admin/series/${s.id}`)
    if (res?.code !== 200) {
      toast(res?.message || '删除失败', 'error')
      return
    }
    toast('已删除系列', 'success')
    await refresh()
    await purgeQuietly()
  } catch (e: any) {
    toast('删除失败: ' + (e.message || '未知错误'), 'error')
  }
}

/* ---------------- 成员管理 / 手动排序 ---------------- */
const membersVisible = ref(false)
const membersLoading = ref(false)
const membersSaving = ref(false)
const membersTarget = ref<any>(null)
const members = ref<any[]>([])
const membersError = ref('')

function statusLabel(s: number) {
  if (s === 1) return '已发布'
  if (s === 2) return '待审核'
  if (s === 3) return '已驳回'
  return '草稿'
}

async function openMembers(s: any) {
  membersTarget.value = s
  membersVisible.value = true
  members.value = []
  await loadMembers(s.id)
}

async function loadMembers(id: number) {
  membersLoading.value = true
  membersError.value = ''
  try {
    const res: any = await get(`/admin/series/${id}`)
    if (res?.code !== 200 || !res.data) throw new Error(res?.message || '读取系列失败')
    members.value = res.data.members || []
  } catch (e: any) {
    membersError.value = e?.message || '读取系列失败'
  } finally {
    membersLoading.value = false
  }
}

function moveMember(i: number, dir: number) {
  const j = i + dir
  if (j < 0 || j >= members.value.length) return
  const arr = [...members.value]
  ;[arr[i], arr[j]] = [arr[j], arr[i]]
  members.value = arr
}

async function saveOrder() {
  if (!membersTarget.value || membersSaving.value) return
  membersSaving.value = true
  try {
    const res: any = await post(`/admin/series/${membersTarget.value.id}/order`, {
      articleIds: members.value.map((m) => m.id)
    })
    if (res?.code !== 200) {
      toast(res?.message || '保存顺序失败', 'error')
      return
    }
    toast('已保存系列顺序', 'success')
    await refresh()
    await purgeQuietly()
    await loadMembers(membersTarget.value.id)
  } catch (e: any) {
    toast('保存顺序失败: ' + (e.message || '未知错误'), 'error')
  } finally {
    membersSaving.value = false
  }
}

async function removeMember(m: any) {
  if (!membersTarget.value) return
  if (!(await confirmDialog(`把《${m.title}》移出系列「${membersTarget.value.name}」？文章不会被删除。`, '移出系列'))) return
  try {
    const res: any = await post('/article/series/assign', { articleIds: [m.id], seriesName: '' })
    if (res?.code !== 200) {
      toast(res?.message || '移出失败', 'error')
      return
    }
    toast('已移出系列', 'success')
    await refresh()
    await purgeQuietly()
    await loadMembers(membersTarget.value.id)
  } catch (e: any) {
    toast('移出失败: ' + (e.message || '未知错误'), 'error')
  }
}

/* ---------------- 精品系列（仅超管） ---------------- */
async function toggleFeatured(s: any) {
  const next = isFeatured(s) ? 0 : 1
  try {
    const res: any = await put(`/admin/series/${s.id}/featured`, { featured: next })
    if (res?.code !== 200) {
      toast(res?.message || '设置失败', 'error')
      return
    }
    toast(next === 1 ? '已设为精品系列' : '已取消精品系列', 'success')
    await refresh()
    await purgeQuietly()
  } catch (e: any) {
    toast('设置失败: ' + (e.message || '未知错误'), 'error')
  }
}
</script>
