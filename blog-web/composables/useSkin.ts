/**
 * 站点风格（皮肤）的唯一状态源。
 *
 * 为什么用 cookie 而不是 localStorage：
 *   皮肤决定首页渲染哪套布局。localStorage 在 SSR 阶段读不到，
 *   服务端会先按默认皮肤吐一版 HTML，水合后再切成用户选的那套 ——
 *   整页闪一下、结构还会跳。cookie 会随请求一起到服务端，SSR 直接按它渲染，
 *   首屏就是正确的那套。
 *
 * 首页、导航和外观面板共享布局标识，同一张站点背景也可以搭配不同排版。
 */

export type ReferenceLayout = 'platform' | 'journal' | 'alpine' | 'album'
export type SkinId = 'studio' | 'paper' | 'sidebar' | 'mint' | 'sky' | ReferenceLayout

/** 首页布局族：皮肤只负责挑一个，具体样式在各自的组件里 */
export type SkinLayout = 'studio' | 'classic' | 'sidebar' | 'mint' | ReferenceLayout

export function isReferenceLayout(layout: SkinLayout): layout is ReferenceLayout {
  return layout === 'platform' || layout === 'journal' || layout === 'alpine' || layout === 'album'
}

export interface SkinDef {
  id: SkinId
  name: string
  /** 设置面板里那行小字，说清这套长什么样 */
  desc: string
  layout: SkinLayout
  /**
   * 这套皮肤的主题色相（0–360）。
   * 只给色相：饱和度与亮度是站点的硬约束（低饱和、低明度），皮肤不许动，
   * 否则「薄荷」那套能调出荧光绿，和整站的纸墨气质就断了。
   */
  hue: number
  /** 缩略图的底色（渐变），只是给人一眼区分，不参与真实渲染 */
  swatch: string
  /** 缩略图上画的小示意块颜色，同样只是示意 */
  accent: string
  /** 内置渐变也用于缺图时的首屏，暖纸只保留页面底色。 */
  wallpaper?: { gradient: string; darkGradient: string; image?: string }
}

export const SKINS: SkinDef[] = [
  {
    id: 'studio',
    name: '晴岚',
    // 2026-12-16 起「默认」就是这套：顶部导航（下滚收成长胶囊）+ 晨曦山景横幅 + 五格统计
    // + 精选封面卡 + 右栏标签/学习统计热力图。旧 id `default`（青野）已退役，老 cookie 自动落回这里。
    desc: '默认：顶部导航、晨曦山景横幅与统计条、精选封面卡与学习统计热力图',
    layout: 'studio',
    // 橙色主按钮：色相 22 的橙，配合冷白底（饱和度见 main.css --ps）
    hue: 22,
    swatch: 'linear-gradient(150deg,#9CC8F2 0%,#E4F0FC 52%,#FFFFFF 100%)',
    accent: '#D4601F',
    // 晨昏山景渐变：外观面板「页面背景」的跟随皮肤 / 使用站长图 / 隐藏、横幅 / 全屏 / 覆盖
    // 以及波浪开关都靠这份 wallpaper 生效（没有它 → 背景来源直接是 none，设置项全灰）。
    wallpaper: {
      gradient: 'linear-gradient(180deg, #a9c6e8 0%, #c9dcf0 38%, #eadbe0 68%, #f6ece6 100%)',
      darkGradient: 'linear-gradient(180deg, #12213a 0%, #1a2c48 45%, #2a2e45 72%, #101a2c 100%)',
    },
  },
  {
    id: 'journal', name: '拾光手记', layout: 'journal', hue: 24,
    desc: '顶部导航与拍立得主视觉，下方是作者栏、右图文章卡和近期文章。',
    swatch: 'linear-gradient(145deg,#f6efde,#ddd2b8 78%,#d3dee2)', accent: '#815d43',
    wallpaper: { gradient: 'linear-gradient(155deg,#c6deeb,#efe8d7 70%,#c8cdae)', darkGradient: 'linear-gradient(155deg,#263743,#322d29 78%,#2e352b)', image: '/images/skins/meadow.webp' },
  },
  {
    id: 'alpine', name: '山岚书架', layout: 'alpine', hue: 260,
    desc: '淡紫分栏刊头整合简介、置顶和标签；正文并列分类日历、精选文章和最新目录。',
    swatch: 'linear-gradient(150deg,#d9e9fc,#ddd9f2 62%,#b9c3e4)', accent: '#68549e',
    wallpaper: { gradient: 'linear-gradient(155deg,#b4cde7,#e2e3f3 58%,#c5cce4)', darkGradient: 'linear-gradient(155deg,#263342,#302d42 58%,#293340)' },
  },
  {
    id: 'paper',
    name: '暖纸',
    desc: '纯暖纸底、无背景图，最安静的一套（三栏：左分类 / 中精品 / 右最新）',
    layout: 'classic',
    hue: 22,
    swatch: 'linear-gradient(135deg,#F7F2E8,#EFE7D8)',
    accent: '#8A6350',
  },
]

export const DEFAULT_SKIN: SkinId = 'studio'

const VALID = new Set<string>(SKINS.map((s) => s.id))

export function isSkinId(v: unknown): v is SkinId {
  return typeof v === 'string' && VALID.has(v)
}

/** 皮肤 id → 定义（未知值一律当默认，避免老 cookie 让页面崩） */
export function skinOf(id: string | undefined | null): SkinDef {
  return SKINS.find((s) => s.id === id) || SKINS[0]
}

/**
 * 当前皮肤。cookie 一年有效，跨设备不同步是刻意的（每台设备屏幕不一样）。
 *
 * 为什么要多套一层 `useState`：
 * `useCookie` 每次调用返回的是**各自独立的 ref**，不是同一个对象。
 * 布局里那份和设置面板里那份互不相通 —— 点一下风格，cookie 变了，
 * 但布局的 ref 不会跟着变，页面就不会重绘。用 `useState` 做唯一真身，
 * cookie 只负责「跨请求持久化」。
 *
 * ⚠️ cookie 用 `sameSite: 'lax'`：站点内部跳转会带上，外链过来也会带上，
 * 不会因为第三方跳转被拦掉。
 */
const SKIN_STATE_KEY = 'site-skin'

export const useSkin = () => {
  const cookie = useCookie<SkinId>(SKIN_STATE_KEY, {
    default: () => DEFAULT_SKIN,
    maxAge: 60 * 60 * 24 * 365,
    sameSite: 'lax',
    path: '/',
  })

  // 初始值取 cookie：SSR 阶段读得到，所以服务端吐出的第一帧就是用户选的那套
  const state = useState<SkinId>(SKIN_STATE_KEY, () =>
    (isSkinId(cookie.value) ? cookie.value : DEFAULT_SKIN)
  )

  const skin = computed<SkinId>(() => (isSkinId(state.value) ? state.value : DEFAULT_SKIN))

  const current = computed<SkinDef>(() => skinOf(skin.value))

  function setSkin(id: SkinId, { persist = true }: { persist?: boolean } = {}) {
    const next = isSkinId(id) ? id : DEFAULT_SKIN
    state.value = next
    if (persist) cookie.value = next
  }

  return { skin, current, setSkin }
}
