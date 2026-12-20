<template>
  <div>
    <AdminPageHeader class="mb-6">
      <button
        type="button"
        class="px-3 py-2 border border-gray-200 dark:border-gray-700 rounded-lg text-sm text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700 transition disabled:opacity-50"
        :disabled="pending"
        @click="refresh()"
      >刷新</button>
      <NuxtLink to="/admin/articles/create" class="px-4 py-2 bg-primary-600 text-white rounded-lg hover:bg-primary-700 text-sm">写文章</NuxtLink>
      <NuxtLink to="/admin/articles" class="px-4 py-2 border border-gray-200 dark:border-gray-700 rounded-lg text-sm hover:bg-gray-50 dark:hover:bg-gray-700 transition">文章管理</NuxtLink>
    </AdminPageHeader>

    <!-- 数据概览 -->
    <div class="grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-6 gap-3 sm:gap-4 mb-4">
      <div v-for="s in stats" :key="s.label" class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-4 min-w-0">
        <p class="text-xs text-gray-500 dark:text-gray-400 truncate">{{ s.label }}</p>
        <p
          class="mt-1 text-2xl font-bold tabular-nums truncate"
          :class="s.warn ? 'text-red-600 dark:text-red-400' : 'text-gray-900 dark:text-gray-100'"
        >{{ pending ? '—' : fmt(s.value) }}</p>
        <p v-if="!pending && s.sub" class="mt-0.5 text-[11px] text-gray-400 truncate">{{ s.sub }}</p>
      </div>
    </div>

    <!-- AI 服务 -->
    <section class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm mb-4">
      <div class="px-4 py-3 border-b border-gray-100 dark:border-gray-700 flex items-center justify-between gap-2">
        <h2 class="text-sm font-medium text-gray-900 dark:text-gray-100">AI 服务</h2>
        <NuxtLink to="/admin/ai/usage" class="text-xs text-primary-600 hover:underline shrink-0">用量详情 →</NuxtLink>
      </div>
      <div v-if="ai" class="p-4">
        <div class="grid grid-cols-3 gap-3">
          <div>
            <p class="text-xs text-gray-500 dark:text-gray-400">今日调用</p>
            <p class="mt-1 text-xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ fmt(ai.todayRequests) }}</p>
          </div>
          <div>
            <p class="text-xs text-gray-500 dark:text-gray-400">今日 Token</p>
            <p class="mt-1 text-xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ fmt(ai.todayTokens) }}</p>
          </div>
          <div>
            <p class="text-xs text-gray-500 dark:text-gray-400">今日花费</p>
            <p class="mt-1 text-xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">¥{{ money(ai.todayCost) }}</p>
          </div>
        </div>
        <div v-if="budget && !budget.unlimited" class="mt-4">
          <div class="flex items-center justify-between text-xs">
            <span class="text-gray-500 dark:text-gray-400">
              今日预算 <b class="text-gray-700 dark:text-gray-200 tabular-nums">¥{{ money(budget.spent) }}</b> / ¥{{ money(budget.budget) }}
            </span>
            <span v-if="budget.exceeded" class="text-red-600 dark:text-red-400 font-medium">已超预算，AI 调用已熔断</span>
            <span v-else class="text-gray-400 tabular-nums">剩余 ¥{{ money(Number(budget.budget) - Number(budget.spent)) }}</span>
          </div>
          <div class="mt-2 h-1.5 rounded-full bg-gray-100 dark:bg-gray-700 overflow-hidden">
            <div
              class="h-full rounded-full transition-all"
              :class="budget.exceeded ? 'bg-red-500' : 'bg-primary-500'"
              :style="{ width: Math.min(100, Math.max(0, Number(budget.ratio) * 100)) + '%' }"
            ></div>
          </div>
        </div>
        <p v-else-if="budget && budget.unlimited" class="mt-4 text-xs text-gray-400">全站日预算未设上限</p>
      </div>
      <p v-else class="px-4 py-6 text-center text-xs text-gray-400">AI 用量暂不可用（未配置模型或接口异常）</p>
    </section>

    <div class="grid grid-cols-1 xl:grid-cols-2 gap-4">
      <!-- 最近文章 -->
      <section class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm overflow-hidden">
        <div class="px-4 py-3 border-b border-gray-100 dark:border-gray-700 flex items-center justify-between">
          <h2 class="text-sm font-medium text-gray-900 dark:text-gray-100">最近文章</h2>
          <NuxtLink to="/admin/articles" class="text-xs text-primary-600 hover:underline">全部 →</NuxtLink>
        </div>
        <ul class="divide-y divide-gray-100 dark:divide-gray-700">
          <li v-for="a in recentArticles" :key="a.id" class="px-4 py-2.5 flex items-center gap-3">
            <NuxtLink :to="`/admin/articles/${a.id}`" class="min-w-0 flex-1 text-sm text-gray-700 dark:text-gray-200 truncate hover:text-primary-600">{{ a.title }}</NuxtLink>
            <span class="text-[11px] text-gray-400 shrink-0 tabular-nums">{{ fmt(a.viewCount) }} 阅</span>
            <span class="text-[11px] shrink-0" :class="statusCls(a.status)">{{ statusLabel(a.status) }}</span>
            <span class="text-[11px] text-gray-400 shrink-0 tabular-nums">{{ (a.createTime || '').substring(0, 10) }}</span>
          </li>
          <li v-if="!pending && !recentArticles.length" class="px-4 py-8 text-center text-xs text-gray-400">还没有文章</li>
        </ul>
      </section>

      <!-- 最近评论 -->
      <section class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm overflow-hidden">
        <div class="px-4 py-3 border-b border-gray-100 dark:border-gray-700 flex items-center justify-between">
          <h2 class="text-sm font-medium text-gray-900 dark:text-gray-100">最近评论</h2>
          <NuxtLink to="/admin/comments" class="text-xs text-primary-600 hover:underline">全部 →</NuxtLink>
        </div>
        <ul class="divide-y divide-gray-100 dark:divide-gray-700">
          <li v-for="c in recentComments" :key="c.id" class="px-4 py-2.5">
            <p class="text-sm text-gray-700 dark:text-gray-200 line-clamp-1">{{ c.content }}</p>
            <p class="mt-1 text-[11px] text-gray-400 flex items-center gap-2">
              <span class="shrink-0">{{ c.nickname || c.username || '匿名' }}</span>
              <span class="truncate">· {{ c.articleTitle || '—' }}</span>
              <span v-if="c.pendingReportCount" class="shrink-0 text-red-500">· 举报 {{ c.pendingReportCount }}</span>
              <span class="shrink-0 tabular-nums ml-auto">{{ (c.createTime || '').replace('T', ' ').substring(0, 16) }}</span>
            </p>
          </li>
          <li v-if="!pending && !recentComments.length" class="px-4 py-8 text-center text-xs text-gray-400">还没有评论</li>
        </ul>
      </section>
    </div>
  </div>
