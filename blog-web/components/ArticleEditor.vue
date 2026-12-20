<template>
  <div class="writing-workspace">
    <AdminPageHeader
      class="mb-6"
      :title="pageTitle"
      :root-label="isAuthorMode ? '作者中心' : undefined"
      :root-to="isAuthorMode ? '/author' : undefined"
      :group="isAuthorMode ? '创作' : undefined"
      :item="isAuthorMode ? pageTitle : undefined"
    >
      <template #meta>
        <span v-if="saveState.text" class="text-xs px-2 py-1 rounded" :class="saveState.cls">{{ saveState.text }}</span>
      </template>
      <button v-if="!isAuthorMode" @click="openPreview" class="px-4 py-2 border rounded-lg text-sm hover:bg-gray-50 dark:hover:bg-gray-700 dark:border-gray-600 transition" title="在新窗口预览草稿">预览</button>
      <button v-if="articleId && !isAuthorMode" @click="goRevisions" class="px-4 py-2 border rounded-lg text-sm hover:bg-gray-50 dark:hover:bg-gray-700 dark:border-gray-600 transition">版本历史</button>
      <button @click="save(0)" :disabled="!canSave" class="px-4 py-2 border rounded-lg text-sm hover:bg-gray-50 dark:hover:bg-gray-700 dark:border-gray-600 disabled:opacity-50 transition">
        {{ saving ? '保存中…' : (isAuthorMode ? '存草稿' : '保存草稿') }}
      </button>
      <button @click="save(1)" :disabled="!canSave" class="px-4 py-2 bg-primary-600 text-white rounded-lg text-sm hover:bg-primary-700 disabled:opacity-50 transition">
        {{ saving ? '提交中…' : (isAuthorMode ? '提交审核' : '发布') }}
      </button>
    </AdminPageHeader>

    <div v-if="loadError" role="alert" class="p-5 rounded-lg border">
      {{ loadError }} <button type="button" class="underline" @click="loadEditor">重试</button>
    </div>
    <div v-else-if="loading" class="text-center py-10 text-gray-400">加载中...</div>
    <div v-else class="writing-sheet bg-white dark:bg-gray-800 rounded-xl border border-gray-100 dark:border-gray-700 shadow-sm p-4 sm:p-6 space-y-4">
      <div v-for="entry in recoverable" :key="entry.key" class="text-sm p-3 rounded border flex flex-wrap items-center gap-3">
        <span>本地草稿 · {{ entry.draft.fields.title || '无标题' }} · {{ new Date(entry.draft.updatedAt).toLocaleString() }}</span>
        <span v-if="serverVersion && entry.draft.editVersion && entry.draft.editVersion !== serverVersion">服务器已有更新，恢复后请核对内容。</span>
        <button class="underline" @click="restoreCopy(entry)">恢复</button>
        <button class="underline" @click="discardCopy(entry)">放弃副本</button>
      </div>
      <div v-if="versionConflict" role="alert" class="text-sm p-3 rounded border">
        服务器版本已更新，自动保存已暂停。重新载入后可以对照并恢复本地草稿。
        <button class="underline" @click="reloadAfterConflict">重新载入</button>
      </div>
      <p v-if="metadataError" role="status" class="text-sm text-amber-700">{{ metadataError }} <button class="underline" @click="loadMetadata">重试</button></p>
      <div class="writing-title flex flex-col lg:flex-row gap-4">
        <input v-model="form.title" placeholder="文章标题" aria-label="文章标题" class="flex-1 px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-lg" />
        <div class="flex gap-2 items-center">
          <select v-model="form.categoryId" aria-label="文章分类" class="px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600">
            <option :value="null">选择分类</option>
            <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</option>
          </select>
          <button v-if="!isAuthorMode" @click="quickCreateCategory" class="px-2 py-2 border rounded-lg text-sm hover:border-primary-500 hover:text-primary-500" title="新建分类">＋</button>
        </div>
      </div>

      <div class="writing-metadata space-y-4">
      <h2 v-if="reference" class="text-sm font-bold">文章设置</h2>
      <div class="writing-options flex flex-col lg:flex-row gap-4">
        <div class="flex-1">
          <input v-model="form.slug" placeholder="自定义URL(可选)" aria-label="自定义 URL" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" @blur="checkSlug" @input="slugState = 'idle'" />
          <p class="mt-1 text-xs" :class="slugHint.cls">{{ slugHint.text }}</p>
        </div>
        <div class="flex flex-col gap-1 lg:w-48">
          <select v-model="seriesSelect" aria-label="所属系列" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm">
            <option value="">不加入系列</option>
            <option v-for="s in seriesOptions" :key="s.id" :value="s.name">{{ s.name }}（{{ s.count }} 篇）</option>
            <option value="__new__">＋ 新建系列…</option>
          </select>
          <input v-if="seriesCreating" v-model="newSeriesName" placeholder="输入新系列名" aria-label="新系列名"
            class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
        </div>
        <div v-if="!isAuthorMode" class="flex flex-col gap-1">
          <label for="article-publish-at" class="text-[11px] text-gray-500 dark:text-gray-400">
            发布时间<span class="text-primary-600 dark:text-primary-400"> *</span>
          </label>
          <input id="article-publish-at" v-model="form.publishAt" type="datetime-local" required
            aria-label="发布时间（必填，同时用于首页热力图统计）"
            class="lg:w-56 px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
        </div>
        <!-- 置顶只有后台能设；作者提交的文章一律进待审队列，字段在 AuthorArticleDTO 里根本不存在 -->
        <label v-if="!isAuthorMode" class="flex items-center gap-1 text-xs text-gray-500 lg:border lg:rounded-lg lg:px-3 lg:py-2 dark:border-gray-600">
          <input type="checkbox" v-model="form.isTop" :true-value="1" :false-value="0" class="mr-1" /> 置顶
        </label>
        <label v-if="isSuper"
          class="flex items-center gap-1 text-xs text-gray-500 lg:border lg:rounded-lg lg:px-3 lg:py-2 dark:border-gray-600"
          title="添加精品标记，并收录到首页精选文章">
          <input type="checkbox" v-model="form.isFeatured" :true-value="1" :false-value="0" class="mr-1" /> 设为精品
        </label>
      </div>

      <div>
        <div class="flex items-center justify-between mb-1">
          <label class="text-sm text-gray-500">标签</label>
          <div v-if="!isAuthorMode" class="flex items-center gap-2">
            <input v-model="newTagName" placeholder="新标签名" class="px-2 py-1 border rounded text-xs dark:bg-gray-700 dark:border-gray-600 w-28" @keyup.enter="quickCreateTag" />
            <button @click="quickCreateTag" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500">＋ 新建</button>
          </div>
        </div>
        <div class="flex flex-wrap gap-2">
          <label v-for="t in tags" :key="t.id" class="flex items-center gap-1 px-3 py-1.5 rounded-full text-xs border cursor-pointer transition" :class="form.tagIds.includes(t.id) ? 'bg-primary-50 border-primary-300 text-primary-600 dark:bg-primary-900/30 dark:border-primary-600 dark:text-primary-400' : 'border-gray-200 dark:border-gray-600 text-gray-500 hover:border-primary-300'">
            <input type="checkbox" :value="t.id" v-model="form.tagIds" class="hidden" />
            {{ t.name }}
          </label>
          <span v-if="tags.length === 0 && !metadataError" class="text-xs text-gray-400">暂无标签</span>
        </div>
      </div>

      <input v-model="form.summary" placeholder="文章摘要（可选，留空发布时自动取正文前 120 字）" aria-label="文章摘要" class="w-full px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />

      <div class="writing-cover">
        <label class="text-sm text-gray-500 mb-1 block">封面图</label>
        <div class="flex gap-2">
          <input v-model="form.cover" placeholder="封面图URL" class="flex-1 px-3 py-2 border rounded-lg dark:bg-gray-700 dark:border-gray-600 text-sm" />
          <button v-if="!isAuthorMode" @click="mediaOpen = true" class="px-3 py-2 border rounded-lg text-sm hover:border-primary-500 hover:text-primary-500">素材库</button>
          <label class="px-3 py-2 border-2 border-dashed rounded-lg text-xs cursor-pointer hover:border-primary-500 hover:text-primary-500 whitespace-nowrap flex items-center">
            <input type="file" accept="image/*" class="hidden" @change="uploadCover" />
            {{ coverUploading ? '上传中...' : '上传' }}
          </label>
        </div>
        <img v-if="form.cover" :src="ossImage(form.cover, { w: IMG_W.card })" alt="封面预览" class="mt-2 h-32 rounded-lg object-cover" />
      </div>

      </div>
      <div class="writing-main">
        <div class="flex items-center justify-between mb-1">
          <label class="text-sm text-gray-500">内容（Markdown）</label>
          <div class="flex items-center gap-2 text-xs text-gray-400">
            <span>{{ wordCount }} 字</span>
            <span>{{ readMinutes }} 分钟阅读</span>
          </div>
        </div>

        <!-- 工具栏 -->
        <div class="flex flex-wrap gap-1 mb-2">
          <button type="button" @click="tool.bold" class="px-2 py-1 border rounded text-xs font-bold hover:border-primary-500 hover:text-primary-500" title="加粗 (Ctrl+B)">B</button>
          <button type="button" @click="tool.italic" class="px-2 py-1 border rounded text-xs italic hover:border-primary-500 hover:text-primary-500" title="斜体 (Ctrl+I)">I</button>
          <button type="button" @click="tool.strike" class="px-2 py-1 border rounded text-xs line-through hover:border-primary-500 hover:text-primary-500" title="删除线">S</button>
          <button type="button" @click="tool.inlineCode" class="px-2 py-1 border rounded text-xs font-mono hover:border-primary-500 hover:text-primary-500" title="行内代码">`</button>
          <span class="text-gray-300 dark:text-gray-600 mx-1">|</span>
          <button type="button" @click="tool.heading(1)" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="一级标题">H1</button>
          <button type="button" @click="tool.heading(2)" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="二级标题">H2</button>
          <button type="button" @click="tool.heading(3)" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="三级标题">H3</button>
          <span class="text-gray-300 dark:text-gray-600 mx-1">|</span>
          <button type="button" @click="tool.list(false)" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="无序列表">• 列表</button>
          <button type="button" @click="tool.list(true)" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="有序列表">1. 列表</button>
          <button type="button" @click="tool.taskList" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="任务列表">☑ 任务</button>
          <button type="button" @click="tool.quote" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="引用">❝</button>
          <button type="button" @click="tool.table" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="插入表格">▦ 表格</button>
          <button type="button" @click="tool.hr" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500" title="分割线">—</button>
          <span class="text-gray-300 dark:text-gray-600 mx-1">|</span>
          <label class="px-3 py-1 border border-dashed rounded text-xs cursor-pointer hover:border-primary-500 hover:text-primary-500" title="插入图片">
            <input type="file" accept="image/*" class="hidden" @change="insertImage" />
            📷 插图
          </label>
          <!-- 附件：保持原文件上传（不压缩），上传成功后在光标处插入 Markdown 链接 -->
          <label class="px-3 py-1 border border-dashed rounded text-xs cursor-pointer hover:border-primary-500 hover:text-primary-500" title="上传附件（10 MiB 内：zip/docx/xlsx/pptx/txt/csv/md/pdf）">
            <input type="file" accept=".zip,.docx,.xlsx,.pptx,.txt,.csv,.md,.pdf" class="hidden" @change="insertAttachment" />
            📎 附件
          </label>
          <button v-if="!isAuthorMode" type="button" @click="mediaOpen = true" class="px-3 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500">🖼 素材库</button>
          <!-- 导入 PDF：前端解析，文字按行重组、内嵌图片走上传接口进 OSS，结果插到光标处 -->
          <label class="px-3 py-1 border rounded text-xs cursor-pointer hover:border-primary-500 hover:text-primary-500" title="选择一个 PDF，自动转成 Markdown 正文">
            <input type="file" accept="application/pdf,.pdf" class="hidden" :disabled="pdfImporting" @change="importPdf" />
            📄 导入 PDF
          </label>
          <button type="button" @click="tool.codeBlock" class="px-3 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500">&lt;/&gt; 代码块</button>
          <button type="button" @click="tool.link" class="px-3 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500">🔗 链接</button>
        </div>

        <!-- PDF 导入进度（解析和上传是两段，用文字说清楚卡在哪一步） -->
        <div v-if="pdfImporting" class="mb-2">
          <div class="flex items-center gap-2 text-xs text-gray-500 mb-1">
            <span>正在导入 PDF：{{ pdfStatus }}</span>
          </div>
          <div class="h-1.5 bg-gray-100 dark:bg-gray-700 rounded-full overflow-hidden">
            <div class="h-full bg-primary-500 transition-all" :style="{ width: pdfPercent + '%' }"></div>
          </div>
        </div>

        <!-- 上传进度条 -->
        <div v-if="uploading" class="mb-2">
          <div class="flex items-center gap-2 text-xs text-gray-500 mb-1">
            <span>上传中 {{ uploadProgress }}%</span>
          </div>
          <div class="h-1.5 bg-gray-100 dark:bg-gray-700 rounded-full overflow-hidden">
            <div class="h-full bg-primary-500 transition-all" :style="{ width: uploadProgress + '%' }"></div>
          </div>
        </div>

        <!-- 三态布局：编辑 / 并排 / 预览 -->
        <div ref="editorWrap" class="border rounded-lg dark:border-gray-600 overflow-hidden flex flex-col bg-white dark:bg-gray-800">
          <div class="flex items-center justify-between px-3 py-1.5 border-b dark:border-gray-700 bg-gray-50 dark:bg-gray-700/40">
            <div class="flex gap-1 text-xs">
              <button @click="layoutMode = 'split'" :class="layoutMode === 'split' ? 'bg-primary-500 text-white' : 'text-gray-500 hover:text-primary-500'" class="px-2 py-1 rounded">并排</button>
              <button @click="layoutMode = 'edit'" :class="layoutMode === 'edit' ? 'bg-primary-500 text-white' : 'text-gray-500 hover:text-primary-500'" class="px-2 py-1 rounded">编辑</button>
              <button @click="layoutMode = 'preview'" :class="layoutMode === 'preview' ? 'bg-primary-500 text-white' : 'text-gray-500 hover:text-primary-500'" class="px-2 py-1 rounded">预览</button>
            </div>
            <button @click="toggleFullscreen" class="px-2 py-1 border rounded text-xs hover:border-primary-500 hover:text-primary-500">{{ isFullscreen ? '退出全屏' : '全屏' }}</button>
          </div>

          <div class="grid" :class="layoutClass" ref="editorGrid">
            <div v-show="layoutMode !== 'preview'" class="relative min-h-[300px]" :style="{ height: editorHeight + 'px' }">
              <div ref="cmHost" class="absolute inset-0 cm-editor-host"></div>
            </div>
            <div v-if="layoutMode !== 'edit'" ref="previewEl" @scroll.passive="onPreviewScroll" class="min-h-[300px] overflow-y-auto px-4 py-3 bg-gray-50 dark:bg-gray-700/50" :style="{ height: editorHeight + 'px' }">
              <MarkdownRenderer :content="form.contentMd" />
            </div>
          </div>
        </div>
      </div>

      <div class="flex items-center gap-2 text-xs text-gray-400">
        <span>快捷键：Ctrl+S 保存草稿 · Ctrl+B 加粗 · Ctrl+I 斜体 · Tab 缩进</span>
      </div>
    </div>

    <MediaLibraryDialog v-if="!isAuthorMode" :open="mediaOpen" @close="mediaOpen = false" @pick="onMediaPick" />
  </div>
</template>

<script setup lang="ts">
import { EditorView, basicSetup } from 'codemirror'
import { ossImage, IMG_W } from '~/utils/image'
import { markdown } from '@codemirror/lang-markdown'
import { languages } from '@codemirror/language-data'
import { EditorState } from '@codemirror/state'
import { keymap } from '@codemirror/view'
import { draftPrefix, readDrafts, type DraftFields, type LocalArticleDraft } from '~/utils/editorDraft'

const props = defineProps<{
  articleId?: string | number
  /**
   * 使用场景：
   * - `admin`（默认）：后台管理员/超管，能发布、定时、置顶、看版本历史
   * - `author`：投稿作者，只能存草稿/提交审核，接口走 `/author/articles`
   *
   * ⚠️ 这里**不写** definePageMeta：中间件和布局属于页面。
   * 以前它被放在组件里（页面自己也声明了一遍，等于重复），
   * 作者页复用这个编辑器时会被 `admin` 中间件弹回首页。
   */
  mode?: 'admin' | 'author'
}>()

/** 投稿作者模式：接口、按钮文案、可用字段全都不同 */
const isAuthorMode = computed(() => props.mode === 'author')
/** 页头标题：新建与编辑两态 */
const pageTitle = computed(() => (props.articleId ? '编辑文章' : '写文章'))

const { get, post, put } = useApi()
const { toast, confirmDialog } = useFeedback()
const { upload, uploadWithProgress, compressImage } = useUpload()
const purgeCache = usePurgeCache()
const router = useRouter()
const { reference } = useReferenceShell()
const auth = useAuthStore()
const createdId = ref<string>()
const articleId = computed(() => createdId.value || props.articleId)
/** 「设为精品」勾选框只对超管渲染（mounted 后才置 true，避免 SSR 水合不一致） */
const isSuper = useIsSuper()

const categories = ref<any[]>([])
const tags = ref<any[]>([])
const loading = ref(true)
const loadError = ref('')
const metadataError = ref('')
const lastAutosaveAt = ref('')
const versionConflict = ref(false)
const canSave = computed(() => !loading.value && !loadError.value && !saving.value && !versionConflict.value)
let serverVersion: string | undefined
let mounted = false
let manualSaveRequired = false
let initialized = false
const saving = ref(false)
const coverUploading = ref(false)
const uploading = ref(false)
const uploadProgress = ref(0)
const mediaOpen = ref(false)
const newTagName = ref('')

const layoutMode = ref<'split' | 'edit' | 'preview'>('split')
const isFullscreen = ref(false)
const editorHeight = ref(500)

const slugState = ref<'idle' | 'checking' | 'ok' | 'taken'>('idle')

const cmHost = ref<HTMLElement | null>(null)
const editorGrid = ref<HTMLElement | null>(null)
const editorWrap = ref<HTMLElement | null>(null)
const previewEl = ref<HTMLElement | null>(null)
let cmView: EditorView | null = null
let syncing = false
let dragging = false
let autosaveTimer: any = null
/**
 * 「有未保存的修改」。必须是 ref —— 它同时驱动顶部的「未保存」徽标，
 * 用普通变量时 computed 读不到变化，那个提示永远不会出现。
 */
const dirty = ref(false)
const recoverable = ref<ReturnType<typeof readDrafts>>([])
let draftKey = ''
let draftTimer: ReturnType<typeof setTimeout> | undefined
let storageWarning = false
/**
 * 编辑版本号：每次表单变更 +1。
 *
 * ⚠️ 为什么需要它：保存是异步的，请求飞出去之后用户还能继续打字。
 * 旧请求回来时若无条件 `dirty = false`，等待期间敲的那几个字就被当成"已保存"，
 * 5 秒后的自动保存看到 dirty=false 直接跳过 —— 最后一次输入悄悄丢了。
 * 现在保存只认「我发出去那一刻的版本」，期间有新输入就保持 dirty 并再排一次。
 */
let editVersion = 0
/** 自动保存失败只提示一次，避免每 5 秒弹一个 toast */
let autosaveFailed = false

/** datetime-local 需要本地时区的 `YYYY-MM-DDTHH:mm`（toISOString 会给 UTC，差 8 小时） */
function nowLocalInput(): string {
  const d = new Date()
  const p = (n: number) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}T${p(d.getHours())}:${p(d.getMinutes())}`
}

