<script setup lang="ts">
import { ArrowLeft, Check, FolderPlus, Layers, Pencil, Plus, Search, Trash2, X } from 'lucide-vue-next'
import { ENGLISH_DEFAULT_SCOPE, englishError, englishScopes, searchHitName, type ConfusableUnit, type ConfusableWord, type EnglishPage, type EnglishScope, type EnglishWord } from '~/utils/english'

definePageMeta({ layout: 'admin', middleware: 'admin' })
useHead({ title: '防混淆词库 · 博观' })
const api = useEnglish()
const auth = useAuthStore()
const { toast, confirmDialog } = useFeedback()
const { data: unitData, pending, error: loadError, refresh: refreshUnits } = await useAsyncData('confusable-units', () => api.units(), {
  watch: [() => auth.token]
})
const units = computed<ConfusableUnit[]>(() => unitData.value || [])
const activeId = ref<number>()
const activeUnit = computed(() => units.value.find(u => u.id === activeId.value) || units.value[0])
const activeWordIds = computed(() => new Set((activeUnit.value?.words || []).map(w => w.id)))
const saving = ref(false)

/* 新建 / 重命名单元词库 */
const unitDialog = ref<HTMLDialogElement>()
const unitMode = ref<'create' | 'rename'>('create')
const editingUnit = ref<number>()
const unitName = ref('')
const unitError = ref('')
const pendingWord = ref<number>()

function openUnitDialog(kind: 'create' | 'rename', unit?: ConfusableUnit, wordId?: number) {
  unitMode.value = kind
  editingUnit.value = unit?.id
  unitName.value = unit?.name || ''
  pendingWord.value = wordId
  unitError.value = ''
  nextTick(() => unitDialog.value?.showModal())
}
async function submitUnit() {
  if (saving.value) return
  const name = unitName.value.trim()
  if (!name) { unitError.value = '请填写单元词库名称'; return }
  saving.value = true
  unitError.value = ''
  try {
    if (unitMode.value === 'rename' && editingUnit.value) {
      await api.saveUnit(editingUnit.value, { name })
      toast('已重命名单元词库', 'success')
    } else {
      const wordId = pendingWord.value
      const id = await api.saveUnit(undefined, { name, wordIds: wordId ? [wordId] : undefined })
      activeId.value = id
      toast(wordId ? '已新建单元词库并添加单词' : '已新建单元词库', 'success')
    }
    unitDialog.value?.close()
    await refreshUnits()
  } catch (err) {
    unitError.value = englishError(err)
  } finally {
    saving.value = false
  }
}
async function deleteUnit(unit: ConfusableUnit) {
  if (saving.value) return
  const ok = await confirmDialog(
    `只删除「${unit.name}」这个单元词库及其分组，不会删除单词本身，也不影响英语树和其他单元词库。`,
    `删除单元词库「${unit.name}」？`, true)
  if (!ok) return
  saving.value = true
  try {
    await api.removeUnit(unit.id)
    if (activeId.value === unit.id) activeId.value = undefined
    await refreshUnits()
    toast('已删除单元词库，原单词保留', 'success')
  } catch (err) {
    toast(englishError(err), 'error')
  } finally {
    saving.value = false
  }
}

/* 当前单元词库的单词成员 */
async function addWord(word: EnglishWord) {
  if (saving.value) return
  const unit = activeUnit.value
  if (!unit) {
    pendingWord.value = word.id
    unitMode.value = 'create'
    editingUnit.value = undefined
    unitName.value = ''
    unitError.value = ''
    nextTick(() => unitDialog.value?.showModal())
    return
  }
  if (activeWordIds.value.has(word.id)) return
  saving.value = true
  try {
    await api.unitMembers(unit.id, [word.id], false)
    await refreshUnits()
    toast(`已把「${word.content.spelling}」添加到「${unit.name}」`, 'success')
  } catch (err) {
    toast(englishError(err), 'error')
  } finally {
    saving.value = false
  }
}
async function removeWord(word: ConfusableWord) {
  const unit = activeUnit.value
  if (!unit || saving.value) return
  saving.value = true
  try {
    await api.unitMembers(unit.id, [word.id], true)
    await refreshUnits()
    toast(`已从「${unit.name}」移出「${word.spelling}」，原单词保留`, 'success')
  } catch (err) {
    toast(englishError(err), 'error')
  } finally {
    saving.value = false
  }
}