</template>

<script setup lang="ts">
definePageMeta({ middleware: 'admin', layout: 'admin' })

const { get } = useApi()

/** 阅读总量按文章列表累加：后端暂无聚合接口，pageSize 上限 100，最多翻 20 页（2000 篇） */
const VIEW_PAGE_SIZE = 100
const VIEW_MAX_PAGES = 20

async function fetchViewTotal(): Promise<{ views: number | null; partial: boolean }> {
  let views = 0
  let fetched = 0
  let total = 0
  for (let page = 1; page <= VIEW_MAX_PAGES; page++) {
    const r = await get<any>(`/article/admin/list?pageNum=${page}&pageSize=${VIEW_PAGE_SIZE}`)
    if (r?.code !== 200) return { views: null, partial: false }
    const records: any[] = r.data?.records || []
    total = Number(r.data?.total ?? 0)
    for (const a of records) views += Number(a.viewCount || 0)
    fetched += records.length
    if (fetched >= total || records.length < VIEW_PAGE_SIZE) break
  }
  return { views, partial: fetched < total }
}

const { data, pending, refresh } = await useAsyncData('admin-dashboard', async () => {
  const [all, published, drafts, auditing, comments, reports, recentArticles, recentComments, ai, budget, viewStat] = await Promise.all([
    get<any>('/article/admin/list?pageNum=1&pageSize=1').catch(() => null),
    get<any>('/article/admin/list?pageNum=1&pageSize=1&status=1').catch(() => null),
    get<any>('/article/admin/list?pageNum=1&pageSize=1&status=0').catch(() => null),
    get<any>('/article/admin/list?pageNum=1&pageSize=1&status=2').catch(() => null),
    get<any>('/comment/admin/list?pageNum=1&pageSize=1').catch(() => null),
    get<any>('/comment/admin/reports?pageNum=1&pageSize=1&status=0').catch(() => null),
    get<any>('/article/admin/list?pageNum=1&pageSize=5').catch(() => null),
    get<any>('/comment/admin/list?pageNum=1&pageSize=5').catch(() => null),
    get<any>('/admin/ai/usage/summary?days=1').catch(() => null),
    get<any>('/admin/ai/usage/budget').catch(() => null),
    fetchViewTotal().catch(() => ({ views: null, partial: false }))
  ])
  const total = (r: any) => (r?.code === 200 ? Number(r.data?.total ?? 0) : null)
  return {
    articleTotal: total(all),
    publishedTotal: total(published),
    draftTotal: total(drafts),
    auditingTotal: total(auditing),
    commentTotal: total(comments),
    reportTotal: total(reports),
    viewTotal: viewStat.views,
    viewPartial: viewStat.partial,
    recentArticles: recentArticles?.code === 200 ? (recentArticles.data?.records || []) : [],
    recentComments: recentComments?.code === 200 ? (recentComments.data?.records || []) : [],
    ai: ai?.code === 200 ? ai.data : null,
    budget: budget?.code === 200 ? budget.data : null
  }
})

