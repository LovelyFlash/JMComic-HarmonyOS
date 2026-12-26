/** 搜索标题栏两侧外留白：左留白由系统返回键使用，右留白由搜索栏使用 */
export const SEARCH_TITLE_EDGE_MARGIN = 16;
/** 系统返回键区域宽度：paddingStart 16vp + 返回键按钮 40vp */
const SEARCH_TITLE_START_OFFSET = 56;

@Component
export struct SearchTitle {
  @Prop topAvoid: number = 0;
  @BuilderParam searchContent: () => void = this.emptyContent;

  @Builder
  emptyContent() {}

  build() {
    Column() {
      Row() {
        Row() {
          this.searchContent()
        }
        .layoutWeight(1)
        .height(44)
      }
      .width(`calc(100% - ${SEARCH_TITLE_START_OFFSET}vp)`)
      .height(56)
      .padding({ left: 8, right: SEARCH_TITLE_EDGE_MARGIN })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding({ top: this.topAvoid })
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Start)
  }
}
