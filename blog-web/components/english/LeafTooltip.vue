<script setup lang="ts">
import { ChevronRight } from 'lucide-vue-next'
import { computed } from 'vue'

const props = defineProps<{
  title: string
  subtitle: string
  preview?: string
  hint?: string
  href?: string
  goLabel?: string
  pinned?: boolean
  anchorX: number
  anchorY: number
}>()

const emit = defineEmits<{ (e: 'go'): void }>()

const pos = computed(() => {
  const vw = typeof window === 'undefined' ? 1280 : window.innerWidth
  const vh = typeof window === 'undefined' ? 800 : window.innerHeight
  const width = Math.min(264, vw - 20)
  const half = width / 2
  const left = Math.min(Math.max(props.anchorX, half + 10), vw - half - 10)
  // 靠近视口上半部就向下弹，否则向上弹；左右夹在视口内，避免贴边被裁掉
  const below = props.anchorY < vh * 0.55
  const top = below ? Math.min(props.anchorY + 16, vh - 14) : Math.max(props.anchorY - 16, 14)
  return {
    left: left + 'px',
    top: top + 'px',
    width: width + 'px',
    transform: below ? undefined : 'translateY(-100%)'
  }
})

function onClick(event: MouseEvent) {
  if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0) return
  event.preventDefault()
  emit('go')
}
</script>

<template>
  <Teleport to="body">
    <div class="leaf-tip" :class="{ pinned }" role="tooltip" :style="pos">
      <div class="tip-head">
        <svg class="tip-leaf" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
          <path class="tip-blade" d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10Z" />
          <path class="tip-vein" d="M2 21c0-3 1.85-5.36 5.08-6C9.5 14.52 12 13 13 12" />
        </svg>
        <div class="tip-text">
          <strong>{{ title }}</strong>
          <span>{{ subtitle }}</span>
        </div>
      </div>
      <p v-if="preview" class="tip-preview">{{ preview }}</p>
      <a v-if="pinned && href" class="tip-go" :href="href" @click="onClick">
        {{ goLabel || '查看词库' }} <ChevronRight :size="14" />
      </a>
      <p v-else-if="hint" class="tip-hint">{{ hint }}</p>
    </div>
  </Teleport>
</template>

<style scoped>
.leaf-tip {
  position: fixed; z-index: 3200;
  padding: 11px 13px; border-radius: 14px;
  background: #fffffb; color: #173d35;
  border: 1px solid #d5e3d8;
  box-shadow: 0 10px 30px rgba(15, 46, 38, .22), 0 2px 6px rgba(15, 46, 38, .12);
  pointer-events: none;
  font-size: 13px; line-height: 1.4;
}
.leaf-tip.pinned { pointer-events: auto }
.dark .leaf-tip { background: #17313a; color: #e6f7ee; border-color: #35515a; box-shadow: 0 12px 32px rgba(0, 0, 0, .5) }
.tip-head { display: flex; align-items: center; gap: 9px }
.tip-leaf { width: 20px; height: 20px; flex: none; color: #2f805c }
.dark .tip-leaf { color: #8eddb4 }
.tip-blade { fill: currentColor; fill-opacity: .86 }
.tip-vein { fill: none; stroke: #f7ffec; stroke-opacity: .7; stroke-width: 1.2; stroke-linecap: round }
.tip-text { min-width: 0; display: grid; gap: 1px }
.tip-text strong { font-size: 14px; font-weight: 650; overflow-wrap: anywhere }
.tip-text span { font-size: 12px; color: #5c766d }
.dark .tip-text span { color: #a9c7bd }
.tip-preview {
  margin-top: 8px; padding-top: 8px; border-top: 1px solid #e2ece5;
  font-size: 12px; color: #4c6a60; overflow-wrap: anywhere;
  display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden;
}
.dark .tip-preview { border-color: #2c474e; color: #b7d2c8 }
.tip-hint { margin-top: 7px; font-size: 12px; color: #2c7a57; font-weight: 600 }
.dark .tip-hint { color: #93dcb7 }
.tip-go {
  margin-top: 9px; display: flex; align-items: center; justify-content: space-between; gap: 6px;
  padding: 8px 11px; border-radius: 9px; background: #1f6e4d; color: #fff; font-weight: 600; font-size: 13px;
}
.tip-go:hover { background: #185c40 }
.dark .tip-go { background: #2f8a63; color: #f2fff8 }
.dark .tip-go:hover { background: #3a9c72 }
</style>
