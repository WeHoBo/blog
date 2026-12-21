<script setup lang="ts">
import { ArrowLeft, BookOpen, Check, ChevronDown, ChevronLeft, ChevronRight, Eye, EyeOff, List, Search, SlidersHorizontal, Volume2 } from 'lucide-vue-next'
import { ENGLISH_DEFAULT_SCOPE, englishError, englishFields, englishLevels, englishScope, englishScopes, searchHitName, wordOrigins, wordUrl, type EnglishScope, type EnglishWord, type EnglishPage, type Definition } from '~/utils/english'

useHead({ title: '单词学习 · 英语树 · 博观' })
useResponseHeader('Cache-Control').value = 'private, no-store'
const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const api = useEnglish()
const { toast } = useFeedback()
const { data: tree, error: treeError, refresh: refreshTree } = await useAsyncData('english-tree', api.tree, { watch: [() => auth.token] })
const scope = computed(() => englishScope(tree.value,
  route.query.trunk === undefined ? undefined : Number(route.query.trunk),
  route.query.branch === undefined ? undefined : Number(route.query.branch)))
const title = computed(() => scope.value.branch?.name || scope.value.trunk?.name || '所有单词')
const query = ref(String(route.query.q || ''))
const searchScope = ref<EnglishScope>(ENGLISH_DEFAULT_SCOPE)
const filter = ref<number | undefined>()
const results = ref<EnglishPage>()
const pageSize = 12
const lastPage = computed(() => Math.ceil((results.value?.total || 0) / pageSize))
const busy = ref(false)
const failure = ref('')
const mounted = ref(false)
const focused = ref(false)
const index = ref(0)
const marking = ref(false)
const setting = ref(false)
const speakable = ref(false)
const visible = ref<Set<keyof Definition>>(new Set(englishFields.map(f => f.key)))
const reveals = ref(new Set<string>())
const RELATED_PREVIEW = 3
const expandedRelated = ref(new Set<number>())
function relatedShown(word: EnglishWord) {
  const list = word.related || []
  return expandedRelated.value.has(word.id) ? list : list.slice(0, RELATED_PREVIEW)
}
function toggleRelated(id: number) {
  const next = new Set(expandedRelated.value)
  if (next.has(id)) next.delete(id)
  else next.add(id)
  expandedRelated.value = next
}
const fields = computed(() => englishFields.filter(f => f.key !== 'spelling'))
const current = computed(() => results.value?.items[index.value])
const cards = computed(() => focused.value ? current.value ? [current.value] : [] : results.value?.items || [])
const position = computed(() => ((results.value?.page || 1) - 1) * pageSize + index.value + 1)
const resultBox = ref<HTMLElement>()
const preferenceKey = 'boguan.english.visible.v1'
let request = 0

