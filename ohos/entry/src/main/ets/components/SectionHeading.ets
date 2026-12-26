import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { ThemePalette } from '../ui/theme/ThemePalette';
import { Translations } from '../common/Translations';

@Component
export struct SectionHeading {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop title: string = ''
  @Prop count: number = 0
  onOpen: () => void = () => {}

  build() {
    Row({ space: 4 }) {
      Text(this.title)
        .fontSize(17).fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      Text(Translations.t('all_items') + ' ' + this.count)
        .fontSize(14).fontColor($r('app.color.text_secondary'))
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(14).fontColor([ThemePalette.icon(this.themeColor)])
    }
    .width('100%').constraintSize({ minHeight: 44 })
    .accessibilityGroup(true)
    .onClick(() => { this.onOpen(); })
  }
}
