import { ThemePalette } from '../../ui/theme/ThemePalette';
import { Translations } from '../../common/Translations';
import { DEFAULT_THEME_COLOR } from '../../common/Constants';
import { JmSurface, SurfaceRole } from '../../ui/material/JmSurface';

@Component
export struct ReaderProgressPanel {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop compact: boolean = false
  @Prop pageText: string = ''
  @Prop pageIndex: number = 0
  @Prop pageCount: number = 0
  @Prop showChapterControls: boolean = false
  @Prop canGoBack: boolean = false
  @Prop canGoForward: boolean = false
  onSeek: (index: number, mode: SliderChangeMode) => void = () => {}
  onChapter: (previous: boolean) => void = () => {}

  @Builder
  chapterButton(previous: boolean) {
    Button(Translations.t(previous ? 'prev_chapter' : 'next_chapter'))
      .layoutWeight(1)
      .height(44)
      .fontSize(13)
      .fontColor($r('app.color.text_on_reader'))
      .backgroundColor($r('app.color.reader_overlay_button'))
      .borderRadius(22)
      .enabled(previous ? this.canGoBack : this.canGoForward)
      .onClick(() => { this.onChapter(previous); })
      .id(previous ? 'progressPrevChapter' : 'progressNextChapter')
  }

  build() {
    Column() {
      JmSurface({ surfaceRole: SurfaceRole.ReaderProgress, cornerSize: 22 }) {
        Column({ space: this.compact ? 0 : 6 }) {
          if (this.pageText.length > 0) {
            Text(this.pageText)
              .fontSize(13).fontColor($r('app.color.text_on_reader'))
              .width('100%').textAlign(TextAlign.Center)
          }
          Slider({
            value: this.pageIndex, min: 0, max: Math.max(this.pageCount - 1, 1),
            step: 1, style: SliderStyle.OutSet
          })
          .enabled(this.pageCount > 1)
            .accessibilityText(Translations.t('reader_progress') + ' ' + (this.pageIndex + 1) + ' / ' + this.pageCount)
            .id('readerSeek')
          .selectedColor(ThemePalette.track(this.themeColor))
          .trackColor($r('app.color.reader_slider_track'))
          .width('100%')
          .onChange((value: number, mode: SliderChangeMode) => {
            this.onSeek(Math.round(value), mode);
          })
          if (this.showChapterControls) {
            Row({ space: 12 }) {
              this.chapterButton(true)
              this.chapterButton(false)
            }
            .width('100%')
            .margin({ top: 2 })
          }
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: this.compact ? 4 : 10, bottom: this.compact ? 4 : 10 })
      }
    }
    .constraintSize({ maxWidth: 680 })
    .padding({ left: 12, right: 12 })
    .width('100%')
  }
}
