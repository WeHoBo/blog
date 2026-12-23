<template>
  <!--
    晴岚（studio）首页 —— 按 2026-12-19 参考稿重做。
    结构：顶部导航（在 Header，下滚收长胶囊）→ 山景横幅（站名 / 口号 / 两个胶囊按钮）
    → 五格统计 → 左主栏（精选三张封面卡 + 最近更新列表）→ 右栏（热门标签 / 学习统计热力图 / 激励卡）。
    数据全部由 pages/index.vue 传入；热力图只用 /article/contribution?month= 这一个既有接口。
  -->
  <div class="st-home">
    <!-- 筛选态（搜索 / 分类 / 标签）：整页让位给结果列表 -->
    <div v-if="filtered" class="st-results">
      <slot name="results" />
    </div>

    <template v-else>
      <!-- 山景横幅（文章列表态不显示） -->
      <section v-if="!listing" class="st-hero" aria-label="站点介绍">
        <!-- 横幅底图走全站同一套壁纸系统：跟随皮肤 / 使用站长图 / 隐藏、横幅 / 全屏 / 覆盖 都与外观设置联动；
             用户没上传站长图时叠上自绘山景（与皮肤渐变同一套配色），上传后让位给照片。 -->
        <div class="st-hero__bg" aria-hidden="true">
          <WallpaperArtwork v-if="visible" :skin="currentSkin" :image="siteImage" @image-error="markImageFailed" />
          <div v-if="!siteImage" class="st-hero__sky">
            <span class="st-hero__sun"></span>
            <svg class="st-hero__birds" viewBox="0 0 120 44">
              <path d="M6 18c4-5 8-5 11 0M17 18c4-5 8-5 11 0M46 30c3-4 7-4 10 0M56 30c3-4 7-4 10 0M84 12c4-5 8-5 11 0M95 12c4-5 8-5 11 0" />
            </svg>
            <svg class="st-hero__mountains" viewBox="0 0 1440 380" preserveAspectRatio="none">
              <path class="m-far" d="M0 330 150 240l140 45 180-120 170 95 160-70 160 80 170-95 170 80 140-50v125H0Z" />
              <path class="m-snow" d="m470 165 35 26-19 5-16-10-18 11-14-7Zm660 10 33 25-19 4-14-10-16 11-16-7Z" />
              <path class="m-mid" d="M0 360 190 288l170 42 200-94 180 76 190-64 180 78 180-68 150 58v54H0Z" />
              <path class="m-near" d="M700 380 960 282l160 48 150-90 170 78v62Z" />
            </svg>
          </div>
          <span v-if="visible" class="st-hero__scrim"></span>
          <!-- 水波纹：与其它皮肤一致，横幅模式才显示，外观设置里的「波浪动画」开关同样生效 -->
          <BannerWaves v-if="wave && bannerVisible" />
        </div>
        <div class="st-hero__content">
          <p class="st-hero__eyebrow">PERSONAL BLOG · {{ year }}</p>
          <h1 class="st-hero__title">{{ siteName }}</h1>
          <p class="st-hero__tagline">保持好奇，持续探索。</p>
          <p class="st-hero__lead">用代码记录成长，用文字观察世界。</p>
          <div class="st-hero__actions">
            <a class="st-btn st-btn--ink" href="#studio-articles">
              浏览文章
              <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
            </a>
            <NuxtLink class="st-btn st-btn--line" to="/about">关于我</NuxtLink>
            <span class="st-live" :class="{ 'is-ready': live }" title="实时在线人数，约 30 秒刷新">
              <i aria-hidden="true"></i>{{ live ? online + ' 人在线' : '在线人数' }}
            </span>
          </div>
        </div>
      </section>

      <!-- 五格统计 -->
      <dl v-if="!listing" class="st-stats" aria-label="站点统计">
        <div v-for="m in metrics" :key="m.label" class="st-stat">
          <span class="st-stat__icon" :style="{ background: m.bg, color: m.fg }" aria-hidden="true">
            <svg viewBox="0 0 24 24"><path :d="m.path" /></svg>
          </span>
          <div class="st-stat__text">
            <dd>{{ m.value }}</dd>
            <dt>{{ m.label }}</dt>
          </div>
        </div>
      </dl>

      <div id="studio-articles" class="st-columns" :class="{ 'is-listing': listing }">
        <main class="st-main">
          <!-- 文章列表态 -->
          <section v-if="listing" class="st-panel" data-article-stream>
            <!-- 所有文章列表态：系列模块置顶成一组，卡内按钮内联展开成员；
                 系列成员不在此处单独出现（最近更新 / 所有文章都排除了系列文章） -->
            <div v-if="seriesList.length" class="st-series-block" aria-label="系列文章">
              <article v-for="s in seriesList" :key="s.id" class="st-series-item">
                <div class="st-series-item__head">
                  <NuxtLink :to="seriesPath(s)" class="st-series-item__main">
                    <span class="st-series-item__thumb">
                      <img v-if="seriesCover(s, 240)" :src="seriesCover(s, 240)" alt="" loading="lazy" decoding="async" @error="markSeriesCoverFailed(s)" />
                      <span v-else class="st-fallback" :style="seriesFallbackStyle(s)">{{ s.name }}</span>
                    </span>
                    <span class="st-series-item__text">
                      <span class="st-series-item__title">
                        {{ s.name }}
                        <span v-if="isFeaturedSeries(s)" class="st-series-pin">精品</span>
                      </span>
                      <span class="st-series-item__meta">系列 · {{ s.count || 0 }} 篇</span>
                      <span v-if="s.description" class="st-series-item__desc">{{ s.description }}</span>
                    </span>
                  </NuxtLink>
                  <button type="button" class="st-series-toggle"
                    :aria-expanded="expandedSeries === seriesKey(s)" :aria-controls="`series-members-${s.id}`"
                    @click="toggleSeries(s)">
                    {{ expandedSeries === seriesKey(s) ? '收起文章' : '展开文章' }}
                    <svg aria-hidden="true" viewBox="0 0 24 24" :class="{ 'is-open': expandedSeries === seriesKey(s) }"><path d="m6 9 6 6 6-6" /></svg>
                  </button>
                </div>
                <div v-if="expandedSeries === seriesKey(s)" :id="`series-members-${s.id}`" class="st-series-members">
                  <p v-if="seriesMembersLoading" class="st-series-members__hint">加载中…</p>
                  <p v-else-if="seriesMembersError" class="st-series-members__hint">
                    {{ seriesMembersError }} <button type="button" class="underline" @click="loadSeriesMembers(s)">重试</button>
                  </p>
                  <template v-else>
                    <NuxtLink v-for="(m, mi) in seriesMembers" :key="m.id" :to="articlePath(m)" class="st-series-member">
                      <span class="st-series-member__no">{{ String(mi + 1).padStart(2, '0') }}</span>
                      <span class="st-series-member__title">{{ m.title }}</span>
                      <span class="st-series-member__date">{{ dateOf(m) }}</span>
                    </NuxtLink>
                    <p v-if="!seriesMembers.length" class="st-series-members__hint">这个系列还没有已发布的文章</p>
                  </template>
                </div>
              </article>
            </div>
            <header class="st-sec-head">
              <h2 class="st-sec-title">
                <svg class="st-sec-ico" aria-hidden="true" viewBox="0 0 24 24"><path d="M5 4h14v16H5zM8 8h8M8 12h8M8 16h5" /></svg>
                {{ title }}
                <span class="st-count">{{ listingTotal }} 篇</span>
              </h2>
              <NuxtLink to="/archive" class="st-more">归档 <span aria-hidden="true">→</span></NuxtLink>
            </header>
            <div v-if="loading" class="st-list">
              <div v-for="i in 4" :key="i" class="st-skel-row"></div>
            </div>
            <div v-else class="st-list">
              <article v-for="a in allList" :key="a.id" class="st-row">
                <NuxtLink :to="articlePath(a)" class="st-row__thumb" :aria-label="a.title">
                  <img v-if="coverOf(a, 300)" :src="coverOf(a, 300)" alt="" loading="lazy" decoding="async" @error="markFailed(a)" />
                  <span v-else class="st-fallback" :style="fallbackStyle(a)">{{ a.categoryName || siteName }}</span>
                </NuxtLink>
                <div class="st-row__body">
                  <h3><NuxtLink :to="articlePath(a)">{{ a.title }}</NuxtLink></h3>
                  <p v-if="a.snippet || a.summary">{{ a.snippet || a.summary }}</p>
                </div>
                <div class="st-row__meta">
                  <time :datetime="dateOf(a)">{{ dateOf(a) }}</time>
                  <span v-if="minutesOf(a)">{{ minutesOf(a) }} 分钟阅读</span>
                </div>
                <NuxtLink :to="articlePath(a)" class="st-arrow" aria-label="阅读全文" tabindex="-1">
                  <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
                </NuxtLink>
              </article>
            </div>
            <p v-if="!loading && !allList.length && !error" class="st-blank">{{ emptyText }}</p>
            <HomeFeedMore :more="feed.hasMore" :pending="feed.pending" :error="feed.error" @load="feed.next()" />
          </section>

          <template v-else>
            <!-- 精选文章：只放精品文章（featured），循环轮播 A→B→C→D→A… -->
            <section aria-label="精选文章">
              <header class="st-sec-head">
                <h2 class="st-sec-title">
                  <svg class="st-sec-ico st-sec-ico--star" aria-hidden="true" viewBox="0 0 24 24"><path d="m12 3 2.6 5.4 6 1-4.2 4.1.9 6-5.3-2.8-5.3 2.8.9-6L3.4 9.4l6-1z" /></svg>
                  精选文章
                </h2>
                <NuxtLink :to="{ path: '/', query: { view: 'articles' } }" class="st-more">查看更多 <span aria-hidden="true">→</span></NuxtLink>
              </header>
              <div v-if="loading" class="st-feature-grid">
                <div v-for="i in 3" :key="i" class="st-skel-card"></div>
              </div>
              <template v-else-if="loopItems.length">
                <div class="st-loop" role="region" aria-label="精选文章轮播" @pointerenter="hovering = $event.pointerType === 'mouse'" @pointerleave="hovering = false" @focusin="focusWithin = true" @focusout="focusWithin = false">
                  <div class="st-stack" :class="{ 'is-pair': loopItems.length === 2, 'has-depth': loopItems.length >= 5 }">
                    <div class="st-stack__stage" @touchstart.passive="onTouchStart" @touchend.passive="onTouchEnd" @touchcancel="touchStart = null">
                      <div v-for="(item, i) in loopItems" :key="item.key" class="st-stack__item" :class="'is-' + stackPos(i)"
                        :aria-hidden="stackPos(i) !== 'center' || undefined" :inert="stackPos(i) === 'hidden' || undefined">
                        <!-- 精品系列卡：点进系列落地页，轮播里排精品文章前面 -->
                        <article v-if="item.kind === 'series'" class="st-card st-card--series" :inert="stackPos(i) !== 'center' || undefined">
                          <NuxtLink :to="seriesPath(item.series)" class="st-card__cover" :aria-label="item.series.name">
                            <img v-if="seriesCover(item.series, 640)" :src="seriesCover(item.series, 640)" alt="" loading="lazy" decoding="async" @error="markSeriesCoverFailed(item.series)" />
                            <span v-else class="st-fallback st-fallback--lg" :style="seriesFallbackStyle(item.series)">{{ item.series.name }}</span>
                            <span class="st-badge st-badge--series">系列 · {{ item.series.count || 0 }} 篇</span>
                            <span class="st-badge st-badge--pin">
                              <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M12 3c1.8 2.6 4 4.1 4 7.4 0 1-.3 1.9-.9 2.6.9-.2 1.6-.8 2.1-1.6.5 1 .8 2 .8 3.1 0 3.1-2.7 5.5-6 5.5s-6-2.4-6-5.5c0-2.6 1.5-4.3 2.6-5.6.2 1 .7 1.8 1.4 2.3C9.6 8.6 10.9 5.9 12 3Z" /></svg>
                              精品系列
                            </span>
                          </NuxtLink>
                          <div class="st-card__body">
                            <h3><NuxtLink :to="seriesPath(item.series)">{{ item.series.name }}</NuxtLink></h3>
                            <p v-if="item.series.description" class="st-card__excerpt">{{ item.series.description }}</p>
                            <div class="st-card__meta">
                              <span class="st-meta-item">共 {{ item.series.count || 0 }} 篇 · 查看系列目录</span>
                              <NuxtLink :to="seriesPath(item.series)" class="st-arrow" aria-label="查看系列" tabindex="-1">
                                <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
                              </NuxtLink>
                            </div>
                          </div>
                        </article>
                        <!-- 精品文章卡 -->
                        <article v-else class="st-card" :inert="stackPos(i) !== 'center' || undefined">
                          <NuxtLink :to="articlePath(item.article)" class="st-card__cover" :aria-label="item.article.title">
                            <img v-if="coverOf(item.article, 640)" :src="coverOf(item.article, 640)" alt="" loading="lazy" decoding="async" @error="markFailed(item.article)" />
                            <span v-else class="st-fallback st-fallback--lg" :style="fallbackStyle(item.article)">{{ item.article.categoryName || siteName }}</span>
                            <span v-if="item.article.categoryName" class="st-badge st-badge--cat" :style="{ background: catTone(item.article.categoryName).bg }">{{ item.article.categoryName }}</span>
                            <span v-if="item.article.isFeatured" class="st-badge st-badge--pin">
                              <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M12 3c1.8 2.6 4 4.1 4 7.4 0 1-.3 1.9-.9 2.6.9-.2 1.6-.8 2.1-1.6.5 1 .8 2 .8 3.1 0 3.1-2.7 5.5-6 5.5s-6-2.4-6-5.5c0-2.6 1.5-4.3 2.6-5.6.2 1 .7 1.8 1.4 2.3C9.6 8.6 10.9 5.9 12 3Z" /></svg>
                              精品
                            </span>
                          </NuxtLink>
                          <div class="st-card__body">
                            <h3><NuxtLink :to="articlePath(item.article)">{{ item.article.title }}</NuxtLink></h3>
                            <p v-if="item.article.snippet || item.article.summary" class="st-card__excerpt">{{ item.article.snippet || item.article.summary }}</p>
                            <div class="st-card__meta">
                              <span v-if="minutesOf(item.article)" class="st-meta-item">
                                <svg aria-hidden="true" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></svg>
                                {{ minutesOf(item.article) }} 分钟阅读<span v-if="item.article.wordCount"> · {{ item.article.wordCount }} 字</span>
                              </span>
                              <NuxtLink :to="articlePath(item.article)" class="st-arrow" aria-label="阅读全文" tabindex="-1">
                                <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
                              </NuxtLink>
                            </div>
                          </div>
                        </article>
                        <!-- 侧边卡整张可点：切到中间（不触达卡片里的链接） -->
                        <button v-if="stackPos(i) !== 'center' && stackPos(i) !== 'hidden'" type="button" class="st-stack__hit"
                          tabindex="-1" aria-hidden="true" @click="goTo(i)"></button>
                      </div>
                    </div>
                    <button v-if="looping" type="button" class="st-stack__nav is-prev" aria-label="上一条" title="上一条" @click="prev()">
                      <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7" /></svg>
                    </button>
                    <button v-if="looping" type="button" class="st-stack__nav is-next" aria-label="下一条" title="下一条" @click="next()">
                      <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7" /></svg>
                    </button>
                  </div>
                  <div v-if="looping" class="st-loop__dots" role="group" aria-label="选择精选内容">
                    <button v-for="i in visibleDots" :key="loopItems[i].key" type="button" class="st-loop__dot" :class="{ 'is-on': i === activeIndex }"
                      :aria-label="loopLabel(loopItems[i], i)" :aria-pressed="i === activeIndex" @click="goTo(i)"></button>
                    <span v-if="loopItems.length > DOT_LIMIT" class="st-loop__count">{{ activeIndex + 1 }} / {{ loopItems.length }}</span>
                  </div>
                </div>
              </template>
              <p v-else class="st-blank">还没有标记为「精品」的文章或系列</p>
            </section>

            <!-- 最近更新 -->
            <section class="st-latest">
              <header class="st-sec-head st-sec-head--wrap">
                <h2 class="st-sec-title">
                  <svg class="st-sec-ico" aria-hidden="true" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></svg>
                  最近更新
                </h2>
                <div class="st-chips" role="group" aria-label="按分类筛选最近更新">
                  <button type="button" class="st-chip" :class="{ 'is-on': filterCat === null }" :aria-pressed="filterCat === null" @click="filterCat = null">全部</button>
                  <button v-for="c in filterCats" :key="c.id" type="button" class="st-chip" :class="{ 'is-on': filterCat === c.id }" :aria-pressed="filterCat === c.id" @click="filterCat = c.id">{{ c.name }}</button>
                </div>
              </header>
              <div class="st-panel st-panel--list">
                <div v-if="loading" class="st-list">
                  <div v-for="i in 4" :key="i" class="st-skel-row"></div>
                </div>
                <div v-else-if="latestList.length" class="st-list">
                  <article v-for="a in latestList" :key="a.id" class="st-row">
                    <NuxtLink :to="articlePath(a)" class="st-row__thumb" :aria-label="a.title">
                      <img v-if="coverOf(a, 300)" :src="coverOf(a, 300)" alt="" loading="lazy" decoding="async" @error="markFailed(a)" />
                      <span v-else class="st-fallback" :style="fallbackStyle(a)">{{ a.categoryName || siteName }}</span>
                    </NuxtLink>
                    <div class="st-row__body">
                      <h3><NuxtLink :to="articlePath(a)">{{ a.title }}</NuxtLink></h3>
                      <p v-if="a.snippet || a.summary">{{ a.snippet || a.summary }}</p>
                    </div>
                    <div class="st-row__meta">
                      <time :datetime="dateOf(a)">{{ dateOf(a) }}</time>
                      <span v-if="minutesOf(a)">{{ minutesOf(a) }} 分钟阅读</span>
                    </div>
                    <NuxtLink :to="articlePath(a)" class="st-arrow" aria-label="阅读全文" tabindex="-1">
                      <svg aria-hidden="true" viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
                    </NuxtLink>
                  </article>
                </div>
                <p v-else-if="!error" class="st-blank st-blank--inner">{{ filterCat !== null ? '这个分类下暂无文章' : emptyText }}</p>
              </div>
              <NuxtLink :to="{ path: '/', query: { view: 'articles' } }" class="st-latest__more">查看全部文章 <span aria-hidden="true">→</span></NuxtLink>
            </section>
          </template>
        </main>

        <!-- 右栏 -->
        <aside class="st-side">
          <!-- 热门标签 -->
          <section v-if="hotTags.length" class="st-side-card">
            <header class="st-side-head">
              <h3>
                <svg class="st-sec-ico" aria-hidden="true" viewBox="0 0 24 24"><path d="M3 4h8l10 10-7 7L3 10zM7.2 7.4h.1" /></svg>
                热门标签
              </h3>
              <NuxtLink to="/tags" class="st-more">查看更多 <span aria-hidden="true">→</span></NuxtLink>
            </header>
            <div class="st-tags">
              <NuxtLink v-for="t in hotTags" :key="t.id" :to="taxonomyPath('/tag', t)" class="st-tag">{{ t.name }}</NuxtLink>
            </div>
          </section>

          <!-- 学习统计：GitHub 风格热力图（近 16 周）+ 三项数字 -->
          <section class="st-side-card">
            <header class="st-side-head">
              <h3>
                <svg class="st-sec-ico" aria-hidden="true" viewBox="0 0 24 24"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2" /></svg>
                学习统计
              </h3>
              <span class="st-side-note">{{ year }} 年 · {{ month }} 月</span>
            </header>
            <div class="st-heat" role="img" :aria-label="`近 16 周发布热力图，共 ${heatPosts} 篇`">
              <div v-for="(col, ci) in heatWeeks" :key="ci" class="st-heat__col">
                <template v-for="(cell, di) in col" :key="di">
                  <span v-if="!cell" class="st-heat__cell is-empty"></span>
                  <span v-else class="st-heat__cell" :data-level="cell.level" :title="`${cell.date} · ${cell.count ? cell.count + ' 篇' : '未发布'}`"></span>
                </template>
              </div>
            </div>
            <div class="st-heat-legend" aria-hidden="true">
              <span>少</span>
              <i v-for="l in 5" :key="l" class="st-heat__cell" :data-level="l - 1"></i>
              <span>多</span>
            </div>
            <dl class="st-heat-stats">
              <div><dd>{{ heatPosts }}</dd><dt>近期发布</dt></div>
              <div><dd>{{ heatActive }}</dd><dt>活跃天数</dt></div>
              <div><dd>{{ categories.length }}</dd><dt>文章分类</dt></div>
            </dl>
          </section>

          <!-- 系列文章：放在学习统计热力图下方（右栏）；系列内文章不在「最近更新」单独出现 -->
          <section v-if="seriesList.length" class="st-side-card st-series-side" aria-label="系列文章">
            <header class="st-side-head">
              <h3>
                <svg class="st-sec-ico" aria-hidden="true" viewBox="0 0 24 24"><path d="M4 6h6v6H4zM14 6h6v6h-6zM4 16h6v4H4zM14 16h6v4h-6z" /></svg>
                系列文章
              </h3>
              <NuxtLink :to="{ path: '/', query: { view: 'articles' } }" class="st-more">全部系列 <span aria-hidden="true">→</span></NuxtLink>
            </header>
            <div class="st-series-list">
              <NuxtLink v-for="s in seriesList" :key="s.id" :to="seriesPath(s)" class="st-series-row">
                <span class="st-series-row__thumb">
                  <img v-if="seriesCover(s, 200)" :src="seriesCover(s, 200)" alt="" loading="lazy" decoding="async" @error="markSeriesCoverFailed(s)" />
                  <span v-else class="st-fallback" :style="seriesFallbackStyle(s)">{{ s.name }}</span>
                </span>
                <span class="st-series-row__text">
                  <span class="st-series-row__title">
                    {{ s.name }}
                    <span v-if="isFeaturedSeries(s)" class="st-series-pin">精品</span>
                  </span>
                  <span class="st-series-row__meta">{{ s.count || 0 }} 篇</span>
                  <span v-if="s.description" class="st-series-row__desc">{{ s.description }}</span>
                </span>
                <svg class="st-series-row__arrow" aria-hidden="true" viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
              </NuxtLink>
            </div>
          </section>

          <!-- 激励卡 -->
          <NuxtLink to="/archive" class="st-promo">
            <span class="st-promo__icon" aria-hidden="true">
              <svg viewBox="0 0 24 24"><path d="M14 4c3.5 0 6 2.5 6 6 0 4-4.5 7.6-8 9-1.1-2.5-2-5.1-2-8 0-3.5 1-7 4-7Z" /><circle cx="15" cy="9" r="1.6" /><path d="M9 15c-1.6.6-2.6 2.4-3 4.5 2.1-.4 3.9-1.4 4.5-3M4 9c1.8.2 3.3 1 4.2 2.2M13 20c.2-1.8 1-3.3 2.2-4.2" /></svg>
            </span>
            <span class="st-promo__text">
              <strong>持续学习，慢慢变强</strong>
              <span>记录每一次思考，见证每一点成长。</span>
            </span>
            <span class="st-promo__arrow" aria-hidden="true">
              <svg viewBox="0 0 24 24"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
            </span>
          </NuxtLink>
        </aside>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import type { useHomeFeed } from '~/composables/useHomeFeed'