async function load(page = 1, offset = 0, scroll = false) {
  const serial = ++request
  failure.value = ''
  reveals.value.clear()
  expandedRelated.value = new Set()
  results.value = undefined
  if (scope.value.invalid || !tree.value) { busy.value = false; return }
  busy.value = true
  try {
    const data = await api.words({
      trunkId: scope.value.trunk?.id, branchId: scope.value.branch?.id,
      q: String(route.query.q || '').trim(), page, size: pageSize, scope: searchScope.value,
      level: auth.isSuper ? filter.value : undefined
    })
    if (serial !== request) return
    results.value = data
    index.value = offset === -1 ? Math.max(0, data.items.length - 1) : Math.min(offset, Math.max(0, data.items.length - 1))
    if (scroll) {
      await nextTick()
      resultBox.value?.scrollIntoView({ block: 'start' })
    }
  } catch (err) {
    if (serial === request) failure.value = englishError(err)
  } finally {
    if (serial === request) busy.value = false
  }
}
function search(clear = false) {
  const q = clear ? '' : query.value.trim()
  query.value = q
  if (q === String(route.query.q || '')) load()
  else router.push({ path: '/english/words', query: { ...route.query, q: q || undefined } })
}
function switchArea(event: Event) {
  const [trunk, branch] = (event.target as HTMLSelectElement).value.split('/').map(Number)
  const area = wordUrl(trunk || undefined, branch || undefined)
  router.push({ ...area, query: { ...area.query, q: route.query.q } })
}
watch([() => route.fullPath, () => auth.token, () => tree.value, filter], () => {
  if (!mounted.value || route.path !== '/english/words') return
  query.value = String(route.query.q || '')
  if (!auth.isSuper) filter.value = undefined
  load()
})
function saveFields(next: Set<keyof Definition>) {
  visible.value = next
  reveals.value.clear()
  try { localStorage.setItem(preferenceKey, JSON.stringify([...next])) } catch {}
}
function toggle(key: keyof Definition) {
  const next = new Set(visible.value)
  if (next.has(key)) next.delete(key)
  else next.add(key)
  saveFields(next)
}
function shown(id: number, key: keyof Definition) {
  return visible.value.has(key) || reveals.value.has(id + '-' + key)
}
function reveal(word: EnglishWord) {
  for (const f of englishFields) reveals.value.add(word.id + '-' + f.key)
}
function move(by: number) {
  if (!results.value || busy.value || marking.value || position.value + by < 1 || position.value + by > results.value.total) return
  const next = index.value + by
  reveals.value.clear()
  if (next < 0 || next >= results.value.items.length) load(results.value.page + by, by < 0 ? -1 : 0)
  else index.value = next
}
function changeMode(focus: boolean) {
  focused.value = focus
  reveals.value.clear()
}
async function mark(word: EnglishWord, level: number) {
  if (marking.value || !auth.isLoggedIn || !results.value) return
  marking.value = true
  const serial = request
  try {
    await api.mark(word.id, level)
    if (serial !== request) return
    word.level = level
    if (filter.value !== undefined && filter.value !== level) await load(results.value!.page, index.value)
  } catch (err) { toast(englishError(err), 'error') }
  finally { marking.value = false }
}
function speak(word: EnglishWord) {
  if (!speakable.value) return
  window.speechSynthesis.cancel()
  const voice = new SpeechSynthesisUtterance(word.content.spelling)
  voice.lang = 'en-US'
  voice.rate = 0.87
  voice.onerror = e => { if (!['canceled','interrupted'].includes(e.error)) toast('当前设备暂时无法朗读此词') }
  window.speechSynthesis.speak(voice)
}
function hotkey(e: KeyboardEvent) {
  if (!focused.value || !current.value || setting.value || e.defaultPrevented || e.repeat || e.isComposing || e.ctrlKey || e.metaKey || e.altKey) return
  if ((e.target as HTMLElement)?.closest('input, textarea, select, [contenteditable], [role=dialog]')) return
  if (e.key === 'ArrowRight') move(1)
  else if (e.key === 'ArrowLeft') move(-1)
  else if (e.key === ' ' && !(e.target as HTMLElement)?.closest('button,a')) reveal(current.value)
  else if (/^[1-5]$/.test(e.key) && auth.isLoggedIn) mark(current.value, Number(e.key))
  else return
  e.preventDefault()
}
onMounted(() => {
  mounted.value = true
  speakable.value = 'speechSynthesis' in window && 'SpeechSynthesisUtterance' in window
  try {
    const prefs = JSON.parse(localStorage.getItem(preferenceKey) || 'null')
    if (Array.isArray(prefs)) visible.value = new Set(englishFields.map(f => f.key).filter(key => prefs.includes(key)))
  } catch {}
  window.addEventListener('keydown', hotkey)
  load()
})
onBeforeUnmount(() => {
  request++
  window.removeEventListener('keydown', hotkey)
  if (speakable.value) window.speechSynthesis.cancel()
})
</script>