/* 检索词库添加单词 */
const text = ref('')
const query = ref('')
const searchScope = ref<EnglishScope>(ENGLISH_DEFAULT_SCOPE)
const results = ref<EnglishPage>()
const searchPage = ref(1)
const searchBusy = ref(false)
const searchError = ref('')
const pageSize = 20
const totalPages = computed(() => Math.max(1, Math.ceil((results.value?.total || 0) / pageSize)))
let serial = 0

async function runSearch(page = 1) {
  const q = text.value.trim()
  query.value = q
  if (!q) { results.value = undefined; searchError.value = ''; return }
  const current = ++serial
  searchBusy.value = true
  searchError.value = ''
  try {
    const data = await api.words({ q, scope: searchScope.value, page, size: pageSize })
    if (current !== serial) return
    results.value = data
    searchPage.value = data.page
  } catch (err) {
    if (current === serial) searchError.value = englishError(err)
  } finally {
    if (current === serial) searchBusy.value = false
  }
}
function changeScope() {
  if (query.value && text.value.trim()) runSearch(1)
}
function clearSearch() {
  serial++
  text.value = ''
  query.value = ''
  results.value = undefined
  searchError.value = ''
  searchBusy.value = false
}
onBeforeUnmount(() => { serial++ })
</script>

<template>
  <div class="confusable-admin">
    <AdminPageHeader
      title="防混淆词库"
      description="按单元词库记录长得像、容易记混的单词：检索后添加进指定单元词库，多个单元词库彼此独立；删除单元词库不会删除原单词。">
      <NuxtLink to="/admin/english" class="action"><ArrowLeft :size="15" />返回英语树管理</NuxtLink>
    </AdminPageHeader>

    <section class="box units-box" :aria-busy="pending">
      <header class="section-head">
        <h2><Layers :size="17" />单元词库 <small>{{ units.length }} 组</small></h2>
        <button class="action primary" :disabled="saving" @click="openUnitDialog('create')"><FolderPlus :size="15" />新建单元词库</button>
      </header>
      <p v-if="loadError" class="state" role="alert">单元词库加载失败 <button @click="refreshUnits()">重试</button></p>
      <p v-else-if="pending && !unitData" class="state">正在读取单元词库…</p>
      <div v-else-if="!units.length" class="state">
        还没有单元词库：先新建一组，再从下方检索单词加入；也可以直接检索后点「新建并添加」。
      </div>
      <div v-else class="unit-grid" role="group" aria-label="全部单元词库">
        <button v-for="unit in units" :key="unit.id" type="button" class="unit-card"
          :aria-pressed="activeUnit?.id === unit.id" :disabled="saving" @click="activeId = unit.id">
          <strong>{{ unit.name }}</strong>
          <span>{{ unit.words.length }} 词</span>
        </button>
      </div>
    </section>

    <div class="work">
      <section v-if="activeUnit" class="box current">
        <header class="section-head">
          <h2>{{ activeUnit.name }} <small>{{ activeUnit.words.length }} 词</small></h2>
          <div class="tools">
            <button class="action" :disabled="saving" @click="openUnitDialog('rename', activeUnit)"><Pencil :size="14" />重命名</button>
            <button class="action danger" :disabled="saving" @click="deleteUnit(activeUnit)"><Trash2 :size="14" />删除词库</button>
          </div>
        </header>
        <p v-if="!activeUnit.words.length" class="state">这个单元词库还没有单词，在右侧检索后点「添加到单元词库」。</p>
        <ul v-else class="unit-words">
          <li v-for="word in activeUnit.words" :key="word.id">
            <div class="word-main">
              <strong>{{ word.spelling }}</strong> <span>{{ word.phonetic }}</span>
              <p>{{ word.pos }} {{ word.meaning }}</p>
            </div>
            <button class="icon danger" :disabled="saving" :aria-label="'从单元词库移出 ' + word.spelling"
              :title="'移出 ' + word.spelling" @click="removeWord(word)"><X :size="16" /></button>
          </li>
        </ul>
      </section>

      <section class="box search-box" :aria-busy="searchBusy">
        <header class="section-head">
          <h2><Search :size="17" />检索单词添加</h2>
          <span v-if="activeUnit" class="target">当前目标：{{ activeUnit.name }}</span>
          <span v-else class="target">还没有单元词库，添加时会引导新建</span>
        </header>
        <form class="search" role="search" @submit.prevent="runSearch(1)">
          <input v-model="text" type="search" maxlength="100" aria-label="检索要添加的单词"
            placeholder="输入单词、中文或例句，检索后添加到单元词库" />
          <select v-model="searchScope" aria-label="检索范围" title="检索范围" @change="changeScope">
            <option v-for="s in englishScopes" :key="s.value" :value="s.value">{{ s.name }}</option>
          </select>
          <button class="action primary" type="submit" :disabled="searchBusy || !text.trim()"><Search :size="15" />{{ searchBusy ? '检索中…' : '检索' }}</button>
          <button v-if="query" class="action" type="button" @click="clearSearch">清空</button>
        </form>
        <p v-if="searchError" class="state" role="alert">{{ searchError }} <button @click="runSearch(searchPage)">重试</button></p>
        <p v-else-if="searchBusy" class="state">正在检索…</p>
        <div v-else-if="results && !results.total" class="state">
          没有符合条件的单词
          <button v-if="searchScope !== 'all'" @click="searchScope = 'all'; runSearch(1)">改为搜索全部范围</button>
        </div>
        <template v-else-if="results">
          <p class="result-meta">共 {{ results.total }} 个单词 · 第 {{ results.page }} / {{ totalPages }} 页</p>
          <ul class="results">
            <li v-for="word in results.items" :key="word.id">
              <div class="word-main">
                <strong>{{ word.content.spelling }}</strong> <span>{{ word.content.phonetic }}</span>
                <p>{{ word.content.pos }} {{ word.content.meaning }}</p>
                <p v-if="word.hits?.length" class="hits" aria-label="检索命中位置">
                  <span v-for="hit in word.hits" :key="hit.field" class="hit">
                    <b>{{ searchHitName(hit.field) }}</b><template v-if="hit.text"> {{ hit.text }}</template>
                  </span>
                </p>
              </div>
              <button class="action" :class="{ primary: !activeWordIds.has(word.id) }"
                :disabled="saving || activeWordIds.has(word.id)" @click="addWord(word)">
                <Check v-if="activeWordIds.has(word.id)" :size="15" /><Plus v-else :size="15" />
                {{ activeWordIds.has(word.id) ? '已在当前词库' : activeUnit ? '添加到单元词库' : '新建并添加' }}
              </button>
            </li>
          </ul>
          <div v-if="totalPages > 1" class="pager">
            <button class="action" :disabled="results.page <= 1 || searchBusy" @click="runSearch(results.page - 1)">上一页</button>
            <span>{{ results.page }} / {{ totalPages }}</span>
            <button class="action" :disabled="results.page >= totalPages || searchBusy" @click="runSearch(results.page + 1)">下一页</button>
          </div>
        </template>
        <p v-else class="state">输入关键词检索词库，每条结果都能直接加进当前单元词库；命中例句时会显示上下文片段，方便判断为什么被搜到。</p>
      </section>
    </div>

    <dialog ref="unitDialog" class="unit-dialog" aria-labelledby="unit-dialog-title"
      @cancel="saving && $event.preventDefault()" @close="pendingWord = undefined">
      <form @submit.prevent="submitUnit">
        <h2 id="unit-dialog-title">{{ unitMode === 'rename' ? '重命名单元词库' : '新建单元词库' }}</h2>
        <p class="help">{{ pendingWord ? '创建后会自动把刚才选的单词加进去，也可以之后再继续检索添加。' : '给这一组容易记混的单词起个名字，例如「adapt / adopt / adept」或「-spect 形近词」。' }}</p>
        <label class="entry">单元词库名称
          <input v-model="unitName" required maxlength="48" placeholder="例如：-spect 形近词 / 容易混淆的一组词" />
        </label>
        <p v-if="unitError" class="danger" role="alert">{{ unitError }}</p>
        <footer>
          <button type="button" class="action" :disabled="saving" @click="unitDialog?.close()">取消</button>
          <button class="action primary" :disabled="saving || !unitName.trim()">{{ saving ? '保存中…' : '保存' }}</button>
        </footer>
      </form>
    </dialog>
  </div>
