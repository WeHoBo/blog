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

check('内容卡边框用半透明蓝黑细线', () => {
  must(css, 'border-color: rgba(15, 23, 42, .08)', '浅色下白边在白卡上等于没边（2026-12-16 换成冷色细线）')
})

check('深色内容卡是实色 surface-2，不再是 66% 半透明', () => {
  must(css, '--surface-2: hsl(222 20% 12%)', '深色第二层表面（冷调）')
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

console.log('\n晴岚主风格（2026-12-19 定稿：顶部导航 + 学习统计热力图）')

check('默认皮肤是 studio，皮肤只保留 4 套（晴岚 / 拾光手记 / 山岚书架 / 暖纸）', () => {
  const skin = norm(read('composables/useSkin.ts'))
  must(skin, "export const DEFAULT_SKIN: SkinId = 'studio'")
  const kept = ["id: 'studio'", "id: 'journal'", "id: 'alpine'", "id: 'paper'"]
  for (const k of kept) must(skin, k, `缺少保留的皮肤 ${k}`)
  for (const gone of ['sidebar', 'mint', 'sky', 'platform', 'album']) {
    mustNot(skin, `id: '${gone}'`, `已删除的皮肤 ${gone} 不应再出现`)
  }
  const shell = norm(read('composables/useReferenceShell.ts'))
  must(shell, "const rail = computed(() => current.value.layout === 'platform' || current.value.layout === 'album')", '晴岚走顶部导航，不能再进左竖栏壳')
  mustNot(shell, "|| studio.value", 'studio 不再走 rail')
})

check('橙色主色 + 冷白页面底色，色相滑块同步', () => {
  must(css, '--ps: 68%;', '饱和度（橙色主按钮）')
  must(css, '--pl: 48%;', '明度')
  must(css, '--page-bg: hsl(214 33% 98%);', '冷白页面底')
  must(css, 'hsl(0 68% 50%) 0%', '色相滑块渐变必须与主题同饱和/明度')
  must(css, 'hsl(360 68% 50%) 100%')
  const tw = norm(read('tailwind.config.ts'))
  must(tw, "500: 'hsl(218 13% 44%)'", 'gray 换成冷中性灰')
})

check('晴岚导航：顶部常驻 + 当前项橙色短横线 + 下滚长胶囊（Header 自带 pill 状态机）', () => {
  must(css, "html[data-skin='studio'] .site-navigation .site-nav-links a[aria-current='page'] {", '当前项橙色文字')
  must(css, "html[data-skin='studio'] .site-navigation .site-nav-links a[aria-current='page']::after {", '底部短横线')
  must(css, "html[data-skin='studio'] .site-navigation .site-nav-links .nav-pill { display: none; }", '晴岚不用墨色胶囊')
  const header = norm(read('components/Header.vue'))
  must(header, "{ to: '/about', label: '关于我' }", '导航按参考稿叫「关于我」')
  must(header, "const pill = computed(() => scrolled.value && !rail.value && !mobileOpen.value)", '下滚收长胶囊的开关')
  must(header, "rounded-full", '胶囊态圆角')
  must(header, "w-[calc(100%_-_1rem)]", '胶囊左右留白')
  const layout = norm(read('layouts/default.vue'))
  must(layout, "'home-banner': homeBanner && !reference && !studio", '晴岚自带横幅，不能再顶出 280px 壁纸留白')
  must(layout, "currentSkin.layout !== 'platform' && !studio", '晴岚首页横幅模式下不叠站点壁纸')
})

check('首页 studio 分支 + HomeStudio：山景横幅 / 五格统计 / 精选三卡 / 学习统计热力图', () => {
  const idx = norm(read('pages/index.vue'))
  must(idx, "v-else-if=\"layoutFamily === 'studio'\"", '首页要有 studio 分支')
  must(idx, '<HomeStudio')
  must(idx, 'v-bind="filterResultProps"', '筛选态复用结果组件')
  const home = norm(read('components/home/HomeStudio.vue'))
  must(home, '保持好奇，持续探索。')
  must(home, '用代码记录成长，用文字观察世界。')
  must(home, '精选文章')
  must(home, '最近更新')
  must(home, '热门标签')
  must(home, '学习统计')
  must(home, '/article/contribution?month=', '热力图复用既有月度贡献接口')
  must(home, 'st-heat__cell', 'GitHub 风格 16 周热力图')
  must(home, 'grid-template-columns: repeat(5, minmax(0, 1fr))', '五格统计')
  must(home, 'grid-template-columns: repeat(3, minmax(0, 1fr))', '精选三张封面卡')
})

check('晴岚横幅接入全站壁纸系统 + 水波纹（2026-12-19 修复）', () => {
  const skin = norm(read('composables/useSkin.ts'))
  const home = norm(read('components/home/HomeStudio.vue'))
  // studio 定义段里必须有 wallpaper，否则 useWallpaper.source 恒为 'none'（外观设置背景来源与模式全灰、无波浪）
  const studioAt = skin.indexOf("id: 'studio'")
  must(skin, 'wallpaper: {', 'studio 皮肤缺 wallpaper 字段 → 壁纸系统不生效')
  const wallpaperAt = skin.indexOf("id: 'studio'") >= 0 ? skin.indexOf('wallpaper: {', studioAt) : -1
  const nextSkinAt = skin.indexOf("id: 'journal'", studioAt)
  if (!(studioAt >= 0 && wallpaperAt > studioAt && (nextSkinAt < 0 || wallpaperAt < nextSkinAt))) {
    throw new Error('wallpaper 必须写在 studio 皮肤定义内')
  }
  must(home, '<WallpaperArtwork v-if="visible" :skin="currentSkin" :image="siteImage" @image-error="markImageFailed" />', '横幅底图复用全站壁纸组件')
  must(home, 'const { visible, bannerVisible, wave, siteImage, markImageFailed } = useWallpaper()', '横幅读取壁纸状态')
  must(home, '<BannerWaves v-if="wave && bannerVisible" />', '横幅要挂水波纹并受波浪开关控制')
  must(home, 'class="st-hero__scrim"', '站长图/渐变上叠可读性遮罩')
  must(home, '<div v-if="!siteImage" class="st-hero__sky">', '无站长图时保留自绘山景')
})

check('晴岚横幅通栏：占满顶部整屏宽（不是居中卡片的一部分）', () => {
  const layout = norm(read('layouts/default.vue'))
  const home = norm(read('components/home/HomeStudio.vue'))
  must(layout, "'studio-bleed': homeBanner && studio", '晴岚首页主区要去掉水平内边距')
  must(css, '#site-main.studio-bleed { padding-top: 4rem; padding-left: 0; padding-right: 0; overflow-x: clip; }', '通栏主区规则：顶到导航下沿 + 去掉左右内边距 + 裁掉 100vw 溢出')
  must(home, 'width: 100vw;', '横幅宽度铺满视口')
  must(home, 'margin-left: calc(50% - 50vw);', '横幅向左溢出到屏幕边缘')
  must(home, 'margin-right: calc(50% - 50vw);', '横幅向右溢出到屏幕边缘')
  must(home, 'margin-top: -1rem;', '抵消 .st-home 顶部内边距，贴住导航栏下沿')
  mustNot(home, 'border-radius: 1.35rem;', '通栏横幅不应再是大圆角卡片')
  must(home, 'min-height: clamp(240px, 20vw, 360px);', '通栏横幅高度随视口放宽')
})

if (failed) {
  console.log(`\n${failed} 项未通过`)
  process.exit(1)
}
console.log('\n全部通过')
