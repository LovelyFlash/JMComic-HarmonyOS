import { LengthMetrics } from '@kit.ArkUI';
import { NativeMaterial } from '../ui/material/NativeMaterial';
import { SearchTitle, SEARCH_TITLE_EDGE_MARGIN } from '../components/SearchTitle';
// pages/SearchPage.ets - 搜索页（禁漫 JM-only + 7 种排序 + 按查询快照分页）- NavDestination
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { PageStateView } from '../components/feedback/PageStateView';
import { ComicPagination, SearchQuery } from '../data/model/ComicPagination';
import { LoadMoreFooter } from '../components/feedback/LoadMoreFooter';
import { ComicRow } from '../components/comic/ComicRow';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { Comic } from '../data/model/Comic';
import { JmApi } from '../data/api/JmApi';
import { Settings } from '../data/preferences/Settings';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { SearchBar } from '../components/SearchBar';

class SortOption {
  key: string = '';
  labelKey: string = '';
  constructor(key: string, labelKey: string) {
    this.key = key;
    this.labelKey = labelKey;
  }
}

@Builder
export function SearchPageBuilder(name: string, param: object) {
  SearchPage({ pageParam: param })
}

@Component
export struct SearchPage {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  pageParam: object | undefined = undefined;
  @State keyword: string = ''
  /** LazyForEach 数据源必须固定实例；刷新只走 replaceAll/clearData/addAll */
  private dataSource: ArrayDataSource<Comic> = new ArrayDataSource<Comic>()
  @State itemCount: number = 0
  /** 请求世代号：新搜索/排序后，迟到的旧响应直接丢弃 */
  private requestSeq: number = 0
  private submitted: SearchQuery = new SearchQuery('', 'mr')
  @State loading: boolean = false
  @State appendFailed: boolean = false
  @State loadingMore: boolean = false
  @State error: string = ''
  @State currentPage: number = 1
  @State hasMore: boolean = false
  private pagination: ComicPagination = new ComicPagination()
  @State searched: boolean = false
  @State sort: string = 'mr'
  

  private makeSorts(): SortOption[] {
    const list: SortOption[] = [];
    list.push(new SortOption('mr', 'order_mr'));
    list.push(new SortOption('mv', 'order_mv'));
    list.push(new SortOption('mv_m', 'order_mv_m'));
    list.push(new SortOption('mv_w', 'order_mv_w'));
    list.push(new SortOption('mv_t', 'order_mv_t'));
    list.push(new SortOption('mp', 'order_mp'));
    list.push(new SortOption('tf', 'order_tf'));
    return list;
  }

  private sortOptions(): SelectOption[] {
    const sorts: SortOption[] = this.makeSorts();
    const opts: SelectOption[] = [];
    for (let i = 0; i < sorts.length; i++) {
      opts.push({ value: Translations.t(sorts[i].labelKey) });
    }
    return opts;
  }

  private sortIndex(): number {
    const sorts: SortOption[] = this.makeSorts();
    for (let i = 0; i < sorts.length; i++) {
      if (sorts[i].key === this.sort) {
        return i;
      }
    }
    return 0;
  }

  private currentSortLabel(): string {
    const sorts: SortOption[] = this.makeSorts();
    const idx: number = this.sortIndex();
    return sorts.length > 0 ? Translations.t(sorts[idx].labelKey) : '';
  }

  private selectSort(index: number): void {
    const sorts: SortOption[] = this.makeSorts();
    if (index < 0 || index >= sorts.length) {
      return;
    }
    const key: string = sorts[index].key;
    if (this.sort !== key) {
      this.sort = key;
      if (this.keyword.length > 0) {
        this.doSearch();
      }
    }
  }

  aboutToAppear(): void {
    if (this.pageParam !== undefined && this.pageParam !== null) {
      const params = this.pageParam as Record<string, Object>;
      const kw = params['keyword'] !== undefined && params['keyword'] !== null ? String(params['keyword']) : '';
      const srt = params['sort'] !== undefined && params['sort'] !== null ? String(params['sort']) : '';
      if (kw.length > 0) { this.keyword = kw; }
      if (srt.length > 0) { this.sort = srt; }
      if (kw.length > 0 || srt.length > 0) { this.doSearch(); }
    }
  }

  private async saveHistory(kw: string): Promise<void> {
    const raw = await Settings.getString('searchHistory', '');
    const parts = raw.length > 0 ? raw.split('|') : [];
    const filtered: string[] = [];
    filtered.push(kw);
    for (let i = 0; i < parts.length && filtered.length < 20; i++) {
      if (parts[i] !== kw && parts[i].length > 0) {
        filtered.push(parts[i]);
      }
    }
    await Settings.putString('searchHistory', filtered.join('|'));
  }

