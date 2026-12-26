// pages/MainPage.ets
import { ThemePalette } from '../ui/theme/ThemePalette';
import { NativeMaterial } from '../ui/material/NativeMaterial';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { MePage } from './MePage';
import { FavoritesContent } from './FavoritesContent';
import { DiscoverPage } from './DiscoverPage';
import { CategoryPage } from './CategoryPage';
import { HdsTabs, HdsTabsController } from '@kit.UIDesignKit';
import { DEFAULT_THEME_COLOR } from '../common/Constants';

@Entry
@Component
struct MainPage {
  @State currentTab: number=0
  
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('bottomAvoidHeight') bottomAvoid: number = 0
  private controller: HdsTabsController = new HdsTabsController();

  build() {
    WithTheme({ theme: ThemePalette.theme(this.themeColor) }) {
      Navigation(NavUtil.stack) {
        HdsTabs({ controller: this.controller, index: this.currentTab }) {
          TabContent() {
            MePage({ onDiscover: () => { this.controller.changeIndex(2); } })
          }.tabBar(this.TabBarContent(0))
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
          TabContent() {
            FavoritesContent({ onDiscover: () => { this.controller.changeIndex(2); } })
          }.tabBar(this.TabBarContent(1))
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
          TabContent() {
            DiscoverPage()
          }.tabBar(this.TabBarContent(2))
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
          TabContent() {
            CategoryPage()
          }.tabBar(this.TabBarContent(3))
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        .height('100%')
        .onAnimationStart((index: number) => { this.currentTab = index; })
        .onChange((index: number) => { this.currentTab = index; })
        .barOverlap(true)
        .vertical(false)
        .barPosition(BarPosition.End)
        .barFloatingStyle({
          barBottomMargin: 16 + this.bottomAvoid,
          gradientMask: {
            maskColor: Color.Transparent,
            maskHeight: 0
          },
          systemMaterialEffect: NativeMaterial.tabs()
        })
      }
      .hideTitleBar(true)
      .mode(NavigationMode.Stack)
      .backgroundColor($r('app.color.bg_page'))
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .width('100%')
      .height('100%')
    }
  }

  private tabIcon(index: number): Resource {
    const selected: boolean = this.currentTab === index;
    switch (index) {
      case 0: return selected ? $r('sys.symbol.house_fill') : $r('sys.symbol.house');
      case 1: return selected ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart');
      case 2: return $r('sys.symbol.square_grid_2x2');
      default: return selected ? $r('sys.symbol.folder_fill') : $r('sys.symbol.folder');
    }
  }

  @Builder
  TabBarContent(index: number) {
    Column({ space: 3 }) {
      SymbolGlyph(this.tabIcon(index))
        .fontSize('22vp')
        .fontColor([ThemePalette.tabIcon(this.themeColor, this.currentTab === index)])
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Regular)
      Text(Translations.t(['tab_home', 'tab_favorites', 'tab_explore', 'tab_category'][index]))
        .fontSize(11).maxFontScale(1.25)
        .maxLines(1)
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Regular)
        .fontColor(this.currentTab === index ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
    }
    .constraintSize({ minHeight: 44 })
    .justifyContent(FlexAlign.Center)
    .accessibilityGroup(true)
    .accessibilitySelected(this.currentTab === index)
  }
}
