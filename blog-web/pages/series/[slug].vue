<template>
  <div class="max-w-4xl mx-auto py-8">
    <nav class="text-xs text-gray-400 mb-3 flex items-center gap-1.5" aria-label="面包屑">
      <NuxtLink to="/" class="hover:text-primary-600 transition">首页</NuxtLink>
      <span class="opacity-50">/</span>
      <NuxtLink :to="{ path: '/', query: { view: 'articles' } }" class="hover:text-primary-600 transition">系列</NuxtLink>
      <span class="opacity-50">/</span>
      <span class="text-gray-500 dark:text-gray-400 truncate max-w-[12rem]">{{ series?.name || '系列' }}</span>
    </nav>

    <header class="mb-6">
      <div v-if="coverUrl" class="rounded-2xl overflow-hidden bg-gray-100 dark:bg-gray-800 mb-5 aspect-[3/1]">
        <img :src="coverUrl" alt="" class="w-full h-full object-cover" decoding="async" @error="coverFailed = true" />
      </div>
      <h1 class="text-2xl font-extrabold text-gray-900 dark:text-gray-100 flex items-center gap-2 flex-wrap">
        <span class="w-1 h-6 bg-primary-600 rounded-full"></span>
        {{ series?.name || '系列' }}
        <span v-if="featured" class="inline-flex items-center px-2 py-0.5 rounded-full text-[11px] font-medium bg-primary-50 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300 border border-primary-200 dark:border-primary-800">
          精品系列
        </span>
      </h1>
      <p v-if="series?.description" class="text-sm text-gray-600 dark:text-gray-300 mt-2 leading-relaxed whitespace-pre-line">
        {{ series.description }}
      </p>
      <div class="mt-3 flex flex-wrap items-center gap-x-4 gap-y-2 text-sm text-gray-500 dark:text-gray-400">
        <span>该系列共 <strong class="text-gray-700 dark:text-gray-200">{{ total }}</strong> 篇文章</span>
        <NuxtLink :to="{ path: '/', query: { view: 'articles' } }" class="text-primary-600 dark:text-primary-400 hover:underline">
          ← 返回所有文章
        </NuxtLink>
      </div>
    </header>

    <div v-if="pending" class="text-center py-16 text-gray-400">加载中...</div>

    <div v-else-if="!ok" class="bg-white dark:bg-gray-800 rounded-xl shadow-sm p-12 text-center text-gray-400">
      <p class="text-sm">系列读取失败，请稍后重试</p>
      <NuxtLink to="/" class="inline-block mt-4 text-sm text-primary-600 dark:text-primary-400 hover:underline">← 返回首页</NuxtLink>
    </div>

    <div v-else-if="!articles.length" class="bg-white dark:bg-gray-800 rounded-xl shadow-sm p-16 text-center text-gray-400">
      <p class="text-sm">这个系列还没有已发布的文章</p>
      <NuxtLink :to="{ path: '/', query: { view: 'articles' } }" class="inline-block mt-4 text-sm text-primary-600 dark:text-primary-400 hover:underline">← 返回所有文章</NuxtLink>
    </div>

    <div v-else class="space-y-3">
      <ArticleCard v-for="a in articles" :key="a.id" :article="a" />
    </div>
  </div>
</template>

<script setup lang="ts">
import { SITE_URL } from '~/utils/taxonomy'
import { ossImage } from '~/utils/image'

const route = useRoute()
const { get } = useApi()

/** 路由参数：slug 优先，也兼容 id / 名称（后端按 id → slug → name 容错匹配） */
const key = computed(() => {
  const raw = route.params.slug
  const v = Array.isArray(raw) ? raw[0] : raw
  const s = String(v || '')
  try {
    return decodeURIComponent(s)
  } catch {
    return s
  }
})

const { data, pending } = await useAsyncData(
  'series-detail',
  async () => {
    if (!key.value) return { ok: true, series: null as any, articles: [] as any[] }
    try {
      const res = await get<any>(`/series/${encodeURIComponent(key.value)}`)
      if (res?.code === 200 && res.data) {
        return { ok: true, series: res.data, articles: (res.data.articles || []) as any[] }
      }
      // 业务 404（系列不存在）是 HTTP 200 + body.code=404，这里按 ok=true + series=null 处理成 404 页面
      if (res?.code === 404) return { ok: true, series: null as any, articles: [] as any[] }
      return { ok: false, series: null as any, articles: [] as any[] }
    } catch {
      return { ok: false, series: null as any, articles: [] as any[] }
    }
  },
  { watch: [key] }
)

const ok = computed(() => data.value?.ok !== false)
const series = computed<any | null>(() => data.value?.series || null)
const articles = computed<any[]>(() => data.value?.articles || [])
const total = computed(() => Number(series.value?.count ?? articles.value.length ?? 0))
const featured = computed(() => series.value?.isFeatured === 1 || series.value?.isFeatured === true)

const coverFailed = ref(false)
const coverUrl = computed(() => {
  const raw = (series.value?.cover || '').trim()
  if (!raw || coverFailed.value) return ''
  return ossImage(raw, { w: 1200 })
})

if (data.value?.ok && !data.value?.series) {
  throw createError({ statusCode: 404, statusMessage: '系列不存在', fatal: true })
}

const canonicalUrl = computed(() => {
  const k = (series.value?.slug && String(series.value.slug).trim()) || key.value
  return `${SITE_URL}/series/${encodeURIComponent(k)}`
})

useSeoMeta({
  title: () => (series.value ? `${series.value.name} - 系列 - 博观` : '系列文章 - 博观'),
  description: () =>
    series.value
      ? (series.value.description || `博观「${series.value.name}」系列，共 ${total.value} 篇文章。`)
      : '按系列浏览博观的技术文章。',
  ogTitle: () => (series.value ? `${series.value.name} - 系列 - 博观` : '系列文章 - 博观'),
  ogDescription: () =>
    series.value ? (series.value.description || `博观「${series.value.name}」系列。`) : '按系列浏览博观的技术文章。',
  ogUrl: () => canonicalUrl.value
})
useHead(() => ({ link: [{ rel: 'canonical', href: canonicalUrl.value }] }))
</script>
