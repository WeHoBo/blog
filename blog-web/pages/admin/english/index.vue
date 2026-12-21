<script setup lang="ts">
import { ArrowUpRight, FileUp, Pencil, Plus, Search, Shuffle, Trash2, X } from 'lucide-vue-next'
import { ENGLISH_DEFAULT_SCOPE, englishError, englishFields, englishLevels, englishScopes, searchHitName, wordOrigins, wordUrl, type EnglishScope, type EnglishTree, type EnglishWord, type EnglishBranch, type ImportResult, type EnglishPage, type Definition, type RelatedWord } from '~/utils/english'

definePageMeta({ layout: 'admin', middleware: 'admin' })
useHead({ title: '英语树管理 · 博观' })
const api = useEnglish()
const auth = useAuthStore()
const { toast, confirmDialog } = useFeedback()
const tree = ref<EnglishTree>()
const filter = ref<number>()
const query = ref('')
const text = ref('')
const searchScope = ref<EnglishScope>(ENGLISH_DEFAULT_SCOPE)
const trunk = ref(1)
const branch = ref<number>()
const destination = ref<number>()
const active = computed(() => tree.value?.trunks.find(t => t.id === trunk.value))
const group = computed(() => active.value?.branches.find(b => b.id === branch.value))
const results = ref<EnglishPage>()
const selection = ref<number[]>([])
const busy = ref(false)
const error = ref('')
const saving = ref(false)
const modal = ref<HTMLDialogElement>()
const mode = ref<'word'|'branch'|'import'>('word')
const editing = ref<number>()
const name = ref('')
const family = ref('')
const draft = ref<Definition>(emptyWord())
const sources = ref<number[]>([])
const branches = ref<number[]>([])
const upload = ref<File>()
const preview = ref<ImportResult>()
const dialogError = ref('')
// 家族词汇：挂在当前单词下面的关联单词，编辑时搜索词库一键添加（只保留拼写/词性/汉语意思）
const related = ref<RelatedWord[]>([])
const relatedQuery = ref('')
const relatedHits = ref<EnglishWord[]>([])
const relatedBusy = ref(false)
const relatedError = ref('')
let relatedSerial = 0
let relatedTimer: ReturnType<typeof setTimeout> | undefined
const selectAll = computed(() => !!results.value?.items.length && results.value.items.every(w => selection.value.includes(w.id)))
let serial = 0

