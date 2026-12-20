<template>
  <div class="edition-settings max-w-2xl">
    <AdminPageHeader class="mb-4" />

    <!-- 二级 Tab（2026-12-20 P4）：字段与保存逻辑都没变，只是把原来一长条分区按主题拆开。
         用 v-show 而不是 v-if：切换 Tab 不销毁输入框，避免填到一半的值被重置。
         当前 Tab 记在 ?tab= 上，刷新/分享链接能回到同一个分区。 -->
    <div class="flex flex-wrap gap-1 border-b border-gray-200 dark:border-gray-700 mb-4" role="tablist" aria-label="系统设置分区">
      <button v-for="t in TABS" :key="t.id" :id="`tab-${t.id}`" type="button" role="tab"
        :aria-selected="tab === t.id" :aria-controls="`panel-${t.id}`"
        class="-mb-px px-3 py-2 text-sm border-b-2 transition inline-flex items-center gap-1.5"
        :class="tab === t.id
          ? 'border-primary-600 text-primary-700 dark:text-primary-300 font-medium'
          : 'border-transparent text-gray-500 dark:text-gray-400 hover:text-gray-700 dark:hover:text-gray-200'"
        @click="switchTab(t.id)">
        {{ t.label }}
        <span v-if="tabDirty(t)" class="w-1.5 h-1.5 rounded-full bg-amber-500" role="status" aria-label="有未保存修改"></span>
      </button>
    </div>

    <p v-if="loadError" role="alert" class="my-4 text-sm text-red-600">
      站点设置读取失败。
      <button type="button" class="underline" @click="refresh()">重新加载</button>
    </p>
    <p v-else-if="pending" role="status" class="my-4 text-sm">正在读取设置…</p>
    <fieldset v-if="ready" :disabled="saving" class="min-w-0">

    <!-- 基础信息 -->
    <section v-show="tab === 'basic'" id="panel-basic" role="tabpanel" aria-labelledby="tab-basic"
      class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-6 space-y-4">
      <h2 class="text-sm font-bold text-gray-900 dark:text-gray-100 flex items-center gap-2">
        <span class="w-1 h-4 bg-primary-600 rounded-full"></span>基础信息
      </h2>
      <div>
        <label class="field-label" for="set-siteName">站点名称</label>
        <input id="set-siteName" v-model="form.siteName" autocomplete="off" class="field" placeholder="博观" />
      </div>
      <div>
        <label class="field-label" for="set-siteDesc">站点描述</label>
        <input id="set-siteDesc" v-model="form.siteDesc" autocomplete="off" class="field" />
        <p class="hint">用于 SEO 描述、以及首页横幅副标题的兜底文案。</p>
      </div>
    </section>

    <!-- 首页横幅：博主信息 -->
    <section v-show="tab === 'banner'" id="panel-banner" role="tabpanel" aria-labelledby="tab-banner"
      class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-6 space-y-4">
      <h2 class="text-sm font-bold text-gray-900 dark:text-gray-100 flex items-center gap-2">
        <span class="w-1 h-4 bg-primary-600 rounded-full"></span>博主信息
      </h2>
      <div>
        <label class="field-label" for="set-bloggerName">博主名称</label>
        <input id="set-bloggerName" v-model="form.bloggerName" autocomplete="off" class="field" placeholder="显示在「你好，我是 ___」里" />
      </div>
      <div>
        <label class="field-label" for="set-bloggerBio">博主简介</label>
        <textarea id="set-bloggerBio" v-model="form.bloggerBio" rows="2" autocomplete="off" class="field"
          placeholder="📝 记录技术成长&#10;💻 分享编程心得"></textarea>
        <p class="hint">横幅只取第一行；首页右栏的小卡片用全部行。</p>
      </div>
      <div>
        <label class="field-label" for="set-bloggerFocus">关注方向</label>
        <input id="set-bloggerFocus" v-model="form.bloggerFocus" autocomplete="off" class="field" placeholder="Java,AI,Python,Linux,Docker" />
        <p class="hint">用英文逗号分隔，横幅上渲染成一个个小胶囊。最多显示 6 个。</p>
      </div>
    </section>

    <!-- 外观背景 -->
    <section v-show="tab === 'appearance'" id="panel-appearance" role="tabpanel" aria-labelledby="tab-appearance"
      class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-6 space-y-4">
      <h2 class="text-sm font-bold text-gray-900 dark:text-gray-100 flex items-center gap-2">
        <span class="w-1 h-4 bg-primary-600 rounded-full"></span>外观背景
      </h2>
      <div>
        <label class="field-label" for="set-bgImage">自定义背景图</label>
        <div class="flex gap-2">
          <input id="set-bgImage" v-model="form.bgImage" @input="cancelUpload" autocomplete="off" placeholder="背景图片 URL" class="min-w-0 flex-1 px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          <label class="relative px-3 py-2 border-2 border-dashed rounded-lg text-xs cursor-pointer focus-within:ring-2 hover:border-primary-500 whitespace-nowrap flex items-center">
            <input type="file" :accept="backgroundAccept" class="absolute inset-0 opacity-0 w-full cursor-pointer" aria-label="上传背景图片" @change="uploadBg" />
            {{ bgUploading ? '重新选图' : '上传图片' }}
          </label>
        </div>
        <p class="hint">支持 {{ backgroundFormats }}，单张最多 10 MiB。</p>
        <p v-if="uploadError" role="alert" class="text-sm text-red-600 break-words select-text">{{ uploadError }}</p>
        <p v-else role="status" class="text-xs mt-1">{{ bgUploading ? '正在上传图片…' : backgroundStatus }}</p>
        <button v-if="form.bgImage || bgUploading" type="button" @click="cancelUpload(); form.bgImage = ''" class="text-xs text-red-500 hover:underline mt-1">清除背景</button>
        <AdminBackgroundPreview :draft="form" />
      </div>

      <!-- 头像：统一用站点 logo。原来这里有个「博主头像URL」输入框，
           但前台同时存在「站点头像」和「登录用户头像」两套来源，
           导致首页横幅和侧栏卡片显示的不是同一张图（用户第一反应是「谁写死的」）。
           现在只剩一个来源：站点 logo 文件。换 logo 换的就是全站头像。 -->
      <div class="flex items-start gap-3 rounded-lg bg-gray-50 dark:bg-white/5 p-3">
        <img src="/logo.svg" alt="站点 logo" class="w-10 h-10 rounded-lg p-1 ring-1 ring-gray-300/70 dark:ring-gray-600 shrink-0"
          style="background: var(--page-bg, #F7F2E8)" />
        <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed">
          头像统一使用站点 Logo（<code class="text-[11px]">public/logo.svg</code>），换 logo 即换全站头像。
          <br />需要换图时执行 <code class="text-[11px]">node scripts/gen-brand-assets.mjs</code> 重新生成各尺寸。
        </p>
      </div>
    </section>

    <!-- 关于页 -->
    <section v-show="tab === 'about'" id="panel-about" role="tabpanel" aria-labelledby="tab-about"
      class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-6 space-y-4">
      <h2 class="text-sm font-bold text-gray-900 dark:text-gray-100 flex items-center gap-2">
        <span class="w-1 h-4 bg-primary-600 rounded-full"></span>关于页
      </h2>
      <div>
        <label class="field-label" for="set-aboutContent">关于页内容（Markdown）</label>
        <textarea id="set-aboutContent" v-model="form.aboutContent" rows="10" autocomplete="off"
          class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm font-mono"></textarea>
      </div>
    </section>

    <!-- AI 助手 -->
    <section v-show="tab === 'ai'" id="panel-ai" role="tabpanel" aria-labelledby="tab-ai"
      class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-6 space-y-4">
      <h2 class="text-sm font-bold text-gray-900 dark:text-gray-100 flex items-center gap-2">
        <span class="w-1 h-4 bg-primary-600 rounded-full"></span>AI 助手
      </h2>
      <div class="grid sm:grid-cols-2 gap-4">
        <div>
          <label class="field-label" for="set-aiName">AI 名字</label>
          <input id="set-aiName" v-model="form.aiName" autocomplete="off" class="field" placeholder="博观 AI" />
        </div>
        <div>
          <label class="field-label" for="set-aiGreeting">欢迎语</label>
          <input id="set-aiGreeting" v-model="form.aiGreeting" autocomplete="off" class="field" placeholder="我可以根据本站的文章帮你解答。" />
        </div>
      </div>

      <div>
        <div class="flex items-center justify-between mb-2">
          <label class="field-label mb-0">问题池</label>
          <span class="text-[11px] text-gray-400">
            共 {{ questions.length }} 条 · 前台一次显示 {{ SHOW_COUNT }} 条
          </span>
        </div>
        <div class="space-y-2">
          <div v-for="(q, i) in questions" :key="i" class="flex items-center gap-2">
            <span class="text-[11px] text-gray-300 dark:text-gray-600 w-5 text-right tabular-nums shrink-0">{{ i + 1 }}</span>
            <input v-model="questions[i]" autocomplete="off" class="field" placeholder="例如：站内有哪些「操作系统」的文章？" />
            <button @click="removeQuestion(i)" class="w-8 h-8 shrink-0 rounded-lg text-gray-400 hover:text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 transition flex items-center justify-center" title="删除这条" aria-label="删除这条">
              <svg class="w-4 h-4" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M18 6 6 18M6 6l12 12"/></svg>
            </button>
          </div>
          <p v-if="!questions.length" class="text-xs text-gray-400 py-2">
            问题池为空时，前台会按站内最新文章自动生成 —— 不填也能用。
          </p>
        </div>
        <button @click="addQuestion" class="mt-3 inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg border border-dashed text-xs text-gray-500 hover:border-primary-400 hover:text-primary-600 transition">
          <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>
          添加问题
        </button>
        <p class="hint mt-2">
          前台点「换一批」时优先抽没出现过的；池子不足 {{ SHOW_COUNT }} 条时会允许重复，只打乱顺序。
        </p>
      </div>
    </section>

    <!-- 维护 -->
    <section v-show="tab === 'maintain'" id="panel-maintain" role="tabpanel" aria-labelledby="tab-maintain"
      class="bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-6">
      <h2 class="text-sm font-bold text-gray-900 dark:text-gray-100 flex items-center gap-2 mb-3">
        <span class="w-1 h-4 bg-primary-600 rounded-full"></span>维护
      </h2>
      <div class="flex items-center justify-between gap-4">
        <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed">
          首页等公开页有 10–60 秒的页面缓存（省服务器）。保存本页会自动清一次；
          手改数据库或 RAG 内容后可以在这里手动清。
        </p>
        <button @click="clearCache" :disabled="purging"
          class="shrink-0 px-4 py-2 rounded-lg border text-xs text-gray-600 dark:text-gray-300 hover:border-primary-400 hover:text-primary-600 transition disabled:opacity-50">
          {{ purging ? '清理中…' : '清除页面缓存' }}
        </button>
      </div>
      <p class="mt-4 text-[11px] text-gray-400 leading-relaxed">
        申请作者的题目与通过题数在左侧「用户与权限 → 申请设置」，不在这里重复一份。
      </p>
    </section>

    <div class="sticky bottom-4 mt-4">
      <button @click="handleSave" :disabled="saving || bgUploading || !hasChanges"
        class="px-6 py-2.5 bg-primary-600 text-white rounded-lg hover:bg-primary-700 text-sm transition disabled:opacity-50 shadow-sm">
        {{ saving ? '保存中…' : '保存' }}
      </button>
      <span v-if="hasChanges" class="ml-3 text-xs text-amber-600 dark:text-amber-400">有未保存的修改（共 {{ changeCount }} 项）</span>
    </div>
    </fieldset>
  </div>
