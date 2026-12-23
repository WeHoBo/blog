/**
 * check-style.mjs —— 视觉层三条护栏（2026-12-15）
 *   1) 参考版式顶栏必须保留导航外胶囊（旧账：这里曾写 background: transparent）
 *   2) 嵌套圆角：封面内缩 4px，内圆角 = 卡片圆角 − 4px
 *   3) 透明描边 + 深色层次：内容卡边框是半透明墨线，深色卡片用 surface-2 实色
 *
 * 只断言 CSS/模板里「写死的约定」，不做渲染验证。
 * 用法：node scripts/check-style.mjs
 */
import { existsSync, readFileSync, readdirSync } from 'node:fs'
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

check('主页顶栏挂 .nav-pill；后台侧栏改用橙棕色选中态（不再用深色胶囊）', () => {
  const header = norm(read('components/Header.vue'))
  const admin = norm(read('layouts/admin.vue'))
  must(header, 'ref="pillEl"')
  must(header, 'class="nav-pill"')
  must(header, 'useSlidingPill(navEl, pillEl')
  mustNot(header, 'text-white bg-gray-900 dark:bg-gray-100 dark:text-gray-900', '当前项不再铺墨块，底交胶囊')
  mustNot(admin, 'railPillEl', '后台侧栏不用深色滑动胶囊')
  mustNot(admin, 'mobPillEl', '后台小屏改为抽屉导航')
})

check('后台导航：统一元数据 + 5 功能分组 + Lucide 图标 + 可折叠', () => {
  const nav = norm(read('utils/adminNav.ts'))
  const admin = norm(read('layouts/admin.vue'))
  const navComp = norm(read('components/AdminNav.vue'))
  must(nav, 'ADMIN_NAV', '导航唯一数据源')
  must(nav, '工作空间', '分组：工作空间')
  must(nav, '内容管理', '分组：内容管理')
  must(nav, '互动管理', '分组：互动管理')
  must(nav, '用户与权限', '分组：用户与权限')
  must(nav, 'AI 服务', '分组：AI 服务')
  must(nav, '系统管理', '分组：系统管理')
  must(nav, "to: '/admin/series'", '系列管理入口')
  must(nav, "label: '系列管理'", '统一命名：系列管理')
  must(nav, 'lucide-vue-next', '图标库：Lucide')
  must(nav, 'superOnly', '超管入口标记保留')
  must(admin, 'ADMIN_NAV', 'layout 从唯一数据源取菜单')
  must(admin, 'collapsed', '侧栏可折叠')
  must(admin, 'localStorage', '折叠状态持久化')
  must(admin, 'drawerOpen', '小屏抽屉导航')
  must(navComp, 'aria-current', '当前路由高亮')
  must(navComp, 'stroke-width', '线性图标线宽')
  must(navComp, 'text-primary-700', '选中态用主题色（橙棕）')
  must(navComp, 'title="collapsed', '收起后悬停提示')
})

check('后台工作台：取数可用 + 阅读总量 + AI 状态（2026-12-20 P2）', () => {
  const dash = norm(read('pages/admin/index.vue'))
  must(dash, 'const { get } = useApi()', '必须解构 useApi，否则 get 未定义 → 统计全是「—」')
  must(dash, '阅读总量', '统计卡：阅读总量')
  must(dash, '待处理举报', '统计卡：待处理举报')
  must(dash, 'fetchViewTotal', '阅读总量按文章列表累加（后端暂无聚合接口）')
  must(dash, '/admin/ai/usage/summary', 'AI 服务卡：今日用量')
  must(dash, '/admin/ai/usage/budget', 'AI 服务卡：今日预算/熔断')
  must(dash, 'refresh()', '支持手动刷新')
})

