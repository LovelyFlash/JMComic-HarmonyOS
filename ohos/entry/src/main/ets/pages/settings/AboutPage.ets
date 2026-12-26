import { NativeMaterial } from '../../ui/material/NativeMaterial';
// pages/settings/AboutPage.ets - 关于页 - NavDestination
import { ThemePalette } from '../../ui/theme/ThemePalette';
import { Translations } from '../../common/Translations';
import { ApiConstants, DEFAULT_THEME_COLOR } from '../../common/Constants';
import { Changelog, ReleaseNote } from '../../common/Changelog';
import { PageTitle } from '../../components/PageTitle';

@Builder
export function AboutPageBuilder(name: string, param: object) {
  AboutPage()
}

@Component
export struct AboutPage {
  @State title: string = Translations.t('about')
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0

  @Builder
  pageTitle() {
    PageTitle({ title: this.title, topAvoid: this.topAvoid })
  }

  build() {
    NavDestination() {
      Column() {
        Scroll() {
          Column() {
            Column({ space: 8 }) {
              SymbolGlyph($r('sys.symbol.book'))
                .fontSize(64)
                .fontColor([ThemePalette.icon(this.themeColor)])

              Text(ApiConstants.APP_NAME)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .margin({ top: 48 })

              Text('HarmonyOS Version')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })

              Text('v' + ApiConstants.APP_VERSION)
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })

              Text(Translations.t('about_desc'))
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 24 })

              Text(Translations.t('about_original'))
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })

            }
            .alignItems(HorizontalAlign.Center)

            Column({ space: 16 }) {
              Text(Translations.t('changelog'))
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .width('100%')
                .margin({ top: 48 })

              ForEach(Changelog.releases, (rel: ReleaseNote) => {
                Column({ space: 6 }) {
                  Row() {
                    Text('v' + rel.version)
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.text_primary'))

                    Text(rel.date)
                      .fontSize(12)
                      .fontColor($r('app.color.text_secondary'))
                      .margin({ left: 8 })

                  }
                  .width('100%')

                  ForEach(rel.items, (item: string) => {
                    Text('· ' + item)
                      .fontSize(13)
                      .lineHeight(20)
                      .fontColor($r('app.color.text_secondary'))
                      .width('100%')

                  }, (item: string, index: number) => rel.version + '_' + index)
                }
                .width('100%')
                .padding({ top: 12, bottom: 12 })
              }, (rel: ReleaseNote) => rel.version)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ left: 24, right: 24 })
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          .width('100%')
          .alignItems(HorizontalAlign.Center)

        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .contentStartOffset(this.topAvoid + 56)
        .contentEndOffset(48)
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .width('100%').height('100%')

    }
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .title({ builder: this.pageTitle(), height: this.topAvoid * 2 + 56 }, {
      barStyle: BarStyle.STACK,
      scrollEffectOptions: {
        scrollEffectType: ScrollEffectType.GRADUAL_BLUR
      },
      systemMaterial: NativeMaterial.title(true)
    })

    .hideTitleBar(false)
    .id('aboutPage')
  }
}