</template>

<script setup lang="ts">
import { SITE_CONFIG_KEY } from '~/composables/useSiteConfig'
import type { SiteConfig } from '~/composables/useSiteConfig'
import { backgroundAccept, backgroundFormats, validateBackground } from '~/utils/upload'

definePageMeta({ middleware: 'admin', layout: 'admin' })
const { get, post } = useApi()
const { toast } = useFeedback()
const route = useRoute()
const router = useRouter()
const bgUploading = ref(false)
const uploadError = ref('')
const backgroundStatus = ref('')
let uploadSequence = 0
const saving = ref(false)
const purging = ref(false)
const { upload } = useUpload()
const purgeCache = usePurgeCache()

/** 前台一次显示几个问题（与 AiFloat 保持一致） */
const SHOW_COUNT = 4

/** 二级 Tab：id 写进 ?tab=，keys 用于「该分区有未保存修改」小圆点 */
const TABS = [
  { id: 'basic', label: '基础信息', keys: ['siteName', 'siteDesc'] },
  { id: 'banner', label: '首页横幅', keys: ['bloggerName', 'bloggerBio', 'bloggerFocus'] },
  { id: 'appearance', label: '外观背景', keys: ['bgImage'] },
  { id: 'about', label: '关于页', keys: ['aboutContent'] },
  { id: 'ai', label: 'AI 助手', keys: ['aiName', 'aiGreeting', 'aiQuestions'] },
  { id: 'maintain', label: '维护', keys: [] }
] as const
type TabId = (typeof TABS)[number]['id']

