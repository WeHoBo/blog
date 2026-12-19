<template>
  <!-- 登录页是独立全屏页（不走 default 布局：没有顶栏/页脚/AI 悬浮层），
       左边品牌 + 右边白卡，背景是自绘的暮色山峦（不依赖外部图片）。 -->
  <div class="lg-page">
    <div class="lg-bg" aria-hidden="true">
      <div class="lg-sky"></div>
      <div class="lg-glow"></div>
      <div class="lg-cloud lg-cloud--1"></div>
      <div class="lg-cloud lg-cloud--2"></div>
      <div class="lg-cloud lg-cloud--3"></div>
      <div class="lg-cloud lg-cloud--4"></div>
      <svg class="lg-mountains" viewBox="0 0 1440 560" preserveAspectRatio="none" focusable="false">
        <defs>
          <!-- 松树剪影：底部中心为原点，高 300，向上为负 y -->
          <path id="lg-pine" d="M0 -320 L28 -250 L16 -250 L44 -176 L27 -176 L62 -92 L12 -92 L12 0 L-12 0 L-12 -92 L-62 -92 L-27 -176 L-44 -176 L-16 -250 L-28 -250 Z" />
          <linearGradient id="lg-haze" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stop-color="#fbd8c0" stop-opacity="0" />
            <stop offset="0.55" stop-color="#fbd8c0" stop-opacity="0.34" />
            <stop offset="1" stop-color="#fbd8c0" stop-opacity="0" />
          </linearGradient>
        </defs>
        <!-- 远山（紫灰） -->
        <path class="lg-m-far" d="M0 300 C90 270 170 250 260 268 C350 286 410 330 500 322 C590 314 650 250 760 236 C870 222 930 272 1020 292 C1110 312 1180 262 1280 252 C1360 244 1410 268 1440 280 L1440 560 L0 560 Z" />
        <!-- 山间雾带 -->
        <rect x="0" y="330" width="1440" height="120" fill="url(#lg-haze)" />
        <!-- 中景山（蓝紫） -->
        <path class="lg-m-mid" d="M0 372 C120 340 210 356 320 372 C430 388 520 330 640 318 C760 306 840 352 950 370 C1060 388 1140 336 1260 326 C1340 320 1400 340 1440 352 L1440 560 L0 560 Z" />
        <!-- 近景山（深蓝） -->
        <path class="lg-m-near" d="M0 448 C130 420 240 436 360 452 C480 468 560 412 700 404 C840 396 920 446 1040 456 C1160 466 1260 420 1380 412 C1410 410 1430 416 1440 420 L1440 560 L0 560 Z" />
        <!-- 最前景暗坡 + 两侧松树剪影 -->
        <path class="lg-m-front" d="M0 520 C160 500 300 512 460 526 C640 542 800 508 980 512 C1160 516 1300 536 1440 520 L1440 560 L0 560 Z" />
        <g class="lg-trees">
          <use href="#lg-pine" transform="translate(52 566) scale(0.92)" />
          <use href="#lg-pine" transform="translate(148 566) scale(0.66)" opacity="0.9" />
          <use href="#lg-pine" transform="translate(224 566) scale(0.46)" opacity="0.78" />
          <use href="#lg-pine" transform="translate(1396 566) scale(0.96)" />
          <use href="#lg-pine" transform="translate(1298 566) scale(0.62)" opacity="0.88" />
          <use href="#lg-pine" transform="translate(1224 566) scale(0.42)" opacity="0.74" />
        </g>
      </svg>
      <div class="lg-veil"></div>
    </div>

    <div class="lg-wrap">
      <!-- 左：品牌 -->
      <div class="lg-brand">
        <NuxtLink to="/" class="lg-brand__lockup" aria-label="博观 首页">
          <svg class="lg-book" viewBox="0 0 64 64" aria-hidden="true">
            <path d="M5 15.5c8.4-4.2 16.4-4.6 24.4-.4v35.6c-8-4.2-16-3.8-24.4.4V15.5Z" fill="currentColor" />
            <path d="M59 15.5c-8.4-4.2-16.4-4.6-24.4-.4v35.6c8-4.2 16-3.8 24.4.4V15.5Z" fill="currentColor" opacity=".82" />
            <path d="M31 13.2c.9-.6 1.1-.9 1-2.2.1 1.3.3 1.6 1 2.2v37.6c-.7.5-1.1.8-1 2.2-.1-1.4-.3-1.7-1-2.2V13.2Z" fill="currentColor" opacity=".45" />
          </svg>
          <span class="lg-brand__words">
            <span class="lg-brand__cn">博观</span>
            <span class="lg-brand__en">CodeUp</span>
          </span>
        </NuxtLink>
        <p class="lg-brand__slogan">记录生活 · 分享知识 · 遇见更好的自己</p>
      </div>

      <!-- 右：登录卡 -->
      <div class="lg-card">
        <header class="lg-head">
          <h1>欢迎回来 <span aria-hidden="true">👋</span></h1>
          <p>登录后继续你的探索之旅</p>
        </header>

        <!-- 密码登录（默认，按设计稿） -->
        <form v-if="tab === 'password'" class="lg-form" novalidate @submit.prevent="doLogin">
          <div class="lg-field">
            <span class="lg-field__icon" aria-hidden="true">
              <svg viewBox="0 0 24 24"><path d="M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm-7 8a7 7 0 0 1 14 0" /></svg>
            </span>
            <input v-model.trim="pwdForm.username" type="text" name="username" autocomplete="username"
              placeholder="用户名" aria-label="用户名" />
          </div>
          <div class="lg-field">
            <span class="lg-field__icon" aria-hidden="true">
              <svg viewBox="0 0 24 24"><rect x="5" y="11" width="14" height="9" rx="2" /><path d="M8 11V8a4 4 0 0 1 8 0v3" /></svg>
            </span>
            <input v-model="pwdForm.password" :type="showPwd ? 'text' : 'password'" name="password"
              autocomplete="current-password" placeholder="密码" aria-label="密码" />
            <button type="button" class="lg-eye" :aria-label="showPwd ? '隐藏密码' : '显示密码'" :aria-pressed="showPwd" @click="showPwd = !showPwd">
              <svg v-if="!showPwd" viewBox="0 0 24 24"><path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12Z" /><circle cx="12" cy="12" r="2.6" /></svg>
              <svg v-else viewBox="0 0 24 24"><path d="M2.5 12S6 5.5 12 5.5c2 0 3.7.7 5.1 1.7M21.5 12S18 18.5 12 18.5c-2 0-3.7-.7-5.1-1.7" /><path d="m4 4 16 16" /></svg>
            </button>
          </div>

          <div class="lg-row">
            <label class="lg-check">
              <input v-model="remember" type="checkbox" />
              <span>记住我</span>
            </label>
            <NuxtLink to="/forgot-password" class="lg-link">忘记密码？</NuxtLink>
          </div>

          <p v-if="error" class="lg-error" role="alert">{{ error }}</p>

          <button type="submit" class="lg-submit" :disabled="loading">
            {{ loading ? '登录中...' : '登录' }}
          </button>
        </form>

        <!-- 验证码登录（次要入口，从卡片底部切换） -->
        <form v-else class="lg-form" novalidate @submit.prevent="doLogin">
          <div class="lg-field">
            <span class="lg-field__icon" aria-hidden="true">
              <svg viewBox="0 0 24 24"><rect x="7" y="2.5" width="10" height="19" rx="2" /><path d="M11 18.5h2" /></svg>
            </span>
            <input v-model.trim="smsForm.phone" type="tel" inputmode="numeric" maxlength="11" autocomplete="tel"
              placeholder="手机号" aria-label="手机号" />
          </div>
          <div class="lg-field">
            <span class="lg-field__icon" aria-hidden="true">
              <svg viewBox="0 0 24 24"><path d="M12 3 5 6v5c0 4.2 2.8 7.7 7 9.5 4.2-1.8 7-5.3 7-9.5V6l-7-3Z" /><path d="m9.3 12 1.9 1.9 3.6-3.8" /></svg>
            </span>
            <input v-model.trim="smsForm.code" type="text" inputmode="numeric" maxlength="6" autocomplete="one-time-code"
              placeholder="6 位验证码" aria-label="验证码" />
            <button type="button" class="lg-code-btn" :disabled="countdown > 0 || sending" @click="sendCode">
              {{ countdown > 0 ? `${countdown} 秒` : (sending ? '发送中' : '获取验证码') }}
            </button>
          </div>

          <p v-if="error" class="lg-error" role="alert">{{ error }}</p>

          <button type="submit" class="lg-submit" :disabled="loading">
            {{ loading ? '登录中...' : '登录' }}
          </button>
        </form>

        <!-- 分隔 -->
        <div class="lg-or"><span>或</span></div>

        <!-- GitHub 登录（主推的第三方入口，按设计稿做成通栏按钮） -->
        <a :href="`${apiBase}/auth/oauth/github`" class="lg-oauth">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 0c-6.626 0-12 5.373-12 12 0 5.302 3.438 9.8 8.207 11.387.599.111.793-.261.793-.577v-2.234c-3.338.726-4.033-1.416-4.033-1.416-.546-1.387-1.333-1.756-1.333-1.756-1.089-.745.083-.729.083-.729 1.205.084 1.839 1.237 1.839 1.237 1.07 1.834 2.807 1.304 3.492.997.107-.775.418-1.305.762-1.604-2.665-.305-5.467-1.334-5.467-5.931 0-1.311.469-2.381 1.236-3.221-.124-.303-.535-1.524.117-3.176 0 0 1.008-.322 3.301 1.23.957-.266 1.983-.399 3.003-.404 1.02.005 2.047.138 3.006.404 2.291-1.552 3.297-1.23 3.297-1.23.653 1.653.242 2.874.118 3.176.77.84 1.235 1.911 1.235 3.221 0 4.609-2.807 5.624-5.479 5.921.43.372.823 1.102.823 2.222v3.293c0 .319.192.694.801.576 4.765-1.589 8.199-6.086 8.199-11.386 0-6.627-5.373-12-12-12z" /></svg>
          <span>使用 GitHub 登录</span>
        </a>

        <!-- 其余第三方入口（设计稿没有单独按钮，收成一行小字保留可用） -->
        <div class="lg-alt">
          <span>其他方式</span>
          <a :href="`${apiBase}/auth/oauth/gitee`">Gitee</a>
          <i aria-hidden="true">·</i>
          <a :href="`${apiBase}/auth/oauth/huawei`">华为账号</a>
        </div>

        <!-- 注册 + 登录方式切换 -->
        <div class="lg-foot">
          <span>还没有账号？<NuxtLink to="/register">立即注册</NuxtLink></span>
          <button v-if="tab === 'password'" type="button" @click="switchTab('sms')">验证码登录</button>
          <button v-else type="button" @click="switchTab('password')">密码登录</button>
        </div>
        <p class="lg-hint">首次使用第三方账号登录会自动创建账号，登录后可在个人中心设置密码并绑定手机号</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
