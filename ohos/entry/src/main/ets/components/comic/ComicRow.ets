import { Translations } from '../../common/Translations';
import { NetworkImage } from '../NetworkImage';

@Component
export struct ComicRow {
  @Prop comicId: string = ''
  @Prop coverUrl: string = ''
  @Prop title: string = ''
  @Prop pageNumber: number = 0
  @Prop author: string = ''
  @Prop showUnfavorite: boolean = false
  onOpen: () => void = () => {}
  onUnfavorite: () => void = () => {}

  build() {
    Row({ space: 8 }) {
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
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center)
      .onClick(() => { this.onOpen(); })
      if (this.showUnfavorite) {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          SymbolGlyph($r('sys.symbol.star_slash'))
            .fontSize(20)
            .fontColor([$r('app.color.danger')])
        }
        .width(40).height(40)
        .backgroundColor($r('app.color.bg_fill'))
        .accessibilityText(Translations.t('unfavorite'))
        .onClick(() => { this.onUnfavorite(); })
        .id('unfavorite' + this.comicId)
      }
    }
    .width('100%').constraintSize({ maxWidth: 840 }).padding(12)
    .alignItems(VerticalAlign.Center)
  }
}
