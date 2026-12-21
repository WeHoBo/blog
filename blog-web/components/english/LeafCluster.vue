<script setup lang="ts">
import type { LeafClusterLayout } from '~/utils/englishLeaves'

const props = defineProps<{
  cluster: LeafClusterLayout
  active: boolean
}>()

const emit = defineEmits<{
  (e: 'reveal', cluster: LeafClusterLayout, el: HTMLElement): void
  (e: 'conceal', cluster: LeafClusterLayout): void
  (e: 'open', cluster: LeafClusterLayout): void
}>()

function target(event: Event) {
  return event.currentTarget as HTMLElement
}
function onEnter(event: MouseEvent) {
  emit('reveal', props.cluster, target(event))
}
function onFocus(event: FocusEvent) {
  emit('reveal', props.cluster, target(event))
}
function onLeave() {
  emit('conceal', props.cluster)
}
function onClick() {
  emit('open', props.cluster)
}
</script>

<template>
  <button
    type="button" class="leaf-cluster" :class="{ 'is-active': active }"
    :style="{ left: cluster.x + '%', top: cluster.y + '%', '--cluster-rot': cluster.rotation + 'deg' }"
    :aria-label="cluster.trunkName + ' · ' + cluster.branches.length + ' 个词库，点击展开'"
    @mouseenter="onEnter"
    @mouseleave="onLeave"
    @focus="onFocus"
    @blur="onLeave"
    @click="onClick"
  >
    <svg viewBox="0 0 34 30" aria-hidden="true" focusable="false">
      <g transform="translate(0 3) rotate(-30 12 12) scale(.72)">
        <path class="cluster-blade" d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10Z" />
      </g>
      <g transform="translate(12 1) rotate(28 12 12) scale(.72)">
        <path class="cluster-blade" d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10Z" />
      </g>
      <g transform="translate(5 5) rotate(-2 12 12) scale(.82)">
        <path class="cluster-blade" d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10Z" />
        <path class="cluster-vein" d="M2 21c0-3 1.85-5.36 5.08-6C9.5 14.52 12 13 13 12" />
      </g>
    </svg>
  </button>
</template>

<style scoped>
.leaf-cluster {
  position: absolute; z-index: 2; display: block; pointer-events: auto;
  width: 40px; height: 35px; padding: 0; border: 0; background: none; cursor: pointer;
  transform: translate(-50%, -50%) rotate(var(--cluster-rot));
  color: #17694a;
  filter: drop-shadow(0 1px 2px rgba(8, 38, 24, .7));
  transition: transform .22s ease, color .22s ease, filter .22s ease;
  -webkit-tap-highlight-color: transparent;
}
.leaf-cluster::before {
  content: ''; position: absolute; inset: -32%; border-radius: 50%; z-index: -1; pointer-events: none;
  background: radial-gradient(circle, rgba(255, 252, 214, .32), rgba(255, 252, 214, 0) 68%);
}
.leaf-cluster::after { content: ''; position: absolute; inset: -6px; border-radius: 50% }
.leaf-cluster svg { display: block; width: 100%; height: 100%; overflow: visible }
.cluster-blade { fill: currentColor; fill-opacity: .95; stroke: rgba(250, 255, 225, .85); stroke-width: .9; transition: fill-opacity .22s ease }
.cluster-vein { fill: none; stroke: #f7ffec; stroke-opacity: .7; stroke-width: 1.1; stroke-linecap: round }
.dark .leaf-cluster { color: #86d8ac }
.leaf-cluster:hover, .leaf-cluster:focus-visible, .leaf-cluster.is-active {
  transform: translate(-50%, -50%) rotate(var(--cluster-rot)) scale(1.14);
  color: #0d553a;
  filter: drop-shadow(0 1px 2px rgba(8, 38, 24, .5)) drop-shadow(0 0 7px rgba(190, 240, 150, .95));
  z-index: 5;
}
.dark .leaf-cluster:hover, .dark .leaf-cluster:focus-visible, .dark .leaf-cluster.is-active { color: #b9f3d0 }
.leaf-cluster:hover .cluster-blade, .leaf-cluster:focus-visible .cluster-blade { fill-opacity: .95 }
.leaf-cluster:focus-visible { outline: 2px solid #f5f2a8; outline-offset: 3px; border-radius: 12px }
@media (prefers-reduced-motion: reduce) {
  .leaf-cluster { transition: none }
}
</style>
