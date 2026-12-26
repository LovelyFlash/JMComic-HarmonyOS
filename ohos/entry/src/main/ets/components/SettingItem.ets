// components/SettingItem.ets - 跳转/值设置项（图标 + 标题 + 值 + 箭头；根为 ListItem，可直接作 List/ListItemGroup 子组件）
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { ThemePalette } from '../ui/theme/ThemePalette';
import { SettingCorner, settingCornerRadius } from './SettingCommon';

@Component
export struct SettingItem {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop icon: Resource = $r('sys.symbol.gearshape')
  @Prop title: string = ''
  @Prop value: string = ''
  @Prop destructive: boolean = false
  @Prop showArrow: boolean = true
  @Prop corner: SettingCorner = SettingCorner.ALL
  onTap: () => void = () => {}

  build() {
    ListItem() {
      Row({ space: 12 }) {
        SymbolGlyph(this.icon)
          .fontSize('24vp')
          .width(24)
          .height(24)
          .fontColor([this.destructive ? $r('app.color.danger') : ThemePalette.icon(this.themeColor)])
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
        if (this.value.length > 0) {
          Text(this.value)
            .constraintSize({ maxWidth: '45%' })
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ right: 4 })
        }
        if (this.showArrow) {
          SymbolGlyph($r('sys.symbol.chevron_right'))
            .fontSize(20)
            .fontColor([ThemePalette.icon(this.themeColor)])
        }
      }
      .width('100%')
      .constraintSize({ minHeight: 52 })
      .padding({ left: 16, right: 16, top: 4, bottom: 4 })
      .onClick(() => { this.onTap(); })
    }
    .backgroundColor($r('app.color.bg_surface'))
    .borderRadius(settingCornerRadius(this.corner))
    .clip(true)
  }
}
