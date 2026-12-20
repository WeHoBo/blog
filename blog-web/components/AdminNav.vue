<template>
  <div class="flex flex-col">
    <template v-for="(g, gi) in groups" :key="g.id">
      <p v-if="!collapsed"
        class="px-2.5 pb-1.5 text-[11px] tracking-wider text-gray-400 dark:text-gray-500 select-none"
        :class="gi === 0 ? 'pt-1' : 'pt-2 mt-1.5 border-t border-gray-200/80 dark:border-gray-700'">{{ g.label }}</p>
      <div v-else-if="gi > 0" class="my-2 border-t border-gray-200/80 dark:border-gray-700" aria-hidden="true"></div>
      <NuxtLink v-for="m in g.items" :key="m.to" :to="m.to"
        class="relative flex items-center rounded-[9px] text-sm transition-colors h-9"
        :class="[collapsed ? 'justify-center px-0' : 'gap-3 px-2.5',
          isActive(m.to)
            ? 'text-primary-700 dark:text-primary-300 bg-primary-50 dark:bg-primary-900/20 font-medium'
            : 'text-gray-600 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-white/5']"
        :title="collapsed ? m.label : undefined"
        :aria-label="m.label"
        :aria-current="isActive(m.to) ? 'page' : undefined">
        <component :is="m.icon" :size="18" :stroke-width="1.8" class="shrink-0" aria-hidden="true" />
        <span v-if="!collapsed" class="truncate">{{ m.label }}</span>
      </NuxtLink>
    </template>
  </div>
</template>

<script setup lang="ts">
import { findAdminNavItem, type AdminNavGroup } from '~/utils/adminNav'

defineProps<{
  groups: AdminNavGroup[]
  /** 收起后只显示图标，分组标题换成细分隔线，文字通过 title 悬停提示 */
  collapsed?: boolean
}>()

const route = useRoute()
const activeTo = computed(() => findAdminNavItem(route.path)?.to || '')
const isActive = (to: string) => activeTo.value === to
</script>
