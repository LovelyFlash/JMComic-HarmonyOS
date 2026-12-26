@Component
export struct PageTitle {
  @Prop title: string = '';
  @Prop topAvoid: number = 0;
  @Prop withBack: boolean = true;
  @BuilderParam trailing: () => void = this.emptyTrailing;

  @Builder
  emptyTrailing() {}

  build() {
    Column() {
      Row() {
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        this.trailing()
      }
      .width(this.withBack ? 'calc(100% - 56vp)' : '100%')
      .height(56)
      .padding({ left: this.withBack ? 8 : 16, right: 16 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding({ top: this.topAvoid })
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Start)
  }
}