<template>
  <div class="study">
    <div class="study-top sheet">
      <nav aria-label="词库路径">
        <NuxtLink to="/english"><ArrowLeft :size="16" />英语树</NuxtLink>
        <template v-if="scope.branch && scope.trunk">
          <ChevronRight :size="14" /><NuxtLink :to="wordUrl(scope.trunk.id)">{{ scope.trunk.name }}</NuxtLink>
        </template>
      </nav>
      <div class="top-row">
        <h1>{{ scope.invalid ? '词库不存在' : title }} <small v-if="results">{{ results.total }} 词</small></h1>
        <div class="switch">
          <button :aria-pressed="!focused" @click="changeMode(false)"><List :size="16" />列表</button>
          <button :aria-pressed="focused" @click="changeMode(true)"><BookOpen :size="16" />背词</button>
        </div>
      </div>
      <div class="filters">
        <select :value="(scope.trunk?.id || 0) + '/' + (scope.branch?.id || 0)" aria-label="切换词库" @change="switchArea">
          <option value="0/0">所有单词</option>
          <optgroup v-for="t in tree?.trunks" :key="t.id" :label="t.name">
            <option :value="t.id + '/0'">{{ t.name }}</option>
            <option v-for="b in t.branches" :key="b.id" :value="t.id + '/' + b.id">{{ t.name }} · {{ b.name }}</option>
          </optgroup>
        </select>
        <form role="search" @submit.prevent="search()">
          <Search :size="17" />
          <input v-model="query" aria-label="检索当前词库" placeholder="搜索单词、中文或例句" maxlength="100" type="search" @search="!query && search()" />
          <button type="submit">搜索</button>
        </form>
        <select v-model="searchScope" aria-label="检索范围" title="检索范围" @change="load()">
          <option v-for="s in englishScopes" :key="s.value" :value="s.value">{{ s.name }}</option>
        </select>
        <select v-if="mounted && auth.isSuper" v-model="filter" aria-label="按我的熟练度筛选" title="按我的熟练度筛选">
          <option :value="undefined">全部熟练度</option>
          <option v-for="(name, i) in englishLevels" :key="name" :value="i">{{ name }}</option>
        </select>
        <button class="eye" :aria-expanded="setting" @click="setting = !setting"><SlidersHorizontal :size="16" />显示设置</button>
      </div>
      <div v-if="setting" class="choices">
        <label v-for="f in englishFields" :key="f.key">
          <input type="checkbox" :checked="visible.has(f.key)" @change="toggle(f.key)" />{{ f.name }}
        </label>
        <button @click="saveFields(new Set(['spelling', 'phonetic']))"><EyeOff :size="15" />只看单词和音标</button>
        <button @click="saveFields(new Set(englishFields.map(f => f.key)))"><Eye :size="15" />全部显示</button>
      </div>
    </div>
    <div ref="resultBox" class="study-results" :aria-busy="busy">
      <div v-if="treeError || failure || scope.invalid" class="sheet centered" role="alert">
        {{ treeError ? '词库加载失败' : failure || '找不到这个分组，可能已经被移除。' }}
        <button v-if="treeError || failure" @click="treeError ? refreshTree() : load()">重试</button>
        <NuxtLink v-else to="/english">返回英语树</NuxtLink>
      </div>
      <div v-else-if="busy || !mounted" class="sheet centered" role="status">正在加载单词…</div>
      <div v-else-if="!results?.total" class="sheet centered">
        <template v-if="route.query.q || filter !== undefined">
          没有符合条件的单词
          <button v-if="route.query.q && searchScope !== 'all'" @click="searchScope = 'all'; load()">改为搜索全部范围</button>
          <button @click="filter = undefined; searchScope = 'all'; search(true)">清除筛选</button>
        </template>
        <template v-else>这个词库还没有单词 <NuxtLink v-if="auth.isAdmin" to="/admin/english">管理词库</NuxtLink></template>
      </div>
      <template v-else-if="tree">
        <div v-if="!auth.isLoggedIn" class="notice">
          <NuxtLink :to="{ path: '/login', query: { redirect: route.fullPath } }">登录后可标记熟练度 <ChevronRight :size="15" /></NuxtLink>
        </div>
        <div class="words" :class="{ focused }">
          <article v-for="word in cards" :key="word.id" class="sheet word">
            <div class="word-header">
              <div class="sound">
                <h2 v-if="shown(word.id, 'spelling')" lang="en">{{ word.content.spelling }}</h2>
                <button v-else class="hidden-field" @click="reveals.add(word.id + '-spelling')"><EyeOff :size="14" />显示单词</button>
                <button v-if="speakable" class="listen" aria-label="朗读单词" @click="speak(word)"><Volume2 :size="18" /></button>
              </div>
              <span v-if="focused" aria-live="polite">{{ position }} / {{ results.total }}</span>
              <span v-else-if="auth.isLoggedIn" class="state">{{ englishLevels[word.level] }}</span>
            </div>
            <div v-if="word.hits?.length" class="hits" aria-label="检索命中位置">
              <span v-for="hit in word.hits" :key="hit.field" class="hit">
                <b>{{ searchHitName(hit.field) }}</b>
                <span v-if="hit.text && shown(word.id, hit.field)" class="hit-text">{{ hit.text }}</span>
              </span>
            </div>
            <dl>
              <template v-for="field in fields" :key="field.key">
                <template v-if="word.content[field.key]">
                  <dt>{{ field.name }}</dt>
                  <dd v-if="shown(word.id, field.key)" :class="field.key" :lang="field.key === 'example' ? 'en' : undefined">
                    {{ word.content[field.key] }}
                  </dd>
                  <dd v-else><button class="hidden-field" :aria-label="'显示' + field.name" @click="reveals.add(word.id + '-' + field.key)"><EyeOff :size="13" />点击显示</button></dd>
                </template>
              </template>
            </dl>
            <button v-if="focused && englishFields.some(f => word.content[f.key] && !shown(word.id, f.key))" class="reveal" @click="reveal(word)"><Eye :size="16" />揭晓本词</button>
            <section v-if="word.related?.length && (!focused || shown(word.id, 'meaning'))" class="related" aria-label="家族词汇">
              <ul class="related-list">
                <li v-for="member in relatedShown(word)" :key="member.id">
                  <strong lang="en">{{ member.spelling }}</strong>
                  <span v-if="member.pos" class="r-pos">{{ member.pos }}</span>
                  <span class="r-meaning">{{ member.meaning }}</span>
                </li>
              </ul>
              <button v-if="(word.related?.length || 0) > RELATED_PREVIEW" type="button" class="related-more"
                :aria-expanded="expandedRelated.has(word.id)" @click="toggleRelated(word.id)">
                {{ expandedRelated.has(word.id) ? '收起' : '查看全部 ' + (word.related?.length || 0) + ' 个家族词汇' }}
                <ChevronDown v-if="!expandedRelated.has(word.id)" :size="14" />
              </button>
            </section>
            <div class="origins" aria-label="单词来源和枝干">
              <div v-for="origin in wordOrigins(tree, word)" :key="origin.id">
                <NuxtLink :to="wordUrl(origin.id)" class="origin" :class="{ active: scope.trunk?.id === origin.id }">{{ origin.name }}</NuxtLink>
                <ChevronRight v-if="origin.branches.length" :size="13" />
                <NuxtLink v-for="b in origin.branches" :key="b.id" :to="wordUrl(origin.id,b.id)" :class="{ active: b.id === scope.branch?.id }">{{ b.name }}</NuxtLink>
              </div>
            </div>
            <div v-if="auth.isLoggedIn" class="ratings" role="group" aria-label="选择我的熟练度">
              <button v-for="(label, num) in englishLevels.slice(1)" :key="label"
                :aria-pressed="word.level === num+1" :disabled="marking" @click="mark(word, num+1)">
                <Check v-if="word.level === num+1" :size="14" />{{ label }}
              </button>
            </div>
          </article>
        </div>
        <div class="pages">
          <button v-if="focused" :disabled="position <= 1 || marking" @click="move(-1)"><ChevronLeft :size="17" />上一个</button>
          <button v-else :disabled="results.page <= 1" @click="load(results.page - 1, 0, true)"><ChevronLeft :size="17" />上一页</button>
          <span v-if="!focused">{{ results.page }} / {{ lastPage }}</span>
          <button v-if="focused" :disabled="position >= results.total || marking" @click="move(1)">下一个<ChevronRight :size="17" /></button>
          <button v-else :disabled="results.page >= lastPage" @click="load(results.page + 1, 0, true)">下一页<ChevronRight :size="17" /></button>
        </div>
        <p v-if="focused" class="keyboard">← → 切换单词 · 空格揭晓答案<span v-if="auth.isLoggedIn"> · 数字 1–5 标记熟练度</span></p>
      </template>
    </div>
  </div>