function emptyWord(): Definition {
  return { spelling: '', phonetic: '', pos: '', meaning: '', example: '', translation: '' }
}
async function reload(page = 1, withTree = true) {
  const current = ++serial
  error.value = ''
  busy.value = true
  selection.value = []
  results.value = undefined
  try {
    if (withTree) {
      const data = await api.tree()
      if (serial !== current) return
      tree.value = data
      if (!group.value) branch.value = undefined
      if (!active.value?.branches.some(b => b.id === destination.value)) destination.value = undefined
    }
    const data = await api.words({ trunkId: trunk.value, branchId: branch.value, page, size: 20,
      q: query.value, scope: searchScope.value, level: auth.isSuper ? filter.value : undefined })
    if (serial === current) results.value = data
  } catch (err) {
    if (serial === current) error.value = englishError(err)
  } finally {
    if (serial === current) busy.value = false
  }
}
onMounted(() => reload())
function choose(t: number, b?: number) {
  trunk.value = t
  branch.value = b
  destination.value = undefined
  query.value = text.value = ''
  filter.value = undefined
  reload(1,false)
}
function search() {
  query.value = text.value.trim()
  reload(1,false)
}
function openDialog(kind: typeof mode.value, word?: EnglishWord, b?: EnglishBranch) {
  mode.value = kind
  name.value = b?.name || ''
  family.value = word?.family || ''
  editing.value = word?.id ?? b?.id
  draft.value = word ? { ...word.content } : emptyWord()
  sources.value = word ? [...word.trunkIds] : [trunk.value]
  branches.value = word ? [...word.branchIds] : branch.value ? [branch.value] : []
  related.value = word?.related ? [...word.related] : []
  relatedQuery.value = ''
  relatedHits.value = []
  relatedBusy.value = false
  relatedError.value = ''
  relatedSerial++
  if (relatedTimer) { clearTimeout(relatedTimer); relatedTimer = undefined }
  upload.value = undefined
  preview.value = undefined
  dialogError.value = ''
  nextTick(() => modal.value?.showModal())
}
watch(relatedQuery, value => {
  if (relatedTimer) clearTimeout(relatedTimer)
  const q = value.trim()
  const serial = ++relatedSerial
  relatedError.value = ''
  if (!q || mode.value !== 'word' || !editing.value) { relatedHits.value = []; relatedBusy.value = false; return }
  relatedTimer = setTimeout(async () => {
    relatedBusy.value = true
    try {
      const data = await api.words({ q, scope: 'word', page: 1, size: 8 })
      if (serial === relatedSerial && modal.value?.open) relatedHits.value = data.items
    } catch (err) {
      if (serial === relatedSerial) relatedError.value = englishError(err)
    } finally {
      if (serial === relatedSerial) relatedBusy.value = false
    }
  }, 250)
})
async function saveRelated(next: RelatedWord[], message: string) {
  if (!editing.value || saving.value) return
  saving.value = true
  relatedError.value = ''
  dialogError.value = ''
  try {
    await api.related(editing.value, next.map(r => r.id))
    related.value = next
    toast(message, 'success')
  } catch (err) {
    relatedError.value = englishError(err)
  } finally { saving.value = false }
}
function relatedPick(word: EnglishWord) {
  if (!editing.value || saving.value || word.id === editing.value || related.value.some(r => r.id === word.id)) return
  saveRelated([...related.value, { id: word.id, spelling: word.content.spelling, pos: word.content.pos, meaning: word.content.meaning }],
    '已添加家族词汇「' + word.content.spelling + '」')
}
function relatedRemove(member: RelatedWord) {
  saveRelated(related.value.filter(r => r.id !== member.id), '已移出家族词汇「' + member.spelling + '」')
}
onBeforeUnmount(() => { if (relatedTimer) clearTimeout(relatedTimer) })
function selectFile(event: Event) {
  upload.value = (event.target as HTMLInputElement).files?.[0]
  preview.value = undefined
  dialogError.value = ''
}
async function mutate(task: () => Promise<unknown>, message: string, page = results.value?.page || 1) {
  if (saving.value) return
  saving.value = true
  dialogError.value = ''
  try {
    await task()
    modal.value?.close()
    toast(message,'success')
    await reload(page)
  } catch (err) {
    if (modal.value?.open) dialogError.value = englishError(err)
    else toast(englishError(err),'error')
  } finally { saving.value = false }
}
async function submit() {
  if (saving.value) return
  if (mode.value === 'branch') {
    return mutate(() => api.save('branches',editing.value,{ trunkId: trunk.value, name: name.value.trim() }),
      editing.value ? '已更新枝干' : '已创建枝干')
  }
  if (mode.value === 'import') {
    if (!upload.value) return
    saving.value = true
    dialogError.value = ''
    try {
      const report = await api.upload(upload.value, trunk.value, branch.value, !preview.value)
      if (!preview.value) preview.value = report
      else {
        modal.value?.close()
        toast('已处理 ' + report.count + ' 行，新增 ' + report.added + ' 个单词','success')
        text.value = query.value = ''
        filter.value = undefined
        await reload()
      }
    } catch (err) { dialogError.value = englishError(err) }
    finally { saving.value = false }
    return
  }
  if (!sources.value.length) { dialogError.value = '请至少选择一个来源主干'; return }
  const branchIds = tree.value!.trunks.filter(t => sources.value.includes(t.id))
    .flatMap(t => t.branches).filter(b => branches.value.includes(b.id)).map(b => b.id)
  await mutate(() => api.save('words',editing.value,{ content: draft.value, trunkIds:sources.value, branchIds, family: family.value }),
    editing.value ? '单词已更新，所有分组同步生效' : '单词已添加')
}
async function clearAll() {
  if (!tree.value?.total || saving.value) return
  const ok = await confirmDialog(
    `将删除全部 ${tree.value.total} 个单词，以及所有用户的学习进度、主干/枝干归属和检索索引。主干和枝干会保留，此操作不可撤销。`,
    '清空所有词汇？', true)
  if (!ok) return
  await mutate(() => api.clear(), '已清空所有词汇，可重新导入')
}
async function remove(kind: 'branches'|'words',id: number,label: string) {
  const message = kind === 'branches' ? '只解除这个枝干的分组关系，单词和个人进度都会保留。'
    : '将从所有主干和枝干中删除这个单词，同时删除所有用户对此词的学习进度。'
  if (await confirmDialog(message,'删除「' + label + '」？', true)) {
    await mutate(() => api.remove(kind,id),'已删除')
  }
}
function batch(remove = false) {
  const target = remove ? branch.value : destination.value
  if (target && selection.value.length) {
    mutate(() => api.members(target,selection.value, remove), remove ? '已从当前枝干移出，原词保留' : '已添加到枝干，原词保留')
  }
}
</script>

