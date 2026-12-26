// 书架数据沿用历史与下载的更新通知。
import { ThemePalette } from '../ui/theme/ThemePalette';
import { ShelfTile } from '../components/comic/ShelfTile';
import { ResumeCard } from '../components/comic/ResumeCard';
import { SectionHeading } from '../components/SectionHeading';
import { ComicAgg } from '../data/download/ComicAgg';
import { ContentLayout } from '../ui/layout/ContentLayout';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { DEFAULT_THEME_COLOR, SettingsKeys } from '../common/Constants';
import { Settings } from '../data/preferences/Settings';
import { JmApi } from '../data/api/JmApi';
import { Database, DownloadItem, HistoryItem } from '../data/database/Database';
import { DownloadManager } from '../data/download/DownloadManager';
import { SearchBar } from '../components/SearchBar';
import { DetailCache } from '../data/cache/DetailCache';
import { Network } from '../common/Network';
import { Comic } from '../data/model/Comic';
import { Chapter } from '../data/model/Chapter';
import { ReaderParam } from '../data/model/ReaderParam';

@Component
export struct MePage {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0

  @State historyItems: HistoryItem[] = []
  @State historyCount: number = 0
  @State downloadItems: DownloadItem[] = []
  @State downloadCount: number = 0
  @State loggedIn: boolean = false
  @State userName: string = ''
  @State accountName: string = ''
  @StorageProp('jmAccountChanged') @Watch('onAccountChanged') jmAccountChanged: number = 0
  @StorageProp('historyChanged') @Watch('onHistoryChanged') historyChanged: number = 0
  @StorageProp('showHistoryImages') showHistoryImages: boolean = false
  @StorageProp('showDownloadImages') showDownloadImages: boolean = false
  @State downloadStats: Map<string, ComicAgg> = new Map()
  @State contentWidth: number = 360
  @State fontScale: number = 1
  onDiscover: () => void = () => {}
  private resumeOpening: boolean = false
  private dlReloadTimer: number = -1
  private downloadsListener: () => void = (): void => {
    this.scheduleDownloadsReload();
  }

  aboutToAppear(): void {
    this.loadHistory();
    this.loadDownloads();
    this.refreshLoginState();
    // 首页历史/下载图片显示开关（持久化 -> AppStorage，设置页/本页实时联动）
    Settings.getBool(SettingsKeys.SHOW_HISTORY_IMAGES, true).then((v: boolean) => {
      AppStorage.setOrCreate('showHistoryImages', v);
    });
    Settings.getBool(SettingsKeys.SHOW_DOWNLOAD_IMAGES, true).then((v: boolean) => {
      AppStorage.setOrCreate('showDownloadImages', v);
    });
    DownloadManager.subscribe(this.downloadsListener);
  }

  aboutToDisappear(): void {
    DownloadManager.unsubscribe(this.downloadsListener);
    if (this.dlReloadTimer >= 0) {
      clearTimeout(this.dlReloadTimer);
      this.dlReloadTimer = -1;
    }
  }

  /** 下载进度回调防抖重载（400ms），避免逐页进度触发整树重绘 */
  private scheduleDownloadsReload(): void {
    if (this.dlReloadTimer >= 0) {
      clearTimeout(this.dlReloadTimer);
    }
    this.dlReloadTimer = setTimeout(() => {
      this.dlReloadTimer = -1;
      this.loadDownloads();
    }, 400);
  }

  private onAccountChanged(): void {
    this.refreshLoginState();
  }

  /** 历史写入广播（详情/阅读页）→ 首页卡片即时重查，无需重启 */
  private onHistoryChanged(): void {
    this.loadHistory();
  }

  private refreshLoginState(): void {
    this.loggedIn = JmApi.isLoggedIn();
    this.userName = JmApi.getUserName();
    this.accountName = JmApi.getAccount();
  }

  /** 已登录时必须显示用户标识（用户名缺失回退账号名），避免误显示"点击登录" */
  private displayName(): string {
    if (!this.loggedIn) {
      return Translations.t('tap_to_login');
    }
    if (this.userName.length > 0) {
      return this.userName;
    }
    return this.accountName.length > 0 ? this.accountName : Translations.t('jm_name');
  }

  async loadHistory(): Promise<void> {
    this.historyItems = await Database.queryHistory();
    this.historyCount = this.historyItems.length;
  }

