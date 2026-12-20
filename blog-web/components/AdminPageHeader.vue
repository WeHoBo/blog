<template>
  <div>
    <nav class="flex items-center gap-1.5 text-xs text-gray-400 dark:text-gray-500 mb-2 flex-wrap" aria-label="面包屑">
      <NuxtLink :to="rootTo" class="hover:text-gray-600 dark:hover:text-gray-300 transition">{{ rootLabel }}</NuxtLink>
      <template v-if="groupName">
        <span aria-hidden="true">/</span>
        <span>{{ groupName }}</span>
        <span aria-hidden="true">/</span>
        <span class="text-gray-600 dark:text-gray-300">{{ itemName }}</span>
      </template>
    </nav>
    <div class="flex justify-between items-start gap-3 flex-wrap">
      <div class="min-w-0">
        <div class="flex items-center gap-3 flex-wrap">
          <h1 class="text-2xl font-bold">{{ title || itemName || rootLabel }}</h1>
          <slot name="meta" />
        </div>
        <p v-if="descText" class="mt-1 text-xs text-gray-500 dark:text-gray-400">{{ descText }}</p>
      </div>
      <div v-if="$slots.default" class="flex gap-2 flex-wrap items-center">
        <slot />
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { adminBreadcrumb } from '~/utils/adminNav'

/**
 * 后台页头（2026-12-20 P3）：面包屑 + 标题 + 描述 + 操作区。
 *
 * 默认全部从 utils/adminNav.ts 的菜单元数据推导，页面只写自己特有的东西：
 *   <AdminPageHeader>操作按钮</AdminPageHeader>
 *   <AdminPageHeader description="更具体的说明">操作按钮</AdminPageHeader>
 *   <AdminPageHeader title="版本历史">（子页面标题与菜单名不同时）</AdminPageHeader>
 *
 * 非后台页面（如 /author 共用 ArticleEditor）没有菜单元数据，用 rootLabel/group/item 覆盖。
 * 根节点**不带外边距**：间距交给调用方的 class 或父级 space-y，避免出现双倍间距。
 */
const props = defineProps<{
  /** 不传时自动取菜单名，保证与左侧菜单一致 */
  title?: string
  /** 不传时自动取菜单 desc */
  description?: string
  /** 面包屑根节点（默认：后台 /admin） */
  rootLabel?: string
  rootTo?: string
  /** 非后台页面手动指定分组名与当前项名（后台页面留空即可，自动从菜单元数据取） */
  group?: string
  item?: string
}>()

const route = useRoute()
const meta = computed(() => adminBreadcrumb(route.path))

const rootLabel = computed(() => props.rootLabel || '后台')
const rootTo = computed(() => props.rootTo || '/admin')
const groupName = computed(() => props.group || meta.value?.group || '')
const itemName = computed(() => props.item || meta.value?.item.label || '')
const descText = computed(() => props.description ?? meta.value?.item.desc ?? '')
</script>
