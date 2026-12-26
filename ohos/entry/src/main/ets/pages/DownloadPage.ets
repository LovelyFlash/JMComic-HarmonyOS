import { NativeMaterial } from '../ui/material/NativeMaterial';
// pages/DownloadPage.ets - 下载管理（漫画聚合进度 + 章节展开/暂停/继续/重试 + 删除连带清理文件）- NavDestination
import { ComicAgg } from '../data/download/ComicAgg';
import { ThemePalette } from '../ui/theme/ThemePalette';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { ToastUtil } from '../common/ToastUtil';
import { ChapterDlStatus, ChapterTask, Database, DownloadItem } from '../data/database/Database';
import { DownloadManager } from '../data/download/DownloadManager';
import { DetailCache } from '../data/cache/DetailCache';
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { fileUri } from '@kit.CoreFileKit';
import { PageTitle } from '../components/PageTitle';

@Builder
export function DownloadPageBuilder(name: string, param: object) {
  DownloadPage()
}

@Component
export struct DownloadPage {
  @State items: DownloadItem[] = []
  @State loading: boolean = true
  @State aggMap: Map<string, ComicAgg> = new Map()
  @State expandedId: string = ''
  @State chapterTasks: ChapterTask[] = []
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  private reloadTimer: number = -1;
  private notifyListener: () => void = (): void => {
    this.scheduleReload();
  }

  aboutToAppear(): void {
    this.loadData(true);
    DownloadManager.subscribe(this.notifyListener);
  }

  aboutToDisappear(): void {
    DownloadManager.unsubscribe(this.notifyListener);
    if (this.reloadTimer >= 0) {
      clearTimeout(this.reloadTimer);
      this.reloadTimer = -1;
    }
  }

  /** 下载进度回调防抖重载（400ms），避免逐页进度触发整树重绘 */
  private scheduleReload(): void {
    if (this.reloadTimer >= 0) {
      clearTimeout(this.reloadTimer);
    }
    this.reloadTimer = setTimeout(() => {
      this.reloadTimer = -1;
      this.loadData(false);
    }, 400);
  }

  async loadData(showLoading: boolean): Promise<void> {
    if (showLoading) {
      this.loading = true;
    }
    const items: DownloadItem[] = await Database.queryDownloads();
    const tasks: ChapterTask[] = await Database.queryAllChapterTasks();
    this.aggMap = ComicAgg.buildAggregates(tasks);
    items.sort((a: DownloadItem, b: DownloadItem) =>
      ComicAgg.busyRank(this.aggMap.get(a.id)) - ComicAgg.busyRank(this.aggMap.get(b.id)));
    this.items = items;
    if (this.expandedId.length > 0) {
      this.chapterTasks = await Database.queryChapterTasks(this.expandedId);
    }
    if (showLoading) {
      this.loading = false;
    }
  }

  /** 漫画行进度文案：优先页数「12/48 页」，页数未知时回退章节数「1/3」 */
  private aggPagesLabel(agg: ComicAgg): string {
    if (agg.pagesTotal > 0) {
      return `${agg.pagesDone}/${agg.pagesTotal}${Translations.t('pages_suffix')}`;
    }
    if (agg.chapters > 0) {
      return `${agg.done}/${agg.chapters}`;
    }
    return '';
  }

  /** 章节行进度百分比（无总页数时：完成 100%，其余 0%） */
  private taskPercent(task: ChapterTask): number {
    if (task.pageCount > 0) {
      return Math.floor(task.progress * 100 / task.pageCount);
    }
    return task.status === ChapterDlStatus.DONE ? 100 : 0;
  }

  /** 取聚合（无任务记录返回空聚合，避免构建器内做空值判断） */
  private aggOf(comicId: string): ComicAgg {
    const agg: ComicAgg | undefined = this.aggMap.get(comicId);
    if (agg !== undefined) {
      return agg;
    }
    return new ComicAgg();
  }

  /** 封面数据源：本地已下载封面优先（沙箱路径需转 file:// URI 才能渲染），回退网络 URL */
  private coverSource(item: DownloadItem): string {
    const local: string = DetailCache.localCoverPath(item.id);
    return local.length > 0 ? fileUri.getUriFromPath(local) : item.coverUrl;
  }

  private statusColor(status: number): ResourceColor {
    if (status === ChapterDlStatus.FAILED) {
      return $r('app.color.danger');
    }
    if (status === ChapterDlStatus.RUNNING || status === ChapterDlStatus.QUEUED) {
      return ThemePalette.link(this.themeColor);
    }
    if (status === ChapterDlStatus.PAUSED) {
      return $r('app.color.text_secondary');
    }
    return $r('app.color.text_tertiary');
  }