function validTab(raw: unknown): TabId | null {
  const id = Array.isArray(raw) ? raw[0] : raw
  return TABS.some(t => t.id === id) ? (id as TabId) : null
}

const tab = ref<TabId>(validTab(route.query.tab) || 'basic')

function switchTab(id: TabId) {
  tab.value = id
  // 基础信息是默认分区，不往地址栏里塞参数，保持 URL 干净
  const next = { ...route.query }
  if (id === 'basic') delete next.tab
  else next.tab = id
  router.replace({ query: next })
}

// 浏览器前进/后退时 Tab 跟着地址栏走
watch(() => route.query.tab, (v) => {
  const id = validTab(v)
  if (id && id !== tab.value) tab.value = id
})

/** 逗号分隔 → 去空去重 */
function parseFocus(raw: string): string {
  const parts = String(raw || '').split(/[,，]/).map((s) => s.trim()).filter(Boolean)
  return [...new Set(parts)].slice(0, 6).join(',')
}

/** 问题池在库里存成 JSON 数组字符串；脏数据一律降级为空池，不让后台崩 */
function parseQuestions(raw: string | undefined): string[] {
  if (!raw) return []
  try {
    const arr = JSON.parse(raw)
    if (!Array.isArray(arr)) return []
    return [...new Set(arr.map((s: any) => String(s || '').trim()).filter(Boolean))].slice(0, 30)
  } catch {
    return []
  }
}

