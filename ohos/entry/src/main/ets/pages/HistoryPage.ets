import { NativeMaterial } from '../ui/material/NativeMaterial';
// pages/HistoryPage.ets - 阅读历史（可点击进入详情）- NavDestination
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { NetworkImage } from '../components/NetworkImage';
import { Database, HistoryItem } from '../data/database/Database';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { ToastUtil } from '../common/ToastUtil';
import { SymbolGlyphModifier } from '@kit.ArkUI';
import { PageTitle } from '../components/PageTitle';

@Builder
export function HistoryPageBuilder(name: string, param: object) {
  HistoryPage()
}

@Component
export struct HistoryPage {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0

  @StorageProp('historyChanged') @Watch('onHistoryChanged') historyChanged: number = 0
  /** LazyForEach 数据源固定为同一实例：删除/清空后必须用 replaceAll 通知刷新，
   *  重新赋值 dataSource 不会触发 LazyForEach 更新（历史列表长按删除后残留旧行即此原因）。 */
  private dataSource: ArrayDataSource<HistoryItem> = new ArrayDataSource<HistoryItem>()
  @State itemCount: number = 0
  @State loading: boolean = true

  aboutToAppear(): void {
    this.loadData(true);
  }

  private onHistoryChanged(): void {
    this.loadData(false);
  }

  async loadData(showLoading: boolean = true): Promise<void> {
    if (showLoading) {
      this.loading = true;
    }
    const items: HistoryItem[] = await Database.queryHistory();
    this.dataSource.replaceAll(items);
    this.itemCount = items.length;
    this.loading = false;
  }

  private confirmClearHistory(): void {
    if (this.itemCount === 0) {
      return;
    }
    this.getUIContext().showAlertDialog({
      title: Translations.t('clear_history'),
      message: Translations.t('clear_history_confirm'),
      primaryButton: {
        value: Translations.t('cancel'),
        action: () => {
        }
      },
      secondaryButton: {
        value: Translations.t('confirm'),
        fontColor: $r('app.color.danger'),
        action: () => {
          Database.clearHistory().then(() => {
            ToastUtil.show(Translations.t('deleted'), 1500);
            // 广播之外再直接刷新一次：确保当前页立刻变为空态
            this.loadData(false);
          });
        }
      }
    });
  }

  private confirmDeleteHistory(item: HistoryItem): void {
    this.getUIContext().showAlertDialog({
      title: Translations.t('delete'),
      message: `${Translations.t('history_delete_confirm_prefix')}${item.title}` +
        `${Translations.t('history_delete_confirm_suffix')}`,
      primaryButton: {
        value: Translations.t('cancel'),
        action: () => {
        }
      },
      secondaryButton: {
        value: Translations.t('delete'),
        fontColor: $r('app.color.danger'),
        action: () => {
          Database.removeHistory(item.id, item.source).then(() => {
            ToastUtil.show(Translations.t('deleted'), 1500);
            // 广播之外再直接刷新一次：不依赖 @Watch 时序，删除后当前列表立即移除该行
            this.loadData(false);
          });
        }
      }
    });
  }

  private readingPosition(item: HistoryItem): string {
    const page: string = Translations.t('read_to_page') + (item.lastPage + 1) + Translations.t('shelf_page');
    return item.readTime > 0 ? page + ' · ' + new Date(item.readTime).toLocaleDateString() : page;
  }

  @Builder
  pageTitle() {
    PageTitle({ title: Translations.t('tab_history'), topAvoid: this.topAvoid }) {
      Button({ type: ButtonType.Circle }) {
        SymbolGlyph($r('sys.symbol.trash'))
          .fontSize(22)
          .fontColor([$r('app.color.danger')])
      }
      .width(44)
      .height(44)
      .backgroundColor(Color.Transparent)
      .accessibilityText(Translations.t('clear_history'))
      .onClick(() => { this.confirmClearHistory(); })
      .id('historyClear')
    }
  }

  build() {
    NavDestination() {

        Column({ space: 0 }) {
          if (this.loading) {
            Column({ space: 8 }) {
              LoadingProgress().width(48).height(48)
            }
            .width('100%').layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else if (this.itemCount === 0) {
            Column({ space: 8 }) {
              Text(Translations.t('no_data'))
                .fontSize(14).fontColor($r('app.color.text_secondary'))
            }
            .width('100%').layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else {
            List({ space: 1 }) {
              LazyForEach(this.dataSource, (item: HistoryItem) => {
                ListItem() {
                  Row() {
                    NetworkImage({ url: item.coverUrl, comicId: item.id, imgWidth: 70, imgHeight: 100, imgBorderRadius: 6 })
                    Column({ space: 8 }) {
                      Text(item.title)
                        .fontSize(16).fontWeight(FontWeight.Medium)
                        .fontColor($r('app.color.text_primary'))
                        .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
                        .width('100%')
                      if (item.author.length > 0) {
                        Text(Translations.t('author') + ': ' + item.author)
                          .fontSize(12).fontColor($r('app.color.text_secondary'))
                          .margin({ top: 4 })
                          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                          .width('100%')
                      }
                      Text(this.readingPosition(item))
                        .fontSize(13).fontColor($r('app.color.text_secondary'))
                        .margin({ top: 2 })
                    }
                    .layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 12 })
                  }
                  .width('100%').padding(12)
                  .onClick(() => {
                    const param: Record<string, Object> = {
                      'comicId': item.id, 'title': item.title, 'source': item.source
                    };
                    NavUtil.push('comicDetail', param);
                  })
                  .gesture(LongPressGesture().onAction(() => {
                    this.confirmDeleteHistory(item);
                  }))
                }
                .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
                .id('historyRow' + item.id + item.source)
              }, (item: HistoryItem) => item.id + item.source)
            }
            .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)
            .contentStartOffset(this.topAvoid + 56)
            .contentEndOffset(36)
            .constraintSize({ maxWidth: 840 })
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
