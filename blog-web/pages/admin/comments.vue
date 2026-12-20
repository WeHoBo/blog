<template>
  <div>
    <AdminPageHeader class="mb-6">
      <button
        @click="switchTab('comments')"
        :class="tab === 'comments' ? 'bg-primary-600 text-white' : 'bg-gray-100 dark:bg-gray-700 text-gray-600 dark:text-gray-300'"
        class="px-4 py-2 rounded-lg text-sm transition"
      >全部评论</button>
      <button
        @click="switchTab('reports')"
        :class="tab === 'reports' ? 'bg-primary-600 text-white' : 'bg-gray-100 dark:bg-gray-700 text-gray-600 dark:text-gray-300'"
        class="px-4 py-2 rounded-lg text-sm transition"
      >
        举报
        <span v-if="pendingReports > 0" class="ml-1 px-1.5 py-0.5 rounded-full bg-red-500 text-white text-xs">{{ pendingReports }}</span>
      </button>
    </AdminPageHeader>

    <!-- 全部评论：信息流（2026-12-20 改版）——头像 + 昵称/时间 + 内容 + 所属文章，不再用 6 列表格 -->
    <div v-if="tab === 'comments'">
      <div class="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-100 dark:border-gray-700">
        <div class="p-4 border-b border-gray-100 dark:border-gray-700 flex flex-wrap items-center gap-3 rounded-t-xl">
          <div class="relative flex-1 min-w-[180px] max-w-xs">
            <Search :size="15" :stroke-width="1.8" class="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none" aria-hidden="true" />
            <input
              v-model="keyword"
              type="search"
              @keyup.enter="search"
              placeholder="搜索评论内容"
              aria-label="搜索评论内容"
              class="w-full h-9 pl-9 pr-3 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm"
            />
          </div>
          <label class="flex items-center gap-2 text-sm text-gray-600 dark:text-gray-300 cursor-pointer">
            <input v-model="onlyReported" type="checkbox" @change="search" />
            只看被举报
          </label>
          <button @click="search" class="h-9 px-4 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 transition">搜索</button>
          <span class="ml-auto text-xs text-gray-400 tabular-nums">共 {{ commentTotal }} 条</span>
        </div>

        <div v-if="loading" class="py-10 text-center text-sm text-gray-400">加载中...</div>
        <div v-else-if="!comments.length" class="py-12 text-center text-sm text-gray-400">没有符合条件的评论</div>
        <ul v-else class="divide-y divide-gray-100 dark:divide-gray-700">
          <li v-for="c in comments" :key="c.id" class="flex items-start gap-3 px-4 py-3.5 hover:bg-gray-50/70 dark:hover:bg-gray-700/20 transition-colors">
            <span class="w-9 h-9 rounded-full bg-primary-50 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300 text-xs font-medium flex items-center justify-center shrink-0 overflow-hidden" aria-hidden="true">
              <img v-if="c.avatar" :src="ossImage(c.avatar, { w: 72 })" alt="" class="w-full h-full object-cover" loading="lazy" />
              <template v-else>{{ initialOf(c) }}</template>
            </span>
            <div class="min-w-0 flex-1">
              <div class="flex items-center gap-2 flex-wrap">
                <span class="text-sm font-medium text-gray-800 dark:text-gray-100">{{ c.nickname || c.username || '匿名' }}</span>
                <span class="text-[11px] text-gray-400 tabular-nums">{{ fmt(c.createTime) }}</span>
                <span v-if="c.status !== 1" class="text-[11px] px-1.5 py-0.5 rounded bg-amber-50 dark:bg-amber-900/30 text-amber-600 dark:text-amber-400">状态 {{ c.status }}，前台不展示</span>
                <span v-if="c.reportCount > 0" class="text-[11px] px-1.5 py-0.5 rounded"
                  :class="c.pendingReportCount > 0 ? 'bg-red-50 dark:bg-red-900/30 text-red-600 dark:text-red-400' : 'bg-gray-100 dark:bg-gray-700 text-gray-500 dark:text-gray-400'">
                  举报 {{ c.reportCount }}<template v-if="c.pendingReportCount > 0">（{{ c.pendingReportCount }} 待处理）</template>
                </span>
              </div>
              <p class="mt-1 text-sm text-gray-700 dark:text-gray-200 whitespace-pre-wrap break-words leading-relaxed">{{ c.content }}</p>
              <div class="mt-1.5 flex items-center gap-1.5 text-xs text-gray-400 min-w-0">
                <FileText :size="12" :stroke-width="1.8" class="shrink-0" aria-hidden="true" />
                <NuxtLink :to="`/article/${c.articleId}`" target="_blank" class="truncate hover:text-primary-600 transition">{{ c.articleTitle || '（文章已删除）' }}</NuxtLink>
              </div>
            </div>
            <button @click="removeComment(c)" title="删除评论" :aria-label="`删除 ${c.nickname || c.username || '匿名'} 的评论`"
              class="shrink-0 inline-flex items-center justify-center w-8 h-8 rounded-lg text-gray-400 hover:text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 transition">
              <Trash2 :size="16" :stroke-width="1.8" aria-hidden="true" />
            </button>
          </li>
        </ul>
        <Pagination :current="pageNum" :total="totalPages" @change="p => { pageNum = p; fetchComments() }" />
      </div>
    </div>

    <!-- 举报：同样按信息流展示，处理动作只有「删除评论 / 忽略」 -->
    <div v-else>
      <div class="flex flex-wrap gap-2 mb-4">
        <button
          v-for="opt in reportStatusOptions"
          :key="String(opt.value)"
          @click="reportStatus = opt.value; reportPage = 1; fetchReports()"
          :class="reportStatus === opt.value ? 'bg-primary-600 text-white' : 'bg-white dark:bg-gray-800 text-gray-600 dark:text-gray-300 border border-gray-200 dark:border-gray-700'"
          class="px-3 py-1.5 rounded-lg text-xs transition"
        >{{ opt.label }}</button>
        <span class="ml-auto self-center text-xs text-gray-400 tabular-nums">共 {{ reportTotal }} 条</span>
      </div>

      <div class="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-100 dark:border-gray-700">
        <div v-if="loading" class="py-10 text-center text-sm text-gray-400">加载中...</div>
        <div v-else-if="!reports.length" class="py-12 text-center text-sm text-gray-400">没有举报记录</div>
        <ul v-else class="divide-y divide-gray-100 dark:divide-gray-700">
          <li v-for="r in reports" :key="r.id" class="flex items-start gap-3 px-4 py-3.5 hover:bg-gray-50/70 dark:hover:bg-gray-700/20 transition-colors">
            <span class="w-9 h-9 rounded-full bg-gray-100 dark:bg-gray-700 text-gray-500 dark:text-gray-300 text-xs font-medium flex items-center justify-center shrink-0" aria-hidden="true">
              {{ (r.reporterNickname || '匿').slice(0, 1).toUpperCase() }}
            </span>
            <div class="min-w-0 flex-1">
              <div class="flex items-center gap-2 flex-wrap">
                <span class="text-sm font-medium text-gray-800 dark:text-gray-100">{{ r.reporterNickname || '匿名' }}</span>
                <span class="text-[11px] text-gray-400">举报</span>
                <span class="text-[11px] px-1.5 py-0.5 rounded bg-amber-50 dark:bg-amber-900/30 text-amber-600 dark:text-amber-400">{{ r.reason }}</span>
                <span class="text-[11px] text-gray-400 tabular-nums">{{ fmt(r.createTime) }}</span>
              </div>
              <div class="mt-1.5 rounded-lg bg-gray-50 dark:bg-white/5 px-3 py-2">
                <p v-if="r.commentContent" class="text-sm text-gray-700 dark:text-gray-200 whitespace-pre-wrap break-words leading-relaxed">{{ r.commentContent }}</p>
                <p v-else class="text-xs text-gray-400">（评论已被删除）</p>
              </div>
              <div class="mt-1.5 flex items-center gap-1.5 text-xs text-gray-400 min-w-0">
                <FileText :size="12" :stroke-width="1.8" class="shrink-0" aria-hidden="true" />
                <span class="truncate">{{ r.articleTitle || '—' }}</span>
              </div>
            </div>
            <div class="shrink-0 flex items-center gap-1.5">
              <template v-if="r.status === 0">
                <button @click="handleReport(r, 'ignore')" class="px-2.5 py-1.5 rounded-lg border border-gray-200 dark:border-gray-600 text-xs text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 transition">忽略</button>
                <button @click="handleReport(r, 'delete')" class="px-2.5 py-1.5 rounded-lg bg-red-500 text-white text-xs hover:bg-red-600 transition">删除评论</button>
              </template>
              <span v-else class="text-xs text-gray-400">{{ r.status === 1 ? '已忽略' : '评论已删除' }}</span>
            </div>
          </li>
        </ul>
        <Pagination :current="reportPage" :total="reportPages" @change="p => { reportPage = p; fetchReports() }" />
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { FileText, Search, Trash2 } from 'lucide-vue-next'
import { ossImage } from '~/utils/image'

