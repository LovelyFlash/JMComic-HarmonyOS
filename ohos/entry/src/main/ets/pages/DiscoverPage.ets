// pages/DiscoverPage.ets - 发现页（禁漫主页分区 + 最新 双模式）
import { ThemePalette } from '../ui/theme/ThemePalette';
import { LoadMoreFooter } from '../components/feedback/LoadMoreFooter';
import { ComicRow } from '../components/comic/ComicRow';
import { uiMaterial } from '@kit.ArkUI';
import { NativeMaterial } from '../ui/material/NativeMaterial';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { Comic } from '../data/model/Comic';
import { JmApi, JmHomeSection } from '../data/api/JmApi';
import { ShelfTile } from '../components/comic/ShelfTile';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { ListCache } from '../data/cache/ListCache';
import { SymbolGlyphModifier } from '@kit.ArkUI';

@Component
export struct DiscoverPage {
  private segmentMaterial: uiMaterial.Material | undefined = NativeMaterial.title();
  @State homeStale: string = ''
  @State latestStale: string = ''
  private requestedLatest: boolean = false;
  @State mode: number = 0
  // 主页模式
  @State homeSource: ArrayDataSource<JmHomeSection> = new ArrayDataSource<JmHomeSection>()
  @State homeLoading: boolean = false
  @State homeError: string = ''
  @State homeRefreshing: boolean = false
  // 最新模式
  @State latestSource: ArrayDataSource<Comic> = new ArrayDataSource<Comic>()
  @State loading: boolean = false
  @State appendFailed: boolean = false
  @State loadingMore: boolean = false
  @State refreshing: boolean = false
  @State error: string = ''
  @State page: number = 1
  @State hasMore: boolean = true
  
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0

  aboutToAppear(): void {
    // 首帧先进入加载态：避免 LazyForEach 先绑定空数据源，后续替换实例导致列表不刷新
    this.homeLoading = this.homeSource.totalCount() === 0;
    // 先展示本地缓存，再后台刷新主页数据
    this.restoreCachedContent().then(() => {
      this.loadHome();
    });
  }

  /** 恢复主页分区与「最新」首屏缓存 */
  private async restoreCachedContent(): Promise<void> {
    const home: JmHomeSection[] | null = await ListCache.loadHome();
    if (home !== null) {
      // LazyForEach 必须固定数据源实例，只更新内部数据
      this.homeSource.replaceAll(home);
      // 缓存已可展示：结束首屏加载态，网络刷新在后台进行
      this.homeLoading = false;
    }
    const latest: Comic[] | null = await ListCache.loadLatest();
    if (latest !== null) {
      this.latestSource.replaceAll(latest);
      this.loading = false;
      this.page = 1;
      this.hasMore = true;
    }
  }

  private switchMode(idx: number): void {
    if (this.mode === idx) {
      return;
    }
    this.mode = idx;
    if (idx === 0 && this.homeSource.totalCount() === 0 && !this.homeLoading) {
      this.loadHome();
    } else if (idx === 1 && (!this.requestedLatest || this.latestSource.totalCount() === 0) && !this.loading) {
      this.loadLatest(true);
    }
  }

  private async cachedMessage(latest: boolean): Promise<string> {
    const saved: number = await ListCache.savedAt(latest);
    const hint: string = Translations.t('stale_cache');
    return saved > 0 ? hint + ' · ' + Translations.t('last_sync') + new Date(saved).toLocaleString() : hint;
  }

