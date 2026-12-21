<script setup lang="ts">
import { ArrowUpRight, BookOpen, ChevronRight, GitBranch, Leaf, ListTree, Search, Settings2, TreeDeciduous } from 'lucide-vue-next'
import { englishError, trunkCodes, wordUrl } from '~/utils/english'

useHead({ title: '英语树 · 博观', meta: [{ name: 'description', content: '在考研、四级和六级词库间探索英语，按词族和主题学习，记录自己的掌握进度。' }] })
useResponseHeader('Cache-Control').value = 'private, no-store'
const api = useEnglish()
const auth = useAuthStore()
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
        <button class="tool" @click="showDirectory"><ListTree :size="17" />词库目录</button>
        <button class="tool" :aria-expanded="showBranches" @click="showBranches = !showBranches">
          <GitBranch :size="17" />全部枝干 {{ branchCount }}
        </button>
        <ClientOnly><NuxtLink v-if="auth.isAdmin" to="/admin/english" class="tool"><Settings2 :size="17" />管理</NuxtLink></ClientOnly>
      </div>
    </header>

    <div v-if="error" class="load-error" role="alert">
      词库暂时无法加载。{{ englishError(error) }} <button @click="refresh()">重试</button>
    </div>
    <template v-else-if="tree">
      <section class="scenery" aria-label="英语树，点击树根查看所有单词，点击主干或枝干进入对应词库">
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
            <div v-if="trunk.branches.length" class="sprig-cluster" :data-parent="trunk.id">
              <NuxtLink v-for="branch in trunk.branches" :key="'b'+branch.id"
                :to="wordUrl(trunk.id, branch.id)" class="sprig"
                :title="trunk.name + ' · ' + branch.name + ' · ' + branch.total + ' 词'">
                <Leaf :size="12" /><span>{{ branch.name }}</span>
              </NuxtLink>
            </div>
          </template>
        </div>
        <NuxtLink class="tree-root" :to="wordUrl()">
          <BookOpen :size="17" />所有单词 <b>{{ tree.total.toLocaleString() }}</b><ChevronRight :size="16" />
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

      <section v-if="showBranches" class="branch-panel" aria-label="全部枝干">
        <article v-for="trunk in tree.trunks" :key="'p'+trunk.id">
          <h3>{{ trunk.name }}<small>{{ trunk.branches.length }} 个枝干</small></h3>
          <NuxtLink v-for="b in trunk.branches" :key="'p'+b.id" :to="wordUrl(trunk.id, b.id)" class="branch-pill">
            {{ b.name }} <small>{{ b.total }} 词</small>
          </NuxtLink>
          <p v-if="!trunk.branches.length" class="empty">暂无枝干</p>
        </article>
      </section>

      <section ref="directory" class="index-block" tabindex="-1" aria-labelledby="index-title">
        <h2 id="index-title">词库目录</h2>
        <div class="catalog">
          <article v-for="trunk in tree.trunks" :key="trunk.id">
            <NuxtLink :to="wordUrl(trunk.id)" class="catalog-head">
              <strong>{{ trunk.name }}</strong><span>{{ trunk.total }} 词</span><ArrowUpRight :size="17" />
            </NuxtLink>
            <NuxtLink v-for="branch in trunk.branches" :key="branch.id" :to="wordUrl(trunk.id, branch.id)" class="branch-row">
              <Leaf :size="14" /><span>{{ branch.name }}</span><small>{{ branch.total }} 词</small><ChevronRight :size="14" />
            </NuxtLink>
            <p v-if="!trunk.branches.length" class="empty">暂无枝干</p>
          </article>
        </div>
        <ClientOnly>
          <NuxtLink v-if="!tree.total && auth.isAdmin" to="/admin/english" class="first-import">去后台导入第一批单词 <ChevronRight :size="16" /></NuxtLink>
        </ClientOnly>
      </section>
    </template>
    <div v-else-if="status === 'pending'" class="waiting" role="status">正在加载英语树…</div>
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
.book,.tree-root,.sprig {
  position:absolute;transform:translate(-50%,-50%);transition:transform .2s,box-shadow .2s;
  box-shadow:0 3px 2px #14362321,0 10px 25px #173b3438; border:1px solid #fffee2bf;
}
.book:hover,.tree-root:hover,.sprig:hover,.book:focus-visible,.sprig:focus-visible,.tree-root:focus-visible {
  transform:translate(-50%,calc(-50% - 4px)); box-shadow:0 0 0 4px #fffbb681,0 12px 25px #142e365c;z-index:3;
}
.book { padding:clamp(9px,1.2cqw,17px) clamp(14px,1.6cqw,24px);border-radius:16px;background:#fffcebfa;color:#214e40; min-width:clamp(120px,13.3cqw,164px) }
.dark .book { background:#1b363deb;color:#e9f6de;border-color:#d3f9d3a0;backdrop-filter:blur(8px) }
.book-1 { left:31%;top:60% }.book-2 { left:50%;top:44% }.book-3 { left:69%;top:60% }
.book span { display:flex;align-items:center;justify-content:space-between;letter-spacing:.12em;font:600 11px system-ui;opacity:.8 }
.book strong { display:block;font-size:clamp(18px,1.8cqw,23px);letter-spacing:.065em;margin:2px 0;white-space:nowrap }
.book small { font-size:13px }
.book i { display:block;background:#8eb39d48;margin-top:8px;border-radius:1em;height:4px;overflow:hidden }
.book b { display:block;height:100%;background:var(--leaf) }
.tree-root,.sprig { display:flex;align-items:center;justify-content:center;gap:7px;white-space:nowrap;border-radius:40px; }
.tree-root { top:85%;left:50%;background:#143e35;color:white;padding:13px 22px;font-weight:600;font-size:16px }
.tree-root b { color:#e3efab;font-size:14px }
.sprig { max-width:16%;min-height:38px;padding:6px 14px;font-size:14px;color:#fffde5;background:#163f36e6;backdrop-filter:blur(8px) }
.sprig svg { color:#def398;flex-shrink:0 }
.sprig span { overflow:hidden;text-overflow:ellipsis }
/* 枝干不再只画前两个：每个主干一个枝干簇，全部枝干都在树上，按容器宽度自动换行 */
.sprig-cluster { position:absolute;display:flex;flex-wrap:wrap;gap:5px;width:clamp(120px,13cqw,190px);z-index:2 }
.sprig-cluster[data-parent="1"] { left:15%;top:41% }
.sprig-cluster[data-parent="2"] { left:37%;top:8% }
.sprig-cluster[data-parent="3"] { left:79%;top:30% }
.sprig-cluster .sprig { position:relative;transform:none;max-width:none;min-height:30px;padding:4px 9px;font-size:12px }
.sprig-cluster .sprig:hover,.sprig-cluster .sprig:focus-visible { transform:translateY(-2px) }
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
.first-import { gap:4px;padding:15px;color:var(--leaf);font-weight:600 }
/* 「全部枝干」面板：树上位置有限，这里按主干分组完整列出（手机上替代被隐藏的枝干簇） */
.branch-panel { display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px;margin-top:16px }
.branch-panel article { background:var(--paper);border:1px solid var(--rule);border-radius:18px;padding:14px }
.branch-panel h3 { display:flex;align-items:baseline;gap:8px;font-size:16px;margin-bottom:10px;font-weight:700 }
.branch-panel h3 small { font-size:12px;color:var(--muted);font-weight:400 }
.branch-pill { display:flex;align-items:center;justify-content:space-between;gap:8px;padding:8px 10px;border-radius:10px;font-size:14px;overflow-wrap:anywhere }
.branch-pill:hover { color:var(--leaf);background:color-mix(in srgb,var(--leaf) 7%,transparent) }
.branch-pill small,.branch-panel .empty { font-size:12px;color:var(--muted);flex:none }
.waiting,.load-error { padding:54px;background:var(--paper);border-radius:0 0 20px 20px;text-align:center }
.load-error button { text-decoration:underline }
@media (max-width:850px) {
  .grove-head,.status-line { padding:14px;gap:10px }
  .head-tools { gap:6px }
  .tool { padding:0 10px }
  .sprig { padding:5px 9px;font-size:13px;min-height:32px }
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
  .tree-root { font-size:14px;padding:12px 16px }
  /* 手机上枝干簇会挤爆横幅：隐藏它，用「全部枝干」面板完整列出 */
  .sprig-cluster { display:none }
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
  .book,.sprig,.tree-root,.wood path { transition:none }
}
</style>
