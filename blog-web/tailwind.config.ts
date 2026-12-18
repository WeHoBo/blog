import type { Config } from 'tailwindcss'

export default <Config>{
  content: [
    './components/**/*.{vue,js,ts}',
    './layouts/**/*.vue',
    './pages/**/*.vue',
    './app.vue'
  ],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        // 主题色：由 🎨 滑块控制色相，饱和度/明度在 main.css（--ps / --pl）。
        // 2026-12-16 晴岚主风格：橙色主按钮，饱和度提到能看出「橙」但不荧光（68%）。
        primary: {
          50: 'hsl(var(--ph) var(--ps) 96%)',
          100: 'hsl(var(--ph) var(--ps) 92%)',
          200: 'hsl(var(--ph) var(--ps) 84%)',
          300: 'hsl(var(--ph) var(--ps) 72%)',
          400: 'hsl(var(--ph) var(--ps) 60%)',
          500: 'hsl(var(--ph) var(--ps) 50%)',
          600: 'hsl(var(--ph) var(--ps) 44%)',
          700: 'hsl(var(--ph) var(--ps) 36%)',
          800: 'hsl(var(--ph) var(--ps) 28%)',
          900: 'hsl(var(--ph) var(--ps) 21%)'
        },
        // 冷中性灰（2026-12-16 晴岚主风格，替换原来偏暖的纸色灰）：
        // 蓝调一点点，白卡 + 浅蓝灰页面的层次靠明度差，而不是暖黄。
        // 改这一处全站 text-gray-* / border-gray-* / dark:bg-gray-* 一起换。
        gray: {
          50: 'hsl(214 33% 98%)',
          100: 'hsl(216 28% 96%)',
          200: 'hsl(216 22% 91%)',
          300: 'hsl(215 16% 84%)',
          400: 'hsl(216 12% 60%)',
          500: 'hsl(218 13% 44%)',
          600: 'hsl(219 16% 33%)',
          700: 'hsl(221 20% 23%)',
          800: 'hsl(223 26% 15%)',
          900: 'hsl(224 32% 10%)'
        },
        // 页面/面板底色（保留 paper 名字，旧类名不用改）
        paper: {
          DEFAULT: 'hsl(214 33% 98%)',
          deep: 'hsl(216 28% 96%)'
        },
        ink: {
          DEFAULT: 'hsl(222 30% 15%)',
          soft: 'hsl(219 16% 33%)'
        }
      },
      fontFamily: {
        // 正文用无衬线，标题用衬线：杂志感主要来自这一处对比
        serif: ['Georgia', 'Songti SC', 'Source Han Serif SC', 'Noto Serif CJK SC', 'STSong', 'SimSun', 'serif']
      },
      boxShadow: {
        // 冷调、极轻的投影（原暖棕调投影换成蓝黑透明）
        paper: '0 1px 2px rgba(15, 23, 42, 0.05), 0 8px 24px -16px rgba(15, 23, 42, 0.18)',
        'paper-dark': '0 1px 2px rgba(0, 0, 0, 0.3)'
      }
    }
  },
  plugins: []
}
