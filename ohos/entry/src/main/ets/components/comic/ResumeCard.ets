import { Translations } from '../../common/Translations';
import { NetworkImage } from '../NetworkImage';

@Component
export struct ResumeCard {
  @Prop coverUrl: string = ''
  @Prop comicId: string = ''
  @Prop title: string = ''
  @Prop caption: string = ''
  @Prop showCover: boolean = false
  onOpen: () => void = () => {}

  build() {
    Row({ space: 14 }) {
      if (this.showCover) {
        NetworkImage({ url: this.coverUrl, comicId: this.comicId, imgWidth: 96, imgHeight: 128, imgBorderRadius: 12 })
      }
      Column({ space: 8 }) {
        Text(this.title)
          .fontSize(18).fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.caption)
          .fontSize(14).fontColor($r('app.color.text_secondary'))
        Button(Translations.t('continue_reading'))
          .buttonStyle(ButtonStyleMode.EMPHASIZED)
          .fontSize(16).fontWeight(FontWeight.Medium)
          .constraintSize({ minHeight: 44 })
          .onClick(() => { this.onOpen(); })
          .id('resumeCard')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%').padding(16)
    .backgroundColor($r('app.color.bg_surface'))
    .borderRadius(20)
  }
}
