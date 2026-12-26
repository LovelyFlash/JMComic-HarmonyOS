import { NativeMaterial } from '../ui/material/NativeMaterial';
// pages/JmPromotePage.ets - 禁漫主页分区漫画分页（/promote_list）- NavDestination
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { PageStateView } from '../components/feedback/PageStateView';
import { ComicPagination } from '../data/model/ComicPagination';
import { LoadMoreFooter } from '../components/feedback/LoadMoreFooter';
import { ComicRow } from '../components/comic/ComicRow';
import { NavUtil } from '../common/NavUtil';
import { Comic } from '../data/model/Comic';
import { JmApi } from '../data/api/JmApi';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { PageTitle } from '../components/PageTitle';

@Builder
export function JmPromotePageBuilder(name: string, param: object) {
  JmPromotePage({ pageParam: param })
}

@Component
export struct JmPromotePage {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  pageParam: object | undefined = undefined;
  promoteId: string = '';
  promoteTitle: string = ''
  /** LazyForEach 数据源必须固定实例；刷新只走 replaceAll/addAll/clearData */
  private dataSource: ArrayDataSource<Comic> = new ArrayDataSource<Comic>()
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
      this.promoteId = params['id'] !== undefined && params['id'] !== null ? String(params['id']) : '';
      this.promoteTitle = params['title'] !== undefined && params['title'] !== null ? String(params['title']) : '';
    }
    this.loadPage(1, true);
  }

  async loadPage(page: number, replace: boolean): Promise<void> {
    if (replace) {
      this.appendFailed = false;
      this.loading = true;
      this.error = '';
    }
    try {
      const result = await JmApi.getPromoteList(this.promoteId, page);
      const fresh: Comic[] = this.pagination.accept(result.comics, result.total, replace);
      this.hasMore = this.pagination.hasMore;
      this.currentPage = page;
      if (replace) {
        this.dataSource.replaceAll(fresh);
      } else {
        this.dataSource.addAll(fresh);
      }
    } catch (e) {
      if (replace) {
        this.error = String(e);
        this.dataSource.clearData();
      } else {
        this.appendFailed = true;
      }
    }
    if (replace) {
      this.loading = false;
    }
  }

  async loadMore(): Promise<void> {
    if (this.loadingMore || this.loading) return;
    if (!this.hasMore) return;
    this.appendFailed = false;
    this.loadingMore = true;
    try {
      await this.loadPage(this.currentPage + 1, false);
    } finally {
      this.loadingMore = false;
    }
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
        .id('jmPromoteComic' + comic.id)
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
    .id('jmPromoteComicRows')
  }

  @Builder
  pageTitle() {
    PageTitle({ title: this.promoteTitle, topAvoid: this.topAvoid })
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
      backgroundColor: Color.Transparent,
      systemMaterial: NativeMaterial.title(true)
    })
    .hideTitleBar(false)
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