const form = reactive({
  title: '',
  summary: '',
  cover: '',
  contentMd: '',
  categoryId: null as number | null,
  tagIds: [] as number[],
  isTop: 0,
  /** 精品（卡片徽标）：只有超管能改，非超管的 payload 里不出现这个字段 */
  isFeatured: 0,
  series: '',
  slug: '',
  // 默认预填「现在」：发布时间是必填项，但绝大多数时候就是「此刻」，
  // 每次手动选一遍纯属浪费；要改再改。
  publishAt: nowLocalInput(),
  /**
   * 这篇稿子当前的状态（0 草稿 / 1 已发布 / 2 待审 / 3 驳回）。
   * ⚠️ 自动保存必须沿用它，不能写死 0 ——
   * 编辑一篇已发布文章时，写死 0 等于「把已发布的打回草稿」。
   * 这个 bug 以前被「0 + 过去时间 = 视同发布」掩盖着（结果恰好仍是已发布），
   * 2026-11-23 修掉那个逻辑后，它就会真的把线上文章撤下来。
   */
  status: 0
})

/* ---------------- 系列选择：已有系列下拉 + 「新建系列…」输入框 ---------------- */
const seriesList = ref<any[]>([])
const seriesCreating = ref(false)
const newSeriesName = ref('')
const seriesOptions = computed(() => {
  const list = seriesList.value.map((s: any) => ({ id: String(s.id), name: s.name, count: Number(s.count || 0) }))
  // 老文章所属的系列可能已不在公开列表里（例如全部成员都未发布），保留当前值避免被清掉
  if (form.series && !list.some((o) => o.name === form.series)) {
    list.push({ id: `current-${form.series}`, name: form.series, count: 0 })
  }
  return list
})
const seriesSelect = computed({
  get() {
    return seriesCreating.value ? '__new__' : (form.series || '')
  },
  set(v: string) {
    if (v === '__new__') {
      seriesCreating.value = true
      newSeriesName.value = ''
      form.series = ''
    } else {
      seriesCreating.value = false
      newSeriesName.value = ''
      form.series = v
    }
  }
})
watch(newSeriesName, (v) => {
  if (seriesCreating.value) form.series = v.trim()
})