import { taxonomyPath, type TaxonomyItem } from '~/utils/taxonomy'
import { articlePath } from '~/utils/articlePath'
import { ossImage } from '~/utils/image'
import { buildCarouselItems, isFeaturedSeries, seriesKey, seriesPath, type CarouselItem } from '~/utils/series'

type Feed = ReturnType<typeof useHomeFeed>
type ArticleItem = any

const props = defineProps<{
  feed: Feed
  featured: Feed
  pinned: Feed
  categories: TaxonomyItem[]
  tags: TaxonomyItem[]
  tagTotal: number
  listing: boolean
  filtered: boolean
  title: string
  keyword: string
  emptyText: string
  siteName: string
  siteDesc: string
  bloggerName: string
  bloggerBio: string
  writePath: string
  /** 公开系列列表（/series/list）：只含有已发布成员的系列，精品在前 */
  series?: any[]
  author: {
    pending: boolean; isMe: boolean; name: string; bio: string
    avatar: string; initial: string; href: string; action: string
  }
}>()

const loading = computed(() => props.feed.pending && !props.feed.records.length)
const error = computed(() => props.feed.error)
const { get } = useApi()
/* 实时在线人数：心跳由 plugins/presence.client.ts 统一启动，这里只读共享状态。
   挂载前一律显示占位文案——心跳可能比水合先回来，直接渲染数字会造成 hydration mismatch。 */