  private async toggleExpand(comicId: string): Promise<void> {
    if (this.expandedId === comicId) {
      this.expandedId = '';
      this.chapterTasks = [];
      return;
    }
    this.expandedId = comicId;
    this.chapterTasks = await Database.queryChapterTasks(comicId);
  }

  private taskAction(task: ChapterTask): void {
    if (task.status === ChapterDlStatus.QUEUED || task.status === ChapterDlStatus.RUNNING) {
      DownloadManager.pause(task.chapterId, task.comicId);
    } else {
      DownloadManager.resume(task.chapterId, task.comicId);
    }
  }

  private comicAction(item: DownloadItem): void {
    const agg: ComicAgg | undefined = this.aggMap.get(item.id);
    if (agg === undefined) {
      return;
    }
    if (agg.status === ChapterDlStatus.RUNNING || agg.status === ChapterDlStatus.QUEUED) {
      DownloadManager.pauseComic(item.id);
    } else {
      DownloadManager.resumeComic(item.id);
    }
  }

  private isComicBusy(agg: ComicAgg): boolean {
    return agg.status === ChapterDlStatus.RUNNING || agg.status === ChapterDlStatus.QUEUED;
  }

  removeDownload(item: DownloadItem): void {
    this.getUIContext().showAlertDialog({
      title: Translations.t('delete_download'),
      message: `${Translations.t('delete_confirm_prefix')}${item.title}${Translations.t('delete_confirm_suffix')}`,
      primaryButton: {
        value: Translations.t('cancel'),
        action: () => {
        }
      },
      secondaryButton: {
        value: Translations.t('delete'),
        fontColor: $r('app.color.danger'),
        action: () => {
          DownloadManager.removeComic(item.id, item.source).then(() => {
            ToastUtil.show(Translations.t('deleted'), 1500);
            if (this.expandedId === item.id) {
              this.expandedId = '';
              this.chapterTasks = [];
            }
            this.loadData(false);
          });
        }
      }
    });
  }

