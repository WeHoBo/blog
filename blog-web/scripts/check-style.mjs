/**
 * check-style.mjs —— 视觉层三条护栏（2026-12-15）
 *   1) 参考版式顶栏必须保留导航外胶囊（旧账：这里曾写 background: transparent）
 *   2) 嵌套圆角：封面内缩 4px，内圆角 = 卡片圆角 − 4px
 *   3) 透明描边 + 深色层次：内容卡边框是半透明墨线，深色卡片用 surface-2 实色
 *
 * 只断言 CSS/模板里「写死的约定」，不做渲染验证。
 * 用法：node scripts/check-style.mjs
 */
import { readFileSync } from 'node:fs'
import { resolve, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const read = (p) => readFileSync(resolve(ROOT, p), 'utf8')

const norm = (s) => s.replace(/\r\n/g, '\n')
const ref = norm(read('assets/css/reference-layout.css'))
const css = norm(read('assets/css/main.css'))
const card = norm(read('components/ArticleCard.vue'))

let failed = 0
const check = (name, fn) => {
  try { fn(); console.log(`  ✓  ${name}`) }
  catch (e) { failed++; console.log(`  ✗  ${name}\n     ${e.message}`) }
}
const must = (src, s, msg = '') => {
  if (!src.includes(s)) throw new Error(`找不到：${s} ${msg}`)
}
const mustNot = (src, s, msg = '') => {
  if (src.includes(s)) throw new Error(`不该出现：${s} ${msg}`)
}

console.log('\n导航外胶囊')

check('参考版式不再把导航胶囊设成透明', () => {
  mustNot(ref, '.edition-topbar .site-nav-links { background: transparent; }',
    '首页有外胶囊、文章页没有，就是这条造成的')
  must(ref, '.edition-topbar .site-nav-links {', '必须显式定义胶囊样式')
  must(ref, 'border: 1px solid var(--edition-rule)', '暖纸顶栏上白胶囊要靠细描边立住')
})

console.log('\n嵌套圆角')

check('封面类名挂在网格卡上', () => {
  must(card, 'article-card__cover', '封面容器要加这个类')
})

check('内圆角 = 卡片圆角 − 4px，且随 mint/sky 大圆角联动', () => {
  must(css, '--card-radius: .75rem;', '默认卡片圆角变量')
  must(css, 'calc(var(--card-radius) - 4px)', '内缩 4px 就要减 4px，否则两条弧不同心')
  must(css, "html[data-skin='mint'] .article-card,\nhtml[data-skin='sky'] .article-card { --card-radius: 1.5rem; }",
    'mint/sky 的卡片圆角是 1.5rem，变量要跟着换')
})

console.log('\n透明描边 / 深色层次')

check('内容卡边框用半透明墨线', () => {
  must(css, 'border-color: rgba(20, 16, 12, .07)', '浅色下白边在白卡上等于没边')
})

check('深色内容卡是实色 surface-2，不再是 66% 半透明', () => {
  must(css, '--surface-2: hsl(28 10% 12%)', '深色第二层表面')
  must(css, '.dark .glass-solid {\n  background-color: var(--surface-2);', '内容卡用实色拉开与页面的层次')
  mustNot(css, '.dark .glass,\n.dark .glass-solid {\n  background-color: rgba(31, 29, 26, .66)', '旧的合并规则会把卡片也变半透明')
})

console.log('\n图标线宽')

check('小尺寸图标按显示尺寸补一档线宽', () => {
  must(css, "svg[fill='none'][stroke-width='1.6'].w-3 { stroke-width: 2; }")
  must(css, "svg[fill='none'][stroke-width='1.6'].w-3\\.5 { stroke-width: 1.8; }")
})

check('悬停加粗时排除已经补偿过的小图标', () => {
  must(css, ':not(.w-3):not(.w-3\\.5) { stroke-width: 1.9; }')
})

console.log('\n正片叠底')

check('封面有 multiply 染色层，悬停淡出，深色关闭', () => {
  must(css, 'mix-blend-mode: multiply;')
  must(css, '.article-card:hover .article-card__cover::after { opacity: 0; }')
  must(css, '.dark .article-card__cover::after { display: none; }')
})

console.log('\n横向滚动 + 边缘渐隐')

check('HScroll：溢出才加 mask，两端状态分开处理，滚动条隐藏', () => {
  const h = norm(read('components/HScroll.vue'))
  must(h, 'is-overflow')
  must(h, 'at-start')
  must(h, 'at-end')
  must(h, 'mask-image: linear-gradient')
  must(h, 'scrollbar-width: none')
  must(h, 'ResizeObserver')
})

check('详情页标签与右栏分区胶囊都换成 HScroll', () => {
  const detail = norm(read('components/ArticleDetail.vue'))
  const index = norm(read('pages/index.vue'))
  must(detail, '<HScroll gap="0.5rem">')
  must(index, '<HScroll v-if="sideCats.length"')
  mustNot(index, 'flex flex-wrap gap-1.5 mb-2 px-1', '分区胶囊不能再换行铺开')
})

console.log('\n吸顶增强（1）')

check('Header：滚动后收成悬浮胶囊 + 回顶端全宽 + 阅读进度线', () => {
  const header = norm(read('components/Header.vue'))
  must(header, 'const scrolled = ref(false)')
  must(header, 'const progress = ref(0)')
  must(header, 'const pill = computed(() => scrolled.value && !rail.value && !mobileOpen.value)')
  must(header, ":class=\"scrolled ? 'h-14' : 'h-16'\"", '64 → 56px')
  must(header, 'rounded-full', '胶囊态大圆角')
  must(header, 'shadow-paper', '胶囊态暖调投影')
  must(header, 'max-w-5xl', '胶囊最大宽度居中')
  must(header, 'w-[calc(100%_-_1rem)]', '胶囊左右留白')
  mustNot(header, "'-translate-y-full'", '不再下滚隐藏：下滚只收胶囊')
  must(header, 'scaleX(${progress})', '2px 进度线靠 scaleX 拉伸')
  must(header, 'scrollHeight - window.innerHeight', '进度分母')
})

console.log('\n滚动渐显（2）')

check('v-reveal：首屏跳过、只触发一次、尊重减少动效', () => {
  const p = norm(read('plugins/reveal.ts'))
  must(p, "defineNuxtPlugin")
  must(p, 'IntersectionObserver')
  must(p, 'prefers-reduced-motion')
  must(p, 'is-reveal-pending')
  must(p, 'is-reveal-in')
  must(p, 'io.disconnect()', '只触发一次，不来回闪')
  must(p, 'root: root || null', 'root 取最近的纵向滚动祖先（ScrollPane）')
  must(p, 'findScrollParent')
})

check('渐显样式与落点', () => {
  must(css, '.is-reveal-pending { opacity: 0; translate: 0 10px; }')
  must(css, '@keyframes reveal-in')
  must(css, '@media (prefers-reduced-motion: reduce)')
  const card = norm(read('components/ArticleCard.vue'))
  const row = norm(read('components/ArticleRow.vue'))
  must(card, 'v-reveal')
  must(row, 'v-reveal')
})

console.log('\n滑动玻璃胶囊（导航当前项）')

check('useSlidingPill：位移 + 沿移动方向拉长 + 回弹 + 减少动效', () => {
  const p = norm(read('composables/useSlidingPill.ts'))
  must(p, 'getBoundingClientRect')
  must(p, 'scaleX')
  must(p, 'scaleY')
  must(p, 'left center')
  must(p, 'el.animate(')
  must(p, 'prefers-reduced-motion')
  must(p, 'ResizeObserver')
})

check('主页顶栏 + 后台侧栏 / 移动端菜单都挂 .nav-pill', () => {
  const header = norm(read('components/Header.vue'))
  const admin = norm(read('layouts/admin.vue'))
  must(header, 'ref="pillEl"')
  must(header, 'class="nav-pill"')
  must(header, 'useSlidingPill(navEl, pillEl')
  mustNot(header, 'text-white bg-gray-900 dark:bg-gray-100 dark:text-gray-900', '当前项不再铺墨块，底交胶囊')
  must(admin, 'ref="railPillEl"')
  must(admin, 'ref="mobPillEl"')
  must(admin, 'useSlidingPill(railNavEl, railPillEl')
  must(admin, 'useSlidingPill(mobNavEl, mobPillEl')
  mustNot(admin, 'dark:bg-gray-100 dark:text-gray-900 font-medium', '后台菜单当前项不再铺墨块')
})

check('玻璃胶囊：半透明玻璃 + 渐变描边细高光 + 深色分支', () => {
  must(css, '.nav-pill {')
  must(css, 'linear-gradient(180deg, rgba(255, 255, 255, .78), rgba(255, 255, 255, .18)) border-box')
  must(css, '-webkit-backdrop-filter: blur(10px) saturate(1.2)')
  must(css, '.dark .nav-pill {')
  must(css, 'box-shadow: inset 0 1px 1px rgba(255, 255, 255, .45)')
})

console.log('\n搜索命中片段 + 代码块工具条')

check('搜索命中正文：两套卡片都优先展示片段，无片段回落摘要', () => {
  must(card, 'snippet?: string')
  must(card, 'article.snippet')
  must(card, 'hlSnippet')
  must(card, 'v-if="hasSnippet"')
  must(card, 'v-else-if="article.summary"')
  const ed = norm(read('components/home/EditionCard.vue'))
  must(ed, 'snippet?: string')
  must(ed, '(article.snippet || article.summary)')
  must(ed, 'highlightKeyword(article.snippet || article.summary, keyword)')
})

check('代码块工具条：复制 / 行号 / 换行（MarkdownRenderer 增强）', () => {
  const md = norm(read('components/MarkdownRenderer.vue'))
  must(md, "copyBtn.textContent = '复制'")
  must(md, 'navigator.clipboard')
  must(md, "lineBtn.textContent = '行号'")
  must(md, "wrapBtn.textContent = '换行'")
  must(md, 'code-action-btn')
})

if (failed) {
  console.log(`\n${failed} 项未通过`)
  process.exit(1)
}
console.log('\n全部通过')