// 独立全屏页：不套 default 布局（无顶栏/页脚/AI 小人），整页自己画背景
definePageMeta({ layout: false })
useHead({ title: '登录 - 博观' })

const config = useRuntimeConfig()
const apiBase = config.public.apiBase

const authStore = useAuthStore()
const route = useRoute()
const { post } = useApi()

type Tab = 'password' | 'sms'
const tab = ref<Tab>('password')
const loading = ref(false)
const sending = ref(false)
const error = ref('')
const countdown = ref(0)
const showPwd = ref(false)
const remember = ref(false)

const pwdForm = reactive({ username: '', password: '' })
const smsForm = reactive({ phone: '', code: '' })

let timer: ReturnType<typeof setInterval> | null = null

onUnmounted(() => {
  if (timer) clearInterval(timer)
})

/**
 * 「记住我」只记用户名（下次打开自动回填并勾上）。
 * 后端的 JWT 本身 24 小时过期，前端 cookie 也只有 24 小时，这里不能延长登录态，
 * 所以不要拿它当「保持登录」用。
 */
const REMEMBER_KEY = 'blog-login-username'
onMounted(() => {
  try {
    const saved = localStorage.getItem(REMEMBER_KEY)
    if (saved) {
      pwdForm.username = saved
      remember.value = true
    }
  } catch { /* 隐私模式忽略 */ }
})