  @Builder
  chapterRow(task: ChapterTask) {
    Row({ space: 10 }) {
      Column({ space: 2 }) {
        Text(task.title.length > 0 ? task.title : `${task.sortOrder}`)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .textAlign(TextAlign.Start)
        Row({ space: 6 }) {
          Text(ComicAgg.statusLabel(task.status))
            .fontSize(11)
            .fontColor(this.statusColor(task.status))
          if (task.pageCount > 0 && task.status !== ChapterDlStatus.DONE) {
            Text(`${task.progress}/${task.pageCount}${Translations.t('pages_suffix')} (${this.taskPercent(task)}%)`)
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      if (task.status === ChapterDlStatus.DONE) {
        SymbolGlyph($r('sys.symbol.checkmark'))
          .fontSize(18)
          .fontColor([ThemePalette.icon(this.themeColor)])
      } else if (task.status === ChapterDlStatus.QUEUED || task.status === ChapterDlStatus.RUNNING) {
        SymbolGlyph($r('sys.symbol.pause'))
          .fontSize(18)
          .fontColor([ThemePalette.icon(this.themeColor)])
          .onClick(() => { this.taskAction(task); })
      } else {
        SymbolGlyph(task.status === ChapterDlStatus.FAILED
          ? $r('sys.symbol.arrow_clockwise') : $r('sys.symbol.play_fill'))
          .fontSize(18)
          .fontColor([ThemePalette.icon(this.themeColor)])
          .onClick(() => { this.taskAction(task); })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Center)
    .id('dlChapter' + task.chapterId)
  }

  @Builder
  expandedPanel(item: DownloadItem) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(ComicAgg.statusLabel(this.aggOf(item.id).status))
          .fontSize(12)
          .fontColor(this.statusColor(this.aggOf(item.id).status))
        Blank().layoutWeight(1)
        Text(this.isComicBusy(this.aggOf(item.id))
          ? Translations.t('pause') : Translations.t('resume'))
          .fontSize(12)
          .fontColor(ThemePalette.link(this.themeColor))
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor($r('app.color.bg_fill'))
          .borderRadius(10)
          .onClick(() => { this.comicAction(item); })
      }
      .width('100%')
      .padding({ left: 92, right: 16 })

      Divider().color($r('app.color.divider'))

      ForEach(this.chapterTasks, (task: ChapterTask) => {
        this.chapterRow(task)
      }, (task: ChapterTask): string => task.chapterId)
    }
    .width('100%')
    .padding({ top: 4, bottom: 8 })
    .backgroundColor($r('app.color.bg_fill'))
  }

  @Builder
  pageTitle() {
    PageTitle({ title: Translations.t('download_manager'), topAvoid: this.topAvoid })
  }

  build() {
    NavDestination() {
      Column({ space: 0 }) {
        if (this.loading) {
          Column() {
            LoadingProgress().width(40).height(40)
          }
          .width('100%').layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.items.length === 0) {
          Column({ space: 12 }) {
            SymbolGlyph($r('sys.symbol.arrow_down_circle'))
              .fontSize(44)
              .fontColor([ThemePalette.icon(this.themeColor)])
            Text(Translations.t('no_downloads'))
              .fontSize(14).fontColor($r('app.color.text_secondary'))
            Text(Translations.t('download_hint'))
              .fontSize(12).fontColor($r('app.color.text_tertiary'))
          }
          .width('100%').layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List({ space: 1 }) {
            ForEach(this.items, (item: DownloadItem) => {
              ListItem() {
                Column({ space: 0 }) {
                  Row({ space: 12 }) {
                    Image(this.coverSource(item))
                      .width(64).height(88).objectFit(ImageFit.Cover)
                      .borderRadius(6)
                      .backgroundColor($r('app.color.bg_fill'))
                    Column({ space: 6 }) {
                      Text(item.title)
                        .fontSize(15).fontWeight(FontWeight.Medium)
                        .fontColor($r('app.color.text_primary'))
                        .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
                        .width('100%')
                      if (this.aggOf(item.id).hasTasks) {
                        Row({ space: 6 }) {
                          Text(ComicAgg.statusLabel(this.aggOf(item.id).status))
                            .fontSize(12)
                            .fontColor(this.statusColor(this.aggOf(item.id).status))
                          Text(this.aggPagesLabel(this.aggOf(item.id)))
                            .fontSize(12)
                            .fontColor($r('app.color.text_secondary'))
                          Text(`${this.aggOf(item.id).percent()}%`)
                            .fontSize(12)
                            .fontColor($r('app.color.text_tertiary'))
                        }
                        .width('100%')
                        .justifyContent(FlexAlign.Start)
                        Progress({
                          value: this.aggOf(item.id).percent(),
                          total: 100,
                          type: ProgressType.Linear
                        })
                          .width('100%')
                          .height(4)
                          .color(this.isComicBusy(this.aggOf(item.id)) ? ThemePalette.action(this.themeColor) : $r('app.color.text_tertiary'))
                          .backgroundColor($r('app.color.bg_fill'))
                      } else {
                        Text(item.source)
                          .fontSize(12).fontColor(ThemePalette.link(this.themeColor))
                      }
                    }
                    .layoutWeight(1).alignItems(HorizontalAlign.Start)
                    SymbolGlyph($r('sys.symbol.chevron_right'))
                      .fontSize(16)
                      .fontColor([ThemePalette.icon(this.themeColor)])
                      .rotate({ x: 0, y: 0, z: 1, angle: this.expandedId === item.id ? 90 : 0 })
                      .onClick(() => {
                        this.toggleExpand(item.id);
                      })
                    SymbolGlyph($r('sys.symbol.trash'))
                      .fontSize(20)
                      .fontColor([$r('app.color.danger')])
                      .onClick(() => {
                        this.removeDownload(item);
                      })
                  }
                  .width('100%').padding({ left: 16, right: 16, top: 10, bottom: 10 })
                  .onClick(() => {
                    const param: Record<string, Object> = {
                      'comicId': item.id, 'title': item.title, 'source': item.source
                    };
                    NavUtil.push('comicDetail', param);
                  })
                  if (this.expandedId === item.id) {
                    this.expandedPanel(item)
                  }
                }
                .width('100%')
              }
              .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
              .id('download' + item.id + item.source)
            }, (item: DownloadItem) => item.id + item.source)
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .contentStartOffset(this.topAvoid + 56)
          .contentEndOffset(32)
          .width('100%')
          .height('100%')
          .padding({ left: 16, right: 16})
        }
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .width('100%').height('100%')

    }

    .title({ builder: this.pageTitle(), height: this.topAvoid * 2 + 56 }, {
      barStyle: BarStyle.STACK,
      scrollEffectOptions: {
        scrollEffectType: ScrollEffectType.GRADUAL_BLUR
      },
      systemMaterial: NativeMaterial.title(true)
    })

    .hideTitleBar(false)
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
