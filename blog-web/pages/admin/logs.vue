<template>
  <div>
    <AdminPageHeader class="mb-6">
      <!-- 筛选用胶囊按钮，与后台其他页导航保持一致；动作按钮一律墨色 -->
      <button v-for="opt in FILTERS" :key="opt.value" type="button" @click="status = opt.value"
        class="px-3 py-1.5 rounded-full border text-xs transition"
        :class="status === opt.value
          ? 'bg-gray-900 text-white border-gray-900 dark:bg-gray-100 dark:text-gray-900 dark:border-gray-100'
          : 'border-gray-200 dark:border-gray-600 text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-white/5'">
        {{ opt.label }}
      </button>
    </AdminPageHeader>

    <!-- 顶部四格统计（2026-12-20：时间线 + 表格双视图） -->
    <div class="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4">
      <div class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-4">
        <p class="text-xs text-gray-500 dark:text-gray-400">日志总数</p>
        <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ stats ? fmtNum(stats.total) : '—' }}</p>
      </div>
      <div class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-4">
        <p class="text-xs text-gray-500 dark:text-gray-400">今日操作</p>
        <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ stats ? fmtNum(stats.todayTotal) : '—' }}</p>
      </div>
      <div class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-4">
        <p class="text-xs text-gray-500 dark:text-gray-400">今日失败</p>
        <p class="mt-1 text-2xl font-bold tabular-nums"
          :class="stats && stats.todayFailed > 0 ? 'text-red-600 dark:text-red-400' : 'text-gray-900 dark:text-gray-100'">
          {{ stats ? fmtNum(stats.todayFailed) : '—' }}
        </p>
      </div>
      <div class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-4">
        <p class="text-xs text-gray-500 dark:text-gray-400">今日活跃用户</p>
        <p class="mt-1 text-2xl font-bold text-gray-900 dark:text-gray-100 tabular-nums">{{ stats ? fmtNum(stats.activeUsers) : '—' }}</p>
      </div>
    </div>

    <div class="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-100 dark:border-gray-700">
      <div class="px-4 py-3 border-b border-gray-100 dark:border-gray-700 flex items-center justify-between gap-2 flex-wrap">
        <span class="text-xs text-gray-400 tabular-nums">共 {{ fmtNum(totalCount) }} 条 · 每页 {{ PAGE_SIZE }} 条</span>
        <div class="flex rounded-lg border border-gray-200 dark:border-gray-600 overflow-hidden text-xs" role="group" aria-label="视图切换">
          <button type="button" @click="view = 'timeline'" :aria-pressed="view === 'timeline'"
            class="inline-flex items-center gap-1 px-3 py-1.5 transition"
            :class="view === 'timeline' ? 'bg-ink text-paper' : 'text-gray-500 dark:text-gray-400 hover:text-primary-600'">
            <Clock :size="13" :stroke-width="1.8" aria-hidden="true" />时间线
          </button>
          <button type="button" @click="view = 'table'" :aria-pressed="view === 'table'"
            class="inline-flex items-center gap-1 px-3 py-1.5 transition"
            :class="view === 'table' ? 'bg-ink text-paper' : 'text-gray-500 dark:text-gray-400 hover:text-primary-600'">
            <Table2 :size="13" :stroke-width="1.8" aria-hidden="true" />表格
          </button>
        </div>
      </div>

      <div v-if="pending" class="py-10 text-center text-sm text-gray-400">加载中...</div>
      <div v-else-if="error" role="alert" class="py-10 text-center text-sm">
        操作日志读取失败。
        <button type="button" @click="refresh()" class="text-primary-600 underline">重新加载</button>
      </div>
      <div v-else-if="!logs.length" class="py-12 text-center text-sm text-gray-400">
        {{ status === 'fail' ? '没有失败记录' : '暂无日志' }}
      </div>

      <!-- 时间线：看最近活动（按时间倒序，左侧时间轴 + 状态圆点） -->
      <ol v-else-if="view === 'timeline'" class="px-4 py-2">
        <li v-for="(log, i) in logs" :key="log.id" class="flex gap-3">
          <div class="w-[74px] shrink-0 text-right pt-1">
            <p class="text-[11px] text-gray-400 tabular-nums">{{ timeOf(log.createTime) }}</p>
            <p class="text-[10px] text-gray-300 dark:text-gray-600 tabular-nums">{{ dateOf(log.createTime) }}</p>
          </div>
          <div class="flex flex-col items-center shrink-0 pt-1.5">
            <span class="w-2.5 h-2.5 rounded-full ring-2 ring-white dark:ring-gray-800"
              :class="log.status === 0 ? 'bg-red-500' : 'bg-primary-500'" aria-hidden="true"></span>
            <span v-if="i < logs.length - 1" class="w-px flex-1 bg-gray-200 dark:bg-gray-700" aria-hidden="true"></span>
          </div>
          <div class="min-w-0 flex-1 pb-4">
            <div class="flex items-center gap-2 flex-wrap">
              <span class="text-sm font-medium text-gray-800 dark:text-gray-100">{{ log.username }}</span>
              <span class="text-sm text-gray-700 dark:text-gray-200">{{ log.action }}</span>
              <span class="inline-block px-1.5 py-0.5 rounded text-[11px] font-medium"
                :class="log.status === 0
                  ? 'bg-red-50 text-red-600 dark:bg-red-500/15 dark:text-red-400'
                  : 'bg-primary-50 text-primary-700 dark:bg-primary-500/15 dark:text-primary-300'">
                {{ log.status === 0 ? '失败' : '成功' }}
              </span>
              <span v-if="log.costMs != null && log.costMs > 1000" class="text-[11px] text-amber-600 dark:text-amber-400 tabular-nums">慢 {{ log.costMs }}ms</span>
            </div>
            <div class="mt-1 flex items-center gap-3 flex-wrap text-[11px] text-gray-400">
              <span class="tabular-nums">IP {{ log.ip || '—' }}</span>
              <span v-if="log.costMs != null && log.costMs <= 1000" class="tabular-nums">耗时 {{ log.costMs }}ms</span>
              <button v-if="log.requestId" type="button" @click="copyRid(log.requestId)"
                :title="`点击复制：${log.requestId}`"
                class="font-mono hover:text-primary-600 dark:hover:text-primary-400 transition">
                请求 ID {{ log.requestId.slice(0, 8) }}…
              </button>
            </div>
          </div>
        </li>
      </ol>

      <!-- 表格：查大量历史记录 -->
      <div v-else class="overflow-x-auto">
        <table class="w-full min-w-[880px] text-sm">
          <thead class="bg-gray-50 dark:bg-gray-700 text-gray-600 dark:text-gray-300">
            <tr>
              <th class="px-4 py-3 text-left w-36">时间</th>
              <th class="px-4 py-3 text-left w-24">用户</th>
              <th class="px-4 py-3 text-left">操作</th>
              <th class="px-4 py-3 text-left w-20">结果</th>
              <th class="px-4 py-3 text-left w-24">耗时</th>
              <th class="px-4 py-3 text-left w-36">IP</th>
              <th class="px-4 py-3 text-left w-40">请求 ID</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="log in logs" :key="log.id"
              class="border-t dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50">
              <td class="px-4 py-3 text-gray-400 text-xs whitespace-nowrap">{{ fmtTime(log.createTime) }}</td>
              <td class="px-4 py-3 text-gray-600 dark:text-gray-300 text-xs font-medium">{{ log.username }}</td>
              <td class="px-4 py-3 text-sm">{{ log.action }}</td>

              <!-- 结果：这是扩容后最该看的一列。失败 = 有人试了但被拒 -->
              <td class="px-4 py-3">
                <span class="inline-block px-1.5 py-0.5 rounded text-[11px] font-medium"
                  :class="log.status === 0
                    ? 'bg-red-50 text-red-600 dark:bg-red-500/15 dark:text-red-400'
                    : 'bg-primary-50 text-primary-700 dark:bg-primary-500/15 dark:text-primary-300'">
                  {{ log.status === 0 ? '失败' : '成功' }}
                </span>
              </td>

              <!-- 耗时：超过 1 秒标黄，别看它是"审计"字段，它也是慢接口的第一手证据 -->
              <td class="px-4 py-3 text-xs whitespace-nowrap"
                :class="log.costMs > 1000 ? 'text-amber-600 dark:text-amber-400' : 'text-gray-400'">
                {{ log.costMs != null ? log.costMs + 'ms' : '—' }}
              </td>

              <td class="px-4 py-3 text-xs text-gray-400 whitespace-nowrap">{{ log.ip || '—' }}</td>

              <!-- 请求 ID：点一下复制，拿去 grep 文件日志就能看到那次请求的全过程 -->
              <td class="px-4 py-3">
                <button v-if="log.requestId" type="button" @click="copyRid(log.requestId)"
                  :title="`点击复制：${log.requestId}`"
                  class="font-mono text-[11px] text-gray-400 hover:text-primary-600 dark:hover:text-primary-400 transition truncate max-w-[140px]">
                  {{ log.requestId.slice(0, 8) }}…
                </button>
                <span v-else class="text-xs text-gray-300 dark:text-gray-600">—</span>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <Pagination :current="page" :total="totalPages" @change="page = $event" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { Clock, Table2 } from 'lucide-vue-next'