function switchTab(t: Tab) {
  tab.value = t
  error.value = ''
}

function startCountdown() {
  countdown.value = 60
  if (timer) clearInterval(timer)
  timer = setInterval(() => {
    countdown.value -= 1
    if (countdown.value <= 0 && timer) {
      clearInterval(timer)
      timer = null
    }
  }, 1000)
}

/**
 * 业务失败是 HTTP 200 + body.code=400，useApi 的 onResponseError 不会触发，
 * 所以必须自己看 code —— 只看 try/catch 会出现「点了没反应」。
 */
async function doLogin() {
  error.value = ''
  if (tab.value === 'password') {
    if (!pwdForm.username || !pwdForm.password) {
      error.value = '请输入用户名和密码'
      return
    }
  } else {
    if (!/^1[3-9]\d{9}$/.test(smsForm.phone)) {
      error.value = '请输入正确的手机号'
      return
    }
    if (!/^\d{6}$/.test(smsForm.code)) {
      error.value = '请输入 6 位验证码'
      return
    }
  }

  loading.value = true
  try {
    const res: any = tab.value === 'password'
      ? await post('/auth/login', { username: pwdForm.username, password: pwdForm.password })
      : await post('/auth/login/sms', { phone: smsForm.phone, code: smsForm.code })

    if (res?.code !== 200) {
      error.value = res?.message || '登录失败'
      return
    }
    try {
      if (remember.value && tab.value === 'password') localStorage.setItem(REMEMBER_KEY, pwdForm.username)
      else localStorage.removeItem(REMEMBER_KEY)
    } catch { /* 隐私模式忽略 */ }
    authStore.setAuthFromLogin(res.data)
    await navigateTo((route.query.redirect as string) || '/')
  } catch (e: any) {
    error.value = e?.message || '登录失败，请稍后重试'
  } finally {
    loading.value = false
  }
}