  async doSearch(query: SearchQuery = new SearchQuery(this.keyword, this.sort)): Promise<void> {
    if (query.keyword.length === 0) {
      return;
    }
    this.submitted = query;
    this.appendFailed = false;
    this.hasMore = false;
    const seq: number = ++this.requestSeq;
    this.loading = true;
    this.loadingMore = false;
    this.error = '';
    this.dataSource.clearData();
    this.itemCount = 0;
    this.currentPage = 1;
    this.searched = true;
    this.saveHistory(query.keyword);
    // 纯数字关键词按漫画 ID 处理：命中直接进入详情页，未命中回退为关键词搜索
    if (/^\d+$/.test(query.keyword)) {
      try {
        const comic: Comic = await JmApi.getComicInfo(query.keyword);
        if (seq !== this.requestSeq) {
          return;
        }
        if (comic.id.length > 0 && comic.title.length > 0 && comic.title !== Translations.t('unknown')) {
          this.loading = false;
          const param: Record<string, Object> = {
            'comicId': comic.id, 'title': comic.title, 'source': comic.source
          };
          NavUtil.replace('comicDetail', param);
          return;
        }
      } catch (e) {
        // ID 不存在或请求失败 → 回退关键词搜索
      }
    }
    try {
      if (seq !== this.requestSeq) {
        return;
      }
      await this.loadPage(1, true, seq);
    } catch (e) {
      if (seq === this.requestSeq) {
        this.error = String(e);
      }
    }
    if (seq === this.requestSeq) {
      this.loading = false;
    }
  }

  async loadPage(page: number, replace: boolean, seq: number): Promise<void> {
    const result = await JmApi.search(this.submitted.keyword, page, this.submitted.sort);
    if (seq !== this.requestSeq) {
      return;
    }
    const fresh: Comic[] = this.pagination.accept(result.comics, result.total, replace);
    this.hasMore = this.pagination.hasMore;
    this.currentPage = page;
    if (replace) {
      this.dataSource.replaceAll(fresh);
      this.itemCount = fresh.length;
    } else {
      this.dataSource.addAll(fresh);
      this.itemCount += fresh.length;
    }
  }

  async loadMore(): Promise<void> {
    if (this.loadingMore || this.loading) return;
    if (!this.hasMore) return;
    const seq: number = this.requestSeq;
    this.appendFailed = false;
    this.loadingMore = true;
    try {
      await this.loadPage(this.currentPage + 1, false, seq);
    } catch (e) {
      if (seq === this.requestSeq) {
        this.appendFailed = true;
      }
    }
    if (seq === this.requestSeq) {
      this.loadingMore = false;
    }
  }

  @Builder
  results() {
    if (this.loading) {
      PageStateView({ busy: true }).layoutWeight(1)
    } else if (this.error.length > 0) {
      PageStateView({
        errorText: this.error,
        onRetry: () => { void this.doSearch(this.submitted); }
      }).layoutWeight(1).id('resultsError')
    } else if (!this.searched) {
      PageStateView({ hint: Translations.t('search_hint') }).layoutWeight(1).id('resultsHint')
    } else if (this.itemCount === 0) {
      PageStateView().layoutWeight(1).id('resultsEmpty')
    } else {
      List({ space: 1 }) {
        LazyForEach(this.dataSource, (comic: Comic) => {
          ListItem() {
            ComicRow({
              comicId: comic.id, coverUrl: comic.coverUrl, title: comic.title, author: comic.author,
              onOpen: () => { NavUtil.openJmComic(comic.id, comic.title); }
            })
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          .id('searchComic' + comic.id)
        }, (comic: Comic) => comic.id)

        ListItem() {
          LoadMoreFooter({
            busy: this.loadingMore, hasMore: this.hasMore, failed: this.appendFailed,
            onLoad: () => { void this.loadMore(); }
          })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .layoutWeight(1)
      .contentStartOffset(this.topAvoid + 56)
      .contentEndOffset(32)
      .divider({ strokeWidth: 0.5, color: $r('app.color.divider') })
      .edgeEffect(EdgeEffect.Spring)
      .onReachEnd(() => { if (!this.appendFailed) { void this.loadMore(); } })
      .id('resultsList')

    }
  }

  @Builder
  searchTitle() {
    SearchTitle({ topAvoid: this.topAvoid }) {
      SearchBar({
        editable: true,
        inTitleBar: true,
        text: this.keyword,
        placeholder: Translations.t('search_hint'),
        showClear: this.keyword.length > 0,
        itemId: 'searchInput',
        showSortSelect: true,
        sortOptions: this.sortOptions(),
        sortIndex: this.sortIndex(),
        sortLabel: this.currentSortLabel(),
        onSortSelect: (index: number) => { this.selectSort(index); },
        onTextChange: (value: string) => { this.keyword = value; },
        onSubmit: () => { this.doSearch(); },
        onClear: () => {
          this.requestSeq++;
          this.hasMore = false;
          this.appendFailed = false;
          this.loading = false;
          this.loadingMore = false;
          this.keyword = '';
          this.dataSource.clearData();
          this.itemCount = 0;
          this.searched = false;
        }
      })
    }
  }

  build() {
    NavDestination() {
      
        Column({ space: 0 }) {
          this.results()
        }
        .width('100%').height('100%')

      
    }

    .title({ builder: this.searchTitle(), height: this.topAvoid * 2 + 56 }, {
      barStyle: BarStyle.STACK,
      scrollEffectOptions: {
        scrollEffectType: ScrollEffectType.GRADUAL_BLUR
      },
      backgroundColor: Color.Transparent,
      systemMaterial: NativeMaterial.title(true),
      paddingStart: LengthMetrics.vp(SEARCH_TITLE_EDGE_MARGIN)
    })
    .hideBackButton(false)
    .hideTitleBar(false)
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