  async loadDownloads(): Promise<void> {
    const items: DownloadItem[] = await Database.queryDownloads();
    this.downloadStats = items.length > 0 ?
      ComicAgg.buildAggregates(await Database.queryAllChapterTasks()) : new Map<string, ComicAgg>();
    items.sort((a: DownloadItem, b: DownloadItem) =>
      ComicAgg.busyRank(this.downloadStats.get(a.id)) - ComicAgg.busyRank(this.downloadStats.get(b.id)));
    this.downloadItems = items.slice(0, 10);
    this.downloadCount = items.length;
  }

  private openBook(id: string, title: string, source: string): void {
    const param: Record<string, Object> = { 'comicId': id, 'title': title, 'source': source };
    NavUtil.push('comicDetail', param);
  }

  /** 首页继续阅读：直接解析章节并进入阅读器对应章节/页码，不再先进入详情页 */
  private async openResume(item: HistoryItem): Promise<void> {
    if (this.resumeOpening) {
      return;
    }
    this.resumeOpening = true;
    const source: string = item.source.length > 0 ? item.source : 'jm';
    let chapters: Chapter[] = [];
    try {
      const cached: Comic | null = await DetailCache.loadComic(item.id, source);
      if (cached !== null && cached.chapters.length > 0) {
        chapters = cached.chapters;
      }
      if (chapters.length === 0) {
        const local: Comic | null = await DetailCache.localDetail(item.id, source);
        if (local !== null && local.chapters.length > 0) {
          chapters = local.chapters;
        }
      }
      if (chapters.length === 0 && await Network.isOnline()) {
        const fresh: Comic = await JmApi.getComicInfo(item.id);
        if (fresh.chapters.length > 0) {
          chapters = fresh.chapters;
        }
      }
    } catch (e) {
      // 章节解析失败：若没有章节列表，阅读器仍可按单章（漫画 ID）尝试打开
    }
    let targetOrder: number = item.lastChapter.length > 0 ? Number(item.lastChapter) : 0;
    if (chapters.length > 0) {
      let matched: boolean = targetOrder > 0;
      if (targetOrder > 0) {
        matched = false;
        for (let i = 0; i < chapters.length; i++) {
          if (chapters[i].order === targetOrder) {
            matched = true;
            break;
          }
        }
      }
      if (!matched) {
        targetOrder = chapters[0].order;
      }
    } else if (targetOrder <= 0) {
      targetOrder = 1;
    }
    const page: number = item.lastPage >= 0 ? item.lastPage : 0;
    const param: ReaderParam = new ReaderParam(
      item.id, source, item.title, [], chapters, targetOrder, page);
    this.resumeOpening = false;
    NavUtil.push('reader', param);
  }

  private pageLabel(item: HistoryItem): string {
    return Translations.t('read_to_page') + (item.lastPage + 1) + Translations.t('shelf_page');
  }

  private downloadLabel(id: string): string {
    const agg: ComicAgg | undefined = this.downloadStats.get(id);
    return agg === undefined ? '' : ComicAgg.statusLabel(agg.status) + ' · ' + agg.percent() + '%';
  }

  private tileWidth(covers: boolean): number {
    const width: number = ContentLayout.tileWidth(this.contentWidth, this.fontScale);
    return covers ? width : Math.max(width, 152);
  }

  @Builder
  profileHeader() {
    Row({ space: 8 }) {
      Text(Translations.t('bookshelf'))
        .minFontSize(16).maxFontSize(22).maxFontScale(1.3).maxLines(1)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      Row({ space: 6 }) {
        SymbolGlyph($r('sys.symbol.person'))
          .fontSize('20vp').fontColor([ThemePalette.icon(this.themeColor)])
        Text(this.displayName())
          .fontSize(14).fontColor($r('app.color.text_secondary'))
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          .constraintSize({ maxWidth: 100 })
      }
      .constraintSize({ minHeight: 44 })
      .accessibilityGroup(true)
      .onClick(() => { NavUtil.push('accounts'); })
      .id('profile')
      Button({ type: ButtonType.Circle }) {
        SymbolGlyph($r('sys.symbol.gearshape'))
          .fontSize('23vp').fontColor([ThemePalette.icon(this.themeColor)])
      }
      .width(44).height(44).backgroundColor($r('app.color.bg_surface'))
      .accessibilityText(Translations.t('tab_settings'))
      .onClick(() => { NavUtil.push('settings'); })
      .id('settingsEntry')
    }
    .width('100%')
  }