const saveState = computed(() => {
  if (saving.value) return { text: '保存中…', cls: 'text-gray-400' }
  if (slugState.value === 'taken') return { text: 'URL 已被占用', cls: 'text-red-500' }
  if (dirty.value) return { text: '未保存', cls: 'text-amber-500' }
  if (lastAutosaveAt.value) return { text: '已自动保存 ' + lastAutosaveAt.value, cls: 'text-green-500' }
  return { text: '', cls: '' }
})

const slugHint = computed(() => {
  if (slugState.value === 'checking') return { text: '检查中…', cls: 'text-gray-400' }
  if (slugState.value === 'ok') return { text: '✓ 该 URL 可用', cls: 'text-green-500' }
  if (slugState.value === 'taken') return { text: '✗ 该 URL 已被占用', cls: 'text-red-500' }
  return { text: '留空则根据标题自动生成', cls: 'text-gray-400' }
})

const layoutClass = computed(() => {
  if (layoutMode.value === 'split') return 'grid-cols-1 md:grid-cols-2'
  return 'grid-cols-1'
})

const wordCount = computed(() => {
  if (!form.contentMd) return 0
  return form.contentMd.replace(/\s/g, '').length
})

const readMinutes = computed(() => {
  const text = (form.contentMd || '').replace(/[#*`>\-\s]/g, '')
  return Math.max(1, Math.ceil(text.length / 500))
})

// ============ 分类 / 标签 ============

async function fetchCategories() {
  const res = await get<any>('/category/list')
  if (res.code !== 200) throw new Error('分类加载失败')
  categories.value = res.data || []
}

async function fetchTags() {
  const res = await get<any>('/tag/list')
  if (res.code !== 200) throw new Error('标签加载失败')
  tags.value = res.data || []
}

async function fetchSeries() {
  const res = await get<any>('/series/list')
  if (res?.code !== 200) throw new Error('系列加载失败')
  seriesList.value = res.data || []
}

async function loadMetadata() {
  const results = await Promise.allSettled([fetchCategories(), fetchTags(), fetchSeries()])
  const missing = ['分类', '标签', '系列'].filter((_, i) => results[i].status === 'rejected')
  metadataError.value = missing.length ? missing.join('、') + '读取失败，已选项会保留。' : ''
}

async function quickCreateCategory() {
  const name = prompt('新分类名：')
  if (!name?.trim()) return
  try {
    await post('/category', { name: name.trim() })
    toast('分类已创建', 'success')
    await fetchCategories()
  } catch (e: any) {
    toast('创建分类失败: ' + (e.message || '未知错误'), 'error')
  }
}

async function quickCreateTag() {
  const name = newTagName.value.trim()
  if (!name) {
    toast('请输入标签名', 'error')
    return
  }
  try {
    const res = await post('/tag', { name })
    if (res.code === 200 && res.data) {
      form.tagIds.push(res.data.id)
      newTagName.value = ''
      await fetchTags()
      toast('标签已创建并选中', 'success')
    }
  } catch (e: any) {
    toast('创建标签失败: ' + (e.message || '未知错误'), 'error')
  }
}

// ============ slug 预检 ============

async function checkSlug() {
  const slug = form.slug.trim()
  if (!slug) {
    slugState.value = 'idle'
    return
  }
  slugState.value = 'checking'
  try {
    const excludeId = articleId.value ? Number(articleId.value) : undefined
    const qs = excludeId ? `?slug=${encodeURIComponent(slug)}&excludeId=${excludeId}` : `?slug=${encodeURIComponent(slug)}`
    // 作者走自己的平行入口：后台那个 slug-available 是 hasRole('admin')，作者打过去必然 403
    const url = isAuthorMode.value
      ? `/author/slug-available${qs}`
      : `/article/slug-available${qs}`
    const res = await get<any>(url)
    slugState.value = res.data?.available ? 'ok' : 'taken'
  } catch {
    slugState.value = 'idle'
  }
}

// ============ CodeMirror 编辑器 ============

function initEditor() {
  if (!cmHost.value) return

  const saveKeymap = keymap.of([
    {
      key: 'Mod-s',
      run: () => { save(0); return true }
    },
    {
      key: 'Mod-b',
      run: () => { tool.bold(); return true }
    },
    {
      key: 'Mod-i',
      run: () => { tool.italic(); return true }
    }
  ])

  const updateListener = EditorView.updateListener.of((update) => {
    if (update.docChanged) {
      form.contentMd = update.state.doc.toString()
      markDirty()
    }
  })

  cmView = new EditorView({
    state: EditorState.create({
      doc: form.contentMd,
      extensions: [
        basicSetup,
        markdown({ codeLanguages: languages }),
        saveKeymap,
        updateListener,
        EditorView.lineWrapping
      ]
    }),
    parent: cmHost.value
  })
  cmView.scrollDOM.addEventListener('scroll', onEditorScroll, { passive: true })
}

function destroyEditor() {
  if (cmView) {
    cmView.scrollDOM.removeEventListener('scroll', onEditorScroll)
    cmView.destroy()
  }
  cmView = null
}

// ============ 滚动同步（编辑区 ↔ 预览区） ============

function onEditorScroll() {
  if (syncing || layoutMode.value !== 'split' || !cmView || !previewEl.value) return
  const scroller = cmView.scrollDOM
  const preview = previewEl.value
  const maxEditor = scroller.scrollHeight - scroller.clientHeight
  const maxPreview = preview.scrollHeight - preview.clientHeight
  if (maxEditor <= 0 || maxPreview <= 0) return
  syncing = true
  preview.scrollTop = (scroller.scrollTop / maxEditor) * maxPreview
  requestAnimationFrame(() => { syncing = false })
}

function onPreviewScroll() {
  if (syncing || layoutMode.value !== 'split' || !cmView || !previewEl.value) return
  const scroller = cmView.scrollDOM
  const preview = previewEl.value
  const maxEditor = scroller.scrollHeight - scroller.clientHeight
  const maxPreview = preview.scrollHeight - preview.clientHeight
  if (maxEditor <= 0 || maxPreview <= 0) return
  syncing = true
  scroller.scrollTop = (preview.scrollTop / maxPreview) * maxEditor
  requestAnimationFrame(() => { syncing = false })
}

function getSelection(): { from: number; to: number; text: string } {
  if (!cmView) return { from: 0, to: 0, text: '' }
  const range = cmView.state.selection.main
  return {
    from: range.from,
    to: range.to,
    text: cmView.state.sliceDoc(range.from, range.to)
  }
}

function replaceRange(from: number, to: number, text: string, selectFrom?: number, selectTo?: number) {
  if (!cmView) return
  cmView.dispatch({
    changes: { from, to, insert: text },
    selection: selectFrom !== undefined && selectTo !== undefined
      ? { anchor: selectFrom, head: selectTo }
      : undefined
  })
}

/** 包裹选中文字；光标保持在新包裹内容的末尾，而不是整段跳到最后 */
function wrapSelection(before: string, after = '', placeholder = '') {
  const { from, to, text } = getSelection()
  const content = text || placeholder
  replaceRange(from, to, before + content + after, from + before.length, from + before.length + content.length)
}

/** 在行首插入前缀（标题/引用/列表） */
function wrapLinePrefix(prefix: string) {
  if (!cmView) return
  const { from } = getSelection()
  const line = cmView.state.doc.lineAt(from)
  replaceRange(line.from, line.from, prefix)
}

/** 把选中的每一行都加上前缀 */
function prefixLines(prefix: string, ordered = false) {
  if (!cmView) return
  const { from, to } = getSelection()
  const startLine = cmView.state.doc.lineAt(from)
  const endLine = cmView.state.doc.lineAt(to)
  const parts: string[] = []
  let num = 1
  for (let i = startLine.number; i <= endLine.number; i++) {
    const line = cmView.state.doc.line(i)
    parts.push((ordered ? `${num}. ` : prefix) + line.text)
    num++
  }
  replaceRange(startLine.from, endLine.to, parts.join('\n'))
}

const tool = {
  bold: () => wrapSelection('**', '**', '加粗文字'),
  italic: () => wrapSelection('*', '*', '斜体文字'),
  strike: () => wrapSelection('~~', '~~', '删除线文字'),
  inlineCode: () => wrapSelection('`', '`', '代码'),
  heading: (level: number) => wrapLinePrefix('#'.repeat(level) + ' '),
  quote: () => prefixLines('> '),
  list: (ordered: boolean) => prefixLines('- ', ordered),
  taskList: () => prefixLines('- [ ] '),
  hr: () => { const { from } = getSelection(); replaceRange(from, from, '\n\n---\n\n') },
  codeBlock: () => { const { from } = getSelection(); replaceRange(from, from, '\n```\n\n```\n', from + 4, from + 4) },
  link: () => wrapSelection('[', '](https://)', '链接文字'),
  table: () => {
    const table = '\n| 列1 | 列2 | 列3 |\n| --- | --- | --- |\n| 内容 | 内容 | 内容 |\n'
    const { from } = getSelection()
    replaceRange(from, from, table)
  }
}

// ============ 图片 ============

async function uploadCover(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return
  coverUploading.value = true
  try {
    const compressed = await compressImage(file)
    form.cover = await uploadWithProgress(compressed, p => { uploadProgress.value = p })
    toast('封面上传成功', 'success')
  } catch (e: any) {
    toast('封面上传失败: ' + (e.message || '未知错误'), 'error')
  } finally {
    coverUploading.value = false
    input.value = ''
  }
}

async function insertImage(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return
  await insertImageFile(file)
  input.value = ''
}

async function insertImageFile(file: File) {
  uploading.value = true
  uploadProgress.value = 0
  const placeholder = `![上传中…]()`
  const { from } = getSelection()
  replaceRange(from, from, `\n${placeholder}\n`)
  try {
    const compressed = await compressImage(file)
    const url = await uploadWithProgress(compressed, p => { uploadProgress.value = p })
    // 用真实 URL 替换占位符
    if (cmView) {
      const doc = cmView.state.doc.toString()
      const idx = doc.indexOf(placeholder)
      if (idx >= 0) {
        replaceRange(idx, idx + placeholder.length, `![](${url})`)
      }
    }
  } catch (e: any) {
    toast('图片上传失败: ' + (e.message || '未知错误'), 'error')
    // 移除占位符
    if (cmView) {
      const doc = cmView.state.doc.toString()
      const idx = doc.indexOf(placeholder)
      if (idx >= 0) replaceRange(idx, idx + placeholder.length, '')
    }
  } finally {
    uploading.value = false
  }
}

/* ---------------- 附件 ---------------- */
/** 与后端 UploadController.ALLOWED_EXT / 10 MiB 上限保持一致 */
const ATTACHMENT_EXT = ['zip', 'docx', 'xlsx', 'pptx', 'txt', 'csv', 'md', 'pdf']
const ATTACHMENT_MAX = 10 * 1024 * 1024

/**
 * 选一个附件 → 原样上传（不压缩，压缩会破坏文档）→ 在光标处插入 `[文件名](url)`。
 * 复用「插图」的上传进度条与占位符替换逻辑，失败时把占位符撤掉，不留死链。
 */
async function insertAttachment(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return
  const name = file.name || '附件'
  const ext = name.includes('.') ? name.substring(name.lastIndexOf('.') + 1).toLowerCase() : ''
  if (!ATTACHMENT_EXT.includes(ext)) {
    toast('不支持的附件类型，仅允许 ' + ATTACHMENT_EXT.join(' / '), 'error')
    input.value = ''
    return
  }
  if (file.size > ATTACHMENT_MAX) {
    toast('附件不能超过 10 MiB，请压缩后重试', 'error')
    input.value = ''
    return
  }
  uploading.value = true
  uploadProgress.value = 0
  const placeholder = `[附件上传中…]()`
  const { from } = getSelection()
  replaceRange(from, from, `\n${placeholder}\n`)
  try {
    const url = await uploadWithProgress(file, p => { uploadProgress.value = p })
    const label = name.replace(/[\[\]]/g, '').trim() || '附件'
    if (cmView) {
      const doc = cmView.state.doc.toString()
      const idx = doc.indexOf(placeholder)
      if (idx >= 0) replaceRange(idx, idx + placeholder.length, `[${label}](${url})`)
    }
    toast('附件已上传', 'success')
  } catch (err: any) {
    if (cmView) {
      const doc = cmView.state.doc.toString()
      const idx = doc.indexOf(placeholder)
      if (idx >= 0) replaceRange(idx, idx + placeholder.length, '')
    }
    toast('附件上传失败: ' + (err.message || '未知错误'), 'error')
  } finally {
    uploading.value = false
    input.value = ''
  }
}

/* ---------------------------------------------------------------
   导入 PDF
   --------------------------------------------------------------- */
const pdfImporting = ref(false)
const pdfPercent = ref(0)
const pdfStatus = ref('')

/**
 * 选一个 PDF → 前端解析成 Markdown → 插到光标处。
 *
 * 几个刻意的取舍：
 * - **不在后端做**：后端解析要改 Java、重打 jar、再部署一轮，而且 PDF 原文（可能有版权内容）
 *   就不必上传了；只有提取出来的图片会进 OSS。
 * - **`utils/pdfImport` 用动态 import**：pdfjs-dist 带 worker，体积不小，不该进编辑器首屏包；
 *   只有真的点了「导入 PDF」才下载。
 * - **解析期间允许继续编辑**：插入是最后一次性完成的，不会边解析边改你的文档。
 */
async function importPdf(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = '' // 清空，否则连续导入同一个文件不会再触发 change
  if (!file) return

  if (file.size > 40 * 1024 * 1024) {
    toast('PDF 超过 40MB，建议先拆分再导入', 'error')
    return
  }

  pdfImporting.value = true
  pdfPercent.value = 0
  pdfStatus.value = '读取文件…'
  try {
    const { pdfToMarkdown } = await import('~/utils/pdfImport')
    const result = await pdfToMarkdown(file, {
      onProgress: (p) => {
        if (p.stage === 'upload') {
          // 上传阶段拿不到总数，按次微增，避免进度条卡住不动
          pdfPercent.value = Math.min(95, pdfPercent.value + 4)
        } else if (p.totalPages) {
          pdfPercent.value = Math.round(5 + ((p.page - 1) / p.totalPages) * 55)
        }
        pdfStatus.value = p.totalPages
          ? `第 ${p.page}/${p.totalPages} 页${p.detail ? ' · ' + p.detail : ''}`
          : (p.detail || '解析中…')
      },
      uploadImage: async (blob, name) => {
        // 走和「插图」完全相同的上传链路：先压成 WebP 再传，省 OSS 流量
        const raw = new File([blob], name, { type: blob.type || 'image/png' })
        const compressed = await compressImage(raw)
        const url = await uploadWithProgress(compressed)
        // 上传接口失败时可能 HTTP 200 + code≠200，甚至 data 是 [] / null。
        // 不校验的话会拼出 `![]()` 这种空地址破图，作者还看不出是哪一步坏的。
        if (typeof url !== 'string' || !/^https?:\/\//.test(url)) {
          throw new Error('图片上传未返回地址')
        }
        return url
      }
    })

    if (!result.markdown.trim()) {
      toast('这个 PDF 没提取到任何内容', 'error')
      return
    }

    const { from } = getSelection()
    // 光标不在文首时补两个空行，避免和上一段粘在一起
    replaceRange(from, from, (from > 0 ? '\n\n' : '') + result.markdown + '\n')

    const bits = [`${result.pages} 页`, `${result.chars} 字`]
    if (result.images) bits.push(`${result.images} 张图`)
    toast(`导入完成：${bits.join(' / ')}，请检查标题与段落`, 'success')
    // 警告逐条提示（扫描件、上传失败、图片超上限等）
    for (const w of result.warnings) toast(w, 'error', 6000)
  } catch (e: any) {
    toast('导入 PDF 失败：' + (e?.message || '未知错误'), 'error')
  } finally {
    pdfImporting.value = false
    pdfPercent.value = 0
    pdfStatus.value = ''
  }
}

function onMediaPick(url: string) {
  if (form.cover === '') {
    form.cover = url
    return
  }
  const { from } = getSelection()
  replaceRange(from, from, `\n![](${url})\n`)
}

// ============ 粘贴 / 拖拽 ============

async function onPaste(e: ClipboardEvent) {
  const items = e.clipboardData?.items
  if (!items) return
  for (const item of items) {
    if (item.type.startsWith('image/')) {
      e.preventDefault()
      const file = item.getAsFile()
      if (file) await insertImageFile(file)
      break
    }
  }
}

function onDrop(e: DragEvent) {
  const files = e.dataTransfer?.files
  if (!files || files.length === 0) return
  e.preventDefault()
  for (const file of Array.from(files)) {
    if (file.type.startsWith('image/')) {
      insertImageFile(file)
      break
    }
  }
}

// ============ 保存 / 自动保存 ============

/**
 * 作者模式的载荷：**只发 AuthorArticleDTO 里有的字段**。
 * status / isTop / isFeatured / publishAt / userId 一个都不带 ——
 * 后端那个 DTO 里本来也没有这些键，多发了只会被 Jackson 丢掉，
 * 但"根本不发"更能说明意图：作者没有任何途径影响这几个值。
 */
function authorPayload() {
  return {
    editVersion: serverVersion,
    title: form.title,
    summary: form.summary,
    cover: form.cover,
    contentMd: form.contentMd,
    categoryId: form.categoryId,
    tagIds: form.tagIds,
    series: form.series,
    slug: form.slug
  }
}

/**
 * 作者的两个动作：存草稿 / 提交审核。没有"发布" ——
 * 上线只能由超管在后台点通过，这一步是整套审核制的门槛。
 */
async function saveAuthor(submit: boolean) {
  if (!form.title.trim()) {
    toast('请输入标题', 'error')
    return
  }
  if (submit && !form.contentMd.trim()) {
    toast('提交审核前请填写正文；还没写完可以先「存草稿」', 'error')
    return
  }
  if (submit) autoSummary()
  saving.value = true
  const versionAtSave = editVersion
  try {
    const qs = `?submit=${submit}`
    // ⚠️ 这里原来只有「新建」判了 code，「更新」把返回值直接吞了 ——
    // 提交审核失败（标题为空被拒、URL 冲突、稿件被驳回后锁定…）也会弹
    // 「已提交审核，站长通过后就会上线」，作者以为交上去了，站长的待审列表里根本没有。
    // 2026-11-23 修。
    const res: any = articleId.value
      ? await put(`/author/articles/${articleId.value}${qs}`, authorPayload())
      : await post<any>(`/author/articles${qs}`, authorPayload())
    if (res?.code !== 200) {
      if (res?.code === 409) {
        versionConflict.value = true
        persistDraft()
      }
      toast(res?.message || '保存失败，内容还在编辑器里，请重试', 'error')
      return
    }
    await completeSave(res.data, versionAtSave, submit ? '/author' : '', false)
    toast(submit ? '已提交审核' : '草稿已保存', 'success')
  } catch (e: any) {
    toast(e.message || '保存失败', 'error')
  } finally {
    saving.value = false
  }
}

function buildPayload(status: number) {
  const payload: Record<string, any> = {
    editVersion: serverVersion,
    title: form.title,
    summary: form.summary,
    cover: form.cover,
    contentMd: form.contentMd,
    categoryId: form.categoryId,
    tagIds: form.tagIds,
    isTop: form.isTop,
    series: form.series,
    slug: form.slug,
    publishAt: resolvePublishAt(status),
    status
  }
  // ⚠️ 非超管**绝不能**带这个字段：后端把「传了 isFeatured」当作一次精品变更请求，
  // 普通管理员编辑一篇已是精品的文章时若把原值一起提交，虽然会被丢弃，
  // 但语义上很脏 —— 干脆不发，让后端走「不传 = 不改动」那条分支。
  if (isSuper.value) payload.isFeatured = form.isFeatured
  return payload
}

/**
 * 发布时间在这个系统里兼职两个角色，必须在这里分开 ——
 * 分不开的后果就是「点保存草稿，文章直接公开了」（2026-11-23 修掉的 P0）：
 *
 *   status=1            → 立即发布，publishAt 就是这篇文章的**发布时间**
 *   status=0 + 未来时间  → 定时发布，publishAt 是**计划发布时刻**，交给后端的心跳任务翻状态
 *   status=0 + 过去/空   → 纯草稿，**必须传 null**
 *
 * 第三条是关键：编辑器默认把 publishAt 填成「此刻」，提交时那一刻已经过去，
 * 过去的时间 + status=0 会被后端理解成「补发一篇旧文」，直接改成已发布。
 * 传 null 从源头掐断；后端 applyPublishSchedule 也会再兜一次（双保险）。
 */
function resolvePublishAt(status: number): string | null {
  if (status === 1) return form.publishAt || null
  const at = form.publishAt
  if (!at) return null
  return new Date(at).getTime() > Date.now() ? at : null
}

function autoSummary() {
  if (form.summary.trim()) return
  const text = form.contentMd.replace(/[#*`>\[\]()!\-|\\]/g, '').replace(/\s+/g, ' ').trim()
  if (text) form.summary = text.slice(0, 120)
}

async function save(status: number, autosave = false) {
  if (!canSave.value) return
  // 作者模式完全走另一条路：没有"发布"，只有存草稿 / 提交审核
  if (isAuthorMode.value) {
    if (autosave) return
    return saveAuthor(status === 1)
  }
  if (!form.title.trim()) {
    toast('请输入标题', 'error')
    return
  }
  if (status === 1) {
    if (!form.contentMd.trim()) {
      toast('发布前请填写正文；如果还没写完，可以先「保存草稿」', 'error')
      return
    }
    // 发布时间是必填项：首页的发布热力图、文章列表上的日期都以它为准，
    // 空着落库就只能退回 create_time，等于热力图少记一篇。
    if (!form.publishAt) {
      toast('请选择发布时间（默认已填当前时间）', 'error')
      return
    }
    autoSummary()
  }
  saving.value = true
  // 记住「这次请求代表的是哪一版内容」—— await 期间用户还能继续打字，
  // 成功回调要凭它判断这几秒里有没有新输入（见下面的 dirty 处理）
  const versionAtSave = editVersion
  try {
    // ⚠️ 必须判 res.code：后端业务失败返回的是 HTTP 200 + code=400（slug 冲突、
    // 标题为空、无权限…），useApi 不抛错。这里以前 PUT 的返回值根本没接，
    // 然后无条件 dirty=false + 弹「已保存」—— 用户以为存下了，实际一个字没落库，
    // 而且未保存标记被清掉，他再也不会收到提醒。2026-11-23 修。
    const res: any = articleId.value
      ? await put(`/article/${articleId.value}?autosave=${autosave}`, buildPayload(status))
      : await post('/article', buildPayload(status))
    if (res?.code !== 200) {
      if (res?.code === 409) {
        versionConflict.value = true
        persistDraft()
      }
      if (!autosave) {
        toast(res?.message || '保存失败，内容还在编辑器里，请重试', 'error')
      } else if (!autosaveFailed) {
        // 自动保存每 5 秒重试一次，失败时只提示一遍，别把屏幕刷满
        autosaveFailed = true
        toast('自动保存失败，请手动点一次保存', 'error')
      }
      return
    }
    autosaveFailed = false
    form.status = res.data?.status ?? status
    await completeSave(res.data, versionAtSave, !autosave && status === 1 ? '/admin/articles' : '', !autosave && status === 1)
    if (!autosave) toast(form.status === 1 ? '发布成功' : '已保存', 'success')
    else if (!dirty.value) lastAutosaveAt.value = new Date().toLocaleTimeString()
  } catch (e: any) {
    toast(e.message || '保存失败', 'error')
  } finally {
    saving.value = false
  }
}

/** 请求过程中的新输入必须继续留在编辑器。 */
async function completeSave(article: any, savedVersion: number, destination: string, purge: boolean) {
  const wasNew = !articleId.value
  if (wasNew && !article?.id) throw new Error('服务器未返回文章编号，请查看文章列表')
  if (wasNew) createdId.value = String(article.id)
  serverVersion = article?.editVersion
  manualSaveRequired = false
  if (purge) await purgeCache()
  if (!mounted) return
  if (savedVersion !== editVersion) {
    persistDraft()
    scheduleAutosave()
    toast('提交期间还有新修改，已保留在编辑器中', 'info')
    return
  }
  dirty.value = false
  removeLocal(draftKey)
  if (destination) await router.push(destination)
  else if (!props.articleId) await router.replace(editorPath(articleId.value!))
}

function editorPath(id: string | number) {
  return isAuthorMode.value ? `/author/${id}` : `/admin/articles/${id}`
}

function storagePrefix(id?: string | number) {
  if (!auth.user?.userId) return ''
  return draftPrefix(auth.user.userId, props.mode || 'admin', id)
}

function newDraftKey(prefix: string) {
  return prefix + (globalThis.crypto?.randomUUID?.() || (Date.now() + '-' + Math.random().toString(36).slice(2)))
}

function showStorageWarning() {
  if (storageWarning) return
  storageWarning = true
  toast('此浏览器无法保存本地副本，离开前请手动保存文章', 'error')
}

function removeLocal(key: string) {
  if (!key) return
  try { localStorage.removeItem(key) } catch { showStorageWarning() }
}

function persistDraft() {
  clearTimeout(draftTimer)
  if (!initialized || !dirty.value || !draftKey) return false
  const { status, ...fields } = form
  const draft: LocalArticleDraft = { fields, updatedAt: Date.now(), editVersion: serverVersion,
    articleId: articleId.value ? String(articleId.value) : undefined }
  try {
    localStorage.setItem(draftKey, JSON.stringify(draft))
    return true
  } catch { showStorageWarning(); return false }
}

type DraftEntry = ReturnType<typeof readDrafts>[number]

function forgetEntry(key: string) {
  recoverable.value = recoverable.value.filter(entry => entry.key !== key)
}

async function discardCopy(entry: DraftEntry) {
  if (!(await confirmDialog('放弃这份本地草稿？', '放弃本地草稿', true))) return
  removeLocal(entry.key)
  forgetEntry(entry.key)
}

async function restoreCopy(entry: DraftEntry) {
  if (dirty.value && !(await confirmDialog('用这份本地草稿替换当前编辑内容？'))) return
  if (!articleId.value && entry.draft.articleId) {
    const prefix = storagePrefix(entry.draft.articleId)
    if (!prefix) return
    try { localStorage.setItem(newDraftKey(prefix), JSON.stringify(entry.draft)) }
    catch { showStorageWarning(); return }
    removeLocal(entry.key)
    forgetEntry(entry.key)
    await router.push(editorPath(entry.draft.articleId))
    return
  }
  // 恢复的副本可能基于旧版本，等待作者确认后再写回服务器。
  manualSaveRequired = true
  clearTimeout(autosaveTimer)
  const fields = entry.draft.fields
  for (const key of Object.keys(form) as (keyof DraftFields | 'status')[]) {
    if (key !== 'status') Object.assign(form, { [key]: fields[key] })
  }
  if (cmView && cmView.state.doc.toString() !== fields.contentMd) {
    cmView.dispatch({ changes: { from: 0, to: cmView.state.doc.length, insert: fields.contentMd } })
  }
  markDirty()
  if (persistDraft()) {
    removeLocal(entry.key)
    forgetEntry(entry.key)
  }
  toast('已恢复本地草稿，确认内容后请手动保存', 'info')
}

function markDirty() {
  if (!initialized) return
  lastAutosaveAt.value = ''
  editVersion++
  dirty.value = true
  clearTimeout(draftTimer)
  draftTimer = setTimeout(persistDraft, 350)
  scheduleAutosave()
}

watch(() => [form.title, form.summary, form.cover, form.categoryId, [...form.tagIds],
  form.isTop, form.isFeatured, form.series, form.slug, form.publishAt], markDirty, { flush: 'sync' })

function scheduleAutosave() {
  if (!articleId.value) return // 新建尚未拿到 id，不自动保存
  // 作者模式不做自动保存：一次静默的 PUT 可能把「已发布」的文章又写一遍，
  // 而作者最需要的是"我点了什么就发生什么"，别在背后改线上内容
  if (isAuthorMode.value || versionConflict.value || manualSaveRequired) return
  if (autosaveTimer) clearTimeout(autosaveTimer)
  autosaveTimer = setTimeout(async () => {
    autosaveTimer = null
    if (!dirty.value) return
    try {
      // 保持原状态自动保存：已发布的仍是已发布，草稿仍是草稿
      await save(form.status, true)
    } catch {}
  }, 5000)
}

// ============ 布局 ============

function toggleFullscreen() {
  if (document.fullscreenElement) {
    document.exitFullscreen?.()
  } else {
    editorWrap.value?.requestFullscreen?.()
  }
}

function onFullscreenChange() {
  const active = !!document.fullscreenElement
  isFullscreen.value = active
  editorHeight.value = active ? Math.max(320, window.innerHeight - 96) : 500
}

function openPreview() {
  // 草稿预览：新窗口打开（admin 能绕过 status 限制读取草稿）
  if (articleId.value && form.slug) {
    window.open(`/post/${form.slug}`, '_blank')
  } else if (articleId.value) {
    window.open(`/article/${articleId.value}`, '_blank')
  } else {
    toast('请先保存草稿，再预览', 'info')
  }
}

function goRevisions() {
  if (articleId.value) router.push(`/admin/articles/revisions/${articleId.value}`)
}

// ============ 未保存拦截 ============

function onBeforeUnload(e: BeforeUnloadEvent) {
  if (dirty.value) {
    persistDraft()
    e.preventDefault()
    e.returnValue = ''
  }
}

// ============ 数据加载 ============

async function fetchArticle() {
  if (!articleId.value) return
  // 作者必须走 /author/articles/{id}：公开的 /article/{id} 只返回已发布的文章，
  // 作者编辑自己的草稿时会 404，看起来像"文章丢了"
  const url = isAuthorMode.value
    ? `/author/articles/${articleId.value}`
    : `/article/${articleId.value}`
  const res = await get<any>(url)
  if (res.code !== 200 || !res.data) throw new Error(res.message || '文章读取失败')
  const a = res.data.article || res.data
  form.title = a.title || ''
  form.summary = a.summary || ''
  form.cover = a.cover || ''
  form.contentMd = a.contentMd || ''
  form.categoryId = a.categoryId ?? null
  form.tagIds = (res.data.tags || []).map((t: any) => t.id)
  form.isTop = a.isTop ?? 0
  form.isFeatured = a.isFeatured ?? 0
  form.series = a.series || ''
  seriesCreating.value = false
  newSeriesName.value = ''
  form.slug = a.slug || ''
  // 老文章的 publish_at 是 NULL（旧逻辑发布时会清空），这里回落到 create_time：
  // 既不留下空值（发布时间必填），也保证「编辑一下老文章」不会把它的发布日期改成今天
  // ——否则热力图上那篇文章会凭空跳到今天。
  form.publishAt = (a.publishAt || a.createTime || '').replace(' ', 'T').slice(0, 16)
  form.status = a.status ?? 0
  serverVersion = a.editVersion
}

// ============ 生命周期 ============

async function loadEditor() {
  initialized = false
  loading.value = true
  loadError.value = ''
  try {
    await fetchArticle()
    if (!mounted) return
    const prefix = storagePrefix(props.articleId)
    if (prefix) {
      draftKey = newDraftKey(prefix)
      try { recoverable.value = readDrafts(localStorage, prefix) }
      catch { showStorageWarning() }
    }
    dirty.value = false
    versionConflict.value = false
    loading.value = false
    await nextTick()
    if (!mounted) return
    initEditor()
    initialized = true
  } catch (e: any) {
    loadError.value = e.message || '文章读取失败'
    loading.value = false
  }
}

function reloadAfterConflict() {
  if (!persistDraft()) return
  destroyEditor()
  void loadEditor()
}

async function allowLeave() {
  if (!dirty.value) return true
  persistDraft()
  if (saving.value) { toast('正在保存，请稍候再离开', 'info'); return false }
  return await confirmDialog('内容尚未保存到服务器，仍要离开编辑页吗？', '离开编辑器')
}
onBeforeRouteLeave(allowLeave)
onBeforeRouteUpdate((to, from) => to.path === from.path || allowLeave())

onMounted(() => {
  mounted = true
  void loadEditor()
  void loadMetadata()
  window.addEventListener('beforeunload', onBeforeUnload)
  window.addEventListener('pagehide', persistDraft)
  document.addEventListener('fullscreenchange', onFullscreenChange)
})

onBeforeUnmount(() => {
  mounted = false
  persistDraft()
  initialized = false
  window.removeEventListener('beforeunload', onBeforeUnload)
  window.removeEventListener('pagehide', persistDraft)
  document.removeEventListener('fullscreenchange', onFullscreenChange)
  clearTimeout(draftTimer)
  clearTimeout(autosaveTimer)
  destroyEditor()
})
</script>

<style scoped>
.cm-editor-host :deep(.cm-editor) {
  height: 100%;
}
.cm-editor-host :deep(.cm-scroller) {
  overflow-y: auto;
  overflow-x: hidden;
}
</style>
