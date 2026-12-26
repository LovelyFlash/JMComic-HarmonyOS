import { LengthMetrics } from '@kit.ArkUI';
import { NativeMaterial } from '../ui/material/NativeMaterial';
import { SearchTitle, SEARCH_TITLE_EDGE_MARGIN } from '../components/SearchTitle';
// pages/PreSearchPage.ets - 搜索入口（历史 + 热词）- NavDestination
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { Settings } from '../data/preferences/Settings';
import { JmApi } from '../data/api/JmApi';
import { ChipTokens, DEFAULT_THEME_COLOR } from '../common/Constants';
import { SearchBar } from '../components/SearchBar';

@Builder
export function PreSearchPageBuilder(name: string, param: object) {
  PreSearchPage()
}

@Component
export struct PreSearchPage {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  @State historyItems: string[] = []
  @State hotTags: string[] = []
  @State hotLoading: boolean = false
  @State inputText: string = ''
  

  aboutToAppear(): void {
    this.loadHistory();
    this.loadHotTags();
  }

  async loadHistory(): Promise<void> {
    const raw = await Settings.getString('searchHistory', '');
    this.historyItems = raw.length > 0 ? raw.split('|') : [];
  }

  async loadHotTags(): Promise<void> {
    this.hotLoading = true;
    try {
      this.hotTags = await JmApi.getHotTags();
    } catch (e) {
      this.hotTags = [];
    }
    this.hotLoading = false;
  }

  private confirmClearSearch(): void {
    this.getUIContext().showAlertDialog({
      title: Translations.t('search_history'),
      message: Translations.t('clear_search_prompt'),
      primaryButton: { value: Translations.t('cancel'), action: () => {} },
      secondaryButton: {
        value: Translations.t('clear_selection'),
        fontColor: $r('app.color.danger'),
        action: () => { this.clearHistory(); }
      }
    });
  }

  private async clearHistory(): Promise<void> {
    await Settings.putString('searchHistory', '');
    this.historyItems = [];
  }

  private gotoSearch(kw: string): void {
    const param: Record<string, Object> = { 'keyword': kw };
    NavUtil.push('search', param);
  }

  @Builder
  searchTitle() {
    SearchTitle({ topAvoid: this.topAvoid }) {
      SearchBar({
        editable: true,
        inTitleBar: true,
        text: this.inputText,
        placeholder: Translations.t('search_hint'),
        showClear: this.inputText.length > 0,
        itemId: 'preSearchBar',
        onTextChange: (value: string) => { this.inputText = value; },
        onSubmit: () => {
          if (this.inputText.length > 0) { this.gotoSearch(this.inputText); }
        },
        onClear: () => { this.inputText = ''; }
      })
    }
  }

  build() {
    NavDestination() {
      
        Column({ space: 0 }) {

          Scroll() {
            Column({ space: 20 }) {
              // 搜索历史
              if (this.historyItems.length > 0) {
                Column({ space: 12 }) {
                  Row() {
                    Text(Translations.t('search_history'))
                      .fontSize(15).fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.text_primary'))
                      .layoutWeight(1)
                    SymbolGlyph($r('sys.symbol.trash'))
                      .fontSize(18)
                      .fontColor([$r('app.color.danger')])
                      .accessibilityText(Translations.t('clear_search_prompt'))
                      .onClick(() => { this.confirmClearSearch(); })
                  }
                  .width('100%')

                  Flex({ wrap: FlexWrap.Wrap }) {
                    ForEach(this.historyItems, (kw: string) => {
                      Text(kw)
                        .fontSize(ChipTokens.FONT_SIZE)
                        .fontColor($r('app.color.text_primary'))
                        .padding({
                          left: ChipTokens.PAD_H, right: ChipTokens.PAD_H,
                          top: ChipTokens.PAD_V, bottom: ChipTokens.PAD_V
                        })
                        .backgroundColor($r('app.color.bg_surface'))
                        .borderRadius(ChipTokens.RADIUS)
                        .margin({ right: ChipTokens.GAP, bottom: ChipTokens.GAP })
                        .onClick(() => { this.gotoSearch(kw); })
                        .id('searchHistory' + kw)
                    }, (kw: string) => kw)
                  }
                  .width('100%')
                }
              }

              // 热门标签
              Column({ space: 12 }) {
                Row() {
                  Text(Translations.t('hot_search'))
                    .fontSize(15).fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
                  if (this.hotLoading) {
                    LoadingProgress().width(20).height(20)
                  }
                }
                .width('100%')

                if (this.hotTags.length > 0) {
                  Flex({ wrap: FlexWrap.Wrap }) {
                    ForEach(this.hotTags.slice(0, 20), (tag: string) => {
                      Text(tag)
                        .fontSize(ChipTokens.FONT_SIZE)
                        .fontColor($r('app.color.text_secondary'))
                        .padding({
                          left: ChipTokens.PAD_H, right: ChipTokens.PAD_H,
                          top: ChipTokens.PAD_V, bottom: ChipTokens.PAD_V
                        })
                        .backgroundColor($r('app.color.bg_surface'))
                        .borderRadius(ChipTokens.RADIUS)
                        .margin({ right: ChipTokens.GAP, bottom: ChipTokens.GAP })
                        .onClick(() => { this.gotoSearch(tag); })
                        .id('preSearchTag' + tag)
                    }, (tag: string) => tag)
                  }
                  .width('100%')
                } else if (!this.hotLoading) {
                  Text(Translations.t('no_hot_tags'))
                    .fontSize(13)
                    .fontColor($r('app.color.text_secondary'))
                }
              }
            }
            .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
            .width('100%')
            .padding({ left: 16, right: 16 })
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          .contentStartOffset(this.topAvoid * 2 + 56)
          .contentEndOffset(32)
          .layoutWeight(1)
          .align(Alignment.Top)

        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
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