check('后台页面取数护栏：用到 get/post/put/del 就必须先解构 useApi', () => {
  const bad = []
  const walk = (dir) => {
    for (const e of readdirSync(resolve(ROOT, dir), { withFileTypes: true })) {
      const rel = `${dir}/${e.name}`
      if (e.isDirectory()) { walk(rel); continue }
      if (!e.name.endsWith('.vue')) continue
      const src = norm(read(rel))
      const usesApi = /\b(?:await\s+)?(?:get|post|put|del)<[^>]*>\(|\b(?:await\s+)?(?:get|post|put|del)\(['"`]\//.test(src)
      if (usesApi && !src.includes('useApi()')) bad.push(rel)
    }
  }
  walk('pages/admin')
  if (bad.length) throw new Error(`缺少 useApi() 解构：${bad.join('、')}`)
})

check('后台页头统一：所有后台页用 AdminPageHeader（面包屑 + 标题 + 描述 + 操作区）', () => {
  const head = norm(read('components/AdminPageHeader.vue'))
  must(head, 'aria-label="面包屑"', '页头含面包屑')
  must(head, 'adminBreadcrumb(route.path)', '面包屑/标题/描述默认从菜单元数据推导')
  must(head, '<slot name="meta" />', '标题旁可放状态徽标（编辑器保存状态）')
  must(head, 'rootLabel', '非后台页面（作者中心）可覆盖面包屑根节点')
  const editor = norm(read('components/ArticleEditor.vue'))
  must(editor, '<AdminPageHeader', '编辑器共用页头（后台写文章/编辑文章 + 作者投稿）')
  must(editor, "isAuthorMode ? '作者中心'", '作者模式面包屑根节点改「作者中心」')
  const skip = new Set(['pages/admin/background-preview.vue', 'pages/admin/articles/create.vue', 'pages/admin/articles/[id].vue'])
  const bad = []
  const walk = (dir) => {
    for (const e of readdirSync(resolve(ROOT, dir), { withFileTypes: true })) {
      const rel = `${dir}/${e.name}`
      if (e.isDirectory()) { walk(rel); continue }
      if (!e.name.endsWith('.vue') || skip.has(rel)) continue
      const src = norm(read(rel))
      if (!src.includes('AdminPageHeader')) bad.push(`${rel}（未接页头）`)
      else if (src.includes('<h1')) bad.push(`${rel}（仍留着旧 h1）`)
    }
  }
  walk('pages/admin')
  if (bad.length) throw new Error(bad.join('、'))
})

check('系统设置二级 Tab（2026-12-20 P4）：6 个分区 + 地址栏同步 + 未保存圆点', () => {
  const s = norm(read('pages/admin/settings.vue'))
  must(s, 'const TABS = [', 'Tab 清单集中定义')
  for (const [id, label] of [['basic', '基础信息'], ['banner', '首页横幅'], ['appearance', '外观背景'], ['about', '关于页'], ['ai', 'AI 助手'], ['maintain', '维护']]) {
    must(s, `id: '${id}'`, `Tab：${label}`)
  }
  must(s, 'role="tablist"', 'Tab 栏语义')
  must(s, 'role="tab"', 'Tab 按钮语义')
  must(s, 'role="tabpanel"', '面板语义')
  must(s, 'v-show="tab ===', '用 v-show 切 Tab（不销毁输入框，避免丢值）')
  mustNot(s, 'v-if="tab ===', '不能用 v-if 切 Tab')
  must(s, 'route.query.tab', '当前 Tab 写进地址栏，刷新/分享能回到同一分区')
  must(s, 'router.replace({ query: next })', '切 Tab 只改 query，不重新取数')
  must(s, 'tabDirty', '页签上标出该分区有未保存修改')
  must(s, 'changeCount', '保存按钮旁显示未保存项数')
  must(s, '申请设置', '维护页说明「申请设置」在独立菜单，不在这里重复')
})

check('分类管理：树形表格 + 折叠/搜索/排序菜单 + 抽屉表单（2026-12-20）', () => {
  const c = norm(read('pages/admin/categories.vue'))
  must(c, 'visibleRows', '树形表格：父分类 + 子分类展平成行')
  must(c, '本分类', '父分类同时显示直属篇数，避免「16 篇 vs 子分类合计 14」的歧义')
  must(c, 'row.slug !== row.name', '名称与别名相同时不重复展示别名')
  mustNot(c, '暂无子分类', '无子分类的父分类不再占一行空占位')
  must(c, 'collapsed', '父分类可折叠')
  must(c, 'toggleAll', '展开全部 / 收起全部')
  must(c, '展开全部', '按钮文案：展开全部')
  must(c, '收起全部', '按钮文案：收起全部')
  must(c, 'MoreHorizontal', '行操作收进「⋯」更多菜单')
  must(c, 'moveSibling', '上移 / 下移调整同级排序')
  must(c, 'descendantIds', '编辑时父分类下拉禁用自身与子孙（防循环层级）')
  must(c, 'drawerOpen', '新建 / 编辑改用右侧抽屉')
  must(c, 'aria-modal="true"', '抽屉弹窗语义')
  must(c, 'relatedTotal', '顶部统计：关联文章')
})

check('标签管理：标签库 + 使用次数 + 查看使用该标签的文章（2026-12-20）', () => {
  const t = norm(read('pages/admin/tags.vue'))
  must(t, 'visibleTags', '标签列表')
  must(t, '按使用次数排序', '按文章数倒序展示')
  must(t, '已使用', '顶部统计：已使用标签数')
  must(t, '关联文章', '顶部统计：关联文章数')
  must(t, '查看文章', '更多菜单里可查看文章')
  must(t, '/tag/', '查看文章跳转公开标签页')
  must(t, 't.slug !== t.name', '名称与别名相同时不重复展示别名')
  must(t, 'dialogVisible', '新增 / 编辑用小弹窗')
})

check('内容列表差异化布局（2026-12-20 第二批）：评论信息流 / 友链卡片 / 系列卡片', () => {
  const c = norm(read('pages/admin/comments.vue'))
  must(c, 'ossImage(c.avatar', '评论信息流：头像（无头像回落首字母）')
  must(c, 'initialOf(c)', '评论信息流：首字母头像兜底')
  must(c, 'commentTotal', '顶部显示评论总数')
  must(c, 'reportTotal', '举报页签显示举报总数')
  mustNot(c, 'min-w-[860px]', '评论不再用 860px 宽表格')
  const l = norm(read('pages/admin/links.vue'))
  must(l, 'grid-cols-1 sm:grid-cols-2 xl:grid-cols-3', '友链卡片墙（响应式三列）')
  must(l, 'initialOf(l)', '友链无头像回落首字母')
  mustNot(l, 'min-w-[720px]', '友链不再用 720px 宽表格')
  const s = norm(read('pages/admin/series/index.vue'))
  must(s, 'aspect-[16/9]', '系列卡片封面 16:9')
  must(s, 'Library', '无封面时的占位图标')
  mustNot(s, 'min-w-[680px]', '系列不再用 680px 宽表格')
  must(s, 'toggleFeatured', '精品系列开关保留')
  must(s, 'v-if="isSuper"', '精品系列仅超管可设')
})

check('操作日志：四格统计 + 时间线/表格双视图（2026-12-20 收尾）', () => {
  const l = norm(read('pages/admin/logs.vue'))
  must(l, '/admin/log/stats', '顶部统计取数（日志总数/今日操作/今日失败/今日活跃用户）')
  for (const k of ['日志总数', '今日操作', '今日失败', '今日活跃用户']) must(l, k, `统计卡：${k}`)
  must(l, "view = ref<'timeline' | 'table'>('timeline')", '默认时间线视图（看最近活动）')
  must(l, 'role="group"', '视图切换按钮组语义')
  must(l, 'aria-pressed', '切换按钮按下态')
  must(l, '<ol', '时间线用有序列表')
  must(l, 'min-w-[880px]', '表格视图保留原 7 列（宽表横向滚动）')
  must(l, 'fmtNum', '统计数字千分位，空值显示「—」而不是 0')
  must(l, 'copyRid', '请求 ID 可复制（拿去找日志）')
})

check('统一视觉规范（2026-12-20 收尾）：后台底色 / 面板圆角描边 / 参考版式兼容 rounded-xl', () => {
  const admin = norm(read('layouts/admin.vue'))
  must(admin, 'bg-[#F1F5F7]', '后台页面底色 #F1F5F7（与纯白面板拉开层次）')
  mustNot(admin, 'bg-white/95', '侧栏不再用半透明底（滚动时透出正文）')
  must(ref, 'bg-white:is(.rounded-lg, .rounded-xl)', '参考版式暖纸描边同时覆盖 rounded-lg / rounded-xl')
  // 后台页面板一律 rounded-xl + border-gray-100 + shadow-sm；旧写法不许回流
  const bad = []
  const walk = (dir) => {
    for (const e of readdirSync(resolve(ROOT, dir), { withFileTypes: true })) {
      const rel = `${dir}/${e.name}`
      if (e.isDirectory()) { walk(rel); continue }
      if (!e.name.endsWith('.vue')) continue
      const src = norm(read(rel))
      if (src.includes('rounded-lg shadow-sm')) bad.push(`${rel}（面板仍是 rounded-lg shadow-sm）`)
      if (src.includes('shadow-paper')) bad.push(`${rel}（残留 shadow-paper）`)
      if (src.includes('bg-white dark:bg-gray-800 rounded-lg shadow-lg')) bad.push(`${rel}（弹窗仍是 rounded-lg）`)
    }
  }
  walk('pages/admin')
  if (bad.length) throw new Error(bad.join('、'))
})

check('英语树（2026-12-21）：导航入口 / 树页 / 单词页 / 后台管理 / 倒排索引与超管筛选', () => {
  const header = norm(read('components/Header.vue'))
  must(header, 'to="/english"', '移动端菜单也有英语树入口')
  must(norm(read('components/ReferenceRail.vue')), "{ to: '/english'", '参考版式侧栏有英语树入口')
  must(norm(read('components/home/SkinSidebar.vue')), "{ to: '/english'", '手记版式侧栏有英语树入口')
  const nav = norm(read('utils/adminNav.ts'))
  must(nav, "to: '/admin/english'", '后台导航有英语树管理')
  must(nav, 'TreeDeciduous', '菜单图标走 Lucide')

  const home = norm(read('pages/english/index.vue'))
  must(home, "useAsyncData('english-tree'", '树页用 useAsyncData 取数（SSR 可用）')
  must(home, 'tree-root', '树根入口（进「所有单词」）')
  must(home, ':to="wordUrl()"', '树根指向总词库')
  must(home, ':to="wordUrl(trunk.id)"', '主干可点击进入对应词库')
  must(home, ':to="wordUrl(trunk.id, branch.id)"', '枝干可点击进入对应分组')
  must(home, 'layoutLeaves', '叶片位置由布局函数按树冠区域计算（不硬编码坐标）')
  must(home, 'EnglishLeafNode', '叶片节点是独立组件（SVG，默认只显示形状）')
  must(home, 'EnglishLeafCluster', '大量词库自动聚合为叶簇')
  must(home, 'EnglishLeafTooltip', '悬停 / 聚焦才显示名称与词数')
  must(home, '全部词库', '顶栏与面板统一叫「词库」')
  must(home, '词汇分类', '目录入口改叫「词汇分类」')
  must(home, 'class="branch-panel"', '「全部词库」面板可一键展开完整列表')
  mustNot(home, 'sprig-cluster', '旧文字胶囊枝干已移除')
  mustNot(home, 'trunk.branches.slice(0, 2)', '旧上限已移除')
  must(home, 'branchCount', '面板标题显示词库总数')
  must(home, 'oak.webp', '真实树形背景图')
  must(home, 'oak-night.webp', '深色模式树图')
  must(home, 'tree.total.toLocaleString()', '树页显示总单词数')

  const words = norm(read('pages/english/words.vue'))
  must(words, 'wordOrigins(tree, word)', '单词标注来源主干与全部枝干')
  must(words, 'englishLevels', '五档熟练度')
  must(words, '只看单词和音标', '可只看单词和音标（其余遮盖）')
  must(words, 'reveals.add(', '被遮盖内容可手动揭开')
  must(words, 'localStorage', '显示偏好存本地')
  must(words, 'auth.isSuper', '按熟练度筛选只给超管')
  must(words, 'englishScope', '非法 trunk/branch 参数走兜底，不白屏')
  must(words, 'aria-label="检索当前词库"', '各单词区都有检索框')
  must(words, 'searchScope', '检索范围可选（仅单词 / 单词+译文 / 全部）')
  must(words, 'scope: searchScope.value', '单词页检索把范围传给后端')
  must(words, 'searchHitName', '命中来源标签（单词 / 译文 / 例句 / 例句翻译）')
  must(words, 'hit.text', '命中例句时显示上下文片段，解释为何被搜到')
  must(words, 'word.related', '单词卡片显示挂载的家族词汇（不是家族标签）')
  must(words, 'related-list', '家族词汇列出关联单词的拼写、词性与汉语意思')
  must(words, '查看全部', '家族词汇超过默认条数可展开全部')
  if (words.includes('word.familyWords') || words.includes('{{ word.family }}')) {
    throw new Error('单词页不再展示分类家族块（family/familyWords 仅后台分类使用）')
  }

  if (existsSync(resolve(ROOT, 'pages/admin/english.vue'))) {
    throw new Error('pages/admin/english.vue 与 pages/admin/english/ 目录并存会让子路由嵌套，管理页必须用 pages/admin/english/index.vue')
  }
  const admin = norm(read('pages/admin/english/index.vue'))
  must(admin, '<AdminPageHeader', '后台页头统一')
  if ((admin.match(/<script setup/g) || []).length !== 1) throw new Error('后台英语树页只能有一个 <script setup>（曾重复出现两个导致 SFC 编译失败）')
  must(admin, "api.save('words'", '单词增改')
  must(admin, 'api.members(', '枝干成员：复制 / 移出（不删原词）')
  must(admin, "remove('branches', b.id, b.name)", '每个枝干胶囊上都能直接删除（不必先选中）')
  must(admin, '新增枝干', '枝干可自定义命名')
  must(admin, '清空所有词汇', '超管可清空全部词库')
  must(admin, 'api.clear()', '清空走后端接口，不直接改库')
  must(admin, 'auth.isSuper', '清空按钮只给超管')
  must(admin, '主干和枝干会保留', '确认文案说清楚清空范围')
  must(admin, '不可撤销', '确认文案提示不可撤销')
  must(admin, '导入词库', 'CSV / Excel 批量导入')
  must(admin, 'saving', '写操作防重复提交')
  must(admin, 'to="/admin/english/confusable"', '页头有「防混淆词库」入口')
  must(admin, '防混淆词库', '按钮名称叫「防混淆词库」')
  if (admin.indexOf('防混淆词库') > admin.indexOf('查看英语树')) {
    throw new Error('「防混淆词库」按钮必须放在「查看英语树」左边')
  }
  must(admin, 'englishScopes', '后台检索也可切换范围')
  must(admin, 'scope: searchScope.value', '后台检索把范围传给后端')
  must(admin, 'searchHitName', '后台列表显示命中来源')
  must(admin, 'hit.text', '后台列表显示命中例句片段')
  must(admin, "family: family.value", '编辑单词时原样保留分类家族，不被清空')
  must(admin, 'relatedPick', '后台编辑可搜索单词并一键添加为家族词汇')
  must(admin, 'api.related(', '家族词汇走独立接口整组保存')
  must(admin, '家族词汇', '后台对话框有家族词汇区块')
  must(admin, '第 7 列可选填「家族」', '导入说明写明第 7 列家族')
  if (admin.includes('家族词汇（可选）')) {
    throw new Error('后台对话框不再用文本框填写家族，改为搜索添加单词的家族词汇区块')
  }

  const confusable = norm(read('pages/admin/english/confusable.vue'))
  must(confusable, "definePageMeta({ layout: 'admin', middleware: 'admin' })", '防混淆词库是后台页，需管理员中间件')
  if ((confusable.match(/<script setup/g) || []).length !== 1) throw new Error('防混淆词库页只能有一个 <script setup>')
  must(confusable, '<AdminPageHeader', '防混淆词库页头统一')
  must(confusable, 'api.units()', '列表读取单元词库（useAsyncData）')
  must(confusable, 'api.saveUnit(', '新建 / 重命名单元词库')
  must(confusable, 'api.removeUnit(', '删除单元词库走后端接口')
  must(confusable, 'api.unitMembers(', '添加 / 移出单词走成员接口')
  must(confusable, '不会删除单词本身', '删除单元词库只解散分组，不删单词')
  must(confusable, 'unit-grid', '多个单元词库分开平铺展示')
  must(confusable, 'activeUnit', '选中哪个单元词库就只管理哪一组单词')
  must(confusable, 'englishScopes', '检索单词时可切换检索范围')
  must(confusable, 'searchHitName', '检索结果标注命中来源')
  must(confusable, 'api.words(', '复用词库检索接口查找要添加的单词')
  must(confusable, '新建并添加', '还没有单元词库时检索后可直接新建并添加')
  must(confusable, 'saving', '写操作防重复提交')

  const util = norm(read('utils/english.ts'))
  must(util, "['尚未学习', '不认识', '模糊', '认识', '熟练', '已掌握']", '熟练度档位：不认识 / 模糊 / 认识 / 熟练 / 已掌握')
  must(util, "name: '仅单词'", '检索范围：仅单词')
  must(util, "name: '单词 + 译文'", '检索范围：单词 + 译文')
  must(util, "name: '全部（含例句）'", '检索范围：全部（含例句）')
  must(util, 'ENGLISH_DEFAULT_SCOPE', '默认检索范围集中在一个常量，方便后续收紧')
  must(util, "example: '命中例句'", '命中来源标签：命中例句')
  must(util, "translation: '命中例句翻译'", '命中来源标签：命中例句翻译')
  const useEng = norm(read('composables/useEnglish.ts'))
  must(useEng, "admin + 'vocabulary/clear'", '清空接口走统一封装')
  must(useEng, "admin + 'units'", '防混淆词库接口走统一封装')
  must(useEng, "admin + 'units/' + unitId + '/members'", '单元词库成员接口走统一封装')

  // 英语树叶片改版（2026-12-21）：隐形叶片 + 悬停提示 + 大量聚合
  const leafLayout = norm(read('utils/englishLeaves.ts'))
  must(leafLayout, 'CROWN_ZONES', '叶片按主干树冠区域分布（左冠 / 顶部 / 右冠）')
  must(leafLayout, 'LEAF_CLUSTER_FROM', '词库过多时自动聚合成叶簇')
  must(leafLayout, 'LEAF_DIRECT_MAX', '词库多时仍保留前 8 个家族单片可直达')
  must(leafLayout, 'branch.total > 0', '0 词家族不画叶子（避免点了进空词库）')
  const leafNode = norm(read('components/english/LeafNode.vue'))
  must(leafNode, '@focus="onFocus"', '键盘 Tab 聚焦也能显示叶片名称')
  must(leafNode, "pointer === 'touch'", '移动端首触显示信息、再触进入词库')
  must(leafNode, 'leaf-blade', '叶片是 SVG 路径而非普通按钮')
  must(leafNode, 'pointer-events: auto', '叶片层 pointer-events:none 会继承，叶片必须显式恢复 auto')
  must(norm(read('components/english/LeafCluster.vue')), 'pointer-events: auto', '叶簇同样要恢复 pointer-events: auto')
  const leafTip = norm(read('components/english/LeafTooltip.vue'))
  must(leafTip, 'anchorX', '提示框按叶片位置自动选择上下方向并夹在视口内')
  must(leafTip, 'Teleport', '提示框挂到 body，不被树图 overflow 裁切')

  // 后端约定：倒排索引表 + 超管专属筛选 + 管理端权限
  // SQL 补丁会随包发到服务器（仓库里有 blog-server/sql）；Java 源码只在本地仓库有，
  // 服务器仓库没有后端源码，所以 Java 断言仅在文件存在时执行，线上由部署脚本直接校验 jar。
  const sql = norm(read('../blog-server/sql/english-tree.sql'))
  must(sql, 'CREATE TABLE IF NOT EXISTS english_term', '倒排索引表（词项 → 单词）')
  must(sql, 'CREATE TABLE IF NOT EXISTS english_progress', '熟练度表（按用户）')
  must(sql, 'CREATE TABLE IF NOT EXISTS english_word_branch', '枝干成员表（同一词可进多个枝干）')
  must(sql, "VALUES (1, '考研词汇'), (2, '四级词汇'), (3, '六级词汇')", '三个主干：考研 / 四级 / 六级')
  const unitSql = norm(read('../blog-server/sql/english-confusable.sql'))
  must(unitSql, 'CREATE TABLE IF NOT EXISTS english_confusable_unit', '防混淆单元词库表')
  must(unitSql, 'CREATE TABLE IF NOT EXISTS english_confusable_member', '单元词库成员表')
  must(unitSql, 'ON DELETE CASCADE', '删单元词库/删单词时靠外键级联，不手动删词')
  must(unitSql, 'REFERENCES english_word(id)', '成员指向英语单词')
  const familySql = norm(read('../blog-server/sql/english-family.sql'))
  must(familySql, 'CREATE TABLE IF NOT EXISTS english_family', '家族表独立于主干/枝干')
  must(familySql, "ADD COLUMN `family_id`", 'english_word 增加 family_id 字段')
  must(familySql, 'information_schema.COLUMNS', '加列用 information_schema 判断，脚本可重复执行')
  must(familySql, 'ON DELETE SET NULL', '删除家族只清空单词的家族归属，不删单词')
  const relatedSql = norm(read('../blog-server/sql/english-related.sql'))
  must(relatedSql, 'CREATE TABLE IF NOT EXISTS english_word_related', '家族词汇关联表独立于家族/枝干')
  must(relatedSql, 'REFERENCES english_word(id) ON DELETE CASCADE', '删单词自动解除家族词汇关联')
  must(relatedSql, 'UNIQUE KEY uk_word_related (word_id, related_id)', '同一单词下家族词汇不重复')
  const seedSql = read('../blog-server/sql/english-related-seed.sql')
  must(seedSql, 'INSERT IGNORE INTO english_word_related (word_id, related_id)', '家族词汇预置数据只补缺失关联')
  must(seedSql, 'a.id <> b.id', '每个词只挂同族其余单词，不含自身')
  must(seedSql, 'ORDER BY FIELD(', '按词族清单顺序写入，展示顺序稳定')
  const seedGroups = (seedSql.match(/^INSERT IGNORE INTO english_word_related/gm) || []).length
  if (seedGroups !== 633) throw new Error('词族预置 SQL 应含 633 组，当前 ' + seedGroups)
  must(norm(read('public/english-sample.csv')), '例句翻译,家族', '示例 CSV 含第 7 列家族')
  const ctlPath = '../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishController.java'
  if (existsSync(resolve(ROOT, ctlPath))) {
    const ctl = norm(read(ctlPath))
    must(ctl, "@PreAuthorize(\"#query.level() == null or hasRole('super')\")", '按熟练度筛选仅超管可用（方法级）')
    must(ctl, '@PreAuthorize("hasRole(\'admin\')")', '词库写接口全部要求管理员')
    must(ctl, '@PostMapping("/admin/vocabulary/clear")', '清空接口独立路径，不与 /words/{id} 冲突')
    must(ctl, '@PreAuthorize("hasRole(\'super\')")', '清空全部词汇仅超管可用')
    must(norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/service/OperationLogService.java')),
      'EnglishController.clearWords', '清空词库要进操作日志')
    const sec = norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/config/SecurityConfig.java'))
    must(sec, '.requestMatchers("/api/english/admin/**").hasRole("admin")', '英语树管理接口 URL 层也要 admin')
    const lib = norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishLibrary.java'))
    must(lib, 'EnglishSearch.contains(term)', '子串检索：每个词项都用 %term% 查单词本身（don → abandon）')
    must(lib, 'EnglishSearch.startsWith(q)', '前缀命中保留，用于排序')
    must(lib, 'EnglishSearch.fields(scope)', '检索按范围收敛到单词 / 译文 / 例句字段')
    must(lib, 'EnglishSearch.hits(definition, searchTokens, scope)', '返回命中来源与例句片段')
    must(lib, 'LEFT JOIN english_family f', '单词查询带出所属家族')
    must(lib, 'FamilyWord', '家族词汇按同 family_id 批量返回')
    must(lib, 'english_word_related', '单词查询批量带出挂载的家族词汇')
    must(lib, 'RelatedWord', '家族词汇只返回拼写/词性/汉语意思')
    must(norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishTerms.java')),
      'static String family(String raw)', '家族名称归一（自动补「家族」后缀）')
    must(norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishImport.java')),
      'cells.size() > 6', '导入读取第 7 列家族')
    const editor = norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishEditor.java'))
    must(editor, 'INSERT IGNORE INTO english_family', '导入/编辑按家族名按需建档')
    must(editor, 'DELETE FROM english_word_related WHERE word_id=?', '家族词汇整组替换')
    must(norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishController.java')),
      '"/admin/words/{id}/related"', '家族词汇接口挂在校验过的单词路径下')
    const search = norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishSearch.java'))
    must(search, 'raw.replace("!", "!!").replace("%", "!%").replace("_", "!_")', 'LIKE 转义顺序：先 ! 再 % _')
    must(search, 'normalizeScope', '检索范围白名单校验（word / text / all，缺省 all）')
    must(search, 'static List<SearchHit> hits(', '命中来源计算集中在一处')
    const unitCtl = norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/english/EnglishConfusableController.java'))
    must(unitCtl, '@RequestMapping("/api/english/admin/units")', '防混淆词库接口挂在英语树管理路径下')
    must(unitCtl, '@PreAuthorize("hasRole(\'admin\')")', '防混淆词库写接口要求管理员')
    must(norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/service/OperationLogService.java')),
      'EnglishConfusableController.members', '调整单元词库成员要进操作日志')
    must(norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/service/OperationLogService.java')),
      '新增防混淆单元词库', '新建单元词库的审计动作名')
    must(norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/service/OperationLogService.java')),
      'EnglishController.related', '调整单词家族词汇要进操作日志')
  }
})

check('实时在线人数（2026-12-21）：首页「关于我」右边 + 任意页面心跳 + 匿名可调', () => {
  const home = norm(read('components/home/HomeStudio.vue'))
  must(home, '关于我</NuxtLink>', '关于我按钮还在')
  must(home, 'class="st-live"', '横幅上有在线人数胶囊')
  if (home.indexOf('关于我</NuxtLink>') > home.indexOf('class="st-live"')) throw new Error('在线人数必须排在「关于我」右边')
  must(home, "online + ' 人在线'", '显示在线人数')
  must(home, 'const { online, ready } = usePresence()', '读共享状态，不自己发请求')
  must(home, 'const live = computed(() => mounted.value && ready.value)', '挂载前只显示占位，避免心跳先回来造成 hydration mismatch')
  must(home, '.st-live i { animation: none; }', '减少动态偏好下停掉呼吸点')

  const presence = norm(read('composables/usePresence.ts'))
  must(presence, 'HEARTBEAT_MS = 30_000', '每 30 秒一次心跳（后端窗口 90 秒）')
  must(presence, "'/presence/ping'", '心跳接口')
  must(presence, 'localStorage', '访客标识存本地')
  must(presence, "document.visibilityState === 'visible'", '切回前台补一次心跳')
  must(norm(read('plugins/presence.client.ts')), 'usePresence().start()', '任意页面打开就启动心跳（客户端插件）')

  // 后端约定：匿名可调 + 禁止缓存。服务器仓库没有后端源码，Java 断言仅在文件存在时执行
  const ctlPath = '../blog-server/blog-front-api/src/main/java/com/blog/front/presence/PresenceController.java'
  if (existsSync(resolve(ROOT, ctlPath))) {
    const ctl = norm(read(ctlPath))
    must(ctl, '@RequestMapping("/api/presence")', '接口前缀')
    must(ctl, 'Cache-Control", "no-store"', '在线人数禁止缓存')
    const sec = norm(read('../blog-server/blog-front-api/src/main/java/com/blog/front/config/SecurityConfig.java'))
    must(sec, '.requestMatchers(HttpMethod.POST, "/api/presence/ping").permitAll()', '心跳匿名可调（打开网页就记）')
    must(sec, '.requestMatchers(HttpMethod.GET, "/api/presence/online").permitAll()', '查询在线人数匿名可调')
  }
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

check('顶栏导航：玻璃外胶囊 + 墨色滑动胶囊 + 固定项（含「文章」「英语树」，所有皮肤统一）', () => {
  const header = norm(read('components/Header.vue'))
  must(header, "[NAV[0], { to: '/?view=articles', label: '文章' }, ...NAV.slice(1)]", '导航含「文章」项')
  must(header, "{ to: '/english', label: '英语树' }", '导航含「英语树」入口（2026-12-21）')
  mustNot(header, 'const navItems = computed(() => reference.value', '不再按皮肤分叉导航项')
  must(header, "{ to: '/about', label: '关于我' }", '导航按参考稿叫「关于我」')
  must(header, 'site-nav-links relative hidden lg:flex items-center gap-1 bg-white/40', '玻璃外胶囊保留')
  must(header, 'class="nav-pill"', '当前项用滑动墨色胶囊')
  must(header, "const pill = computed(() => scrolled.value && !rail.value && !mobileOpen.value)", '下滚收长胶囊的开关')
  must(header, "rounded-full", '胶囊态圆角')
  must(header, "w-[calc(100%_-_1rem)]", '胶囊左右留白')
  // 晴岚不再单独覆盖导航（2026-12-19 回归通用样式）
  mustNot(css, "html[data-skin='studio'] .site-navigation .site-nav-links .nav-pill { display: none; }", '晴岚不再隐藏墨色胶囊')
  mustNot(css, "html[data-skin='studio'] .site-navigation .site-nav-links a[aria-current='page']", '晴岚不再用橙色短横线')
  mustNot(css, "html[data-skin='studio'] .site-navigation:not(.rounded-full)", '晴岚顶栏不再单独覆盖背景')
  must(css, "html[data-skin='studio']:not(.dark) { --page-bg: hsl(220 33% 97%); }", '晴岚页面底色保留')
  const layout = norm(read('layouts/default.vue'))
  must(layout, "'home-banner': homeBanner && !reference && !studio", '晴岚自带横幅，不能再顶出 280px 壁纸留白')
  must(layout, "currentSkin.layout !== 'platform' && !studio", '晴岚首页横幅模式下不叠站点壁纸')
})

check('首页 studio 分支 + HomeStudio：山景横幅 / 五格统计 / 精品轮播 / 学习统计热力图', () => {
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
  // 精选文章 = 精品系列 + 精品文章 + 循环轮播（2026-12-19 系列功能）
  must(home, 'const loopItems = computed<CarouselItem[]>(() => buildCarouselItems(seriesList.value, props.featured.records))', '精选 = 精品系列在前 + 精品文章在后，不回落最新')
  mustNot(home, 'props.feed.records).slice(0, 3)', '精选不再用最新文章凑数')
  must(home, 'class="st-stack__stage"', '精选文章轮播采用 iOS 后台堆叠舞台')
  must(home, 'stackPos(i)', '按环形相对位置分主卡、近卡、远卡和隐藏卡')
  must(home, 'loopItems.value.length >= 5 && Math.abs(d) === 2', '内容够五张时才展开第二层侧卡')
  must(home, "return d < 0 ? 'far-left' : 'far-right'", '两侧远卡方向对称')
  must(home, 'translateX(var(--x, 0%)) scale(var(--scale, 1))', '按层级平移和缩放')
  must(home, '.st-stack__item:is(.is-far-left, .is-far-right)', '第二层卡片样式')
  must(home, 'transform .58s var(--spring)', '切换时轻微回弹')
  must(home, 'v-for="i in visibleDots"', '精选较多时使用圆点窗口')
  must(home, 'Math.abs(to.clientY - from.clientY)', '纵向滚动不切卡')
  must(home, '.st-stack__nav, .st-loop__dot::before { transition: none; }', '减少动效时关闭切换过渡')
  must(home, 'stackOffset(i: number)', '首尾循环靠环形偏移，不需要复制卡片')
  must(home, 'class="st-stack__nav is-prev"', '轮播左侧「上一条」按钮')
  must(home, 'class="st-stack__nav is-next"', '轮播右侧「下一条」按钮')
  must(home, '@click="prev()"', '左按钮切到上一条')
  must(home, '@click="next()"', '右按钮切到下一条')
  must(home, 'onTouchStart', '手机可左右滑动切卡')
  must(home, 'class="st-stack__hit"', '点侧边卡直接切到中间')
  must(home, 'const AUTO_MS = 4000', '自动轮播间隔')
  must(home, 'st-loop__dot', '圆点指示')
  must(home, ":inert=\"stackPos(i) !== 'center' || undefined\"", '非主卡卡片不可聚焦（侧卡只用于切换）')
  mustNot(home, 'st-loop__track', '旧横向轨道已替换为堆叠')
})

check('系列模块：首页常态卡片 + 所有文章置顶成组可内联展开（2026-12-19）', () => {
  const idx = norm(read('pages/index.vue'))
  const home = norm(read('components/home/HomeStudio.vue'))
  const util = norm(read('utils/series.ts'))
  must(util, 'export function buildCarouselItems', '轮播条目组装是纯函数，可单测')
  must(util, 'export function seriesPath', '系列链接统一走 seriesPath（slug 优先 / id 兜底）')
  must(util, 'isFeatured?: number | boolean | null', '兼容后端 1/0 与布尔')
  must(idx, "get<any>('/series/list')", '首屏并发拉公开系列列表')
  must(idx, ':series="seriesList"', '系列列表传给首页版式')
  must(idx, "params.set('series', '0')", '首页时间流 / 所有文章列表态排除系列成员')
  must(idx, 'if (!filtered.value) params.set(\'series\', \'0\')', '筛选态不排除：搜索/分类/标签仍按普通文章展示系列成员')
  must(home, 'buildCarouselItems(seriesList.value, props.featured.records)', '轮播：精品系列在前 + 精品文章在后')
  must(home, 'class="st-side-card st-series-side"', '常态首页系列模块在右栏')
  {
    const heat = home.indexOf('class="st-heat-stats"')
    const series = home.indexOf('class="st-side-card st-series-side"')
    const promo = home.indexOf('class="st-promo"')
    if (!(heat > -1 && series > heat && promo > series)) {
      throw new Error('系列模块必须放在右栏「学习统计热力图」下方、「激励卡」上方')
    }
  }
  must(home, 'class="st-series-block"', '所有文章列表态系列模块置顶成组')
  must(home, 'toggleSeries(s)', '卡内按钮展开成员')
  must(home, ':aria-expanded="expandedSeries === seriesKey(s)"', '展开按钮要有 aria-expanded')
  must(home, '`/series/${encodeURIComponent(key)}`', '成员懒加载走 /series/{key}')
  must(home, 'seriesMembersCache', '展开结果按系列缓存，重复展开不再请求')
  must(home, 'const allList = computed<ArticleItem[]>(() => props.feed.records)', '列表态不再合并 featured，系列成员不单独出现')
})

check('系列落地页 / 后台管理 / 编辑器系列下拉 / 批量归属（2026-12-19）', () => {
  const page = norm(read('pages/series/[slug].vue'))
  must(page, 'useAsyncData', 'SSR 取数走 useAsyncData')
  must(page, "get<any>(`/series/${encodeURIComponent(key.value)}`)", '系列详情接口')
  must(page, 'statusCode: 404', '系列不存在给 404')
  must(page, 'SITE_URL', 'canonical 用站点规范域名')
  must(page, '<ArticleCard', '成员卡片与普通文章一致')
  must(page, '← 返回所有文章', '返回列表入口')
  const admin = norm(read('pages/admin/series/index.vue'))
  must(admin, "middleware: 'admin'", '后台中间件')
  must(admin, "useAsyncData('admin-series-list'", '列表 SSR 取数')
  must(admin, 'toggleFeatured', '精品系列开关')
  must(admin, 'v-if="isSuper"', '精品系列仅超管可设')
  must(admin, 'res?.code !== 200', '业务异常 HTTP 200 + code=400，必须自判 code')
  must(admin, 'purgeCache', '写操作后清页面缓存')
  must(admin, '/admin/series/${s.id}/featured', '精品系列接口')
  must(admin, 'uploadCover', '系列封面支持本地选择图片上传')
  must(admin, 'uploadWithProgress', '封面上传走既有 /api/upload 链路')
  must(admin, '选择图片', '本地选图按钮文案')
  must(admin, 'ossImage(dialogForm.cover', '上传后显示封面预览')
  const nav = norm(read('utils/adminNav.ts'))
  must(nav, "to: '/admin/series'", '后台侧栏系列入口（统一导航元数据）')
  const list = norm(read('pages/admin/articles/index.vue'))
  must(list, "'/article/series/assign'", '批量归属接口')
  must(list, 'openAssign', '批量栏加入/移出系列入口')
  must(list, 'res?.code !== 200', '批量归属必须自判 code')
  const ed = norm(read('components/ArticleEditor.vue'))
  must(ed, 'seriesSelect', '编辑器系列下拉（已有 + 新建）')
  must(ed, 'series: form.series', '作者载荷也要带 series')
  must(ed, 'fetchSeries', '编辑器元数据并发拉系列列表')
  const nuxt = norm(read('nuxt.config.ts'))
  must(nuxt, "'/series/**': { headers: { Vary: 'Cookie' }, cache: { maxAge: 30, swr: true, varies: ['cookie'] } }", '系列页缓存规则')
})

check('系列 P3：暖纸/参考版式系列模块 + 后台排序弹窗 + 详情页系列目录入口（2026-12-19）', () => {
  const idx = norm(read('pages/index.vue'))
  must(idx, 'aria-label="系列文章"', '暖纸首页系列模块')
  must(idx, ':series="seriesList"', '系列列表传给参考版式')
  must(idx, 'seriesPath(s)', '系列卡片走 seriesPath')
  const ref = norm(read('components/home/ReferenceEdition.vue'))
  must(ref, 'class="series-block"', '参考版式列表态系列置顶成组')
  must(ref, 'toggleSeries(s)', '参考版式列表态可展开成员')
  must(ref, 'const seriesList = computed<any[]>(() => props.series || [])', '参考版式消费 series prop')
  const admin = norm(read('pages/admin/series/index.vue'))
  must(admin, 'openMembers', '成员/排序弹窗入口')
  must(admin, 'saveOrder', '保存手动排序')
  must(admin, '/order`', '排序接口')
  must(admin, 'moveMember', '上移/下移')
  must(admin, 'removeMember', '弹窗内移出成员')
  const detail = norm(read('components/ArticleDetail.vue'))
  must(detail, 'seriesHref', '详情页系列名/系列目录入口')
  must(detail, '查看系列目录', '系列落地页入口')
  must(detail, '已是本系列最后一篇', '最后一篇也给系列目录入口')
  mustNot(detail, '站内暂无 series_order 字段', 'series_order 已落地，注释要更新')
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

check('登录页：全屏暮色山景 + 左侧品牌 + 右侧白卡（2026-12-19 按设计稿重做）', () => {
  const login = norm(read('pages/login.vue'))
  must(login, 'definePageMeta({ layout: false })', '登录页独立全屏，不套默认布局（无顶栏/页脚/AI 小人）')
  must(login, '记录生活 · 分享知识 · 遇见更好的自己', '左侧品牌标语')
  must(login, '欢迎回来', '卡片标题')
  must(login, '登录后继续你的探索之旅', '卡片副标题')
  must(login, '记住我', '记住我选项')
  must(login, '使用 GitHub 登录', 'GitHub 通栏按钮')
  must(login, 'lg-mountains', '自绘山峦背景（不依赖外部图片）')
  must(login, '/forgot-password', '忘记密码入口')
  must(login, '/register', '注册入口保留')
  must(login, '/auth/oauth/gitee', 'Gitee 入口保留')
  must(login, '/auth/oauth/huawei', '华为账号入口保留')
  must(login, 'authStore.setAuthFromLogin(res.data)', '登录成功写 store')
  must(login, 'switchTab(', '验证码登录入口保留')
  mustNot(login, 'particleCanvas', '旧粒子画布已移除')
  mustNot(login, 'bg-gradient-to-br from-primary-600', '旧蓝色渐变品牌面板已移除')
})

if (failed) {
  console.log(`\n${failed} 项未通过`)
  process.exit(1)
}
console.log('\n全部通过')
