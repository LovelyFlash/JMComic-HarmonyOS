import { Translations } from '../../common/Translations';

// 仅用于首屏。追加错误交给 LoadMoreFooter，不替换已显示的列表。
@Component
export struct PageStateView {
  @Prop busy: boolean = false
  @Prop errorText: string = ''
  @Prop hint: string = ''
  onRetry: () => void = () => {}

  build() {
    Column({ space: 12 }) {
      if (this.busy) {
        LoadingProgress().width(40).height(40)
      } else if (this.errorText.length > 0) {
        Text(this.errorText).fontSize(14).fontColor($r('app.color.danger'))
        Button(Translations.t('retry'))
          .fontSize(14)
          .buttonStyle(ButtonStyleMode.EMPHASIZED)
          .onClick(() => { this.onRetry(); })
      } else {
        Text(this.hint.length > 0 ? this.hint : Translations.t('no_data'))
          .fontSize(14).fontColor($r('app.color.text_secondary'))
      }
    }
    .width('100%').height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