  @Builder
  shelf(history: boolean) {
    Column({ space: 4 }) {
      SectionHeading({
        title: Translations.t(history ? 'recent_reading' : 'my_downloads'),
        count: history ? this.historyCount : this.downloadCount,
        onOpen: () => { NavUtil.push(history ? 'history' : 'downloads'); }
      })
      if (history && this.historyCount === 0) {
        Button(Translations.t('shelf_empty'))
          .buttonStyle(ButtonStyleMode.NORMAL)
          .onClick(() => { this.onDiscover(); })
      } else if (!history && this.downloadCount === 0) {
        Text(Translations.t('no_downloads'))
          .fontColor($r('app.color.text_secondary')).fontSize(14)
          .width('100%').padding({ bottom: 12 })
      } else if (!history || this.historyCount > 1) {
        Scroll() {
          Row({ space: 12 }) {
            if (history) {
              ForEach(this.historyItems.slice(1, 11), (item: HistoryItem) => {
                ShelfTile({ title: item.title, comicId: item.id, coverUrl: item.coverUrl,
                  tileWidth: this.tileWidth(this.showHistoryImages), showCover: this.showHistoryImages,
                  caption: this.pageLabel(item),
                  onOpen: () => { this.openBook(item.id, item.title, item.source); }
                }).id('historyItem' + item.id)
              }, (item: HistoryItem) => item.source + item.id + ':' + item.readTime)
            } else {
              ForEach(this.downloadItems, (item: DownloadItem) => {
                ShelfTile({ title: item.title, comicId: item.id, coverUrl: item.coverUrl,
                  tileWidth: this.tileWidth(this.showDownloadImages), showCover: this.showDownloadImages,
                  caption: this.downloadLabel(item.id),
                  onOpen: () => { this.openBook(item.id, item.title, item.source); }
                }).id('downloadItem' + item.id)
              }, (item: DownloadItem) => item.source + item.id)
            }
          }
          .alignItems(VerticalAlign.Top)
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .align(Alignment.Start)
        .width('100%')
      }
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .width('100%')
    .id(history ? 'historyCard' : 'downloadCard')
  }

  @Builder
  quickEntry(icon: Resource, label: string, onTap: () => void) {
    Row({ space: 12 }) {
      SymbolGlyph(icon)
        .fontSize(22)
        .fontColor([ThemePalette.icon(this.themeColor)])
      Text(label)
        .fontSize(15)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(16)
        .fontColor([ThemePalette.icon(this.themeColor)])
    }
    .width('100%')
    .constraintSize({ minHeight: 52 })
    .padding({ left: 14, right: 14 })
    .backgroundColor($r('app.color.bg_surface'))
    .borderRadius(12)
    .onClick(() => { onTap(); })
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        this.profileHeader()
        SearchBar({
          editable: false,
          placeholder: Translations.t('search_hint'),
          itemId: 'searchEntry',
          onTap: () => { NavUtil.push('preSearch'); }
        })
        if (this.historyItems.length > 0) {
          ResumeCard({
            title: this.historyItems[0].title, caption: this.pageLabel(this.historyItems[0]),
            comicId: this.historyItems[0].id, coverUrl: this.historyItems[0].coverUrl,
            showCover: this.showHistoryImages,
            onOpen: () => {
              const item: HistoryItem = this.historyItems[0];
              void this.openResume(item);
            }
          })
        }
        this.shelf(true)
        this.shelf(false)
        this.quickEntry($r('sys.symbol.list_number'), Translations.t('ranking'), () => {
          const param: Record<string, Object> = {
            'slug': '0', 'title': Translations.t('ranking'), 'order': 'mv'
          };
          NavUtil.push('jmCategory', param);
        })
        this.quickEntry($r('sys.symbol.clock'), Translations.t('week_recommendation'), () => {
          NavUtil.push('jmWeek');
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .width('100%')
      .constraintSize({ maxWidth: 960 })
      .onAreaChange((_old: Area, area: Area) => {
        this.contentWidth = Math.max(240, Number(area.width) - 32);
        this.fontScale = this.getUIContext().fp2px(16) / this.getUIContext().vp2px(16);
      })
      .padding({ left: 16, right: 16 })
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .contentStartOffset(this.topAvoid + 12)
    .contentEndOffset(100)
    .align(Alignment.Top)
    .width('100%').height('100%')
    .backgroundColor($r('app.color.bg_page'))
  }
}