const { online, ready } = usePresence()
const mounted = ref(false)
onMounted(() => { mounted.value = true })
const live = computed(() => mounted.value && ready.value)

/* 横幅底图与全站壁纸同一套状态：来源（跟随皮肤/站长图/隐藏）、模式、波浪开关 */
const { current: currentSkin } = useSkin()
const { visible, bannerVisible, wave, siteImage, markImageFailed } = useWallpaper()

/** 当前日期（SSR 与客户端同一秒内渲染，不会水合不一致） */
const now = new Date()
const year = now.getFullYear()
const month = now.getMonth() + 1

/* ---------------- 精选（精品系列 + 精品文章，循环轮播）/ 最近 ---------------- */
/** 公开系列列表（可能为空数组） */
const seriesList = computed<any[]>(() => props.series || [])
/**
 * 轮播条目：精品系列在前（顺序由 /series/list 给出：精品优先、更新时间倒序），
 * 精品文章在后，都不设上限。系列文章本身不在这里单独出现 —— 它属于系列卡。
 */
const loopItems = computed<CarouselItem[]>(() => buildCarouselItems(seriesList.value, props.featured.records))

/* 环形堆叠：主卡、左右近卡、左右远卡。仅主卡的内容可以聚焦；侧卡仅用于切换。 */
const AUTO_MS = 4000
const active = ref(0)
/** 悬停或焦点在轮播内时暂停自动播放（分两个状态，避免鼠标移出但焦点仍在卡片上时误恢复） */
const hovering = ref(false)
const focusWithin = ref(false)
let autoTimer: ReturnType<typeof setInterval> | null = null

