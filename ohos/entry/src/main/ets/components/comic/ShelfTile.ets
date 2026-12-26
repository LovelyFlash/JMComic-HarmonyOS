import { NetworkImage } from '../NetworkImage';

@Component
export struct ShelfTile {
  @Prop coverUrl: string = ''
  @Prop comicId: string = ''
  @Prop title: string = ''
  @Prop caption: string = ''
  @Prop showCover: boolean = false
  @Prop tileWidth: number = 104
  onOpen: () => void = () => {}

  build() {
    Column({ space: 6 }) {
      if (this.showCover) {
        NetworkImage({ url: this.coverUrl, comicId: this.comicId, imgWidth: this.tileWidth,
          imgHeight: Math.round(this.tileWidth * 4 / 3), imgBorderRadius: 10 })
      }
      Text(this.title)
        .fontSize(14).fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      if (this.caption.length > 0) {
        Text(this.caption)
          .fontSize(12).fontColor($r('app.color.text_secondary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width(this.tileWidth)
    .constraintSize({ minHeight: 44 })
    .padding(this.showCover ? 0 : 12)
    .borderRadius(12)
    .backgroundColor(this.showCover ? Color.Transparent : $r('app.color.bg_surface'))
    .accessibilityGroup(true)
    .onClick(() => { this.onOpen(); })
  }
}
