<template>
  <div class="h-scroll-wrap" :class="{ 'is-overflow': canScroll, 'at-start': atStart, 'at-end': atEnd }">
    <div ref="el" class="h-scroll" :style="gap ? { gap } : undefined" @scroll.passive="sync">
      <slot />
    </div>
  </div>
</template>

<script setup lang="ts">
/**
 * HScroll —— 横向滚动条 + 两端边缘渐隐（2026-12-15）
 *
 * 只在内容真的溢出时才加 mask：不溢出时和普通 flex 一样，不会把第一个 /
 * 最后一个元素的边缘「虚」掉。SSR 阶段 canScroll=false，水合后再测，避免首屏闪一下。
 * 已滚到最左 / 最右时，对应那一侧的渐隐自动取消。
 */
defineProps<{ gap?: string }>()

const el = ref<HTMLElement | null>(null)
const canScroll = ref(false)
const atStart = ref(true)
const atEnd = ref(true)

function sync() {
  const n = el.value
  if (!n) return
  const max = n.scrollWidth - n.clientWidth
  canScroll.value = max > 2
  atStart.value = n.scrollLeft <= 1
  atEnd.value = n.scrollLeft >= max - 1
}

let ro: ResizeObserver | null = null

onMounted(() => {
  sync()
  ro = new ResizeObserver(sync)
  if (el.value) ro.observe(el.value)
  window.addEventListener('resize', sync)
})

onBeforeUnmount(() => {
  ro?.disconnect()
  window.removeEventListener('resize', sync)
})
</script>

<style scoped>
.h-scroll-wrap { position: relative; min-width: 0; }
.h-scroll {
  display: flex;
  gap: .5rem;
  overflow-x: auto;
  overscroll-behavior-x: contain;
  scroll-snap-type: x proximity;
  -webkit-overflow-scrolling: touch;
  scrollbar-width: none;
  -ms-overflow-style: none;
}
.h-scroll::-webkit-scrollbar { display: none; }
.h-scroll > :deep(*) { flex: 0 0 auto; scroll-snap-align: start; }
/* 两侧都溢出（在中间）：左右各 16px 渐隐 */
.h-scroll-wrap.is-overflow:not(.at-start):not(.at-end) .h-scroll {
  -webkit-mask-image: linear-gradient(to right, transparent 0, #000 16px, #000 calc(100% - 16px), transparent 100%);
  mask-image: linear-gradient(to right, transparent 0, #000 16px, #000 calc(100% - 16px), transparent 100%);
}
/* 已在最左：只遮右侧 */
.h-scroll-wrap.is-overflow.at-start:not(.at-end) .h-scroll {
  -webkit-mask-image: linear-gradient(to right, #000 0, #000 calc(100% - 16px), transparent 100%);
  mask-image: linear-gradient(to right, #000 0, #000 calc(100% - 16px), transparent 100%);
}
/* 已在最右：只遮左侧 */
.h-scroll-wrap.is-overflow.at-end:not(.at-start) .h-scroll {
  -webkit-mask-image: linear-gradient(to right, transparent 0, #000 16px, #000 100%);
  mask-image: linear-gradient(to right, transparent 0, #000 16px, #000 100%);
}
</style>