const looping = computed(() => loopItems.value.length > 1)
const activeIndex = computed(() => {
  const n = loopItems.value.length
  return n ? active.value % n : 0
})
function loopLabel(item: CarouselItem, i: number) {
  return item.kind === 'series'
    ? `第 ${i + 1} 个：系列 ${item.series.name}`
    : `第 ${i + 1} 篇：${item.article.title}`
}
// 长列表只展示当前项附近的圆点，按钮仍按原始索引跳转。
const DOT_LIMIT = 7
const visibleDots = computed(() => {
  const count = Math.min(DOT_LIMIT, loopItems.value.length)
  const first = Math.max(0, Math.min(activeIndex.value - Math.floor(count / 2), loopItems.value.length - count))
  return Array.from({ length: count }, (_, i) => first + i)
})
/** 取最短的有符号环形距离，跨越首尾时相邻卡仍然只移动一层。 */
function stackOffset(i: number) {
  const n = loopItems.value.length
  if (n <= 1) return 0
  let d = (((i - active.value) % n) + n) % n
  const half = Math.floor(n / 2)
  if (d > half) d -= n
  return d
}
function stackPos(i: number) {
  const d = stackOffset(i)
  if (d === 0) return 'center'
  if (d === -1) return 'left'
  if (d === 1) return 'right'
  // 四张时 ±2 指向同一条内容，只保留左右近卡，避免单侧多出一层。
  if (loopItems.value.length >= 5 && Math.abs(d) === 2) return d < 0 ? 'far-left' : 'far-right'
  return 'hidden'
}
function advance(step: number) {
  const n = loopItems.value.length
  if (n <= 1) return
  active.value = (active.value + step + n) % n
}
function stopAuto() {
  if (autoTimer) { clearInterval(autoTimer); autoTimer = null }
}
function startAuto() {
  stopAuto()
  if (typeof window === 'undefined' || !looping.value) return
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
  autoTimer = setInterval(() => {
    if (hovering.value || focusWithin.value || touchStart.value || document.hidden) return
    advance(1)
  }, AUTO_MS)
}
/** 手动切换（左右按钮 / 圆点 / 点侧边卡 / 滑动）后重新计时，避免刚切完就自动跳走 */
function releaseControlFocus() {
  if (typeof document === 'undefined') return
  const el = document.activeElement
  // 鼠标点按不保留按钮焦点（否则 focusWithin 一直为真、自动播放不恢复）；键盘操作保留焦点
  if (el instanceof HTMLElement && el.matches('.st-loop button') && !el.matches(':focus-visible')) el.blur()
}
function next() {
  if (!looping.value) return
  releaseControlFocus()
  advance(1)
  startAuto()
}
function prev() {
  if (!looping.value) return
  releaseControlFocus()
  advance(-1)
  startAuto()
}
function goTo(i: number) {
  if (!looping.value || i < 0 || i >= loopItems.value.length) return
  releaseControlFocus()
  active.value = i
  startAuto()
}
const touchStart = shallowRef<Touch | null>(null)
function onTouchStart(e: TouchEvent) {
  touchStart.value = e.touches.length === 1 ? e.touches[0] : null
}
function onTouchEnd(e: TouchEvent) {
  const from = touchStart.value
  touchStart.value = null
  const to = e.changedTouches[0]
  if (!from || !to || from.identifier !== to.identifier) return
  const dx = to.clientX - from.clientX
  if (Math.abs(dx) < 36 || Math.abs(dx) <= Math.abs(to.clientY - from.clientY)) return
  if (dx < 0) next()
  else prev()
}

onMounted(startAuto)
onBeforeUnmount(stopAuto)
watch(looping, startAuto)
watch(() => loopItems.value.length, n => {
  if (active.value >= n) active.value = 0
  startAuto()
})

const featuredIds = computed(() => new Set(props.featured.records.map((a) => a.id)))
const latestSource = computed<ArticleItem[]>(() => props.feed.records.filter((a) => !featuredIds.value.has(a.id)))

/** 「最近更新」顶部的分类切换：只在前端筛已取到的记录，不发额外请求 */
const filterCat = ref<number | null>(null)
const filterCats = computed(() =>
  [...props.categories]
    .filter((c) => !c.parentId && (c.articleCount || 0) > 0)
    .sort((a, b) => (b.articleCount || 0) - (a.articleCount || 0))
    .slice(0, 3)
)
const latestList = computed(() => {
  const list = filterCat.value === null
    ? latestSource.value
    : latestSource.value.filter((a) => a.categoryId === filterCat.value)
  return list.slice(0, 8)
})

/**
 * 列表态（所有文章）：系列成员已在首页请求时用 series=0 排除，
 * 这里不再合并 featured —— 否则「精品且属于系列」的文章会在列表里单独冒出来。
 * 系列本身由上方置顶的系列模块呈现。
 */
const allList = computed<ArticleItem[]>(() => props.feed.records)
const listingTotal = computed(() => props.feed.total)

/* ---------------- 五格统计 ---------------- */
/** 最后更新：取已取到文章里最新的发布日期 */
const latestDate = computed(() => {
  const dates = [...props.featured.records, ...props.feed.records]
    .map((a) => (a.publishAt || a.createTime || '').slice(0, 10))
    .filter(Boolean)
    .sort()
  return dates.length ? dates[dates.length - 1] : '—'
})
const totalPublic = computed(() => props.featured.total + props.feed.total)
const metrics = computed(() => [
  { label: '精品文章', value: props.featured.total, path: 'M5 3h9l5 5v13H5zM14 3v6h5M8 13h8M8 17h6', bg: '#e8f0fe', fg: '#2563eb' },
  { label: '最新文章', value: totalPublic.value, path: 'M4 20h4L19 9l-4-4L4 16v4ZM13.5 6.5l4 4', bg: '#e0f4fd', fg: '#0284c7' },
  { label: '文章分类', value: props.categories.length, path: 'M3 7V5h6l3 3h9v11H3z', bg: '#dcf5f0', fg: '#0d9488' },
  { label: '文章标签', value: props.tags.length, path: 'M3 4h8l10 10-7 7L3 10zM7.2 7.4h.1', bg: '#e8e9fd', fg: '#6366f1' },
  { label: '最后更新', value: latestDate.value, path: 'M5 5h14v15H5zM8 3v4M16 3v4M5 10h14', bg: '#e3f6e9', fg: '#16a34a' },
])

/* ---------------- 卡片辅助 ---------------- */
const failedCovers = ref<Record<number, string>>({})
function coverOf(a: ArticleItem, w: number) {
  const raw = (a?.cover || '').trim()
  if (!raw || failedCovers.value[a.id] === raw) return ''
  return ossImage(raw, { w })
}
function markFailed(a: ArticleItem) {
  failedCovers.value = { ...failedCovers.value, [a.id]: (a.cover || '').trim() }
}
function dateOf(a: ArticleItem) {
  return (a?.publishAt || a?.createTime || '').slice(0, 10)
}
function minutesOf(a: ArticleItem) {
  const wc = Number(a?.wordCount || 0)
  return wc > 0 ? Math.max(1, Math.round(wc / 400)) : 0
}

const CAT_TONES = ['#2563eb', '#0891b2', '#0d9488', '#d97706', '#7c3aed', '#db2777']
/** 分类徽标配色：按名字散列到固定几支，同一分类永远同一色 */
function catTone(name: string) {
  let h = 0
  for (let i = 0; i < name.length; i++) h = (h * 31 + name.charCodeAt(i)) % 997
  return { bg: CAT_TONES[h % CAT_TONES.length] }
}
/** 没有封面时的占位：分类主色的冷调渐变 */
function fallbackStyle(a: ArticleItem) {
  const c = catTone(a?.categoryName || '博观').bg
  return { background: `linear-gradient(135deg, ${c}26, ${c}55)` , color: c }
}

/* ---------------- 系列：封面 / 占位 / 列表态内联展开 ---------------- */
const failedSeriesCovers = ref<Record<string, string>>({})
function seriesCover(s: any, w: number) {
  const raw = (s?.cover || '').trim()
  if (!raw || failedSeriesCovers.value[String(s.id)] === raw) return ''
  return ossImage(raw, { w })
}
function markSeriesCoverFailed(s: any) {
  failedSeriesCovers.value = { ...failedSeriesCovers.value, [String(s.id)]: (s.cover || '').trim() }
}
function seriesFallbackStyle(s: any) {
  const c = catTone(s?.name || props.siteName).bg
  return { background: `linear-gradient(135deg, ${c}26, ${c}55)`, color: c }
}

/** 列表态展开的系列 key（slug 优先，空则 id） */
const expandedSeries = ref('')
const seriesMembers = ref<any[]>([])
const seriesMembersLoading = ref(false)
const seriesMembersError = ref('')
const seriesMembersCache = ref<Record<string, any[]>>({})

function toggleSeries(s: any) {
  const key = seriesKey(s)
  if (expandedSeries.value === key) {
    expandedSeries.value = ''
    return
  }
  expandedSeries.value = key
  seriesMembers.value = seriesMembersCache.value[key] || []
  seriesMembersError.value = ''
  void loadSeriesMembers(s)
}

/** 内联展开成员：懒加载 `/series/{key}`，结果按系列缓存，重复展开不再请求 */
async function loadSeriesMembers(s: any) {
  const key = seriesKey(s)
  if (seriesMembersCache.value[key]) {
    if (expandedSeries.value === key) {
      seriesMembers.value = seriesMembersCache.value[key]
      seriesMembersError.value = ''
    }
    return
  }
  seriesMembersLoading.value = true
  seriesMembersError.value = ''
  try {
    const res = await get<any>(`/series/${encodeURIComponent(key)}`)
    if (res?.code !== 200 || !res.data) throw new Error(res?.message || '读取系列失败')
    const list = res.data.articles || []
    seriesMembersCache.value = { ...seriesMembersCache.value, [key]: list }
    if (expandedSeries.value === key) seriesMembers.value = list
  } catch (e: any) {
    if (expandedSeries.value === key) seriesMembersError.value = e?.message || '读取系列失败'
  } finally {
    if (expandedSeries.value === key) seriesMembersLoading.value = false
  }
}

/* ---------------- 热门标签 ---------------- */
const hotTags = computed(() =>
  [...props.tags].sort((a, b) => (b.articleCount || 0) - (a.articleCount || 0)).slice(0, 6)
)