<template>
  <div class="english-admin">
    <AdminPageHeader>
      <NuxtLink to="/admin/english/confusable" class="action"><Shuffle :size="16" />防混淆词库</NuxtLink>
      <NuxtLink to="/english" class="action">查看英语树 <ArrowUpRight :size="15" /></NuxtLink>
      <button class="action" :disabled="!tree || saving" @click="openDialog('import')"><FileUp :size="16" />导入词库</button>
      <button v-if="auth.isSuper" class="action danger" :disabled="!tree?.total || saving" @click="clearAll">
        <Trash2 :size="16" />清空所有词汇
      </button>
      <button class="action primary" :disabled="!tree || saving" @click="openDialog('word')"><Plus :size="16" />新建单词</button>
    </AdminPageHeader>

    <section v-if="tree" class="box">
      <div class="tabs" role="group" aria-label="选择主干">
        <button v-for="t in tree.trunks" :key="t.id" :aria-pressed="trunk === t.id" :disabled="saving" @click="choose(t.id)">
          {{ t.name }} <b>{{ t.total }}</b>
        </button>
        <NuxtLink :to="wordUrl()" class="total">共 {{ tree.total }} 词，已去重 <ArrowUpRight :size="15" /></NuxtLink>
      </div>
      <div class="groups">
        <button class="chip" :aria-pressed="!branch" :disabled="saving" @click="choose(trunk)">主干全部</button>
        <span v-for="b in active?.branches" :key="b.id" class="chip-group">
          <button class="chip" :aria-pressed="branch === b.id" :disabled="saving" @click="choose(trunk, b.id)">
            {{ b.name }} · {{ b.total }}
          </button>
          <button class="chip-del" :aria-label="'删除枝干 ' + b.name" :title="'删除枝干 ' + b.name"
            :disabled="saving" @click="remove('branches', b.id, b.name)"><Trash2 :size="13" /></button>
        </span>
        <button class="action dashed" :disabled="saving" @click="openDialog('branch')"><Plus :size="15" />新增枝干</button>
      </div>
      <div v-if="group" class="branch-tools">
        <NuxtLink :to="wordUrl(trunk,group.id)">{{ group.name }} <ArrowUpRight :size="14" /></NuxtLink>
        <button :disabled="saving" @click="openDialog('branch',undefined,group)"><Pencil :size="14" />重命名</button>
        <button class="danger" :disabled="saving" @click="remove('branches',group.id,group.name)"><Trash2 :size="14" />删除枝干</button>
      </div>
    </section>

    <section class="box" :aria-busy="busy">
      <form role="search" class="search" @submit.prevent="search">
        <input v-model="text" type="search" placeholder="在当前范围搜索单词、中文或例句" aria-label="关键词" maxlength="100" />
        <select v-model="searchScope" aria-label="检索范围" title="检索范围" @change="search">
          <option v-for="s in englishScopes" :key="s.value" :value="s.value">{{ s.name }}</option>
        </select>
        <select v-if="auth.isSuper" v-model="filter" aria-label="按我的熟练度筛选" @change="search">
          <option :value="undefined">全部熟练度</option>
          <option v-for="(level,i) in englishLevels" :key="level" :value="i">{{ level }}</option>
        </select>
        <button class="action" :disabled="saving"><Search :size="15" />搜索</button>
      </form>
      <div v-if="error" class="state" role="alert">{{ error }} <button @click="reload()">重试</button></div>
      <div v-else-if="busy || !results" class="state">正在读取词库…</div>
      <div v-else-if="!results.total" class="state">
        <template v-if="query || filter !== undefined">未找到单词 <button @click="text = ''; filter = undefined; search()">清除筛选</button></template>
        <template v-else-if="group">枝干中还没有单词 <button @click="choose(trunk)">从主干选择单词</button></template>
        <template v-else>当前主干还没有单词 <button @click="openDialog('import')">导入第一批单词</button></template>
      </div>
      <template v-else-if="tree">
        <div class="bulk">
          <label><input type="checkbox" :checked="selectAll" :indeterminate="selection.length > 0 && !selectAll"
            @change="selection = selectAll ? [] : results.items.map(w => w.id)" />本页全选 · {{ selection.length }}</label>
          <select v-if="active?.branches.length" v-model="destination" aria-label="目标枝干">
            <option :value="undefined">选择目标枝干</option>
            <option v-for="b in active.branches" :key="b.id" :value="b.id" :disabled="branch === b.id">{{ b.name }}</option>
          </select>
          <button v-if="active?.branches.length" class="action" :disabled="saving || !destination || !selection.length" @click="batch()">复制到枝干</button>
          <button v-if="group" class="action" :disabled="saving || !selection.length" @click="batch(true)">移出当前枝干</button>
        </div>
        <article v-for="w in results.items" :key="w.id">
          <input v-model="selection" type="checkbox" :value="w.id" :aria-label="'选中 ' + w.content.spelling" />
          <div class="term">
            <strong>{{ w.content.spelling }}</strong> <span>{{ w.content.phonetic }}</span>
            <p>{{ w.content.pos }} {{ w.content.meaning }}</p>
            <p v-if="w.hits?.length" class="hits" aria-label="检索命中位置">
              <span v-for="hit in w.hits" :key="hit.field" class="hit">
                <b>{{ searchHitName(hit.field) }}</b><template v-if="hit.text"> {{ hit.text }}</template>
              </span>
            </p>
          </div>
          <div class="tags">
            <p v-for="origin in wordOrigins(tree, w)" :key="origin.id">
              <b>{{ origin.name }}</b><span v-if="origin.branches.length"> → {{ origin.branches.map(b=>b.name).join('、') }}</span>
            </p>
            <p v-if="w.family" class="family-tag"><b>家族</b><span> → {{ w.family }}</span></p>
          </div>
          <div class="row-tools">
            <button :disabled="saving" :aria-label="'编辑 ' + w.content.spelling" @click="openDialog('word',w)"><Pencil :size="16" /></button>
            <button :disabled="saving" class="danger" :aria-label="'删除 ' + w.content.spelling" @click="remove('words',w.id,w.content.spelling)"><Trash2 :size="16" /></button>
          </div>
        </article>
        <div class="pager">
          <span>共 {{ results.total }} 个单词</span>
          <button class="action" :disabled="results.page <= 1 || saving" @click="reload(results.page-1,false)">上一页</button>
          {{ results.page }} / {{ Math.ceil(results.total/results.size) }}
          <button class="action" :disabled="results.page * results.size >= results.total || saving" @click="reload(results.page+1,false)">下一页</button>
        </div>
      </template>
    </section>

    <dialog ref="modal" aria-labelledby="edit-heading" @cancel="saving && $event.preventDefault()">
      <form @submit.prevent="submit">
        <h2 id="edit-heading">{{ mode === 'import' ? '导入词库' : (editing ? '编辑' : '新建') + (mode === 'word' ? '单词' : '枝干') }}</h2>
        <p v-if="mode !== 'word'" class="scope">{{ active?.name }}<span v-if="mode==='import' && group"> / {{ group.name }}</span></p>
        <fieldset :disabled="saving">
          <label v-if="mode === 'branch'" class="entry">枝干名称
            <input v-model="name" required maxlength="32" placeholder="例如，阅读高频词" />
          </label>
          <template v-else-if="mode === 'word'">
            <div class="fields">
              <label v-for="f in englishFields" :key="f.key" class="entry">
                {{ f.name }}{{ f.key === 'translation' ? '（可选）' : '' }}
                <textarea v-if="f.limit === 1000" v-model="draft[f.key]" rows="2" :maxlength="f.limit" :required="f.key !== 'translation'" />
                <input v-else v-model="draft[f.key]" required :maxlength="f.limit" />
              </label>
            </div>
            <section class="related-box" aria-label="家族词汇">
              <h3>家族词汇</h3>
              <template v-if="editing">
                <p class="help">搜索词库中的单词，一键添加到当前单词下面；只保存单词和汉语意思，在单词页跟随这个词展示。</p>
                <ul v-if="related.length" class="related-items">
                  <li v-for="member in related" :key="member.id">
                    <strong lang="en">{{ member.spelling }}</strong>
                    <span v-if="member.pos" class="r-pos">{{ member.pos }}</span>
                    <span class="r-meaning">{{ member.meaning }}</span>
                    <button type="button" class="r-del" :disabled="saving" :aria-label="'移出家族词汇 ' + member.spelling" @click="relatedRemove(member)"><X :size="14" /></button>
                  </li>
                </ul>
                <p v-else class="help">还没有家族词汇。</p>
                <div role="search" class="related-search">
                  <Search :size="15" />
                  <input v-model="relatedQuery" type="search" maxlength="100" placeholder="搜索单词并添加，例如 succeed" aria-label="搜索要添加的家族词汇" />
                </div>
                <p v-if="relatedBusy" class="help">正在搜索…</p>
                <p v-else-if="relatedError" class="danger" role="alert">{{ relatedError }}</p>
                <ul v-else-if="relatedHits.length" class="related-hits">
                  <li v-for="hit in relatedHits" :key="hit.id">
                    <span class="r-word"><strong lang="en">{{ hit.content.spelling }}</strong> <span v-if="hit.content.pos" class="r-pos">{{ hit.content.pos }}</span> {{ hit.content.meaning }}</span>
                    <button type="button" class="r-add" :disabled="saving || hit.id === editing || related.some(r => r.id === hit.id)" @click="relatedPick(hit)">
                      {{ hit.id === editing ? '当前词' : related.some(r => r.id === hit.id) ? '已添加' : '添加' }}
                    </button>
                  </li>
                </ul>
                <p v-else-if="relatedQuery.trim()" class="help">没有匹配的单词。</p>
              </template>
              <p v-else class="help">保存单词后，再点「编辑」即可搜索词库，把相关单词添加为它的家族词汇。</p>
            </section>
            <h3>来源主干和枝干</h3>
            <div v-for="t in tree?.trunks" :key="t.id" class="origins">
              <label><input v-model="sources" type="checkbox" :value="t.id" />{{ t.name }}</label>
              <template v-if="sources.includes(t.id)">
                <label v-for="b in t.branches" :key="b.id"><input v-model="branches" type="checkbox" :value="b.id" />{{ b.name }}</label>
              </template>
            </div>
            <p v-if="editing" class="help">释义和例句在所有分组中同步更新。取消主干也会移除这个主干下的枝干归属。</p>
          </template>
          <template v-else>
            <p class="help">支持 UTF-8 CSV 和 Excel（.xlsx）首个工作表。每次最多 10,000 行、5 MB。</p>
            <p class="help">按顺序填写单词、音标、词性、译文、例句和可选的例句翻译；第 7 列可选填「家族」（如 succeed 或 succeed 家族，自动归一为「succeed 家族」），只用于后台分类，不影响单词页展示。</p>
            <a href="/english-sample.csv" download="英语树导入示例.csv">下载示例模板（20 词）</a>
            <input type="file" aria-label="词库文件" accept=".csv,.xlsx" required @change="selectFile" />
            <div v-if="preview" class="preview">
              <b>共 {{ preview.count }} 行 · 新词 {{ preview.added }} · 已有或重复 {{ preview.duplicates }}</b>
              <p>已有词只补充分组与家族，保留原释义和个人进度。文件内同词保留第一条。</p>
              <h3>文件预览（前 {{ preview.preview.length }} 个不同单词）</h3>
              <p v-for="row in preview.preview" :key="row.spelling"><strong>{{ row.spelling }}</strong> {{ row.pos }} {{ row.meaning }}</p>
            </div>
          </template>
        </fieldset>
        <p v-if="dialogError" role="alert" class="danger">{{ dialogError }}</p>
        <footer>
          <button type="button" class="action" :disabled="saving" @click="modal?.close()">取消</button>
          <button class="action primary" :disabled="saving || (mode === 'import' && !upload)">
            {{ saving ? '处理中…' : mode === 'import' ? preview ? '确认导入' : '预览导入' : '保存' }}
          </button>
        </footer>
      </form>
    </dialog>
  </div>
