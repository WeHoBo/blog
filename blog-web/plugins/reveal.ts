/**
 * v-reveal —— 滚动渐显（2026-12-15）
 *
 * 用法：<NuxtLink v-reveal ...>（挂在使用该指令的元素上，必须是元素本身）
 *
 * 三条约束：
 *  1) 首屏已在视口内的元素直接跳过 —— 不加隐藏类，水合后不会闪一下；
 *  2) root 取「最近的纵向滚动祖先」（ScrollPane 内部滚动、页面滚动两种情况都成立），
 *     找不到就当视口用；
 *  3) prefers-reduced-motion 时不注册任何类，元素保持可见。
 * 只触发一次：进入视口后 disconnect，不会来回闪。
 */
function findScrollParent(el: HTMLElement): HTMLElement | null {
  let p = el.parentElement
  while (p && p !== document.body && p !== document.documentElement) {
    const s = getComputedStyle(p)
    if (/(auto|scroll|overlay)/.test(s.overflowY)) return p
    p = p.parentElement
  }
  return null
}

export default defineNuxtPlugin((nuxtApp) => {
  nuxtApp.vueApp.directive('reveal', {
    mounted(el: any) {
      if (!import.meta.client) return
      if (typeof IntersectionObserver === 'undefined') return
      if (window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) return

      const root = findScrollParent(el)
      const rr = root ? root.getBoundingClientRect() : { top: 0, bottom: window.innerHeight }
      const r = el.getBoundingClientRect()
      if (r.bottom > rr.top && r.top < rr.bottom) return

      el.classList.add('is-reveal-pending')
      const io = new IntersectionObserver((entries) => {
        for (const e of entries) {
          if (!e.isIntersecting) continue
          el.classList.remove('is-reveal-pending')
          el.classList.add('is-reveal-in')
          io.disconnect()
          break
        }
      }, { root: root || null, rootMargin: '0px 0px -6% 0px' })
      io.observe(el)
      el.__revealIo = io
    },
    unmounted(el: any) {
      el.__revealIo?.disconnect?.()
    },
  })
})
