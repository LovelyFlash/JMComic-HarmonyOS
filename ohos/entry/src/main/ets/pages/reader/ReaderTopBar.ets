import { DEFAULT_THEME_COLOR } from '../../common/Constants';
import { ThemePalette } from '../../ui/theme/ThemePalette';
import { Translations } from '../../common/Translations';

@Component
export struct ReaderTopBar {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @Prop title: string = ''
  @Prop chapterTitle: string = ''
  @Prop compact: boolean = false
  @Prop topAvoid: number = 0
  onExit: () => void = () => {}

  @Builder
  backButton() {
    Button({ type: ButtonType.Circle, stateEffect: true }) {
      Image($r('app.media.reader_back'))
        .width(24).height(24)
        .fillColor(ThemePalette.reader(this.themeColor))
        .draggable(false)
    }
    .width(44).height(44)
      .accessibilityText(Translations.t('navigate_back'))
    .backgroundColor($r('app.color.reader_overlay'))
    .shadow({ radius: 10, color: '#66000000', offsetX: 0, offsetY: 2 })
    .onClick(() => {
      this.onExit();
    })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column()
        .width('100%')
        .height(this.compact ? Math.max(82, this.topAvoid + 64) : 148)
        .linearGradient({
          angle: 180,
          colors: [['#D9000000', 0.0], ['#B3000000', 0.55], ['#00000000', 1.0]]
        })
        .hitTestBehavior(HitTestMode.None)

      Row({ space: 8 }) {
        this.backButton()
        Column({ space: 2 }) {
          Text(this.title)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_on_reader'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
          if (this.chapterTitle.length > 0) {
            Text(this.chapterTitle)
              .fontSize(11)
              .fontColor($r('app.color.reader_text_secondary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      // 阅读器隐藏状态栏后 topAvoid 可能为 0，仍需给状态栏/摄像头区域留出安全距离
      .padding({ left: 12, right: 12, top: this.compact ? this.topAvoid + 6 : Math.max(this.topAvoid, 34) + 10 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height(this.compact ? Math.max(82, this.topAvoid + 64) : 148)
  }
}