const { data: initial, error: loadError, pending, refresh } = await useAsyncData('admin-site-config', async () => {
  const res = await get<{ code: number; data: SiteConfig; message?: string }>('/site-config/public')
  if (res.code !== 200 || !res.data) throw new Error(res.message || '读取站点设置失败')
  return res.data
})

const ready = computed(() => !!initial.value && !loadError.value && !pending.value)
const form = reactive({
  siteName: '', siteDesc: '', aboutContent: '', bgImage: '', bloggerName: '',
  bloggerBio: '', bloggerFocus: '', aiName: '', aiGreeting: ''
})
const questions = ref<string[]>([])
const baseline = ref<Record<string, string>>({})
const values = computed<Record<string, string>>(() => ({
  siteName: form.siteName.trim(),
  siteDesc: form.siteDesc.trim(),
  aboutContent: form.aboutContent,
  bgImage: form.bgImage.trim(),
  bloggerName: form.bloggerName.trim(),
  bloggerBio: form.bloggerBio,
  bloggerFocus: parseFocus(form.bloggerFocus),
  aiName: form.aiName.trim(),
  aiGreeting: form.aiGreeting.trim(),
  aiQuestions: JSON.stringify([...new Set(questions.value.map(s => s.trim()).filter(Boolean))])
}))
const changes = computed(() => Object.fromEntries(
  Object.entries(values.value).filter(([key, value]) => baseline.value[key] !== value)
))
const hasChanges = computed(() => Object.keys(changes.value).length > 0)
const changeCount = computed(() => Object.keys(changes.value).length)
/** 某个 Tab 里有没有未保存的修改（页签上的琥珀色小圆点） */
function tabDirty(t: { keys: readonly string[] }) {
  return t.keys.some(k => k in changes.value)
}

