<script setup lang="ts">
import { ArrowUpRight, BookOpen, ChevronRight, GitBranch, Leaf, ListTree, Search, Settings2, TreeDeciduous } from 'lucide-vue-next'
import EnglishLeafCluster from '~/components/english/LeafCluster.vue'
import EnglishLeafNode from '~/components/english/LeafNode.vue'
import EnglishLeafTooltip from '~/components/english/LeafTooltip.vue'
import { englishError, trunkCodes, wordUrl } from '~/utils/english'
import { layoutLeaves, type LeafClusterLayout, type LeafNodeLayout } from '~/utils/englishLeaves'

useHead({ title: '英语树 · 博观', meta: [{ name: 'description', content: '在考研、四级和六级词库间探索英语，按词族和主题学习，记录自己的掌握进度。' }] })
useResponseHeader('Cache-Control').value = 'private, no-store'
const api = useEnglish()
const auth = useAuthStore()
const router = useRouter()
const { data: tree, status, error, refresh } = await useAsyncData('english-tree', api.tree, { watch: [() => auth.token] })
const progress = computed(() => tree.value?.total ? Math.round(tree.value.mastered * 100 / tree.value.total) : 0)
const keyword = ref('')
const directory = ref<HTMLElement>()
const showBranches = ref(false)
const branchCount = computed(() => tree.value?.trunks.reduce((n, t) => n + t.branches.length, 0) ?? 0)
const tracks = [
  'M 683 500 Q 602 433 515 413 L 396 366',
  'M 715 465 Q 669 380 730 268 L 697 195',
  'M 775 489 Q 878 452 934 390 L 1056 347'
]

// 叶片位置由布局函数按主干树冠区域确定性计算：每棵主干一份，避免在模板里重复算
const layouts = computed(() => {
  const map = new Map<number, ReturnType<typeof layoutLeaves>>()
  for (const trunk of tree.value?.trunks ?? []) map.set(trunk.id, layoutLeaves(trunk.branches, trunk.id, trunk.name))
  return map
})
const layoutOf = (trunkId: number) => layouts.value.get(trunkId)
const hrefFor = (trunkId: number, branchId: number) => router.resolve(wordUrl(trunkId, branchId)).href

interface TipState {
  title: string
  subtitle: string
  preview?: string
  hint?: string
  href?: string
  branchId?: number
  clusterKey?: string
  x: number
  y: number
  pinned: boolean
}
const tip = ref<TipState | null>(null)
const clusterDialog = ref<HTMLDialogElement>()
const openCluster = ref<LeafClusterLayout | null>(null)

function centerOf(el: HTMLElement) {
  const rect = el.getBoundingClientRect()
  return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 }
}
function revealLeaf(leaf: LeafNodeLayout, el: HTMLElement, pinned: boolean) {
  if (tip.value?.pinned && !pinned) return
  if (tip.value?.pinned && pinned && tip.value.branchId === leaf.branch.id) return
  const { x, y } = centerOf(el)
  tip.value = {
    title: leaf.branch.name,
    subtitle: leaf.trunkName + ' · ' + leaf.branch.total + ' 个单词',
    hint: pinned ? undefined : '点击进入查看全部单词',
    href: hrefFor(leaf.trunkId, leaf.branch.id),
    branchId: leaf.branch.id,
    x, y, pinned
  }
}
function concealLeaf(leaf: LeafNodeLayout) {
  if (!tip.value || tip.value.pinned || tip.value.branchId !== leaf.branch.id) return
  tip.value = null
}
function goLeaf(leaf: LeafNodeLayout) {
  tip.value = null
  navigateTo(wordUrl(leaf.trunkId, leaf.branch.id))
}
function revealCluster(cluster: LeafClusterLayout, el: HTMLElement) {
  if (tip.value?.pinned) return
  const { x, y } = centerOf(el)
  tip.value = {
    title: cluster.branches.length + ' 个词库',
    subtitle: cluster.trunkName,
    preview: cluster.branches.map(b => b.name).join('、'),
    hint: '点击展开这组词库',
    clusterKey: cluster.key,
    x, y, pinned: false
  }
}
function concealCluster(cluster: LeafClusterLayout) {
  if (!tip.value || tip.value.pinned || tip.value.clusterKey !== cluster.key) return
  tip.value = null
}
function openClusterDialog(cluster: LeafClusterLayout) {
  tip.value = null
  openCluster.value = cluster
  nextTick(() => {
    if (clusterDialog.value && !clusterDialog.value.open) clusterDialog.value.showModal()
  })
}
function closeCluster() {
  if (clusterDialog.value?.open) clusterDialog.value.close()
  openCluster.value = null
}
function goTip() {
  const href = tip.value?.href
  tip.value = null
  if (href) navigateTo(href)
}
function onDocPointerDown(event: PointerEvent) {
  if (!tip.value?.pinned) return
  const target = event.target as HTMLElement | null
  if (target?.closest('.leaf, .leaf-cluster, .leaf-tip')) return
  tip.value = null
}
function onDocKeydown(event: KeyboardEvent) {
  if (event.key === 'Escape' && tip.value) tip.value = null
}
function dismissTip() {
  tip.value = null
}
onMounted(() => {
  document.addEventListener('pointerdown', onDocPointerDown, true)
  document.addEventListener('keydown', onDocKeydown)
  window.addEventListener('scroll', dismissTip, true)
  window.addEventListener('resize', dismissTip)
})
onBeforeUnmount(() => {
  document.removeEventListener('pointerdown', onDocPointerDown, true)
  document.removeEventListener('keydown', onDocKeydown)
  window.removeEventListener('scroll', dismissTip, true)
  window.removeEventListener('resize', dismissTip)
})