/* ---------------- 学习统计热力图（近 16 周，GitHub 风格） ---------------- */
const HEAT_WEEKS = 16
function fmtDate(d: Date) {
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}
const heatEnd = new Date(now.getFullYear(), now.getMonth(), now.getDate())
const heatStart = (() => {
  const s = new Date(heatEnd)
  const dow = (heatEnd.getDay() + 6) % 7 // 周一当一周第一天
  s.setDate(heatEnd.getDate() - dow - (HEAT_WEEKS - 1) * 7)
  return s
})()
const heatStartKey = fmtDate(heatStart)
const heatMonthKeys = (() => {
  const keys: string[] = []
  const cur = new Date(heatStart.getFullYear(), heatStart.getMonth(), 1)
  const last = new Date(heatEnd.getFullYear(), heatEnd.getMonth(), 1)
  while (cur <= last) {
    keys.push(`${cur.getFullYear()}-${String(cur.getMonth() + 1).padStart(2, '0')}`)
    cur.setMonth(cur.getMonth() + 1)
  }
  return keys
})()

/**
 * 热力图数据：复用既有月度贡献接口，一次并发取覆盖到的月份（最多 5 个）。
 * 失败静默降级成空格子，不影响首页其它区块。
 */
const { data: heatDays } = useAsyncData(
  `studio-heatmap:${heatStartKey}`,
  async () => {
    const results = await Promise.all(
      heatMonthKeys.map((m) => get<any>(`/article/contribution?month=${m}`).catch(() => null))
    )
    const days: Record<string, number> = {}
    for (const r of results) {
      if (r?.code === 200 && r.data?.days) Object.assign(days, r.data.days)
    }
    return days
  },
  { default: () => ({} as Record<string, number>) }
)

type HeatCell = { date: string; count: number; level: number }
const heatWeeks = computed<Array<Array<HeatCell | null>>>(() => {
  const map = heatDays.value || {}
  const cols: Array<Array<HeatCell | null>> = []
  for (let w = 0; w < HEAT_WEEKS; w++) {
    const col: Array<HeatCell | null> = []
    for (let d = 0; d < 7; d++) {
      const dt = new Date(heatStart)
      dt.setDate(heatStart.getDate() + w * 7 + d)
      if (dt > heatEnd) {
        col.push(null)
        continue
      }
      const key = fmtDate(dt)
      const count = Number(map[key] || 0)
      const level = count <= 0 ? 0 : count === 1 ? 1 : count === 2 ? 2 : count <= 4 ? 3 : 4
      col.push({ date: key, count, level })
    }
    cols.push(col)
  }
  return cols
})
const heatPosts = computed(() => heatWeeks.value.reduce((sum, col) => sum + col.reduce((s, c) => s + (c?.count || 0), 0), 0))
const heatActive = computed(() => heatWeeks.value.reduce((sum, col) => sum + col.filter((c) => c && c.count > 0).length, 0))
</script>

<style scoped>
/* ============ 基础布局 ============ */
.st-home {
  --st-ink: #0f172a;
  --st-sub: #5b667a;
  --st-muted: #8491a5;
  --st-line: rgb(15 23 42 / .07);
  --st-card: #ffffff;
  --st-page: hsl(220 33% 97%);
  --st-soft: hsl(220 36% 95%);
  --st-shadow: 0 1px 2px rgb(15 23 42 / .04), 0 10px 24px -22px rgb(15 23 42 / .35);
  max-width: 1280px;
  margin: 0 auto;
  padding: 1rem 1rem 3rem;
  color: var(--st-ink);
}
.dark .st-home {
  --st-ink: #e8eef7;
  --st-sub: #94a3b8;
  --st-muted: #7c8ba1;
  --st-line: rgb(255 255 255 / .09);
  --st-card: hsl(222 22% 12%);
  --st-page: hsl(222 24% 8%);
  --st-soft: hsl(222 20% 16%);
  --st-shadow: 0 4px 18px rgb(0 0 0 / .28);
}
.st-results { padding-top: .25rem; }

/* ============ 横幅 ============ */
/* 横幅通栏：宽度撑满视口、贴到导航栏下沿（首页 main 带 .studio-bleed 去掉了水平内边距）；
   下方五格统计与两栏仍守 .st-home 的 1280 居中栏宽。padding-inline 让文案与下方版心左缘对齐。 */
