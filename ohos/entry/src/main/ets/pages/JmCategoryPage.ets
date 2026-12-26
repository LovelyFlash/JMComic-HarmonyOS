// pages/JmCategoryPage.ets - 禁漫分类漫画分页（/categories/filter + 排序）- NavDestination
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { PageStateView } from '../components/feedback/PageStateView';
import { ComicPagination } from '../data/model/ComicPagination';
import { LoadMoreFooter } from '../components/feedback/LoadMoreFooter';
import { ComicRow } from '../components/comic/ComicRow';
import { NativeMaterial } from '../ui/material/NativeMaterial';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { Comic } from '../data/model/Comic';
import { JmApi } from '../data/api/JmApi';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { PageTitle } from '../components/PageTitle';

class SortOption {
  key: string = '';
  labelKey: string = '';
  constructor(key: string, labelKey: string) {
    this.key = key;
    this.labelKey = labelKey;
  }
}

@Builder
export function JmCategoryPageBuilder(name: string, param: object) {
  JmCategoryPage({ pageParam: param })
}

@Component
export struct JmCategoryPage {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  pageParam: object | undefined = undefined;
  slug: string = ''
  categoryTitle: string = ''
  @State sort: string = 'mr'
  /** LazyForEach 数据源必须固定实例；刷新只走 replaceAll/addAll/clearData */
  private dataSource: ArrayDataSource<Comic> = new ArrayDataSource<Comic>()
  /** 请求世代号：切换排序后，迟到的旧响应直接丢弃 */
  private requestSeq: number = 0
  @State loading: boolean = true
  @State appendFailed: boolean = false
  @State loadingMore: boolean = false
  @State error: string = ''
  @State currentPage: number = 1
  @State hasMore: boolean = false
  private pagination: ComicPagination = new ComicPagination()
  

  aboutToAppear(): void {
    if (this.pageParam !== undefined && this.pageParam !== null) {
      const params = this.pageParam as Record<string, Object>;
      this.slug = params['slug'] !== undefined && params['slug'] !== null ? String(params['slug']) : '';
      this.categoryTitle = params['title'] !== undefined && params['title'] !== null ? String(params['title']) : '';
      const order = params['order'] !== undefined && params['order'] !== null ? String(params['order']) : '';
      if (order.length > 0) {
        this.sort = order;
      }
    }
    this.loadPage(1, true);
  }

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

  async loadPage(page: number, replace: boolean): Promise<void> {
    const seq: number = replace ? ++this.requestSeq : this.requestSeq;
    if (replace) {
      this.appendFailed = false;
      this.loading = true;
      this.loadingMore = false;
      this.error = '';
    }
    try {
      const result = await JmApi.getCategoryComics(this.slug, this.sort, page);
      if (seq !== this.requestSeq) {
        return;
      }
      const fresh: Comic[] = this.pagination.accept(result.comics, result.total, replace);
      this.hasMore = this.pagination.hasMore;
      this.currentPage = page;
      if (replace) {
        this.dataSource.replaceAll(fresh);
      } else {
        this.dataSource.addAll(fresh);
      }
    } catch (e) {
      if (seq === this.requestSeq && replace) {
        this.error = String(e);
        this.dataSource.clearData();
      } else if (seq === this.requestSeq && !replace) {
        this.appendFailed = true;
      }
    } finally {
      if (seq === this.requestSeq && replace) {
        this.loading = false;
      }
    }
  }

  async loadMore(): Promise<void> {
    if (this.loadingMore || this.loading) return;
    if (!this.hasMore) return;
    const seq: number = this.requestSeq;
    this.appendFailed = false;
    this.loadingMore = true;
    try {
      await this.loadPage(this.currentPage + 1, false);
    } finally {
      if (seq === this.requestSeq) {
        this.loadingMore = false;
      }
    }
  }

  private changeSort(key: string): void {
    if (this.sort === key) {
      return;
    }
    this.sort = key;
    this.loadPage(1, true);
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
    this.changeSort(sorts[index].key);
  }

  @Builder
  pageTitle() {
    PageTitle({ title: this.categoryTitle, topAvoid: this.topAvoid }) {
      this.sortMenu()
    }
  }

  @Builder
  sortMenu() {
    Row() {
      Select(this.sortOptions())
        .selected(this.sortIndex())
        .value(this.currentSortLabel())
        .font({ size: 14 })
        .fontColor($r('app.color.text_secondary'))
        .selectedOptionBgColor($r('app.color.bg_fill'))
        .selectedOptionFontColor($r('app.color.text_primary'))
        .selectedOptionFont({ weight: FontWeight.Bold })
        .optionFontColor($r('app.color.text_primary'))
        .menuBackgroundColor($r('app.color.bg_elevated'))
        .menuAlign(MenuAlignType.END)
        .height(28)
        .constraintSize({ maxWidth: 120 })
        .onSelect((index: number) => {
          this.selectSort(index);
        })
    }
    .height(56)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  comicRows() {
    List({ space: 1 }) {
      LazyForEach(this.dataSource, (comic: Comic) => {
        ListItem() {
          ComicRow({
            comicId: comic.id, coverUrl: comic.coverUrl, title: comic.title, author: comic.author,
            onOpen: () => { NavUtil.openJmComic(comic.id, comic.title); }
          })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .id('jmCategoryComic' + comic.id)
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
    // 标题栏为 STACK 悬浮层：列表内容从状态栏下方 + 标题栏高度之后开始
    .contentStartOffset(this.topAvoid + 56)
    .contentEndOffset(32)
    .divider({ strokeWidth: 0.5, color: $r('app.color.divider') })
    .edgeEffect(EdgeEffect.Spring)
    .onReachEnd(() => { if (!this.appendFailed) { void this.loadMore(); } })
    .id('jmCategoryComicRows')
  }

  build() {
    NavDestination() {
      
        Column({ space: 0 }) {
          if (this.loading || this.error.length > 0 || this.dataSource.totalCount() === 0) {
            PageStateView({
              busy: this.loading, errorText: this.error,
              onRetry: () => { void this.loadPage(1, true); }
            }).layoutWeight(1)
          } else {
            this.comicRows()
          }
        }
        .width('100%').height('100%')

      
    }

    .title({ builder: this.pageTitle(), height: this.topAvoid * 2 + 56 }, {
      barStyle: BarStyle.STACK,
      scrollEffectOptions: {
        scrollEffectType: ScrollEffectType.GRADUAL_BLUR
      },
      systemMaterial: NativeMaterial.title()
    })
    .hideTitleBar(false)
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
