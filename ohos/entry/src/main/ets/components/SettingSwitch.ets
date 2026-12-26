// components/SettingSwitch.ets - 开关设置项（图标 + 标题 + 开关；根为 ListItem，可直接作 List/ListItemGroup 子组件）
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { ThemePalette } from '../ui/theme/ThemePalette';
import { SettingCorner, settingCornerRadius } from './SettingCommon';

@Component
export struct SettingSwitch {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop icon: Resource = $r('sys.symbol.gearshape')
  @Prop title: string = ''
  @Prop isOn: boolean = false
  @Prop corner: SettingCorner = SettingCorner.ALL
  onToggle: (value: boolean) => void = () => {}

  build() {
    ListItem() {
      Row({ space: 12 }) {
        SymbolGlyph(this.icon)
          .fontSize('24vp')
          .width(24)
          .height(24)
          .fontColor([ThemePalette.icon(this.themeColor)])
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.isOn })
          .accessibilityText(this.title)
          .onChange((isOn: boolean) => {
            this.onToggle(isOn);
          })
      }
      .width('100%')
      .constraintSize({ minHeight: 52 })
      .padding({ left: 16, right: 16, top: 4, bottom: 4 })
      .backgroundColor($r('app.color.bg_surface'))
      .borderRadius(settingCornerRadius(this.corner))
      .clip(true)
    }
    .backgroundColor(Color.Transparent)
  }
}