.st-hero {
  position: relative;
  overflow: hidden;
  width: 100vw;
  margin-left: calc(50% - 50vw);
  margin-right: calc(50% - 50vw);
  margin-top: -1rem;
  padding-inline: max(1rem, calc((100vw - 1280px) / 2 + 1rem));
  min-height: clamp(240px, 20vw, 360px);
  display: flex;
  align-items: center;
  background: linear-gradient(180deg, #a9c6e8 0%, #c9dcf0 38%, #eadbe0 68%, #f6ece6 100%);
  isolation: isolate;
}
/* 横幅底图容器：壁纸层 / 自绘山景 / 可读性遮罩 / 水波纹依次叠放，裁在圆角里 */
.st-hero__bg {
  position: absolute;
  inset: 0;
  border-radius: inherit;
  overflow: hidden;
  pointer-events: none;
}
.st-hero__bg :deep(.wallpaper-artwork) { border-radius: inherit; }
/* 可读性遮罩：照片当底时左侧压一层页面色渐变，标题与按钮不糊在图里 */
.st-hero__scrim {
  position: absolute;
  inset: 0;
  background: linear-gradient(90deg, hsl(214 40% 96% / .94) 0%, hsl(214 40% 96% / .78) 34%, hsl(214 40% 96% / .28) 62%, transparent 84%);
}
.dark .st-hero__scrim {
  background: linear-gradient(90deg, hsl(222 30% 10% / .92) 0%, hsl(222 30% 10% / .7) 38%, hsl(222 30% 10% / .2) 64%, transparent 86%);
}
.dark .st-hero {
  background: linear-gradient(180deg, #12213a 0%, #1a2c48 45%, #2a2e45 72%, #101a2c 100%);
}
.st-hero__sky { position: absolute; inset: 0; pointer-events: none; }
.st-hero__sun {
  position: absolute;
  right: 24%;
  top: 22%;
  width: 120px;
  height: 120px;
  border-radius: 999px;
  background: radial-gradient(circle, rgb(255 244 224 / .95) 0%, rgb(255 226 200 / .55) 38%, transparent 70%);
  filter: blur(1px);
}
.dark .st-hero__sun { background: radial-gradient(circle, rgb(226 232 240 / .55) 0%, rgb(148 163 184 / .2) 40%, transparent 70%); }
.st-hero__birds {
  position: absolute;
  right: 20%;
  top: 26%;
  width: 110px;
  height: 40px;
  fill: none;
  stroke: rgb(51 65 85 / .55);
  stroke-width: 1.4;
  stroke-linecap: round;
}
.st-hero__mountains {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 0;
  width: 100%;
  height: 88%;
}
.st-hero__mountains .m-far { fill: rgb(140 166 203 / .55); }
.st-hero__mountains .m-snow { fill: rgb(255 255 255 / .72); }
.st-hero__mountains .m-mid { fill: rgb(103 134 178 / .6); }
.st-hero__mountains .m-near { fill: rgb(62 92 138 / .68); }
.dark .st-hero__mountains .m-far { fill: rgb(71 95 138 / .5); }
.dark .st-hero__mountains .m-snow { fill: rgb(226 232 240 / .28); }
.dark .st-hero__mountains .m-mid { fill: rgb(38 60 96 / .7); }
.dark .st-hero__mountains .m-near { fill: rgb(20 34 58 / .8); }
.st-hero__content {
  position: relative;
  z-index: 1;
  max-width: 40rem;
  padding-block: clamp(1.4rem, 4vw, 3rem);
}
.st-hero__eyebrow {
  font-size: .72rem;
  font-weight: 600;
  letter-spacing: .16em;
  color: #3c5a80;
}
.dark .st-hero__eyebrow { color: #9fb6d4; }
.st-hero__title {
  margin-top: .45rem;
  font-size: clamp(2rem, 4.4vw, 3.1rem);
  font-weight: 800;
  line-height: 1.1;
  letter-spacing: -.02em;
  color: #0b1a30;
}
.dark .st-hero__title { color: #f1f6fd; }
.st-hero__tagline {
  margin-top: .75rem;
  font-size: clamp(.95rem, 1.5vw, 1.08rem);
  font-weight: 700;
  color: #1c2f4a;
}
.dark .st-hero__tagline { color: #dbe6f4; }
.st-hero__lead {
  margin-top: .2rem;
  font-size: clamp(.86rem, 1.3vw, .98rem);
  color: #40597a;
}
.dark .st-hero__lead { color: #a9bdd6; }
.st-hero__actions {
  display: flex;
  flex-wrap: wrap;
  gap: .6rem;
  margin-top: 1.1rem;
}
.st-btn {
  display: inline-flex;
  align-items: center;
  gap: .4rem;
  padding: .52rem 1.1rem;
  border-radius: 999px;
  font-size: .84rem;
  font-weight: 600;
  line-height: 1.35;
  transition: transform .16s ease, box-shadow .16s ease, background-color .16s ease;
}
.st-btn svg { width: .9rem; height: .9rem; fill: none; stroke: currentColor; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; }
.st-btn--ink {
  background: #0f172a;
  color: #fff;
  box-shadow: 0 10px 20px -12px rgb(15 23 42 / .7);
}
.st-btn--ink:hover { background: #1e293b; transform: translateY(-1px); }
.dark .st-btn--ink { background: #f1f5f9; color: #0f172a; }
.st-btn--line {
  background: rgb(255 255 255 / .68);
  color: #14233a;
  border: 1px solid rgb(255 255 255 / .9);
}
.st-btn--line:hover { background: #fff; transform: translateY(-1px); }
.dark .st-btn--line { background: rgb(255 255 255 / .08); color: #e2e8f0; border-color: rgb(255 255 255 / .16); }
.st-btn:focus-visible { outline: 2px solid var(--primary); outline-offset: 2px; }
/* 实时在线人数（2026-12-21）：和「关于我」同款胶囊，只读不可点 */
.st-live {
  display: inline-flex;
  align-items: center;
  gap: .4rem;
  padding: .52rem 1.1rem;
  border-radius: 999px;
  font-size: .84rem;
  font-weight: 600;
  line-height: 1.35;
  font-variant-numeric: tabular-nums;
  color: #14233a;
  background: rgb(255 255 255 / .68);
  border: 1px solid rgb(255 255 255 / .9);
  cursor: default;
  user-select: none;
}
.dark .st-live { background: rgb(255 255 255 / .08); color: #e2e8f0; border-color: rgb(255 255 255 / .16); }
.st-live i {
  width: .45rem;
  height: .45rem;
  border-radius: 50%;
  background: #22c55e;
  box-shadow: 0 0 0 0 rgb(34 197 94 / .5);
  animation: st-live-pulse 2.4s ease-out infinite;
}
.st-live:not(.is-ready) i { background: #94a3b8; animation: none; }
@keyframes st-live-pulse {
  0% { box-shadow: 0 0 0 0 rgb(34 197 94 / .5); }
  70% { box-shadow: 0 0 0 .35rem rgb(34 197 94 / 0); }
  100% { box-shadow: 0 0 0 0 rgb(34 197 94 / 0); }
}

/* ============ 五格统计 ============ */
.st-stats {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: .75rem;
  margin: .9rem 0 0;
}
.st-stat {
  display: flex;
  align-items: center;
  gap: .65rem;
  padding: .72rem .8rem;
  background: var(--st-card);
  border: 1px solid var(--st-line);
  border-radius: .9rem;
  box-shadow: var(--st-shadow);
}
.st-stat__icon {
  flex: none;
  display: grid;
  place-items: center;
  width: 2.15rem;
  height: 2.15rem;
  border-radius: .65rem;
}
.st-stat__icon svg { width: 1.05rem; height: 1.05rem; fill: none; stroke: currentColor; stroke-width: 1.7; stroke-linecap: round; stroke-linejoin: round; }
.st-stat__text { min-width: 0; }
.st-stat dd {
  margin: 0;
  font-size: clamp(.98rem, 1.5vw, 1.22rem);
  font-weight: 750;
  line-height: 1.15;
  font-variant-numeric: tabular-nums;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.st-stat dt { margin-top: .1rem; font-size: .68rem; color: var(--st-muted); }

/* ============ 主体两栏 ============ */
.st-columns {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 304px;
  gap: 1.25rem;
  align-items: start;
  margin-top: 1.35rem;
}
.st-columns.is-listing { margin-top: .5rem; }
.st-main { min-width: 0; }
.st-side { display: grid; gap: 1rem; min-width: 0; }

.st-sec-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: .6rem;
  margin-bottom: .75rem;
}
.st-sec-head--wrap { flex-wrap: wrap; }
.st-sec-title {
  display: inline-flex;
  align-items: center;
  gap: .42rem;
  font-size: 1.02rem;
  font-weight: 750;
  color: var(--st-ink);
}
.st-sec-ico {
  width: 1.05rem;
  height: 1.05rem;
  flex: none;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.7;
  stroke-linecap: round;
  stroke-linejoin: round;
  color: var(--st-sub);
}
.st-sec-ico--star { color: #f59e0b; fill: #fbbf24; stroke: #f59e0b; }
.st-more { font-size: .74rem; font-weight: 600; color: var(--st-sub); white-space: nowrap; transition: color .15s ease; }
.st-more:hover { color: hsl(var(--ph) 68% 46%); }
.st-count { font-size: .72rem; font-weight: 500; color: var(--st-muted); }

/* 精选封面卡 */
.st-feature-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: .95rem;
}
/* 卡宽 × (平移比例 + 缩放比例 / 2) < 50%，远卡外沿保留圆角和阴影。 */
.st-loop { position: relative; isolation: isolate; }
.st-stack {
  --near-x: 39%;
  --far-x: 49%;
  --spring: cubic-bezier(.22, 1.23, .36, 1);
  position: relative;
}
.st-stack.has-depth { --near-x: 30%; }
.st-stack__stage { display: grid; grid-template-columns: minmax(0, 1fr); touch-action: pan-y pinch-zoom; }
.st-stack__item {
  position: relative;
  grid-area: 1 / 1;
  justify-self: center;
  width: 56%;
  min-width: 0;
  border-radius: 1.15rem;
  transform: translateX(var(--x, 0%)) scale(var(--scale, 1));
  transition: transform .58s var(--spring), opacity .32s ease, box-shadow .38s ease;
}
.st-stack__item .st-card { height: 100%; border-radius: inherit; box-shadow: none; transition: filter .38s ease; }
.st-stack__item .st-card:hover { transform: none; }
.st-stack__item .st-card__cover { aspect-ratio: 16 / 9; }
.st-stack__item::after {
  content: '';
  position: absolute;
  inset: 0;
  pointer-events: none;
  border-radius: inherit;
  background: linear-gradient(var(--shade-dir, 90deg), transparent, rgb(15 23 42 / .35)), var(--st-card);
  opacity: var(--veil, 0);
  transition: opacity .35s ease;
}
.st-stack__item.is-center {
  z-index: 3;
  box-shadow: 0 3px 8px rgb(15 23 42 / .08), 0 16px 32px -14px rgb(15 23 42 / .32);
}
.st-stack__item.is-left { --x: calc(-1 * var(--near-x)); }
.st-stack__item.is-right { --x: var(--near-x); }
.st-stack__item.is-far-left { --x: calc(-1 * var(--far-x)); }
.st-stack__item.is-far-right { --x: var(--far-x); }
.st-stack__item:is(.is-right, .is-far-right) { --shade-dir: 270deg; }
.st-stack__item:is(.is-left, .is-right) {
  z-index: 2;
  --scale: .86;
  --veil: .21;
  box-shadow: 0 8px 24px -6px rgb(15 23 42 / .24);
}
.st-stack__item:is(.is-far-left, .is-far-right) {
  z-index: 1;
  --scale: .74;
  --veil: .43;
  box-shadow: 0 6px 18px -5px rgb(15 23 42 / .18);
}
.st-stack__item:is(.is-left, .is-right) .st-card { filter: saturate(.88) blur(.4px); }
.st-stack__item:is(.is-far-left, .is-far-right) .st-card { filter: saturate(.76) blur(1.2px); }
.st-stack.is-pair .is-center { --x: -12%; }
.st-stack.is-pair .is-right { --x: 38%; }
.st-stack__item.is-hidden { z-index: 0; pointer-events: none; --scale: .64; opacity: 0; }
@media (hover: hover) {
  .st-stack__item:has(.st-stack__hit:hover)::after { opacity: .08; }
}
.st-stack__hit {
  position: absolute;
  inset: 0;
  z-index: 3;
  padding: 0;
  border: 0;
  border-radius: inherit;
  background: transparent;
  cursor: pointer;
}
.st-stack__nav {
  position: absolute;
  top: 50%;
  z-index: 4;
  display: grid;
  place-items: center;
  width: 2.5rem;
  height: 2.5rem;
  padding: 0;
  border-radius: 999px;
  border: 1px solid var(--st-line);
  background: var(--st-card);
  background: color-mix(in srgb, var(--st-card) 87%, transparent);
  -webkit-backdrop-filter: blur(12px);
  backdrop-filter: blur(12px);
  color: var(--st-ink);
  box-shadow: 0 2px 9px rgb(15 23 42 / .14);
  transform: translateY(-50%);
  cursor: pointer;
  transition: transform .18s ease, background-color .18s ease, color .18s ease, border-color .18s ease;
}
.st-stack__nav.is-prev { left: .5rem; }
.st-stack__nav.is-next { right: .5rem; }
.st-stack__nav:hover { background: hsl(var(--ph) 68% 48%); border-color: transparent; color: #fff; transform: translateY(-50%) scale(1.06); }
.st-stack__nav:active { transform: translateY(-50%) scale(.96); }
.st-stack__nav:focus-visible { outline: 2px solid var(--primary); outline-offset: 2px; }
.st-stack__nav svg { width: 1.15rem; height: 1.15rem; fill: none; stroke: currentColor; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }
.st-loop__dots { display: flex; align-items: center; justify-content: center; margin-top: .7rem; }
.st-loop__dot {
  display: grid; place-items: center;
  width: 1.5rem; height: 1.75rem; padding: 0; border: 0; border-radius: 999px;
  background: transparent; cursor: pointer;
}
.st-loop__dot::before {
  content: ''; width: .42rem; height: .42rem; border-radius: inherit;
  background: var(--st-muted); opacity: .42;
  transition: width .25s ease, opacity .25s ease, background-color .25s ease;
}
.st-loop__dot.is-on::before { width: 1.15rem; opacity: 1; background: hsl(var(--ph) 78% 55%); }
.st-loop__dot:hover::before { opacity: 1; }
.st-loop__dot:focus-visible { outline: 2px solid hsl(var(--ph) 78% 55%); }
.st-loop__count { margin-left: .5rem; min-width: 7ch; font-size: .75rem; font-variant-numeric: tabular-nums; color: var(--st-sub); }
.st-card {
  display: flex;
  flex-direction: column;
  background: var(--st-card);
  border: 1px solid var(--st-line);
  border-radius: 1rem;
  box-shadow: var(--st-shadow);
  overflow: hidden;
  transition: transform .18s ease, box-shadow .18s ease;
}
.st-card:hover { transform: translateY(-2px); box-shadow: 0 2px 4px rgb(15 23 42 / .05), 0 18px 30px -24px rgb(15 23 42 / .45); }
.st-card__cover {
  position: relative;
  display: block;
  aspect-ratio: 16 / 9.6;
  overflow: hidden;
  background: var(--st-soft);
}
.st-card__cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  transition: transform .4s ease;
}
.st-card:hover .st-card__cover img { transform: scale(1.035); }
.st-fallback {
  display: grid;
  place-items: center;
  width: 100%;
  height: 100%;
  font-size: .78rem;
  font-weight: 700;
  text-align: center;
  padding: .25rem;
  overflow: hidden;
}
.st-fallback--lg { font-size: 1.05rem; }
.st-badge {
  position: absolute;
  display: inline-flex;
  align-items: center;
  gap: .18rem;
  padding: .16rem .5rem;
  border-radius: .38rem;
  font-size: .64rem;
  font-weight: 650;
  line-height: 1.4;
}
.st-badge--cat { top: .55rem; left: .55rem; color: #fff; }
.st-badge--pin {
  top: .55rem;
  right: .55rem;
  background: rgb(15 23 42 / .62);
  color: #fdba74;
  -webkit-backdrop-filter: blur(6px);
  backdrop-filter: blur(6px);
}
.st-badge--pin svg { width: .72rem; height: .72rem; fill: #fb923c; stroke: none; }
.st-card__body {
  display: flex;
  flex-direction: column;
  flex: 1;
  padding: .8rem .9rem .85rem;
}
.st-card h3 {
  font-size: .95rem;
  font-weight: 700;
  line-height: 1.42;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.st-card h3 a:hover { color: hsl(var(--ph) 68% 46%); }
.st-card__excerpt {
  margin-top: .35rem;
  font-size: .78rem;
  line-height: 1.6;
  color: var(--st-sub);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.st-card__meta {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: .5rem;
  margin-top: auto;
  padding-top: .75rem;
}
.st-meta-item {
  display: inline-flex;
  align-items: center;
  gap: .28rem;
  font-size: .69rem;
  color: var(--st-muted);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.st-meta-item svg { width: .82rem; height: .82rem; flex: none; fill: none; stroke: currentColor; stroke-width: 1.6; stroke-linecap: round; stroke-linejoin: round; }
.st-arrow {
  flex: none;
  display: grid;
  place-items: center;
  width: 1.75rem;
  height: 1.75rem;
  border-radius: 999px;
  border: 1px solid var(--st-line);
  color: var(--st-sub);
  background: var(--st-card);
  transition: background-color .16s ease, color .16s ease, border-color .16s ease;
}
.st-arrow svg { width: .85rem; height: .85rem; fill: none; stroke: currentColor; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; }
.st-card:hover .st-arrow, .st-row:hover .st-arrow { background: hsl(var(--ph) 68% 48%); border-color: transparent; color: #fff; }

/* 最近更新 */
.st-latest { margin-top: 1.55rem; }
.st-panel {
  background: var(--st-card);
  border: 1px solid var(--st-line);
  border-radius: 1rem;
  box-shadow: var(--st-shadow);
  padding: .35rem 1.1rem;
}
.st-row {
  display: flex;
  align-items: center;
  gap: .9rem;
  padding: .8rem 0;
}
.st-row + .st-row { border-top: 1px solid var(--st-line); }
.st-row__thumb {
  flex: none;
  width: 7.2rem;
  aspect-ratio: 16 / 10;
  border-radius: .6rem;
  overflow: hidden;
  background: var(--st-soft);
  display: block;
}
.st-row__thumb img { width: 100%; height: 100%; object-fit: cover; display: block; }
.st-row__body { flex: 1; min-width: 0; }
.st-row__body h3 {
  font-size: .92rem;
  font-weight: 700;
  line-height: 1.4;
  display: -webkit-box;
  -webkit-line-clamp: 1;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.st-row__body h3 a:hover { color: hsl(var(--ph) 68% 46%); }
.st-row__body p {
  margin-top: .22rem;
  font-size: .76rem;
  line-height: 1.55;
  color: var(--st-sub);
  display: -webkit-box;
  -webkit-line-clamp: 1;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.st-row__meta {
  flex: none;
  display: grid;
  justify-items: end;
  gap: .12rem;
  font-size: .68rem;
  color: var(--st-muted);
  white-space: nowrap;
  font-variant-numeric: tabular-nums;
}
.st-latest__more {
  display: inline-flex;
  margin-top: .75rem;
  font-size: .76rem;
  font-weight: 600;
  color: hsl(var(--ph) 68% 44%);
}
.st-latest__more:hover { text-decoration: underline; }

/* 分类切换胶囊 */
.st-chips { display: flex; flex-wrap: wrap; gap: .35rem; }
.st-chip {
  padding: .24rem .68rem;
  border-radius: 999px;
  font-size: .72rem;
  font-weight: 550;
  color: var(--st-sub);
  background: transparent;
  border: 1px solid transparent;
  transition: background-color .15s ease, color .15s ease;
}
.st-chip:hover { color: var(--st-ink); background: var(--st-soft); }
.st-chip.is-on { background: #0f172a; color: #fff; font-weight: 650; }
.dark .st-chip.is-on { background: #e2e8f0; color: #0f172a; }

/* ============ 系列模块（右栏，学习统计下方） ============ */
.st-series-list { display: grid; gap: .15rem; }
.st-series-row {
  display: flex;
  align-items: center;
  gap: .65rem;
  padding: .45rem .1rem;
  border-radius: .6rem;
  transition: background-color .15s ease;
}
.st-series-row + .st-series-row { border-top: 1px solid var(--st-line); border-radius: 0; }
.st-series-row:hover { background: var(--st-soft); }
.st-series-row__thumb {
  flex: none;
  width: 4.6rem;
  aspect-ratio: 16 / 10;
  border-radius: .45rem;
  overflow: hidden;
  background: var(--st-soft);
  display: block;
}
.st-series-row__thumb img { width: 100%; height: 100%; object-fit: cover; display: block; transition: transform .35s ease; }
.st-series-row:hover .st-series-row__thumb img { transform: scale(1.05); }
.st-series-row__text { flex: 1; min-width: 0; display: grid; gap: .08rem; }
.st-series-row__title {
  display: flex;
  align-items: center;
  gap: .35rem;
  font-size: .86rem;
  font-weight: 700;
  color: var(--st-ink);
  min-width: 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.st-series-row__meta { font-size: .68rem; color: var(--st-muted); }
.st-series-row__desc {
  font-size: .72rem;
  line-height: 1.45;
  color: var(--st-sub);
  display: -webkit-box;
  -webkit-line-clamp: 1;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.st-series-row__arrow { flex: none; width: .95rem; height: .95rem; fill: none; stroke: var(--st-muted); stroke-width: 1.7; stroke-linecap: round; stroke-linejoin: round; transition: transform .15s ease, stroke .15s ease; }
.st-series-row:hover .st-series-row__arrow { stroke: hsl(var(--ph) 68% 46%); transform: translateX(2px); }
.st-series-pin {
  flex: none;
  display: inline-flex;
  align-items: center;
  padding: .06rem .38rem;
  border-radius: .32rem;
  font-size: .62rem;
  font-weight: 650;
  color: hsl(var(--ph) 68% 42%);
  background: hsl(var(--ph) 68% 50% / .12);
}
.dark .st-series-pin { color: hsl(var(--ph) 78% 72%); background: hsl(var(--ph) 68% 50% / .2); }
.st-badge--series {
  top: .55rem;
  left: .55rem;
  background: rgb(15 23 42 / .68);
  color: #fff;
  -webkit-backdrop-filter: blur(6px);
  backdrop-filter: blur(6px);
}

/* 所有文章列表态：系列置顶成一组 + 卡内展开成员 */
.st-series-block {
  display: grid;
  gap: .6rem;
  padding: .75rem 0 .9rem;
  margin-bottom: .35rem;
  border-bottom: 1px solid var(--st-line);
}
.st-series-item {
  background: var(--st-soft);
  border: 1px solid var(--st-line);
  border-radius: .85rem;
  padding: .65rem .75rem;
}
.st-series-item__head { display: flex; align-items: center; gap: .7rem; }
.st-series-item__main { flex: 1; min-width: 0; display: flex; align-items: center; gap: .75rem; }
.st-series-item__thumb {
  flex: none;
  width: 5.4rem;
  aspect-ratio: 16 / 10;
  border-radius: .55rem;
  overflow: hidden;
  background: var(--st-card);
  display: block;
}
.st-series-item__thumb img { width: 100%; height: 100%; object-fit: cover; display: block; }
.st-series-item__text { min-width: 0; display: grid; gap: .12rem; }
.st-series-item__title { display: flex; align-items: center; gap: .35rem; font-size: .9rem; font-weight: 700; color: var(--st-ink); }
.st-series-item__meta { font-size: .7rem; color: var(--st-muted); }
.st-series-item__desc {
  font-size: .75rem;
  line-height: 1.5;
  color: var(--st-sub);
  display: -webkit-box;
  -webkit-line-clamp: 1;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.st-series-toggle {
  flex: none;
  display: inline-flex;
  align-items: center;
  gap: .25rem;
  padding: .3rem .7rem;
  border-radius: 999px;
  border: 1px solid var(--st-line);
  background: var(--st-card);
  color: var(--st-sub);
  font-size: .72rem;
  font-weight: 600;
  white-space: nowrap;
  transition: color .15s ease, border-color .15s ease;
}
.st-series-toggle:hover { color: hsl(var(--ph) 68% 46%); border-color: hsl(var(--ph) 68% 50% / .5); }
.st-series-toggle svg { width: .78rem; height: .78rem; fill: none; stroke: currentColor; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; transition: transform .18s ease; }
.st-series-toggle svg.is-open { transform: rotate(180deg); }
.st-series-members {
  margin-top: .6rem;
  padding-top: .5rem;
  border-top: 1px dashed var(--st-line);
  display: grid;
  gap: .1rem;
}
.st-series-member {
  display: flex;
  align-items: center;
  gap: .6rem;
  padding: .4rem .2rem;
  border-radius: .5rem;
  transition: background-color .15s ease;
}
.st-series-member:hover { background: var(--st-card); }
.st-series-member__no { flex: none; font-size: .68rem; font-variant-numeric: tabular-nums; color: var(--st-muted); }
.st-series-member__title { flex: 1; min-width: 0; font-size: .82rem; font-weight: 550; color: var(--st-ink); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.st-series-member:hover .st-series-member__title { color: hsl(var(--ph) 68% 46%); }
.st-series-member__date { flex: none; font-size: .68rem; color: var(--st-muted); font-variant-numeric: tabular-nums; }
.st-series-members__hint { padding: .5rem .2rem; font-size: .76rem; color: var(--st-muted); }

/* 空白 / 骨架 */
.st-blank {
  padding: 1.6rem 1rem;
  text-align: center;
  font-size: .82rem;
  color: var(--st-muted);
  background: var(--st-card);
  border: 1px dashed var(--st-line);
  border-radius: 1rem;
}
.st-blank--inner { border: 0; background: transparent; }
.st-list { display: grid; }
.st-skel-row { height: 4.7rem; border-radius: .75rem; margin: .55rem 0; background: var(--st-soft); animation: stPulse 1.5s ease-in-out infinite; }
.st-skel-card { aspect-ratio: 4 / 3.6; border-radius: 1rem; background: var(--st-soft); animation: stPulse 1.5s ease-in-out infinite; }
@keyframes stPulse { 0%, 100% { opacity: .5; } 50% { opacity: .9; } }

/* ============ 右栏 ============ */
.st-side-card {
  background: var(--st-card);
  border: 1px solid var(--st-line);
  border-radius: 1rem;
  box-shadow: var(--st-shadow);
  padding: 1rem 1.05rem 1.1rem;
}
.st-side-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: .5rem;
  margin-bottom: .7rem;
}
.st-side-head h3 {
  display: inline-flex;
  align-items: center;
  gap: .38rem;
  font-size: .9rem;
  font-weight: 700;
  color: var(--st-ink);
}
.st-side-note { font-size: .68rem; color: var(--st-muted); white-space: nowrap; font-variant-numeric: tabular-nums; }

.st-tags { display: flex; flex-wrap: wrap; gap: .42rem; }
.st-tag {
  padding: .26rem .62rem;
  border-radius: .55rem;
  background: var(--st-soft);
  color: #334155;
  font-size: .74rem;
  line-height: 1.4;
  max-width: 100%;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  transition: background-color .15s ease, color .15s ease;
}
.st-tag:hover { background: hsl(var(--ph) 68% 47%); color: #fff; }
.dark .st-tag { color: #cbd5e1; background: rgb(255 255 255 / .07); }

/* 学习统计热力图：GitHub 风格（16 列 × 7 行）+ 截图同款绿色阶梯 */
.st-heat {
  display: flex;
  gap: 3px;
}
.st-heat__col {
  flex: 1;
  display: grid;
  grid-template-rows: repeat(7, 1fr);
  gap: 3px;
  min-width: 0;
}
.st-heat__cell {
  width: 100%;
  aspect-ratio: 1;
  border-radius: 3px;
  background: #e3eaf2;
  display: block;
}
.st-heat__cell.is-empty { background: transparent; }
.st-heat__cell[data-level='1'] { background: #c6ecd7; }
.st-heat__cell[data-level='2'] { background: #8cdcb4; }
.st-heat__cell[data-level='3'] { background: #45c08a; }
.st-heat__cell[data-level='4'] { background: #1f9d63; }
.dark .st-heat__cell { background: rgb(255 255 255 / .07); }
.dark .st-heat__cell.is-empty { background: transparent; }
.dark .st-heat__cell[data-level='1'] { background: #14532d; }
.dark .st-heat__cell[data-level='2'] { background: #166534; }
.dark .st-heat__cell[data-level='3'] { background: #16a34a; }
.dark .st-heat__cell[data-level='4'] { background: #22c55e; }
.st-heat-legend {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 3px;
  margin-top: .45rem;
  font-size: .62rem;
  color: var(--st-muted);
}
.st-heat-legend .st-heat__cell { width: .6rem; height: .6rem; aspect-ratio: auto; }
.st-heat-legend span { margin-inline: .15rem; }
.st-heat-stats {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: .4rem;
  margin: .8rem 0 0;
  padding-top: .75rem;
  border-top: 1px solid var(--st-line);
  text-align: center;
}
.st-heat-stats dd { margin: 0; font-size: 1rem; font-weight: 750; line-height: 1.2; font-variant-numeric: tabular-nums; }
.st-heat-stats dt { margin-top: .12rem; font-size: .66rem; color: var(--st-muted); }

/* 激励卡 */
.st-promo {
  display: flex;
  align-items: center;
  gap: .7rem;
  padding: 1rem;
  border-radius: 1rem;
  background: linear-gradient(135deg, #1e3a8a 0%, #2563eb 55%, #3b82f6 100%);
  color: #fff;
  box-shadow: 0 14px 28px -20px rgb(30 64 175 / .8);
  transition: transform .18s ease;
}
.st-promo:hover { transform: translateY(-2px); }
.st-promo__icon {
  flex: none;
  display: grid;
  place-items: center;
  width: 2.3rem;
  height: 2.3rem;
  border-radius: .75rem;
  background: rgb(255 255 255 / .16);
}
.st-promo__icon svg { width: 1.25rem; height: 1.25rem; fill: none; stroke: #fff; stroke-width: 1.6; stroke-linecap: round; stroke-linejoin: round; }
.st-promo__text { flex: 1; min-width: 0; display: grid; gap: .18rem; }
.st-promo__text strong { font-size: .88rem; font-weight: 700; }
.st-promo__text span { font-size: .7rem; line-height: 1.5; color: rgb(219 234 254 / .92); }
.st-promo__arrow {
  flex: none;
  display: grid;
  place-items: center;
  width: 1.7rem;
  height: 1.7rem;
  border-radius: 999px;
  border: 1px solid rgb(255 255 255 / .45);
}
.st-promo__arrow svg { width: .82rem; height: .82rem; fill: none; stroke: #fff; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; }

@media (prefers-reduced-motion: reduce) {
  .st-skel-row, .st-skel-card { animation: none; }
  .st-card, .st-btn, .st-promo, .st-card__cover img { transition: none; }
  .st-live i { animation: none; }
  .st-stack__item, .st-stack__item::after, .st-stack__item .st-card,
  .st-stack__nav, .st-loop__dot::before { transition: none; }
}

/* ============ 响应式 ============ */
@media (max-width: 1023px) {
  .st-columns { grid-template-columns: minmax(0, 1fr); }
  .st-side { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .st-series-side { grid-column: 1 / -1; }
  .st-promo { grid-column: 1 / -1; }
}
@media (max-width: 760px) {
  .st-stats { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .st-stats > :last-child { grid-column: 1 / -1; }
  .st-feature-grid { grid-template-columns: minmax(0, 1fr); }
  .st-stack { --near-x: 24%; --far-x: 30.5%; }
  .st-stack.has-depth { --near-x: 17%; }
  .st-stack__item { width: 72%; border-radius: 1rem; }
  .st-stack.is-pair .is-center { --x: -7%; }
  .st-stack.is-pair .is-right { --x: 24%; }
  .st-stack__nav { width: 2.25rem; height: 2.25rem; }
  .st-stack__nav.is-prev { left: 0; }
  .st-stack__nav.is-next { right: 0; }
  .st-loop__dot { width: min(1.5rem, 7vw); }
  .st-series-item__head { flex-wrap: wrap; }
  .st-series-toggle { margin-left: 6.15rem; }
  .st-row { flex-wrap: wrap; gap: .6rem .7rem; }
  .st-row__thumb { width: 5.4rem; }
  .st-row__meta { display: flex; gap: .5rem; width: 100%; padding-left: 6.1rem; justify-items: start; }
  .st-row > .st-arrow { display: none; }
  .st-side { grid-template-columns: minmax(0, 1fr); }
}
</style>
