<template>
  <!-- 后台页面底色 #F1F5F7（2026-12-20 统一视觉规范）：与纯白面板拉开层次，比 gray-50 更冷一点 -->
  <div class="min-h-screen bg-[#F1F5F7] dark:bg-gray-900 flex flex-col relative"
    :class="{ 'edition-shell edition-admin': reference, 'edition-side-shell': rail }">
    <WallpaperLayer v-if="reference && visible && mode !== 'banner'" />
    <div v-if="!reference && bgImage" class="fixed inset-0 z-0 bg-cover bg-center bg-no-repeat opacity-30 dark:opacity-20" :style="{ backgroundImage: `url(${bgImage})` }"></div>
    <StarryBackground v-else-if="!reference" />
    <!-- Reading progress bar -->
    <div class="fixed top-0 left-0 z-50 h-0.5 bg-gradient-to-r from-primary-500 to-primary-500 transition-all" :style="{ width: progress + '%' }"></div>
    <!-- 顶栏也 sticky：后台页面（文章列表、日志）都很长，滚到中部时
         「现在是谁登录的 / 退出」不该消失。侧栏的 top 值要和这里的 56px 对齐。 -->
    <Header v-if="reference" admin />
    <header v-else class="sticky top-0 z-30 bg-white/80 dark:bg-gray-800/80 backdrop-blur-md shadow-sm border-b dark:border-gray-700">
      <div class="container mx-auto px-4 max-w-7xl flex items-center gap-2.5 h-14">
        <NuxtLink to="/" class="flex items-center gap-2 shrink-0" aria-label="回到站点首页">
          <img src="/logo.svg" alt="" width="28" height="28" class="w-7 h-7 rounded-lg object-contain p-0.5 ring-1 ring-gray-300/70 dark:ring-gray-600"
            style="background: var(--page-bg, #F7F2E8)" />
          <span class="font-bold text-gray-900 dark:text-gray-100">博观</span>
        </NuxtLink>
        <span class="text-[11px] px-2 py-0.5 rounded-full bg-gray-100 dark:bg-white/10 text-gray-500 dark:text-gray-400 shrink-0">后台</span>

        <div class="flex-1"></div>

        <div class="flex items-center gap-3 text-sm shrink-0">
          <span class="text-gray-500 hidden sm:inline">{{ authStore.user?.nickname }}</span>
          <button @click="authStore.logout" class="text-gray-400 hover:text-red-500 transition">退出</button>
        </div>
      </div>
    </header>

    <div class="admin-workspace relative z-10 flex-1 container mx-auto px-4 py-6 max-w-7xl">
      <!-- 小屏（< lg）没有侧栏，改为抽屉式导航：点「导航」从左侧滑出完整菜单 -->
      <div class="lg:hidden mb-4 flex items-center gap-3">
        <button type="button" @click="drawerOpen = true"
          class="inline-flex items-center gap-2 px-3 h-10 rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 text-sm text-gray-700 dark:text-gray-200"
          aria-label="打开后台导航">
          <Menu :size="18" :stroke-width="1.8" aria-hidden="true" />
          <span>导航</span>
        </button>
        <span class="text-sm text-gray-500 dark:text-gray-400 truncate">{{ currentLabel }}</span>
      </div>

      <div class="flex items-start gap-6">

        <!-- 左侧栏（lg 及以上）：220px 展开 / 68px 收起，状态记在 localStorage。
             选中态用主题色（橙棕）而不是深色胶囊；收起后只留图标，文字走 title 悬停提示。 -->
        <aside class="admin-rail hidden lg:block shrink-0 sticky top-[4.5rem]">
          <nav class="relative rounded-xl bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 p-2 max-h-[calc(100vh-5.5rem)] overflow-y-auto overflow-x-hidden"
            :class="collapsed ? 'w-[68px]' : 'w-[220px]'"
            aria-label="后台导航">
            <div class="flex items-center mb-2" :class="collapsed ? 'justify-center' : 'justify-between gap-2'">
              <NuxtLink v-if="rail" to="/" class="edition-wordmark"><img src="/logo.svg" alt="" width="34" height="34" /><strong>{{ siteConfig?.siteName || '博观' }}</strong></NuxtLink>
              <button type="button" @click="toggleCollapsed"
                class="inline-flex items-center justify-center w-8 h-8 rounded-lg text-gray-400 hover:text-gray-600 dark:hover:text-gray-200 hover:bg-gray-100 dark:hover:bg-white/10 transition"
                :title="collapsed ? '展开导航' : '收起导航'" :aria-label="collapsed ? '展开导航' : '收起导航'">
                <component :is="collapsed ? PanelLeftOpen : PanelLeftClose" :size="18" :stroke-width="1.8" aria-hidden="true" />
              </button>
            </div>
            <AdminNav :groups="menuGroups" :collapsed="collapsed" />

            <!-- 底部当前登录用户：固定贴底（sticky），收起时只留头像首字母 -->
            <div class="admin-user sticky bottom-0 -mx-2 px-2 mt-3 pt-3 border-t border-gray-200/80 dark:border-gray-700 bg-white dark:bg-gray-800"
              :class="collapsed ? 'flex justify-center' : ''">
              <div v-if="collapsed"
                class="flex items-center justify-center w-9 h-9 rounded-full bg-primary-100 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300 text-xs font-medium"
                :title="`${userName} · ${roleLabel}`">{{ initial }}</div>
              <div v-else class="flex items-center gap-2 min-w-0">
                <span class="flex items-center justify-center w-8 h-8 rounded-full bg-primary-100 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300 text-xs font-medium shrink-0">{{ initial }}</span>
                <div class="min-w-0 flex-1">
                  <p class="text-xs font-medium text-gray-700 dark:text-gray-200 truncate">{{ userName }}</p>
                  <p class="text-[11px] text-gray-400 truncate">{{ roleLabel }}</p>
                </div>
                <button type="button" @click="authStore.logout"
                  class="shrink-0 inline-flex items-center justify-center w-8 h-8 rounded-lg text-gray-400 hover:text-red-500 hover:bg-gray-100 dark:hover:bg-white/10 transition"
                  title="退出登录" aria-label="退出登录">
                  <LogOut :size="16" :stroke-width="1.8" aria-hidden="true" />
                </button>
              </div>
            </div>
          </nav>
        </aside>

        <!-- min-w-0 不能省：里面的表格有 min-w-[920px]，不加的话 flex 子项会被内容撑破，
             侧栏和正文一起横向溢出整个页面。 -->
        <main class="flex-1 min-w-0">
          <slot />
        </main>
      </div>
    </div>

    <!-- 小屏抽屉导航：与侧栏同一份 menuGroups，路由切换或点遮罩关闭 -->
    <div v-if="drawerOpen" class="fixed inset-0 z-[60] lg:hidden" role="dialog" aria-modal="true" aria-label="后台导航">
      <div class="absolute inset-0 bg-black/40" @click="drawerOpen = false"></div>
      <aside class="absolute left-0 top-0 h-full w-[260px] max-w-[85vw] bg-white dark:bg-gray-800 shadow-xl flex flex-col">
        <div class="flex items-center justify-between px-4 h-14 border-b border-gray-200 dark:border-gray-700 shrink-0">
          <span class="text-sm font-medium text-gray-900 dark:text-gray-100">后台导航</span>
          <button type="button" @click="drawerOpen = false"
            class="inline-flex items-center justify-center w-9 h-9 rounded-lg text-gray-500 hover:bg-gray-100 dark:hover:bg-white/10 transition"
            aria-label="关闭后台导航">
            <X :size="18" :stroke-width="1.8" aria-hidden="true" />
          </button>
        </div>
        <nav class="flex-1 overflow-y-auto px-2 py-3" aria-label="后台导航">
          <AdminNav :groups="menuGroups" />
        </nav>
        <div class="shrink-0 border-t border-gray-200 dark:border-gray-700 p-3 flex items-center gap-2">
          <span class="flex items-center justify-center w-8 h-8 rounded-full bg-primary-100 dark:bg-primary-900/30 text-primary-700 dark:text-primary-300 text-xs font-medium shrink-0">{{ initial }}</span>
          <div class="min-w-0 flex-1">
            <p class="text-xs font-medium text-gray-700 dark:text-gray-200 truncate">{{ userName }}</p>
            <p class="text-[11px] text-gray-400 truncate">{{ roleLabel }}</p>
          </div>
          <button type="button" @click="authStore.logout"
            class="shrink-0 inline-flex items-center justify-center w-8 h-8 rounded-lg text-gray-400 hover:text-red-500 hover:bg-gray-100 dark:hover:bg-white/10 transition"
            title="退出登录" aria-label="退出登录">
            <LogOut :size="16" :stroke-width="1.8" aria-hidden="true" />
          </button>
        </div>
      </aside>
    </div>

    <button @click="scrollToTop" v-show="showTopBtn" class="fixed bottom-6 right-6 z-50 w-10 h-10 rounded-full bg-primary-600 text-white shadow-lg hover:bg-primary-700 transition flex items-center justify-center" title="返回顶部" aria-label="返回顶部">
      <svg class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M12 19V5"/><path d="m5 12 7-7 7 7"/></svg>
    </button>
    <AppToast />
    <AppConfirm />
  </div>