function search() {
  if (keyword.value.trim()) navigateTo({ path: '/english/words', query: { q: keyword.value.trim() } })
}
function showDirectory() {
  directory.value?.scrollIntoView({ behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth' })
  directory.value?.focus({ preventScroll: true })
}
</script>

<template>
  <div class="grove">
    <header class="grove-head">
      <div class="grove-title">
        <span class="tree-stamp"><TreeDeciduous :size="28" /></span>
        <div><h1>英语树</h1><p>English Tree</p></div>
      </div>
      <div class="head-tools">
        <form role="search" @submit.prevent="search">
          <Search :size="17" />
          <input v-model="keyword" aria-label="检索全部单词" placeholder="搜索单词、中文或例句" type="search" maxlength="100" />
          <button type="submit" aria-label="搜索" :disabled="!keyword.trim()"><ChevronRight :size="18" /></button>
        </form>
        <button class="tool" @click="showDirectory"><ListTree :size="17" />词汇分类</button>
        <button class="tool" :aria-expanded="showBranches" @click="showBranches = !showBranches">
          <GitBranch :size="17" />全部词库 {{ branchCount }}
        </button>
        <ClientOnly><NuxtLink v-if="auth.isAdmin" to="/admin/english" class="tool"><Settings2 :size="17" />管理</NuxtLink></ClientOnly>
      </div>
    </header>

    <div v-if="error" class="load-error" role="alert">
      词库暂时无法加载。{{ englishError(error) }} <button @click="refresh()">重试</button>
    </div>
    <template v-else-if="tree">
      <section class="scenery" aria-label="英语树：叶片代表词汇集合，点击主干、叶片或树根进入对应词库">
        <div class="foliage" aria-hidden="true">
          <i v-for="i in 9" :key="i" :style="{ '--n': i, left: (10 + i * 8.3) + '%', top: (15 + (i * 17) % 38) + '%' }" />
        </div>
        <svg viewBox="0 0 1440 780" class="wood" aria-hidden="true">
          <NuxtLink v-for="trunk in tree.trunks" :key="trunk.id" :to="wordUrl(trunk.id)" tabindex="-1">
            <path :d="tracks[trunk.id-1]" />
          </NuxtLink>
          <NuxtLink :to="wordUrl()" tabindex="-1">
            <path d="M718 547 L720 651 M532 661 Q670 653 720 584 Q810 676 911 665" />
          </NuxtLink>
        </svg>
        <div class="canopy">
          <template v-for="trunk in tree.trunks" :key="trunk.id">
            <NuxtLink :to="wordUrl(trunk.id)" class="book" :class="'book-'+trunk.id">
              <span>{{ trunkCodes[trunk.id] }} <ArrowUpRight :size="14" /></span>
              <strong>{{ trunk.name }}</strong>
              <small>{{ trunk.total.toLocaleString() }} 词</small>
              <i v-if="auth.isLoggedIn" :title="'已掌握 ' + trunk.mastered + ' 词'"><b :style="{ width: (trunk.total ? trunk.mastered / trunk.total * 100 : 0) + '%' }" /></i>
            </NuxtLink>
          </template>
        </div>
        <!-- 叶片默认只显示形状；悬停 / 键盘聚焦才显示名称与词数，点击进入既有词库页 -->
        <div class="leaves">
          <template v-for="trunk in tree.trunks" :key="'leaves-'+trunk.id">
            <template v-for="leaf in layoutOf(trunk.id)?.leaves ?? []" :key="'leaf-'+leaf.branch.id">
              <EnglishLeafNode
                :leaf="leaf"
                :href="hrefFor(leaf.trunkId, leaf.branch.id)"
                :label="leaf.trunkName + ' · ' + leaf.branch.name + ' · ' + leaf.branch.total + ' 词'"
                :active="!!tip && tip.pinned && tip.branchId === leaf.branch.id"
                @reveal="revealLeaf" @conceal="concealLeaf" @go="goLeaf"
              />
            </template>
            <template v-for="cluster in layoutOf(trunk.id)?.clusters ?? []" :key="cluster.key">
              <EnglishLeafCluster
                :cluster="cluster"
                :active="!!tip && !tip.pinned && tip.clusterKey === cluster.key"
                @reveal="revealCluster" @conceal="concealCluster" @open="openClusterDialog"
              />
            </template>
          </template>
        </div>
        <NuxtLink class="tree-root" :to="wordUrl()">
          <BookOpen :size="18" />
          <span class="root-label"><b>全部单词</b><small>已收录单词 · 点击查看完整词库</small></span>
          <em>{{ tree.total.toLocaleString() }}</em><ChevronRight :size="16" />
        </NuxtLink>
      </section>

      <div class="status-line">
        <span><Leaf :size="17" />共 <b>{{ tree.total.toLocaleString() }}</b> 个单词</span>
        <template v-if="auth.isLoggedIn">
          <span>已学习 <b>{{ tree.studied }}</b></span><span>已掌握 <b>{{ tree.mastered }}</b></span>
          <progress :value="tree.mastered" :max="tree.total || 1" aria-label="已掌握比例" />
          <b>{{ progress }}%</b>
        </template>
        <NuxtLink v-else to="/login">登录后记录学习进度 <ChevronRight :size="14" /></NuxtLink>
      </div>

      <section v-if="showBranches" class="branch-panel" aria-label="全部词库">
        <article v-for="trunk in tree.trunks" :key="'p'+trunk.id">
          <h3>{{ trunk.name }}<small>{{ trunk.branches.length }} 个词库</small></h3>
          <NuxtLink v-for="b in trunk.branches" :key="'p'+b.id" :to="wordUrl(trunk.id, b.id)" class="branch-pill" :class="{ 'is-empty': !b.total }">
            {{ b.name }} <small>{{ b.total ? b.total + ' 词' : '待补充' }}</small>
          </NuxtLink>
          <p v-if="!trunk.branches.length" class="empty">暂无词库</p>
        </article>
      </section>

      <section ref="directory" class="index-block" tabindex="-1" aria-labelledby="index-title">
        <h2 id="index-title">词汇分类</h2>
        <div class="catalog">
          <article v-for="trunk in tree.trunks" :key="trunk.id">
            <NuxtLink :to="wordUrl(trunk.id)" class="catalog-head">
              <strong>{{ trunk.name }}</strong><span>{{ trunk.total }} 词</span><ArrowUpRight :size="17" />
            </NuxtLink>
            <NuxtLink v-for="branch in trunk.branches" :key="branch.id" :to="wordUrl(trunk.id, branch.id)" class="branch-row" :class="{ 'is-empty': !branch.total }">
              <Leaf :size="14" /><span>{{ branch.name }}</span><small>{{ branch.total ? branch.total + ' 词' : '待补充' }}</small><ChevronRight :size="14" />
            </NuxtLink>
            <p v-if="!trunk.branches.length" class="empty">暂无词库</p>
          </article>
        </div>
        <ClientOnly>
          <NuxtLink v-if="!tree.total && auth.isAdmin" to="/admin/english" class="first-import">去后台导入第一批单词 <ChevronRight :size="16" /></NuxtLink>
        </ClientOnly>
      </section>
    </template>
    <div v-else-if="status === 'pending'" class="waiting" role="status">正在加载英语树…</div>

    <dialog ref="clusterDialog" class="cluster-dialog" aria-labelledby="cluster-title" @close="openCluster = null" @click.self="closeCluster()">
      <div v-if="openCluster" class="cluster-box">
        <h2 id="cluster-title">{{ openCluster.trunkName }} · {{ openCluster.branches.length }} 个词库</h2>
        <p class="cluster-sub">这组叶片合并显示，点击词库进入对应单词列表。</p>
        <div class="cluster-list">
          <NuxtLink v-for="b in openCluster.branches" :key="b.id" :to="wordUrl(openCluster.trunkId, b.id)" class="cluster-link">
            <Leaf :size="14" /><span>{{ b.name }}</span><small>{{ b.total }} 词</small>
          </NuxtLink>
        </div>
        <button type="button" class="cluster-close" @click="closeCluster()">关闭</button>
      </div>
    </dialog>

    <EnglishLeafTooltip
      v-if="tip" :title="tip.title" :subtitle="tip.subtitle" :preview="tip.preview" :hint="tip.hint"
      :href="tip.href" :pinned="tip.pinned" :anchor-x="tip.x" :anchor-y="tip.y" @go="goTip"
    />
  </div>
</template>

<style scoped>
.grove {
  --ink:#173d35; --muted:#5c766d; --leaf:#247157; --paper:#fffffb; --rule:#dce7de;
  max-width:1240px; margin:0 auto 3rem; padding-top:clamp(12px, 1.7vw, 26px); color:var(--ink);
}
.dark .grove { --ink:#e2f6ec;--muted:#abcbc1;--leaf:#94dbb9;--paper:#152c32;--rule:#30494e }
.grove-head,.grove-title,.head-tools,.head-tools form,.tool,.status-line,.status-line span,.status-line a,.catalog-head,.branch-row,.first-import {
  display:flex; align-items:center;
}
.grove-head,.status-line,.catalog article,.index-block h2 { background:var(--paper); }
.grove-head,.status-line { padding:17px 24px; gap:14px; flex-wrap:wrap; border:1px solid var(--rule); }
.grove-head { justify-content:space-between; border-radius:23px 23px 0 0; border-bottom:0 }
.grove-title { gap:12px }
.tree-stamp { display:grid;place-items:center;width:46px;height:46px;color:#f4f5d6;background:#21594a;border-radius:50% 50% 50% 12px; }
h1,h2,.book strong,.catalog-head strong { font-family:"Songti SC","Noto Serif SC","STSong","SimSun",serif;font-weight:700; }
h1 { font-size:25px;line-height:1.15;letter-spacing:.08em }
.grove-title p { font:11px Georgia,serif;text-transform:uppercase;color:var(--muted);letter-spacing:.17em;margin-top:4px }
.head-tools { gap:10px }
.tool,.head-tools form { border:1px solid var(--rule);border-radius:12px;min-height:42px;gap:7px;padding:0 14px;font-size:14px;white-space:nowrap }
.head-tools form { padding-right:0; color:var(--muted) }
.head-tools form:focus-within { border-color:var(--leaf) }
.head-tools form button { display:grid;place-items:center;width:38px;height:40px }
.head-tools form input { width:clamp(150px,18vw,265px);outline:none;background:transparent;color:var(--ink) }
.tool:hover,.branch-row:hover,.catalog-head:hover { color:var(--leaf);background:color-mix(in srgb,var(--leaf) 7%,transparent) }
.scenery { position:relative;isolation:isolate;aspect-ratio:1440/780;background:#aedce4 url('/images/english/oak.webp') center center / 100% 100% no-repeat;overflow:hidden;container-type:inline-size }
.dark .scenery { background-color:#1b3746;background-image:url('/images/english/oak-night.webp') }
.wood,.foliage { position:absolute;inset:0;width:100%;height:100% }
.wood path { stroke:transparent;stroke-width:82px;fill:none;stroke-linecap:round;cursor:pointer;transition:stroke .22s }
.wood a:hover path { stroke:#ffe99445 }
.foliage { pointer-events:none }
.foliage i { position:absolute;display:block;width:10px;height:6px;background:#daeb63;border-radius:75% 0;animation:drift 13s ease-in infinite;animation-delay:calc(-3.6s * var(--n)) }
.dark .foliage i { width:4px;height:4px;box-shadow:0 0 9px 3px #e1f09f90;background:#ffffa2;border-radius:50%;animation-name:glimmer }
@keyframes drift { 0%,65%,100%{opacity:0}70%{opacity:.95} 86%{transform:translate(-30px,9cqw) rotate(160deg)}96%{opacity:.9;transform:translate(15px,18cqw) rotate(340deg)}100%{transform:translate(33px,19cqw) rotate(380deg)} }
@keyframes glimmer { 0%,100%{opacity:0} 42%{opacity:1;transform:translate(24px,14px)}65%{transform:translate(-13px,4px)} }
.book,.tree-root {
  position:absolute;transform:translate(-50%,-50%);transition:transform .2s,box-shadow .2s;
  box-shadow:0 3px 2px #14362321,0 10px 25px #173b3438; border:1px solid #fffee2bf;
}
.book:hover,.book:focus-visible {
  transform:translate(-50%,calc(-50% - 4px)); box-shadow:0 0 0 4px #fffbb681,0 12px 25px #142e365c;z-index:3;
}
.book { z-index:1; padding:clamp(9px,1.2cqw,17px) clamp(14px,1.6cqw,24px);border-radius:16px;background:#fffcebfa;color:#214e40; min-width:clamp(120px,13.3cqw,164px) }
.dark .book { background:#1b363deb;color:#e9f6de;border-color:#d3f9d3a0;backdrop-filter:blur(8px) }
.book-1 { left:31%;top:60% }.book-2 { left:50%;top:44% }.book-3 { left:69%;top:60% }
.book span { display:flex;align-items:center;justify-content:space-between;letter-spacing:.12em;font:600 11px system-ui;opacity:.8 }
.book strong { display:block;font-size:clamp(18px,1.8cqw,23px);letter-spacing:.065em;margin:2px 0;white-space:nowrap }
.book small { font-size:13px }
.book i { display:block;background:#8eb39d48;margin-top:8px;border-radius:1em;height:4px;overflow:hidden }
.book b { display:block;height:100%;background:var(--leaf) }
/* 叶片层只做定位容器，本身不吃指针事件，避免挡住主干卡片 */
.leaves { position:absolute;inset:0;z-index:2;pointer-events:none }
.tree-root {
  bottom:4%;left:50%;top:auto;z-index:3;transform:translate(-50%,0);display:flex;align-items:center;justify-content:center;gap:10px;
  white-space:nowrap;border-radius:40px;background:#143e35;color:white;padding:11px 20px 11px 16px;
  font-weight:600;font-size:15px;border-color:#ffffff26;max-width:calc(100% - 24px);box-shadow:0 8px 24px #0d2c2655;
}
.tree-root:hover,.tree-root:focus-visible {
  transform:translate(-50%,-4px);box-shadow:0 0 0 4px #fffbb681,0 12px 25px #142e365c;z-index:3;
}
.tree-root .root-label { display:flex;flex-direction:column;align-items:flex-start;line-height:1.25;text-align:left }
.tree-root .root-label b { font-size:15px }
.tree-root .root-label small { font-size:11px;font-weight:400;color:#c9e2d4;white-space:nowrap }
.tree-root em { font-style:normal;color:#e3efab;font-size:16px;font-variant-numeric:tabular-nums }
.status-line { font-size:14px;border-radius:0 0 23px 23px;border-top:0;color:var(--muted) }
.status-line span { gap:6px }.status-line b { color:var(--ink) }
.status-line a,.status-line span:first-child { color:var(--leaf) }
.status-line span:first-child { margin-right:auto }
progress { accent-color:var(--leaf);width:120px;height:8px }
.index-block { margin-top:24px;scroll-margin-top:100px;outline:none }
.index-block h2 { display:inline-block;font-size:20px;padding:6px 14px;border-radius:12px }
.catalog { display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px;margin-top:12px }
.catalog article { padding:12px;border-radius:18px;border:1px solid var(--rule) }
.catalog-head,.branch-row,.empty { padding:10px;gap:8px;border-radius:10px }
.catalog-head strong { margin-right:auto;font-size:18px }
.catalog-head span,.branch-row small,.empty { font-size:13px;color:var(--muted) }
.branch-row { font-size:14px }
.branch-row span { flex:1;overflow-wrap:anywhere }
.branch-row svg:first-child { color:var(--leaf) }
.branch-pill.is-empty,.branch-row.is-empty { opacity:.55 }
.first-import { gap:4px;padding:15px;color:var(--leaf);font-weight:600 }
/* 「全部词库」面板：树上位置有限，这里按主干分组完整列出（手机上也是完整入口） */
.branch-panel { display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px;margin-top:16px }
.branch-panel article { background:var(--paper);border:1px solid var(--rule);border-radius:18px;padding:14px }
.branch-panel h3 { display:flex;align-items:baseline;gap:8px;font-size:16px;margin-bottom:10px;font-weight:700 }
.branch-panel h3 small { font-size:12px;color:var(--muted);font-weight:400 }
.branch-pill { display:flex;align-items:center;justify-content:space-between;gap:8px;padding:8px 10px;border-radius:10px;font-size:14px;overflow-wrap:anywhere }
.branch-pill:hover { color:var(--leaf);background:color-mix(in srgb,var(--leaf) 7%,transparent) }
.branch-pill small,.branch-panel .empty { font-size:12px;color:var(--muted);flex:none }
.waiting,.load-error { padding:54px;background:var(--paper);border-radius:0 0 20px 20px;text-align:center }
.load-error button { text-decoration:underline }
/* 叶簇展开：一簇超过 8 个词库时点开看完整列表 */
.cluster-dialog {
  width:min(420px,calc(100% - 24px));max-height:min(82dvh,620px);padding:0;
  border:1px solid var(--rule);border-radius:18px;background:var(--paper);color:var(--ink);
  box-shadow:0 24px 80px #0d2c2655;
}
.cluster-dialog::backdrop { background:#0d1f1b99;backdrop-filter:blur(3px) }
.cluster-box { padding:18px;display:grid;gap:10px }
.cluster-box h2 { font-size:18px;overflow-wrap:anywhere }
.cluster-sub { font-size:12px;color:var(--muted);margin-top:-4px }
.cluster-list { display:grid;gap:4px;max-height:46dvh;overflow-y:auto;margin:4px 0 }
.cluster-link { display:flex;align-items:center;gap:8px;padding:9px 10px;border-radius:10px;font-size:14px }
.cluster-link svg { color:var(--leaf);flex:none }
.cluster-link span { flex:1;overflow-wrap:anywhere }
.cluster-link small { color:var(--muted);font-size:12px;flex:none }
.cluster-link:hover,.cluster-link:focus-visible { background:color-mix(in srgb,var(--leaf) 8%,transparent);color:var(--leaf) }
.cluster-close { justify-self:end;padding:8px 14px;border:1px solid var(--rule);border-radius:10px;font-size:13px;background:var(--paper);color:var(--ink) }
.cluster-close:hover { color:var(--leaf);border-color:var(--leaf) }
@media (max-width:850px) {
  .grove-head,.status-line { padding:14px;gap:10px }
  .head-tools { gap:6px }
  .tool { padding:0 10px }
  .book { padding:10px 13px;min-width:110px }
  .book span { display:none }
  .catalog { gap:9px }
}
@media (max-width:710px) {
  .grove { margin-inline:-6px }
  .head-tools { display:contents }
  .grove-title { margin-right:auto;gap:9px }
  .tree-stamp { width:37px;height:37px }
  h1 {font-size:21px}
  .grove-title p {font-size:9px}
  .head-tools form { order:3;flex-basis:100% }
  .head-tools form input { min-width:0;flex:1 }
  .tool { font-size:13px;gap:4px;min-height:40px;padding:0 8px }
  .scenery { aspect-ratio:auto;height:clamp(345px,73vw,442px);background-size:auto 100% }
  .wood { left:50%;width:auto;max-width:none;transform:translateX(-50%);aspect-ratio:1440/780 }
  .book { min-width:auto;padding:10px clamp(9px,3.2vw,16px);border-radius:12px;text-align:center }
  .book-1 { left:20% }.book-2 { top:40% }.book-3 { left:80% }
  .book strong { font-size:16px;letter-spacing:0;margin:0 }
  .book small { font-size:12px }
  .tree-root { font-size:14px;padding:9px 15px 9px 13px;gap:8px;bottom:3% }
  .tree-root .root-label small { display:none }
  .tree-root em { font-size:15px }
  .branch-panel { grid-template-columns:1fr;gap:9px;margin-top:12px }
  .branch-panel article { padding:12px;border-radius:14px }
  .status-line { font-size:12px;gap:7px }
  .status-line progress { flex:1;min-width:40%;height:6px }
  .catalog { grid-template-columns:1fr }
  .index-block { margin-top:16px }
}
@media (max-width:375px) {
  .tool svg { display:none }
  .book strong { font-size:14px }
}
@media (prefers-reduced-motion:reduce) {
  .foliage { display:none }
  .book,.tree-root,.wood path { transition:none }
}
</style>