definePageMeta({ middleware: 'admin', layout: 'admin' })

/**
 * 评论管理。
 *
 * 两个视角：
 * - 全部评论：日常巡检用，支持按内容搜索、只看被举报；
 * - 举报：按状态过滤，处理动作只有「删除评论」和「忽略」两种，不给自己留模糊地带。
 *
 * ⚠️ 后端业务失败是 HTTP 200 + body.code != 200（见 GlobalExceptionHandler），
 * useApi 不会抛错，所以这里每处都显式判 code。
 */
const { get, del, put } = useApi()
const { toast, confirmDialog } = useFeedback()

const tab = ref<'comments' | 'reports'>('comments')
const loading = ref(false)

const pageNum = ref(1)
const totalPages = ref(0)
const commentTotal = ref(0)
const keyword = ref('')
const onlyReported = ref(false)
const comments = ref<any[]>([])

const reportPage = ref(1)
const reportPages = ref(0)
const reportTotal = ref(0)
const reportStatus = ref<number | undefined>(0)
const reports = ref<any[]>([])
const pendingReports = ref(0)

const reportStatusOptions = [
  { label: '待处理', value: 0 },
  { label: '已忽略', value: 1 },
  { label: '评论已删除', value: 2 },
  { label: '全部', value: undefined }
]

