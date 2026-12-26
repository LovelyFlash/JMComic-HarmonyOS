import { Translations } from '../../common/Translations';
import { NetworkImage } from '../NetworkImage';

@Component
export struct ComicRow {
  @Prop comicId: string = ''
  @Prop coverUrl: string = ''
  @Prop title: string = ''
  @Prop pageNumber: number = 0
  @Prop author: string = ''
  onOpen: () => void = () => {}

  build() {
    Row({ space: 12 }) {
      NetworkImage({ url: this.coverUrl, comicId: this.comicId, imgWidth: 80, imgHeight: 110, imgBorderRadius: 6 })
      Column({ space: 6 }) {
        Text(this.title)
          .fontSize(16).fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        if (this.author.length > 0) {
          Text(this.author)
            .fontSize(14).fontColor($r('app.color.text_secondary'))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        if (this.pageNumber > 0) {
          Text(Translations.t('read_to_page') + this.pageNumber + Translations.t('shelf_page'))
            .fontSize(13).fontColor($r('app.color.text_secondary'))
        }
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxWidth: 840 }).padding(12)
    .onClick(() => { this.onOpen(); })
  }
}