definePageMeta({ middleware: 'admin', layout: 'admin' })

const { get } = useApi()
const { toast } = useFeedback()

const FILTERS = [
  { label: '全部', value: 'all' },
  { label: '只看失败', value: 'fail' },
  { label: '只成功', value: 'ok' }
] as const

const PAGE_SIZE = 50
const page = ref(1)
const status = ref<'all' | 'fail' | 'ok'>('all')
/** 视图：时间线看最近活动，表格查大量历史记录 */
const view = ref<'timeline' | 'table'>('timeline')

/**
 * key 必须跟着筛选走。
 *
 * <p>如果 key 固定、把结果塞进一个普通 ref，那么在 SSR 之后的客户端水合阶段
 * handler 不会重跑，ref 是空的 —— 表现就是「明明有日志却显示暂无日志，
 * 点一下筛选才冒出来」。让 data 由 useAsyncData 自己持有才是对的。
 */
const { data, pending, error, refresh } = await useAsyncData(
  () => `admin-logs-${status.value}-${page.value}`,
  async () => {
    const params = new URLSearchParams({ pageNum: String(page.value), pageSize: String(PAGE_SIZE) })
    if (status.value === 'fail') params.set('status', '0')
    if (status.value === 'ok') params.set('status', '1')
    const res = await get<any>(`/admin/log/list?${params.toString()}`)
    if (res.code !== 200 || !res.data) throw new Error(res.message || '读取失败')
    return res.data
  },
  { watch: [page, status] }
)