</template>

<script setup lang="ts">
import { LogOut, Menu, PanelLeftClose, PanelLeftOpen, X } from 'lucide-vue-next'
import { ADMIN_NAV, adminNavGroups, findAdminNavItem } from '~/utils/adminNav'

definePageMeta({ middleware: 'admin' })
const authStore = useAuthStore()
const route = useRoute()
const { current, reference, rail } = useReferenceShell()
const { visible, mode, setImage } = useWallpaper()
useHead({ htmlAttrs: { 'data-skin': () => reference.value ? current.value.id : undefined } })

/**
 * `mounted` 这道开关是为了不触发水合不一致：
 * SSR 时读不到 localStorage，`isSuper` 恒为 false；而客户端 store 一创建就已经拿到用户，
 * 于是首帧就成了「服务端少几项、客户端多几项」。挂载后再放开，两边首帧保持一致。
 */
const mounted = ref(false)
const collapsed = ref(false)
const drawerOpen = ref(false)

/** 菜单项集中定义在 utils/adminNav.ts（唯一数据源），这里只按权限过滤 */
const menus = computed(() => ADMIN_NAV.filter(m => !m.superOnly || (mounted.value && authStore.isSuper)))
const menuGroups = computed(() => adminNavGroups(menus.value))

const currentLabel = computed(() => findAdminNavItem(route.path)?.label || '后台')
const userName = computed(() => authStore.user?.nickname || authStore.user?.username || '未登录')
const roleLabel = computed(() => authStore.roleLabel || '')
const initial = computed(() => (userName.value || '?').trim().slice(0, 1).toUpperCase())

