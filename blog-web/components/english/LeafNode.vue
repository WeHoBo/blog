<script setup lang="ts">
import type { LeafNodeLayout } from '~/utils/englishLeaves'

const props = defineProps<{
  leaf: LeafNodeLayout
  href: string
  label: string
  active: boolean
}>()

const emit = defineEmits<{
  (e: 'reveal', leaf: LeafNodeLayout, el: HTMLElement, pinned: boolean): void
  (e: 'conceal', leaf: LeafNodeLayout): void
  (e: 'go', leaf: LeafNodeLayout): void
}>()

let pointer = 'mouse'

function target(event: Event) {
  return event.currentTarget as HTMLElement
}
function onPointerDown(event: PointerEvent) {
  pointer = event.pointerType || 'mouse'
}
function onEnter(event: MouseEvent) {
  emit('reveal', props.leaf, target(event), false)
}
function onFocus(event: FocusEvent) {
  emit('reveal', props.leaf, target(event), false)
}
function onLeave() {
  emit('conceal', props.leaf)
}
function onClick(event: MouseEvent) {
  // 新标签页 / 新窗口打开：交给浏览器默认行为
  if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0) return
  // 触屏没有 hover：第一次点只显示名称，再点一次（或点提示框里的按钮）才进入词库
  if (pointer === 'touch' && event.detail > 0 && !props.active) {
    event.preventDefault()
    emit('reveal', props.leaf, target(event), true)
    return
  }
  event.preventDefault()
  emit('go', props.leaf)
}
</script>

<template>
  <a
    class="leaf" :class="['tone-' + leaf.tone, { 'is-active': active }]"
    :href="href" :aria-label="label"
    :style="{ left: leaf.x + '%', top: leaf.y + '%', '--leaf-rot': leaf.rotation + 'deg', '--leaf-size': leaf.size + 'px' }"
    @pointerdown="onPointerDown"
    @mouseenter="onEnter"
    @mouseleave="onLeave"
    @focus="onFocus"
    @blur="onLeave"
    @click="onClick"
  >
    <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">
      <path class="leaf-blade" d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10Z" />
      <path class="leaf-vein" d="M2 21c0-3 1.85-5.36 5.08-6C9.5 14.52 12 13 13 12" />
    </svg>
  </a>
</template>

<style scoped>
.leaf {
  position: absolute; z-index: 2; display: block; pointer-events: auto;
  width: var(--leaf-size); height: var(--leaf-size);
  transform: translate(-50%, -50%) rotate(var(--leaf-rot));
  color: var(--leaf-tone, #2e8b57);
  filter: drop-shadow(0 1px 2px rgba(8, 38, 24, .7));
  transition: transform .22s ease, color .22s ease, filter .22s ease;
  -webkit-tap-highlight-color: transparent;
}
/* 树冠本身很花，给每片叶一层很淡的日光晕，叶片才不会被背景吞掉（仍不显示文字） */
.leaf::before {
  content: ''; position: absolute; inset: -34%; border-radius: 50%; z-index: -1; pointer-events: none;
  background: radial-gradient(circle, rgba(255, 252, 214, .32), rgba(255, 252, 214, 0) 68%);
}
.leaf::after { content: ''; position: absolute; inset: -10px; border-radius: 50% }
.leaf svg { display:block; width:100%; height:100%; overflow:visible }
.leaf-blade { fill: currentColor; fill-opacity: .95; stroke: rgba(250, 255, 225, .9); stroke-width: .9; transition: fill-opacity .22s ease }
.leaf-vein { fill: none; stroke: #f7ffec; stroke-opacity: .75; stroke-width: 1.1; stroke-linecap: round }
.leaf.tone-0 { --leaf-tone: #0f5c43; --leaf-hot: #0a4632 }
.leaf.tone-1 { --leaf-tone: #2e8b57; --leaf-hot: #1c6a42 }
.leaf.tone-2 { --leaf-tone: #a9d65c; --leaf-hot: #c6ee78 }
.dark .leaf.tone-0 { --leaf-tone: #6ecb9a; --leaf-hot: #c0f6d6 }
.dark .leaf.tone-1 { --leaf-tone: #93dcb3; --leaf-hot: #d2fbe2 }
.dark .leaf.tone-2 { --leaf-tone: #d3f18a; --leaf-hot: #ecffb8 }
.leaf:hover, .leaf:focus-visible, .leaf.is-active {
  transform: translate(-50%, -50%) rotate(var(--leaf-rot)) scale(1.24);
  color: var(--leaf-hot);
  filter: drop-shadow(0 1px 2px rgba(8, 38, 24, .5)) drop-shadow(0 0 7px rgba(190, 240, 150, .95));
  z-index: 5;
}
.leaf:hover .leaf-blade, .leaf:focus-visible .leaf-blade, .leaf.is-active .leaf-blade { fill-opacity: .96 }
.leaf:focus-visible { outline: 2px solid #f5f2a8; outline-offset: 3px; border-radius: 45% 10% 45% 10% }
@media (prefers-reduced-motion: reduce) {
  .leaf { transition: none }
}
</style>