</template>

<style scoped>
.english-admin { --paper:white;--edge:#dce2e7;--muted:#63727e;--tone:hsl(var(--ph) 55% 37%);--ink:#233039;color:var(--ink);font-size:14px;overflow-wrap:anywhere }
.dark .english-admin { --paper:#1f2937;--edge:#3c4b5e;--muted:#b1bfd0;--tone:hsl(var(--ph) 70% 72%);--ink:#edf3fa;color-scheme:dark }
.box,dialog { background:var(--paper);border-radius:12px;border:1px solid var(--edge);padding:18px;margin-top:20px }
.tabs,.groups,.branch-tools,.branch-tools a,.search,.bulk,.row-tools,.pager,.total,.origins,label,.action,button,footer { display:flex;align-items:center;gap:8px;flex-wrap:wrap }
button,.action,.tabs button,.total { justify-content:center;min-height:38px;border-radius:8px;gap:6px }
.action,.tabs button,.chip { padding:7px 12px;border:1px solid var(--edge);background:var(--paper) }
.action.primary { background:hsl(var(--ph) 54% 38%);color:white;border-color:transparent }
button:disabled { opacity:.5;cursor:not-allowed }
button:hover:enabled,.action:hover:not(:disabled) { border-color:var(--tone);filter:brightness(.96) }
button[aria-pressed=true] { color:var(--tone);border-color:currentColor;background:color-mix(in srgb,var(--tone) 8%,transparent) }
.tabs button { font-weight:600 }
.tabs b,.help,.total,.tags,.term span,.scope { color:var(--muted);font-size:13px }
.total { margin-left:auto }
.groups,.bulk,.branch-tools,.pager { margin-top:14px }
.groups,.pager { padding-top:14px;border-top:1px solid var(--edge) }
.chip,.dashed { min-height:34px;font-size:13px;padding:6px 10px }
.chip-group { display:inline-flex;align-items:stretch }
.chip-group .chip { border-radius:8px 0 0 8px;border-right:0 }
.chip-del { display:inline-flex;align-items:center;justify-content:center;min-height:34px;padding:0 7px;border:1px solid var(--edge);border-left:0;border-radius:0 8px 8px 0;background:var(--paper);color:var(--muted) }
.chip-del:hover { color:#c24141;border-color:#c24141 }
.dark .chip-del:hover { color:#fda4af;border-color:#fda4af }
.dashed { border-style:dashed;color:var(--tone) }
.branch-tools { font-size:13px;gap:18px }
.branch-tools a,.state button,dialog a { color:var(--tone) }
.branch-tools a { margin-right:auto }
.danger { color:#c24141 }
.dark .danger { color:#fda4af }
.action.danger { border-color:color-mix(in srgb,#c24141 35%,var(--edge)) }
input,select,textarea { min-width:0;max-width:100%;background:var(--paper);color:var(--ink);border:1px solid var(--edge);padding:8px 10px;border-radius:8px;font:inherit }
input[type=checkbox] { height:16px;width:16px;accent-color:var(--tone);cursor:pointer;flex:none }
.search input { flex:1;min-width:min(240px,100%) }
.bulk label { margin-right:auto }
.bulk select { max-width:min(100%,220px) }
.state { padding:40px 10px;text-align:center;color:var(--muted) }
.state button { display:inline-flex;margin-left:8px }
article { display:grid;grid-template-columns:18px minmax(0,1fr) minmax(0,1fr) 78px;align-items:center;gap:14px;padding:15px 0;border-top:1px solid var(--edge) }
.bulk { margin-bottom:12px }
.term strong { font:600 19px Georgia,serif }
.term p,.tags p { margin-top:3px }
.hits { display:flex;flex-wrap:wrap;gap:4px 8px }
.hit { max-width:100%;font-size:12px;line-height:1.5;color:var(--muted) }
.hit b { color:var(--tone);font-weight:600;white-space:nowrap }
.row-tools button { width:35px }
.pager,footer { justify-content:flex-end }
.pager span { margin-right:auto }

dialog { margin:auto;width:min(620px,calc(100% - 24px));max-height:min(88dvh,850px);padding:0;color:var(--ink);box-shadow:0 24px 100px #1118273d }
dialog::backdrop { background:#10191996;backdrop-filter:blur(3px) }
dialog form { padding:clamp(16px,3vw,27px);display:grid;gap:15px }
dialog h2 { font:700 21px "Songti SC","SimSun",serif }
dialog h3 { margin-top:8px;font-weight:650 }
dialog fieldset { display:grid;gap:10px;min-width:0;border:0;padding:0 }
.fields { display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px }
.entry { display:grid;align-items:start;gap:5px;font-size:13px }
.entry input,.entry textarea { width:100% }
.origins { padding:7px 9px;border:1px solid var(--edge);border-radius:9px }
.origins label { min-height:32px }
.help,.preview p { color:var(--muted);line-height:1.65 }
.preview { border:1px solid var(--edge);border-radius:10px;padding:12px;max-height:185px;overflow-y:auto;line-height:1.8 }
.related-box { display:grid;gap:8px;padding:12px;border:1px solid var(--edge);border-radius:10px }
.related-box h3 { margin:0;font-weight:650 }
.related-items,.related-hits { display:grid;gap:6px;list-style:none;padding:0;margin:0;max-height:190px;overflow-y:auto }
.related-items li,.related-hits li { display:flex;align-items:baseline;flex-wrap:wrap;gap:3px 7px;font-size:13px;line-height:1.6 }
.related-items strong,.related-hits strong { font:600 15px Georgia,serif }
.related-items .r-meaning,.related-hits .r-word { color:var(--muted);min-width:0 }
.related-items .r-del { margin-left:auto;width:28px;min-height:28px;padding:0;color:var(--muted) }
.related-items .r-del:hover { color:#c24141;border-color:#c24141 }
.r-pos { color:var(--tone) }
.r-word { flex:1;min-width:0;overflow-wrap:anywhere }
.related-search { display:flex;align-items:center;gap:7px }
.related-search input { flex:1;min-width:0 }
.related-hits .r-add { min-height:30px;padding:4px 10px;font-size:12px }
.related-hits li { padding-top:6px;border-top:1px solid var(--edge) }
.related-hits li:first-child { border-top:0;padding-top:0 }
dialog footer { border-top:1px solid var(--edge);padding-top:12px }
@media (max-width:700px) {
  .box { padding:13px;border-radius:10px }
  .tabs,.groups { gap:6px }
  .tabs button { font-size:13px;padding-inline:9px }
  .total { margin-left:0 }
  .bulk { gap:8px }
  article { grid-template-columns:19px minmax(0,1fr) auto;gap:9px }
  .tags { grid-column:2 / 4;order:3 }
  .row-tools { grid-column:3;grid-row:1 }
  .row-tools button { width:30px }
  .search input { min-width:0 }
}
@media(max-width:460px) {
  .english-admin .action { min-height:35px;padding:6px 9px;font-size:13px }
  .english-admin { font-size:13px }
  .fields { grid-template-columns:minmax(0,1fr) }
  .bulk label { flex-basis:100% }
  dialog form { gap:11px }
}
</style>