</template>

<style scoped>
.confusable-admin { --paper:#fff;--edge:#dce2e7;--muted:#63727e;--tone:hsl(var(--ph) 55% 37%);--ink:#233039;color:var(--ink);font-size:14px;overflow-wrap:anywhere }
.dark .confusable-admin { --paper:#1f2937;--edge:#3c4b5e;--muted:#b1bfd0;--tone:hsl(var(--ph) 70% 72%);--ink:#edf3fa;color-scheme:dark }
.box,dialog { background:var(--paper);border-radius:12px;border:1px solid var(--edge);padding:18px;margin-top:20px }
.section-head,.search,.tools,.pager,label,.action,button,footer { display:flex;align-items:center;gap:8px;flex-wrap:wrap }
.section-head { justify-content:space-between }
.section-head h2 { display:flex;align-items:center;gap:7px;font-weight:650;font-size:15px }
.section-head h2 small,.target,.result-meta,.help,.word-main span,.state { color:var(--muted);font-size:13px }
.target { margin-left:auto;max-width:100% }
button,.action { justify-content:center;min-height:38px;border-radius:8px;gap:6px }
.action { padding:7px 12px;border:1px solid var(--edge);background:var(--paper);cursor:pointer }
.action.primary { background:hsl(var(--ph) 54% 38%);color:white;border-color:transparent }
.action.danger,.danger { color:#c24141 }
.dark .action.danger,.dark .danger { color:#fda4af }
.action.danger { border-color:color-mix(in srgb,#c24141 35%,var(--edge)) }
button:disabled { opacity:.5;cursor:not-allowed }
.action:hover:enabled { border-color:var(--tone);filter:brightness(.96) }
.icon { width:34px;min-height:34px;padding:0;border:1px solid var(--edge);background:var(--paper) }
.unit-grid { display:grid;grid-template-columns:repeat(auto-fill,minmax(170px,1fr));gap:10px;margin-top:14px }
.unit-card { flex-direction:column;align-items:flex-start;gap:4px;padding:11px 13px;border:1px solid var(--edge);border-radius:10px;background:var(--paper);color:var(--ink);cursor:pointer;text-align:left }
.unit-card strong { font-weight:650;max-width:100% }
.unit-card span { color:var(--muted);font-size:12px }
.unit-card[aria-pressed=true] { border-color:var(--tone);background:color-mix(in srgb,var(--tone) 9%,var(--paper));color:var(--tone) }
.work { display:grid;grid-template-columns:minmax(0,.9fr) minmax(0,1.1fr);gap:20px;align-items:start;margin-top:20px }
.work .box { margin-top:0 }
.state { padding:22px 6px;text-align:center;line-height:1.7;margin:0 }
.state button { color:var(--tone);text-decoration:underline }
.unit-words,.results { display:grid;gap:0;margin-top:12px;padding:0;list-style:none }
.unit-words li,.results li { display:flex;align-items:flex-start;gap:12px;padding:12px 0;border-top:1px solid var(--edge) }
.unit-words li { align-items:center }
.word-main { flex:1;min-width:0 }
.word-main strong { font:600 17px Georgia,serif }
.word-main p { margin-top:2px;line-height:1.55 }
.unit-words .word-main p { color:var(--muted);font-size:13px }
.results .action { flex-shrink:0;white-space:nowrap;font-size:13px }
.hits { display:flex;flex-wrap:wrap;gap:4px 8px }
.hit { max-width:100%;font-size:12px;line-height:1.5;color:var(--muted) }
.hit b { color:var(--tone);font-weight:600;white-space:nowrap }
.result-meta { margin-top:10px }
.search { margin-top:12px }
.search input { flex:1;min-width:min(220px,100%);min-height:40px;padding:8px 10px;border:1px solid var(--edge);border-radius:8px;background:var(--paper);color:var(--ink);font:inherit }
.search select { min-height:40px;max-width:min(190px,100%);padding:8px 10px;border:1px solid var(--edge);border-radius:8px;background:var(--paper);color:var(--ink);font:inherit }
.pager { justify-content:flex-end;margin-top:10px }
dialog { margin:auto;width:min(520px,calc(100% - 24px));padding:0;color:var(--ink);box-shadow:0 24px 100px #1118273d }
dialog::backdrop { background:#10191996;backdrop-filter:blur(3px) }
dialog form { padding:clamp(16px,3vw,26px);display:grid;gap:13px }
dialog h2 { font:700 20px "Songti SC","SimSun",serif }
.entry { display:grid;align-items:start;gap:5px;font-size:13px }
.entry input { width:100%;min-height:40px;padding:8px 10px;border:1px solid var(--edge);border-radius:8px;background:var(--paper);color:var(--ink);font:inherit }
dialog footer { justify-content:flex-end;border-top:1px solid var(--edge);padding-top:12px }
@media (max-width:1000px) {
  .work { grid-template-columns:minmax(0,1fr);gap:16px;margin-top:16px }
}
@media (max-width:700px) {
  .box { padding:13px;border-radius:10px }
  .section-head { gap:8px }
  .target { margin-left:0;flex-basis:100% }
  .results li { flex-wrap:wrap }
  .results .action { width:100% }
  .unit-grid { grid-template-columns:repeat(auto-fill,minmax(140px,1fr));gap:8px }
  .search select { flex:1;max-width:100% }
}
</style>
