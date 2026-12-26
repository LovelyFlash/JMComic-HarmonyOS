import { DEFAULT_THEME_COLOR } from '../../common/Constants';
import { ThemePalette } from '../theme/ThemePalette';

// 背板由操作组统一绘制，按钮只负责命中区域、图标、标签和按压反馈。
@Component
export struct JmActionButton {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop icon: Resource = $r('sys.symbol.message')
  @Prop label: string = ''
  @Prop iconTint: ResourceColor | undefined = undefined
  onTap: () => void = () => {}

  build() {
    Button({ type: ButtonType.Normal, stateEffect: true }) {
      Column({ space: 5 }) {
        SymbolGlyph(this.icon)
          .fontSize(24)
          .fontColor([this.iconTint ?? ThemePalette.icon(this.themeColor)])
        Text(this.label)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%').height(72)
    .padding({ left: 2, right: 2 })
    .borderRadius(18)
    .backgroundColor(Color.Transparent)
    .accessibilityText(this.label)
    .onClick(() => { this.onTap(); })
  }
}