async function sendCode() {
  if (countdown.value > 0 || sending.value) return
  error.value = ''
  if (!/^1[3-9]\d{9}$/.test(smsForm.phone)) {
    error.value = '请输入正确的手机号'
    return
  }
  sending.value = true
  try {
    // scene=login：后端会先查这个号码是否已注册，没注册就不白花一条短信
    const res: any = await post('/auth/sms/send', { phone: smsForm.phone, scene: 'login' })
    if (res?.code !== 200) {
      error.value = res?.message || '验证码发送失败'
      return
    }
    startCountdown()
  } catch (e: any) {
    error.value = e?.message || '验证码发送失败'
  } finally {
    sending.value = false
  }
}
</script>

<style scoped>
/* ============ 整页 ============ */
.lg-page {
  position: relative;
  isolation: isolate;
  min-height: 100vh;
  min-height: 100dvh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: clamp(1.5rem, 4vw, 3rem) clamp(1rem, 4vw, 3rem);
  overflow: hidden;
  background: #2f3d6b;
}

/* ============ 背景：暮色山峦（纯 CSS + SVG，无外部图片） ============ */
.lg-bg { position: absolute; inset: 0; z-index: -1; overflow: hidden; }
.lg-sky {
  position: absolute; inset: 0;
  background: linear-gradient(180deg,
    #31457c 0%, #465a92 12%, #6b78ab 28%, #9d8fb7 42%,
    #d4a5af 53%, #f1b596 64%, #fcc99b 74%, #f2aa7e 84%,
    #c07c74 93%, #7c5d73 100%);
}
.lg-glow {
  position: absolute; right: 4%; bottom: 18%;
  width: 64vw; height: 64vw; max-width: 880px; max-height: 880px;
  transform: translate(18%, 26%);
  background: radial-gradient(circle, rgb(255 228 190 / .78) 0%, rgb(255 190 148 / .34) 34%, transparent 64%);
  filter: blur(12px);
}
.lg-cloud { position: absolute; border-radius: 999px; filter: blur(42px); }
.lg-cloud--1 {
  left: -8%; top: 20%; width: 50vw; height: 13vw;
  background: linear-gradient(90deg, rgb(200 188 234 / .62), rgb(232 186 208 / .46));
  transform: rotate(-4deg);
}
.lg-cloud--2 {
  right: -8%; top: 34%; width: 46vw; height: 12vw;
  background: linear-gradient(90deg, rgb(255 200 168 / .72), rgb(255 226 200 / .5));
  transform: rotate(3deg);
}
.lg-cloud--3 {
  left: 20%; top: 4%; width: 34vw; height: 8vw;
  background: rgb(136 148 208 / .36);
}
.lg-cloud--4 {
  left: 34%; top: 40%; width: 40vw; height: 9vw;
  background: linear-gradient(90deg, rgb(255 222 204 / .5), rgb(244 196 206 / .34));
  transform: rotate(-2deg);
}
.lg-mountains {
  position: absolute; left: 0; right: 0; bottom: 0;
  width: 100%; height: 64%;
}
.lg-m-far { fill: #9389ba; opacity: .58; }
.lg-m-mid { fill: #66659c; opacity: .82; }
.lg-m-near { fill: #3e4170; }
.lg-m-front { fill: #2a2e50; }
.lg-trees { fill: #1f2440; }
.lg-veil {
  position: absolute; inset: 0;
  background:
    linear-gradient(90deg, rgb(16 20 42 / .46) 0%, rgb(16 20 42 / .2) 36%, transparent 60%),
    linear-gradient(180deg, transparent 56%, rgb(14 16 36 / .52) 100%);
}

/* ============ 主体两栏 ============ */
.lg-wrap {
  position: relative; z-index: 1;
  width: 100%; max-width: 1120px; margin: 0 auto;
  display: grid;
  grid-template-columns: minmax(0, 1fr) 420px;
  align-items: center;
  gap: clamp(2rem, 6vw, 6rem);
}

/* ---- 左：品牌 ---- */
.lg-brand { color: #fff; max-width: 440px; }
.lg-brand__lockup {
  display: inline-flex; align-items: center; gap: 1rem;
  color: #fff; text-decoration: none;
}
.lg-brand__lockup:hover { opacity: .92; }
.lg-book { width: 74px; height: 74px; flex: none; filter: drop-shadow(0 6px 16px rgb(12 16 36 / .35)); }
.lg-brand__words { display: flex; flex-direction: column; line-height: 1.12; }
.lg-brand__cn {
  font-size: clamp(2.1rem, 3.4vw, 2.9rem);
  font-weight: 800; letter-spacing: .08em;
  text-shadow: 0 2px 18px rgb(12 16 36 / .35);
}
.lg-brand__en {
  margin-top: .3rem;
  font-size: clamp(1.05rem, 1.5vw, 1.35rem);
  font-weight: 600; letter-spacing: .06em; opacity: .92;
  text-shadow: 0 2px 14px rgb(12 16 36 / .35);
}
.lg-brand__slogan {
  margin-top: 1.6rem;
  font-size: clamp(.86rem, 1.1vw, .98rem);
  letter-spacing: .12em; color: rgb(255 255 255 / .88);
  text-shadow: 0 1px 12px rgb(12 16 36 / .4);
}

/* ---- 右：白卡 ---- */
.lg-card {
  width: 100%; max-width: 420px; justify-self: end;
  padding: clamp(1.5rem, 2.4vw, 2.2rem);
  border-radius: 20px;
  background: #fff;
  color: #1e2438;
  box-shadow: 0 30px 60px -28px rgb(16 20 44 / .6), 0 2px 10px rgb(16 20 44 / .12);
}
.lg-head h1 {
  margin: 0;
  font-size: 1.5rem; font-weight: 800; letter-spacing: -.01em; line-height: 1.3;
}
.lg-head h1 span { font-size: 1.25rem; vertical-align: .06em; }
.lg-head p { margin: .35rem 0 0; font-size: .82rem; color: #7a8398; }

/* ---- 表单 ---- */
.lg-form { display: flex; flex-direction: column; gap: .8rem; margin-top: 1.35rem; }
.lg-field {
  display: flex; align-items: center; gap: .55rem;
  height: 46px; padding: 0 .85rem;
  border: 1px solid #e3e7f0; border-radius: 10px;
  background: #f8f9fc;
  transition: border-color .15s ease, box-shadow .15s ease, background-color .15s ease;
}
.lg-field:focus-within {
  border-color: hsl(var(--ph) 78% 55% / .72);
  background: #fff;
  box-shadow: 0 0 0 3px hsl(var(--ph) 78% 55% / .14);
}
.lg-field__icon { flex: none; width: 18px; height: 18px; color: #8a93a8; display: inline-flex; }
.lg-field__icon svg,
.lg-eye svg { width: 18px; height: 18px; fill: none; stroke: currentColor; stroke-width: 1.6; stroke-linecap: round; stroke-linejoin: round; }
.lg-field input {
  flex: 1; min-width: 0; height: 100%;
  border: 0; outline: 0; background: transparent;
  font-size: .9rem; color: inherit;
}
.lg-field input::placeholder { color: #9aa3b7; }
.lg-eye {
  flex: none; display: inline-flex; align-items: center; justify-content: center;
  width: 30px; height: 30px; margin-right: -.3rem;
  border: 0; border-radius: 8px; background: transparent;
  color: #8a93a8; cursor: pointer;
  transition: color .15s ease, background-color .15s ease;
}
.lg-eye:hover { color: #4a5570; background: #eef1f7; }
.lg-eye:focus-visible { outline: 2px solid hsl(var(--ph) 78% 55%); outline-offset: 1px; }
.lg-code-btn {
  flex: none; height: 32px; padding: 0 .7rem; margin-right: -.45rem;
  border: 0; border-radius: 8px;
  background: hsl(var(--ph) 78% 55% / .12);
  color: hsl(var(--ph) 78% 42%);
  font-size: .76rem; font-weight: 600; white-space: nowrap; cursor: pointer;
  transition: background-color .15s ease;
}
.lg-code-btn:hover:not(:disabled) { background: hsl(var(--ph) 78% 55% / .2); }
.lg-code-btn:disabled { opacity: .55; cursor: not-allowed; }

.lg-row {
  display: flex; align-items: center; justify-content: space-between;
  margin-top: -.1rem; font-size: .8rem;
}
.lg-check { display: inline-flex; align-items: center; gap: .45rem; color: #6b7488; cursor: pointer; }
.lg-check input { width: 15px; height: 15px; margin: 0; accent-color: hsl(var(--ph) 78% 55%); cursor: pointer; }
.lg-link { color: hsl(var(--ph) 78% 48%); text-decoration: none; }
.lg-link:hover { text-decoration: underline; }

.lg-error { margin: 0; font-size: .78rem; line-height: 1.55; color: #cf4a38; }

.lg-submit {
  width: 100%; height: 46px; margin-top: .2rem;
  border: 0; border-radius: 10px;
  background: hsl(var(--ph) 78% 55%);
  color: #fff; font-size: .92rem; font-weight: 700; letter-spacing: .08em;
  cursor: pointer;
  box-shadow: 0 12px 24px -14px hsl(var(--ph) 78% 46% / .85);
  transition: background-color .15s ease, transform .15s ease, box-shadow .15s ease;
}
.lg-submit:hover:not(:disabled) { background: hsl(var(--ph) 78% 49%); transform: translateY(-1px); }
.lg-submit:active:not(:disabled) { transform: none; }
.lg-submit:disabled { opacity: .6; cursor: not-allowed; }
.lg-submit:focus-visible { outline: 2px solid hsl(var(--ph) 78% 40%); outline-offset: 2px; }

/* ---- 分隔「或」 ---- */
.lg-or {
  display: flex; align-items: center; gap: .7rem;
  margin: 1.05rem 0 .85rem;
  font-size: .74rem; color: #9aa3b7;
}
.lg-or::before, .lg-or::after { content: ''; flex: 1; height: 1px; background: #e8ebf3; }

/* ---- GitHub 按钮 ---- */
.lg-oauth {
  display: flex; align-items: center; justify-content: center; gap: .55rem;
  height: 46px; border: 1px solid #e3e7f0; border-radius: 10px;
  background: #fff; color: #1f2438;
  font-size: .88rem; font-weight: 600; text-decoration: none;
  transition: background-color .15s ease, border-color .15s ease, transform .15s ease;
}
.lg-oauth:hover { background: #f6f7fb; border-color: #cfd6e6; transform: translateY(-1px); }
.lg-oauth:focus-visible { outline: 2px solid hsl(var(--ph) 78% 55%); outline-offset: 2px; }
.lg-oauth svg { width: 18px; height: 18px; fill: currentColor; }

/* ---- 其他第三方 / 底部 ---- */
.lg-alt {
  display: flex; align-items: center; justify-content: center; gap: .4rem;
  margin-top: .75rem; font-size: .74rem; color: #9aa3b7;
}
.lg-alt a { color: #6b7488; text-decoration: none; }
.lg-alt a:hover { color: hsl(var(--ph) 78% 46%); text-decoration: underline; }
.lg-alt i { font-style: normal; color: #c2c9d8; }

.lg-foot {
  display: flex; align-items: center; justify-content: space-between;
  margin-top: 1.05rem; padding-top: .9rem;
  border-top: 1px solid #eef1f7;
  font-size: .78rem; color: #8a93a8;
}
.lg-foot a { color: hsl(var(--ph) 78% 48%); font-weight: 600; text-decoration: none; }
.lg-foot a:hover { text-decoration: underline; }
.lg-foot button {
  padding: 0; border: 0; background: none;
  font-size: .78rem; color: #6b7488; cursor: pointer;
}
.lg-foot button:hover { color: hsl(var(--ph) 78% 46%); }

.lg-hint { margin: .6rem 0 0; text-align: center; font-size: .68rem; line-height: 1.55; color: #a6aec0; }

/* ============ 深色模式 ============ */
.dark .lg-card {
  background: #1b2135;
  color: #e6eaf4;
  box-shadow: 0 30px 60px -28px rgb(0 0 0 / .7), 0 2px 10px rgb(0 0 0 / .35);
}
.dark .lg-head p { color: #98a2b8; }
.dark .lg-field { background: #232a42; border-color: #333c5a; }
.dark .lg-field:focus-within { background: #262e48; border-color: hsl(var(--ph) 78% 62% / .7); }
.dark .lg-field input::placeholder { color: #7e89a3; }
.dark .lg-field__icon, .dark .lg-eye { color: #8b96b0; }
.dark .lg-eye:hover { color: #dbe2f0; background: #2e3752; }
.dark .lg-check { color: #a4aec4; }
.dark .lg-or::before, .dark .lg-or::after { background: #2f3852; }
.dark .lg-or, .dark .lg-alt { color: #7e89a3; }
.dark .lg-alt a { color: #a4aec4; }
.dark .lg-oauth { background: #232a42; border-color: #333c5a; color: #e6eaf4; }
.dark .lg-oauth:hover { background: #2a3350; border-color: #414c6e; }
.dark .lg-foot { border-top-color: #2b3350; color: #98a2b8; }
.dark .lg-foot button { color: #a4aec4; }
.dark .lg-hint { color: #6f7b96; }

/* ============ 响应式 ============ */
@media (max-width: 900px) {
  .lg-wrap { grid-template-columns: minmax(0, 1fr); gap: 1.8rem; max-width: 440px; }
  .lg-brand { max-width: none; text-align: center; }
  .lg-brand__lockup { justify-content: center; }
  .lg-brand__slogan { margin-top: 1rem; }
  .lg-card { justify-self: center; max-width: none; }
  .lg-veil {
    background:
      linear-gradient(180deg, rgb(16 20 42 / .34) 0%, rgb(16 20 42 / .1) 34%, transparent 52%),
      linear-gradient(180deg, transparent 56%, rgb(14 16 36 / .55) 100%);
  }
}
@media (max-width: 480px) {
  .lg-book { width: 58px; height: 58px; }
  .lg-brand__lockup { gap: .75rem; }
}
@media (prefers-reduced-motion: reduce) {
  .lg-submit, .lg-oauth { transition: none; }
}
</style>