function toggleCollapsed() {
  collapsed.value = !collapsed.value
  try { localStorage.setItem('admin-rail-collapsed', collapsed.value ? '1' : '0') } catch { /* 隐私模式忽略 */ }
}

function onKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape') drawerOpen.value = false
}

watch(() => route.fullPath, () => { drawerOpen.value = false })

const progress = ref(0)
const showTopBtn = ref(false)
const { data: siteConfig } = await useSiteConfig()
const bgImage = computed(() => siteConfig.value?.bgImage || '')
watch([reference, bgImage], ([active, image]) => { if (active) setImage(image) }, { immediate: true })

let rafId = 0

function onScroll() {
  // rAF 节流，避免高频滚动事件直接触发重渲染
  if (rafId) return
  rafId = requestAnimationFrame(() => {
    rafId = 0
    const scrollTop = window.scrollY
    const docHeight = document.documentElement.scrollHeight - window.innerHeight
    progress.value = docHeight > 0 ? Math.round((scrollTop / docHeight) * 100) : 0
    showTopBtn.value = scrollTop > 500
  })
}

onMounted(() => {
  mounted.value = true
  try { collapsed.value = localStorage.getItem('admin-rail-collapsed') === '1' } catch { /* 隐私模式忽略 */ }
  window.addEventListener('scroll', onScroll, { passive: true })
  window.addEventListener('keydown', onKeydown)
})

onBeforeUnmount(() => {
  window.removeEventListener('scroll', onScroll)
  window.removeEventListener('keydown', onKeydown)
  if (rafId) cancelAnimationFrame(rafId)
})

function scrollToTop() { window.scrollTo({ top: 0, behavior: 'smooth' }) }
</script>
