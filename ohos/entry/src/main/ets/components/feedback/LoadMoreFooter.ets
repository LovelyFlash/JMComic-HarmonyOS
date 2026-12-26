import { ThemePalette } from '../../ui/theme/ThemePalette';
import { DEFAULT_THEME_COLOR } from '../../common/Constants';
import { Translations } from '../../common/Translations';

@Component
export struct LoadMoreFooter {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop busy: boolean = false
  @Prop hasMore: boolean = false
  @Prop failed: boolean = false
  onLoad: () => void = () => {}

  build() {
    Column() {
      if (this.busy) {
        LoadingProgress().width(32).height(32)
      } else if (this.hasMore) {
        Text(Translations.t(this.failed ? 'retry' : 'load_more'))
          .fontSize(13)
          .fontColor(this.failed ? $r('app.color.danger') : ThemePalette.link(this.themeColor))
          .width('100%').height(48)
          .textAlign(TextAlign.Center)
          .onClick(() => { this.onLoad(); })
      }
    }
    .width('100%')
    .height(this.busy || this.hasMore ? 48 : 0)
    .justifyContent(FlexAlign.Center)
  }
}