const stats = computed(() => {
  const d = data.value
  const auditing = d?.auditingTotal || 0
  const reportTotal = d?.reportTotal || 0
  return [
    { label: '文章总数', value: d?.articleTotal },
    { label: '已发布', value: d?.publishedTotal },
    { label: '草稿', value: d?.draftTotal, sub: auditing ? `另有 ${auditing} 篇待审核` : '' },
    { label: '阅读总量', value: d?.viewTotal, sub: d?.viewPartial ? `仅统计前 ${VIEW_PAGE_SIZE * VIEW_MAX_PAGES} 篇` : '' },
    { label: '评论数', value: d?.commentTotal },
    { label: '待处理举报', value: d?.reportTotal, warn: reportTotal > 0, sub: reportTotal ? '前往评论管理处理' : '' }
  ]
})
const recentArticles = computed<any[]>(() => data.value?.recentArticles || [])
const recentComments = computed<any[]>(() => data.value?.recentComments || [])
const ai = computed<any>(() => data.value?.ai || null)
const budget = computed<any>(() => data.value?.budget || null)

function fmt(v: any) {
  if (v === null || v === undefined || v === '') return '—'
  const n = Number(v)
  return Number.isFinite(n) ? n.toLocaleString('zh-CN') : String(v)
}
function money(v: any) {
  const n = Number(v)
  return Number.isFinite(n) ? n.toFixed(2) : '0.00'
}
function statusLabel(status: number) {
  if (status === 1) return '已发布'
  if (status === 2) return '待审核'
  if (status === 3) return '已驳回'
  return '草稿'
}
function statusCls(status: number) {
  if (status === 1) return 'text-green-600 dark:text-green-400'
  if (status === 2) return 'text-amber-600 dark:text-amber-400'
  if (status === 3) return 'text-red-500'
  return 'text-gray-400'
}
</script>