watch(initial, cfg => {
  if (!cfg) return
  for (const key of Object.keys(form) as (keyof typeof form)[]) form[key] = cfg[key] ?? ''
  form.bloggerFocus = cfg.bloggerFocus ?? 'Java,AI,Python,Linux,Docker'
  questions.value = parseQuestions(cfg.aiQuestions)
  baseline.value = { ...values.value }
}, { immediate: true })

function addQuestion() {
  if (questions.value.length >= 30) {
    toast('问题池最多 30 条', 'error')
    return
  }
  questions.value.push('')
}

function removeQuestion(i: number) {
  questions.value.splice(i, 1)
}

function cancelUpload() {
  uploadSequence++
  bgUploading.value = false
  backgroundStatus.value = ''
  uploadError.value = ''
}

async function uploadBg(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return
  cancelUpload()
  const sequence = uploadSequence
  uploadError.value = validateBackground(file)
  if (uploadError.value) return
  bgUploading.value = true
  try {
    const url = await upload(file)
    if (sequence !== uploadSequence) return
    form.bgImage = url
    backgroundStatus.value = '图片已上传，保存后生效。'
  } catch (e) {
    if (sequence === uploadSequence) uploadError.value = e instanceof Error ? e.message : '上传失败，请重试'
  } finally {
    if (sequence === uploadSequence) bgUploading.value = false
  }
}
onBeforeUnmount(cancelUpload)

const { data: publicConfig } = useNuxtData<SiteConfig>(SITE_CONFIG_KEY)
const { setImage } = useWallpaper()

async function handleSave() {
  if (!ready.value || saving.value || bgUploading.value || !hasChanges.value) return
  saving.value = true
  const payload = { ...changes.value }
  try {
    const res = await post<{ code: number; message?: string }>('/site-config/save', payload)
    if (res.code !== 200) throw new Error(res.message || '保存失败')
    initial.value = { ...initial.value, ...payload }
    publicConfig.value = { ...publicConfig.value, ...payload }
    if ('bgImage' in payload) {
      setImage(payload.bgImage)
      backgroundStatus.value = '背景已保存。'
    }
    const purged = await purgeCache()
    toast(purged ? '站点设置已保存' : '设置已保存，公开页面将在缓存到期后更新', 'success')
  } catch (e) {
    toast(e instanceof Error ? e.message : '保存失败', 'error')
  } finally {
    saving.value = false
  }
}

async function clearCache() {
  if (purging.value) return
  purging.value = true
  try {
    const ok = await purgeCache()
    toast(ok ? '缓存已清除' : '清除失败，请重新登录后再试', ok ? 'success' : 'error')
  } finally {
    purging.value = false
  }
}
</script>

<style scoped>
.field-label {
  @apply text-sm text-gray-500 mb-1 block;
}
.field {
  @apply w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm;
}
.hint {
  @apply mt-1 text-[11px] text-gray-400 leading-relaxed;
}
</style>