function fmt(v: string) {
  return (v || '').replace('T', ' ').substring(0, 16)
}

function initialOf(c: any) {
  return String(c.nickname || c.username || '匿').trim().slice(0, 1).toUpperCase() || '匿'
}

async function fetchComments() {
  loading.value = true
  try {
    const params: any = { pageNum: pageNum.value, pageSize: 10 }
    if (keyword.value.trim()) params.keyword = keyword.value.trim()
    if (onlyReported.value) params.reported = true
    const res = await get<any>(`/comment/admin/list?${new URLSearchParams(params).toString()}`)
    if (res.code !== 200) {
      toast(res.message || '加载失败', 'error')
      return
    }
    comments.value = res.data?.records || []
    totalPages.value = res.data?.pages || 0
    commentTotal.value = res.data?.total || 0
  } catch (e: any) {
    toast('加载失败：' + (e.message || '未知错误'), 'error')
  } finally {
    loading.value = false
  }
}

async function fetchReports() {
  loading.value = true
  try {
    const params: any = { pageNum: reportPage.value, pageSize: 10 }
    if (reportStatus.value !== undefined) params.status = reportStatus.value
    const res = await get<any>(`/comment/admin/reports?${new URLSearchParams(params).toString()}`)
    if (res.code !== 200) {
      toast(res.message || '加载失败', 'error')
      return
    }
    reports.value = res.data?.records || []
    reportPages.value = res.data?.pages || 0
    reportTotal.value = res.data?.total || 0
  } catch (e: any) {
    toast('加载失败：' + (e.message || '未知错误'), 'error')
  } finally {
    loading.value = false
  }
}

/** 顶部那个红点：只数「待处理」的举报，不受当前筛选影响 */
async function fetchPendingCount() {
  try {
    const res = await get<any>('/comment/admin/reports?pageNum=1&pageSize=1&status=0')
    if (res.code === 200) pendingReports.value = res.data?.total || 0
  } catch {
    // 红点失败不影响主流程，静默
  }
}

function search() {
  pageNum.value = 1
  fetchComments()
}

function switchTab(t: 'comments' | 'reports') {
  tab.value = t
  if (t === 'comments') fetchComments()
  else fetchReports()
}

async function removeComment(c: any) {
  if (!(await confirmDialog('删除后不可恢复，确定删除这条评论？', '删除评论', true))) return
  await doDelete(c.id)
}

async function doDelete(id: number) {
  try {
    const res = await del<any>(`/comment/admin/${id}`)
    if (res.code !== 200) {
      toast(res.message || '删除失败', 'error')
      return
    }
    toast('已删除', 'success')
    await Promise.all([fetchComments(), fetchPendingCount()])
    if (tab.value === 'reports') await fetchReports()
  } catch (e: any) {
    toast('删除失败：' + (e.message || '未知错误'), 'error')
  }
}

async function handleReport(r: any, action: 'delete' | 'ignore') {
  if (action === 'delete') {
    if (!(await confirmDialog('删除这条评论？该评论下所有举报会一并标记为已处理。', '删除评论', true))) return
  }
  try {
    const res = await put<any>(`/comment/admin/reports/${r.id}`, { action })
    if (res.code !== 200) {
      toast(res.message || '操作失败', 'error')
      return
    }
    toast(action === 'delete' ? '评论已删除' : '已忽略', 'success')
    await Promise.all([fetchReports(), fetchPendingCount()])
  } catch (e: any) {
    toast('操作失败：' + (e.message || '未知错误'), 'error')
  }
}

onMounted(() => {
  fetchComments()
  fetchPendingCount()
})
</script>