</template>

<style scoped>
.study { --ink:#183e34;--muted:#64786f;--accent:#226c53;--soft:#ebf5ec;--paper:#fffefa;--line:#dae5dc;color:var(--ink);max-width:1120px;margin:18px auto 60px;overflow-wrap:anywhere }
.dark .study { --ink:#e5f6ed;--muted:#aac2bb;--accent:#8fdbb9;--soft:#25433e;--paper:#14272b;--line:#364c4d;color-scheme:dark }
.sheet,.pages,.notice,.keyboard { background:var(--paper);border:1px solid var(--line);border-radius:18px }
.study-top,.word { padding:clamp(15px,2.3vw,28px) }
nav,nav a,.top-row,.switch,.filters,.filters form,.study button,.choices,.choices label,.word-header,.sound,.origins div,.pages,.notice a { display:flex;align-items:center;gap:7px }
.study button { justify-content:center;cursor:pointer;transition:color .18s,background .18s }
.study button[disabled] { cursor:default;opacity:.46 }
nav,.keyboard,.notice,.state,.word-header>span { font-size:13px;color:var(--muted) }
nav a:hover,.notice a:hover,.centered a:hover { text-decoration:underline }
.top-row,.word-header { justify-content:space-between;flex-wrap:wrap }
.top-row { margin:12px 0 18px }
h1 { font-size:clamp(22px,2.5vw,30px);font-family:"Songti SC","SimSun",serif;font-weight:bold }
h1 small { color:var(--muted);font:14px system-ui;white-space:nowrap }
.switch,.listen,.choices,.hidden-field,.origins a,.ratings button,.reveal,.pages button,.eye[aria-expanded=true] { background:var(--soft);color:var(--accent) }
.switch { border-radius:12px;padding:4px }
.switch button,.choices button,.filters form button,.eye,.pages button,.reveal { padding:9px 14px;border-radius:9px;font-size:14px;white-space:nowrap }
.switch button[aria-pressed=true],.filters form button,.ratings button[aria-pressed=true],.pages button:enabled:hover,.origins .active { background:var(--accent);color:var(--paper) }
.filters,.choices { flex-wrap:wrap;gap:10px }
.filters select,.filters form,.eye { min-width:0;min-height:44px;border-radius:11px;border:1px solid var(--line);padding:0 12px;font-size:14px;background:var(--paper) }
.filters select { max-width:min(245px,100%);text-overflow:ellipsis }
.filters form { flex:1;padding:3px 3px 3px 12px;gap:10px;min-width:245px }
.filters form:focus-within { border-color:var(--accent) }
.filters input { min-width:0;outline:none;flex:1;background:transparent }
.filters form button { padding:8px 14px }
.choices { padding:12px 16px;border-radius:13px;margin-top:12px;gap:7px 17px }
.choices label { cursor:pointer;font-size:14px;padding-block:7px }
.choices input { accent-color:var(--accent);width:16px;height:16px }
.choices button { border:1px solid var(--line);background:var(--paper) }
.study-results { scroll-margin-top:95px;margin-top:14px }
.words { display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px }
.words.focused { grid-template-columns:minmax(0,760px);justify-content:center }
.word { display:flex;flex-direction:column;gap:16px }
.focused .word { padding:clamp(17px,3vw,44px) }
.sound { min-width:0;gap:12px }
.sound h2 { font:600 clamp(27px,3vw,38px)/1.15 Georgia,serif;letter-spacing:-.02em;min-width:0 }
.focused h2 { font-size:clamp(32px,4.4vw,56px) }
.listen { width:38px;height:38px;border-radius:50%;flex-shrink:0 }
.hit { display:inline-flex;flex-wrap:wrap;align-items:baseline;gap:4px;max-width:100%;padding:3px 8px;border-radius:7px;background:var(--soft);font-size:12px;line-height:1.45;color:var(--muted) }
.hits { display:flex;flex-wrap:wrap;gap:5px 8px }
.hit b { color:var(--accent);font-weight:600;white-space:nowrap }
.hit-text { min-width:0 }
dl { display:grid;grid-template-columns:4.3rem minmax(0,1fr);row-gap:7px;line-height:1.65 }
dt { font-size:13px;align-self:baseline;color:var(--muted);padding-top:3px }
dd { font-size:15px;white-space:pre-line }
dd.phonetic,.example { font:17px/1.55 Georgia,"Times New Roman",serif }
.translation { color:var(--muted);font-size:14px }
.meaning { font-weight:600 }
.hidden-field { font-size:12px;padding:6px 12px;border-radius:8px;min-height:32px }
.reveal { align-self:center }
.related { display:grid;gap:8px;padding:12px 14px;border:1px solid var(--line);border-radius:12px;background:var(--soft) }
.related-list { display:grid;gap:6px;list-style:none;padding:0;margin:0 }
.related-list li { display:flex;align-items:baseline;flex-wrap:wrap;gap:3px 7px;font-size:13px;line-height:1.6;color:var(--muted) }
.related-list strong { font:600 15px Georgia,serif;color:var(--ink) }
.related-list .r-pos { color:var(--accent) }
.related-list .r-meaning { min-width:0;color:var(--ink) }
.study button.related-more { justify-self:start;justify-content:flex-start;gap:3px;min-height:0;padding:2px 0;border:0;border-radius:0;background:none;font-size:12px;color:var(--muted) }
.study button.related-more:hover { color:var(--accent) }
.origins { display:grid;gap:6px;margin-top:auto;padding-top:12px;border-top:1px solid var(--line);justify-items:start }
.origins div { flex-wrap:wrap;gap:5px;max-width:100% }
.origins a { padding:4px 9px;font-size:12px;border-radius:7px }
.origins .origin { font-weight:600 }
.origins a:hover { text-decoration:underline }
.ratings { display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:5px }
.ratings button { font-size:13px;min-height:41px;border-radius:9px;gap:3px }
.ratings button:not([aria-pressed=true]):hover,.hidden-field:hover,.reveal:hover,.listen:hover { box-shadow:inset 0 0 0 1px var(--accent) }
.pages,.notice,.keyboard { max-width:max-content;margin:16px auto;padding:8px 14px;justify-content:center;gap:12px;font-size:14px }
.keyboard { font-size:12px;text-align:center }
.centered { text-align:center;padding:45px 15px }
.centered button,.centered a { display:inline-block;margin-left:12px;color:var(--accent);text-decoration:underline }
@media (max-width:840px) {
  .words { grid-template-columns:minmax(0,1fr) }
  .filters form { order:-1;flex-basis:100% }
  .filters select { flex:1;max-width:100% }
  .keyboard { display:none }
}
@media (max-width:520px) {
  .study { margin:12px -5px 40px }
  .switch button,.pages button,.eye { padding:8px 10px;font-size:13px }
  .ratings button { font-size:12px }
  .ratings button svg { display:none }
  .filters { gap:7px }
  .filters select { padding:0 5px;font-size:13px }
  .filters form { min-width:0 }
  .eye svg { display:none }
  .choices { padding:9px }
  .choices button { padding:6px 9px;font-size:13px }
  dl { grid-template-columns:3.9rem minmax(0,1fr) }
  .word { gap:12px }
  .pages { padding:7px;gap:6px }
}
</style>
