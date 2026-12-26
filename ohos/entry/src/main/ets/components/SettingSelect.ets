// components/SettingSelect.ets - 下拉设置项（图标 + 标题 + Select 下拉菜单；根为 ListItem，可直接作 List/ListItemGroup 子组件）
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { ThemePalette } from '../ui/theme/ThemePalette';
import { SettingCorner, settingCornerRadius } from './SettingCommon';

@Component
export struct SettingSelect {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop icon: Resource = $r('sys.symbol.gearshape')
  @Prop title: string = ''
  @Prop options: string[] = []
  @Prop selectedIndex: number = 0
  @Prop corner: SettingCorner = SettingCorner.ALL
  /** false = 置灰不可选（如自动切换开启时手动分流禁用，与 SettingCheckItem.interactive 语义一致） */
  @Prop interactive: boolean = true
  onSelect: (index: number) => void = () => {}

  private toSelectOptions(): SelectOption[] {
    const opts: SelectOption[] = [];
    for (let i = 0; i < this.options.length; i++) {
      opts.push({ value: this.options[i] });
    }
    return opts;
  }

  private selectedValue(): string {
    if (this.selectedIndex >= 0 && this.selectedIndex < this.options.length) {
      return this.options[this.selectedIndex];
    }
    return '';
  }

  build() {
    ListItem() {
      Row({ space: 12 }) {
        SymbolGlyph(this.icon)
          .fontSize('24vp')
          .width(24)
          .height(24)
          .fontColor([this.interactive ? ThemePalette.icon(this.themeColor) : $r('app.color.text_tertiary')])
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
        Select(this.toSelectOptions())
          .constraintSize({ minHeight: 44, maxWidth: '52%' })
          .accessibilityText(this.title + ' ' + this.selectedValue())
          .selected(this.selectedIndex)
          .value(this.selectedValue())
          .enabled(this.interactive)
          .font({ size: 14 })
          .fontColor($r('app.color.text_secondary'))
          .selectedOptionBgColor($r('app.color.bg_fill'))
          .selectedOptionFontColor($r('app.color.text_primary'))
          .selectedOptionFont({ weight: FontWeight.Bold })
          .optionFontColor($r('app.color.text_primary'))
          .menuBackgroundColor($r('app.color.bg_elevated'))
          .menuAlign(MenuAlignType.END)
          .onSelect((index: number) => {
            if (this.interactive) {
              this.onSelect(index);
            }
          })
      }
      .width('100%')
      .constraintSize({ minHeight: 52 })
      .padding({ left: 16, right: 16, top: 4, bottom: 4 })

    }
    .backgroundColor($r('app.color.bg_surface'))
    .borderRadius(settingCornerRadius(this.corner))
    .clip(true)

  }
}