  @Builder
  cacheNotice(message: string) {
    ListItem() {
      Text(message)
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }

  private async loadHome(): Promise<void> {
    this.homeLoading = this.homeSource.totalCount() === 0;
    this.homeError = '';
    this.homeStale = '';
    try {
      const sections: JmHomeSection[] = await JmApi.getHomePage();
      // 固定数据源实例：replaceAll 触发 LazyForEach 全量刷新
      this.homeSource.replaceAll(sections);
      ListCache.saveHome(sections).catch((e: Object) => {
        // 缓存写入失败不影响页面
      });
    } catch (e) {
      // 有缓存时保留列表，不切错误页
      if (this.homeSource.totalCount() === 0) {
        this.homeError = String(e);
      } else {
        this.homeStale = await this.cachedMessage(false);
      }
    }
    this.homeLoading = false;
    this.homeRefreshing = false;
  }

  private async loadLatest(reset: boolean): Promise<void> {
    if (reset) {
      this.requestedLatest = true;
      this.latestStale = '';
      this.appendFailed = false;
      // 已有数据时用下拉刷新动画，不切整页加载圈
      this.loading = this.latestSource.totalCount() === 0;
      this.error = '';
      this.page = 1;
      this.hasMore = true;
    }
    try {
      const items: Comic[] = await JmApi.getLatest(1);
      this.latestSource.replaceAll(items);
      this.page = 1;
      this.hasMore = items.length > 0;
      ListCache.saveLatest(items).catch((e: Object) => {
        // 缓存写入失败不影响页面
      });
    } catch (e) {
      // 有缓存时保留列表，不切错误页
      if (reset && this.latestSource.totalCount() === 0) {
        this.error = String(e);
      } else if (reset) {
        this.latestStale = await this.cachedMessage(true);
      }
    }
    this.loading = false;
    this.refreshing = false;
  }

  private async loadMore(): Promise<void> {
    if (this.loading || this.loadingMore || !this.hasMore || this.error.length > 0) {
      return;
    }
    this.appendFailed = false;
    this.loadingMore = true;
    try {
      const items = await JmApi.getLatest(this.page + 1);
      const existing: Set<string> = new Set<string>();
      const current: Comic[] = this.latestSource.getAllData();
      for (let i = 0; i < current.length; i++) {
        existing.add(current[i].id);
      }
      const added: Comic[] = [];
      for (let i = 0; i < items.length; i++) {
        if (!existing.has(items[i].id)) {
          existing.add(items[i].id);
          added.push(items[i]);
        }
      }
      if (added.length > 0) {
        this.latestSource.addAll(added);
        this.page = this.page + 1;
      } else {
        this.hasMore = false;
      }
    } catch (e) {
      this.appendFailed = true;
    }
    this.loadingMore = false;
  }

  @Builder
  homeSectionItem(section: JmHomeSection) {
    Column({ space: 10 }) {
      Row() {
        Text(section.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
        Text(Translations.t('view_more'))
          .fontSize(13)
          .fontColor(ThemePalette.link(this.themeColor))
          .onClick(() => {
            const param: Record<string, Object> = { 'id': section.id, 'title': section.title };
            NavUtil.push('jmPromote', param);
          })
      }

      .width('100%')

      Scroll() {
        Row({ space: 10 }) {
          ForEach(section.comics, (comic: Comic) => {
            ShelfTile({
              title: comic.title, comicId: comic.id, coverUrl: comic.coverUrl, showCover: true,
              onOpen: () => { NavUtil.openJmComic(comic.id, comic.title); }
            })
            .id('sectionItem' + comic.id)
          }, (comic: Comic) => comic.id)
        }
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')

    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .width('100%')
    .padding({ left: 16, right: 16, top: 6, bottom: 6 })
    .id('discoverSection' + section.id)
  }

  @Builder
  homeBody() {
    Refresh({ refreshing: $$this.homeRefreshing, offset: 64, friction: 100 }) {
      List({ space: 16 }) {
        if (this.homeStale.length > 0) {
          this.cacheNotice(this.homeStale)
        }
        LazyForEach(this.homeSource, (section: JmHomeSection) => {
          ListItem() {
            this.homeSectionItem(section)
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        }, (section: JmHomeSection) => section.id + section.title)
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .scrollBar(BarState.Off)
      .contentStartOffset(this.topAvoid + 60)
      .contentEndOffset(104)
      .constraintSize({ maxWidth: 960 })
      .width('100%')
      .height('100%')

    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

    .layoutWeight(1)
    .onRefreshing(() => { this.loadHome(); })
  }

  @Builder
  homeContent() {
    if (this.homeLoading && this.homeSource.totalCount() === 0) {
      Column() {
        LoadingProgress().width(40).height(40)
      }
      .layoutWeight(1).justifyContent(FlexAlign.Center)
    } else if (this.homeError.length > 0 && this.homeSource.totalCount() === 0) {
      Column({ space: 12 }) {
        Text(this.homeError).fontSize(14).fontColor($r('app.color.danger'))
        Button(Translations.t('retry')).fontSize(14).buttonStyle(ButtonStyleMode.EMPHASIZED)
          .onClick(() => { this.loadHome(); })
      }
      .layoutWeight(1).justifyContent(FlexAlign.Center)
      .id('homeError')
    } else {
      this.homeBody()
    }
  }

  @Builder
  latestList() {
    Refresh({ refreshing: $$this.refreshing, offset: 64, friction: 100 }) {
      List({ space: 1 }) {
        if (this.latestStale.length > 0) {
          this.cacheNotice(this.latestStale)
        }
        LazyForEach(this.latestSource, (comic: Comic) => {
          ListItem() {
            ComicRow({
              comicId: comic.id, coverUrl: comic.coverUrl, title: comic.title, author: comic.author,
              onOpen: () => { NavUtil.openJmComic(comic.id, comic.title); }
            })

            .id('latestComic' + comic.id)
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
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
      .contentStartOffset(this.topAvoid + 60)
      .contentEndOffset(104)
      .constraintSize({ maxWidth: 960 })
      .divider({ strokeWidth: 0.5, color: $r('app.color.divider') })
      .edgeEffect(EdgeEffect.Spring)
      .onReachEnd(() => { if (!this.appendFailed) { void this.loadMore(); } })

    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .layoutWeight(1)
    .onRefreshing(() => { this.loadLatest(true); })
    .id('latestList')

  }

  @Builder
  latestContent() {
    if (this.loading && this.latestSource.totalCount() === 0) {
      Column() {
        LoadingProgress().width(40).height(40)
      }
      .layoutWeight(1).justifyContent(FlexAlign.Center)
    } else if (this.error.length > 0 && this.latestSource.totalCount() === 0) {
      Column({ space: 12 }) {
        Text(this.error).fontSize(14).fontColor($r('app.color.danger'))
        Button(Translations.t('retry')).fontSize(14).buttonStyle(ButtonStyleMode.EMPHASIZED)
          .onClick(() => { this.loadLatest(true); })
      }
      .layoutWeight(1).justifyContent(FlexAlign.Center)
      .id('latestError')
    } else {
      this.latestList()
    }
  }

  @Builder
  titleSwitcher() {
    Column() {
      Row() {
        Row({ space: 4 }) {
          this.titleSegment(Translations.t('explore_home'), 0)
          this.titleSegment(Translations.t('explore_latest'), 1)
        }
        .padding(2)
        .borderRadius(18)
        .backgroundColor(this.segmentMaterial === undefined ? $r('app.color.bg_fill') : Color.Transparent)
        .systemMaterial(this.segmentMaterial)
        Blank().layoutWeight(1)
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.arrow_clockwise'))
            .fontSize(22)
            .fontColor([ThemePalette.icon(this.themeColor)])
        }
        .width(44)
        .height(44)
        .backgroundColor(Color.Transparent)
        .accessibilityText(Translations.t('refresh'))
        .onClick(() => { this.refreshCurrent(); })
        .id('discoverRefresh')
      }
      .width('100%')
      .height(56)
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 12 })
    }
    .width('100%')
    .height('100%')
    .padding({ top: this.topAvoid })
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  titleSegment(label: string, idx: number) {
    Button(label)
      .type(ButtonType.Normal)
      .fontSize(15)
      .fontWeight(this.mode === idx ? FontWeight.Medium : FontWeight.Normal)
      .fontColor(this.mode === idx ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
      .backgroundColor(this.mode === idx ? $r('app.color.bg_surface') : Color.Transparent)
      .constraintSize({ minHeight: 0 })
      .height(36)
      .responseRegion({ x: 0, y: -4, width: '100%', height: 44 })
      .accessibilitySelected(this.mode === idx)
      .padding({ left: 14, right: 14 })
      .borderRadius(16)
      .onClick(() => { this.switchMode(idx); })
  }

  private refreshCurrent(): void {
    if (this.mode === 0) {
      this.loadHome();
    } else {
      this.loadLatest(true);
    }
  }

  build() {
    NavDestination() {
      Column() {
        if (this.mode === 0) {
          this.homeContent()
        } else {
          this.latestContent()
        }
      }
      .width('100%')
      .height('100%')
    }
    // 发现页为根页签，无系统返回键；标题高度只需容纳状态栏 + 56vp，避免模糊层压住列表首行
    .title({ builder: this.titleSwitcher(), height: this.topAvoid + 56 }, {
      barStyle: BarStyle.STACK,
      scrollEffectOptions: {
        scrollEffectType: ScrollEffectType.GRADUAL_BLUR },
    })
    .hideBackButton(true)
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

  }
}
