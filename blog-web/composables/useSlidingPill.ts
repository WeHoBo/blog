import { nextTick, onBeforeUnmount, onMounted, reactive, watch, type Ref } from 'vue'

export interface SlidingPillBox {
  x: number
  y: number
  w: number
  h: number
  ready: boolean
}

/**
 * 滑动玻璃胶囊指示器（2026-12-15）
 *
 * 行为：
 *   1. 位置/宽高跟随容器里当前 [aria-current="page"] 的项，首次就位不播动画；
 *   2. 切换时用 WAAPI 画三拍：滑向新位置（带过冲）→ 沿移动方向拉长到 1.18 →
 *      回落 0.985 → 回正（弹性回弹）；
 *   3. 「沿移动方向拉长」= 原点固定在来向一侧（向右移用 left center），
 *      前缘向外伸，看着像被拖着走；
 *   4. prefers-reduced-motion 时不播动画，只落位。
 *
 * 胶囊元素本身样式在 main.css 的 `.nav-pill`，宽高/位移由调用方绑到 box 上。
 * 容器需要 position: relative（或任意定位上下文），且滚动容器时会自动把 scrollLeft/Top 算进去。
 */
export function useSlidingPill(
  container: Ref<HTMLElement | null>,
  pill: Ref<HTMLElement | null>,
  deps: () => unknown,
  selector = '[aria-current="page"]'
) {
  const box = reactive<SlidingPillBox>({ x: 0, y: 0, w: 0, h: 0, ready: false })
  let rafId = 0
  let ro: ResizeObserver | null = null

  function measure() {
    const c = container.value
    if (!c) return null
    const active = c.querySelector<HTMLElement>(selector)
    if (!active) return null
    const cr = c.getBoundingClientRect()
    const ar = active.getBoundingClientRect()
    // 减 clientLeft/Top 是去掉容器边框；加 scrollLeft/Top 是相对滚动内容的坐标
    return {
      x: ar.left - cr.left - c.clientLeft + c.scrollLeft,
      y: ar.top - cr.top - c.clientTop + c.scrollTop,
      w: ar.width,
      h: ar.height,
    }
  }

  function refresh(animate = true) {
    if (rafId) cancelAnimationFrame(rafId)
    rafId = requestAnimationFrame(async () => {
      rafId = 0
      await nextTick()
      const el = pill.value
      const c = container.value
      if (!el || !c) return

      const next = measure()
      if (!next) {
        box.ready = false
        return
      }

      const prev = { x: box.x, y: box.y }
      const first = !box.ready || !animate
      box.x = Math.round(next.x)
      box.y = Math.round(next.y)
      box.w = Math.round(next.w)
      box.h = Math.round(next.h)
      box.ready = true

      if (first) {
        el.style.transformOrigin = 'center'
        return
      }
      if (typeof window.matchMedia === 'function'
          && window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
        return
      }

      const dx = box.x - prev.x
      const dy = box.y - prev.y
      if (!dx && !dy) return

      const horizontal = Math.abs(dx) >= Math.abs(dy)
      const dir = Math.sign(horizontal ? dx : dy)
      const axis = horizontal ? 'scaleX' : 'scaleY'
      const origin = horizontal
        ? (dir > 0 ? 'left center' : 'right center')
        : (dir > 0 ? 'center top' : 'center bottom')
      el.style.transformOrigin = origin

      const dist = Math.abs(horizontal ? dx : dy)
      const overshoot = Math.max(2, Math.min(9, dist * 0.12)) * dir
      const ox = horizontal ? overshoot : 0
      const oy = horizontal ? 0 : overshoot
      const tx = (x: number, y: number) => `translate(${x}px, ${y}px)`

      el.animate(
        [
          { transform: `${tx(prev.x, prev.y)} ${axis}(1)`, offset: 0 },
          { transform: `${tx(box.x + ox, box.y + oy)} ${axis}(1.18)`, offset: 0.5 },
          { transform: `${tx(box.x - ox * 0.35, box.y - oy * 0.35)} ${axis}(0.985)`, offset: 0.82 },
          { transform: `${tx(box.x, box.y)} ${axis}(1)`, offset: 1 },
        ],
        { duration: 520, easing: 'cubic-bezier(0.25, 1, 0.4, 1)' }
      )
    })
  }

  function onResize() {
    refresh(false)
  }

  watch(deps, () => refresh(true))

  onMounted(() => {
    refresh(false)
    if (container.value && typeof ResizeObserver !== 'undefined') {
      ro = new ResizeObserver(onResize)
      ro.observe(container.value)
    }
    window.addEventListener('resize', onResize, { passive: true })
  })

  onBeforeUnmount(() => {
    if (rafId) cancelAnimationFrame(rafId)
    ro?.disconnect()
    window.removeEventListener('resize', onResize)
  })

  return { box, refresh }
}