/** 顶部四格统计：与筛选无关，只取一次；失败不影响列表 */
const { data: stats } = await useAsyncData('admin-log-stats', async () => {
  const res = await get<any>('/admin/log/stats').catch(() => null)
  return res?.code === 200 ? res.data : null
})

const logs = computed<any[]>(() => data.value?.records || [])
const totalCount = computed(() => data.value?.total || 0)
const totalPages = computed(() => Math.max(1, Math.ceil((data.value?.total || 0) / PAGE_SIZE)))

// 切筛选时回到第一页，否则会停在"第 3 页但只有 1 页"的空列表上
watch(status, () => { page.value = 1 })

function fmtTime(v?: string) {
  return v ? v.replace('T', ' ').substring(0, 19) : '—'
}
function dateOf(v?: string) {
  return v ? v.replace('T', ' ').substring(0, 10) : '—'
}
function timeOf(v?: string) {
  return v ? v.replace('T', ' ').substring(11, 19) : '—'
}
function fmtNum(v: any) {
  const n = Number(v)
  return Number.isFinite(n) ? n.toLocaleString('zh-CN') : '—'
}

async function copyRid(rid: string) {
  try {
    await navigator.clipboard.writeText(rid)
    toast('请求 ID 已复制，可直接去日志里 grep', 'success')
  } catch {
    toast('复制失败，请手动选择', 'error')
  }
}
</script>
