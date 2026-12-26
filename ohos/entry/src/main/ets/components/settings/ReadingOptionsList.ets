import { Translations } from '../../common/Translations';
import { ReadingConfig } from '../../common/ReadingConfig';
import { Logger } from '../../common/Logger';
import { SettingSwitch } from '../SettingSwitch';
import { SettingSelect } from '../SettingSelect';
import { SettingCorner } from '../SettingCommon';

const AUTO_TIMES: number[] = [3, 5, 8, 10, 15];

// 宿主仅处理阅读中的即时行为。两处入口共享控件、选项转换与持久化。
export enum ReadingChange {
  Values,
  Mode,
  Volume,
  Screen,
  Preload,
  PreloadCount,
  Interval
}

@Component
export struct ReadingOptionsList {
  @Prop inSheet: boolean = false
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  onChanged: (change: ReadingChange) => void = () => {}
  @State readMode: number = ReadingConfig.readMode
  @State tapTurnPage: boolean = ReadingConfig.tapTurnPage
  @State invertTap: boolean = ReadingConfig.invertTap
  @State showPageInfo: boolean = ReadingConfig.showPageInfo
  @State pageAnimation: boolean = ReadingConfig.pageAnimation
  @State imageLayout: number = ReadingConfig.imageLayout
  @State keepScreenOn: boolean = ReadingConfig.keepScreenOn
  @State doubleTapZoom: boolean = ReadingConfig.doubleTapZoom
  @State pinchZoom: boolean = ReadingConfig.pinchZoom
  @State autoPreloadNext: boolean = ReadingConfig.autoPreloadNext
  @State preloadChapterCount: number = Math.min(2, Math.max(1, ReadingConfig.preloadChapterCount))
  @State volumeKeyTurnPage: boolean = ReadingConfig.volumeKeyTurnPage
  @State imageQuality: number = ReadingConfig.imageQuality
  @State autoPageTime: number = ReadingConfig.autoPageTime

  private save(change: ReadingChange = ReadingChange.Values): void {
    this.onChanged(change);
    ReadingConfig.saveAll().catch((error: Object) => {
      Logger.exception('ReadingOptionsList', 'save failed', error);
    });
  }

  private readModeLabels(): string[] {
    const keys: string[] = ['mode_ltr', 'mode_rtl', 'mode_ttb', 'mode_continuous', 'mode_dual', 'mode_dual_rtl'];
    const labels: string[] = [];
    for (let i = 0; i < keys.length; i++) {
      labels.push(Translations.t(keys[i]));
    }
    return labels;
  }

  private imageLayoutLabels(): string[] {
    const keys: string[] = ['layout_contain', 'layout_fill', 'layout_cover'];
    const labels: string[] = [];
    for (let i = 0; i < keys.length; i++) {
      labels.push(Translations.t(keys[i]));
    }
    return labels;
  }

  private imageQualityLabels(): string[] {
    return [
      Translations.t('quality_original'),
      Translations.t('quality_high'),
      Translations.t('quality_medium')
    ];
  }

  private preloadCountLabels(): string[] {
    return [Translations.t('preload_one'), Translations.t('preload_two')];
  }

  private autoPageTimeLabels(): string[] {
    const labels: string[] = [];
    for (let i = 0; i < AUTO_TIMES.length; i++) {
      labels.push(`${AUTO_TIMES[i]}${Translations.t('seconds_suffix')}`);
    }
    return labels;
  }

  /** 分组标题（bg_page 垫底，随列表滚动） */
  @Builder
  groupHeader(title: string) {
    Text(title)
      .fontSize(13)
      .fontColor($r('app.color.text_secondary'))
      .width('100%')
      .padding({ left: 4, top: 16, bottom: 8 })
      .backgroundColor(this.inSheet ? Color.Transparent : $r('app.color.bg_page'))
  }

  build() {
    // 分组间距 = List space 8 + groupHeader top padding 16 = 24vp（与设置页一致）
    List({ space: 8 }) {
      ListItemGroup({ header: this.groupHeader(Translations.t('section_turn_method')) }) {
        SettingSelect({
          corner: SettingCorner.ALL,
          icon: $r('sys.symbol.arrowshape_turn_up_left'),
          title: Translations.t(this.inSheet ? 'reading_mode' : 'section_turn_method'),
          options: this.readModeLabels(),
          selectedIndex: this.readMode,
          onSelect: (index: number) => {
            this.readMode = index;
            ReadingConfig.readMode = this.readMode;
            this.save(ReadingChange.Mode);
          }
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      ListItemGroup({ header: this.groupHeader(Translations.t('section_turn_control')) }) {
        SettingSwitch({
          corner: SettingCorner.FIRST,
          icon: $r('sys.symbol.hand_tap'),
          title: Translations.t('tap_turn_page'),
          isOn: this.tapTurnPage,
          onToggle: (v: boolean) => {
            this.tapTurnPage = v;
            ReadingConfig.tapTurnPage = this.tapTurnPage;
            this.save();
          }
        })
        SettingSwitch({
          corner: SettingCorner.MIDDLE,
          icon: $r('sys.symbol.arrowshape_turn_up_left'),
          title: Translations.t('invert_tap'),
          isOn: this.invertTap,
          onToggle: (v: boolean) => {
            this.invertTap = v;
            ReadingConfig.invertTap = this.invertTap;
            this.save();
          }
        })
        SettingSwitch({
          corner: SettingCorner.LAST,
          icon: $r('sys.symbol.speaker_wave_2'),
          title: Translations.t('volume_key'),
          isOn: this.volumeKeyTurnPage,
          onToggle: (v: boolean) => {
            this.volumeKeyTurnPage = v;
            ReadingConfig.volumeKeyTurnPage = this.volumeKeyTurnPage;
            this.save(ReadingChange.Volume);
          }
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      .divider({ strokeWidth: 0.5, color: $r('app.color.divider')})

      ListItemGroup({ header: this.groupHeader(Translations.t('section_display')) }) {
        SettingSwitch({
          corner: SettingCorner.FIRST,
          icon: $r('sys.symbol.brightness'),
          title: Translations.t('keep_screen_on'),
          isOn: this.keepScreenOn,
          onToggle: (v: boolean) => {
            this.keepScreenOn = v;
            ReadingConfig.keepScreenOn = this.keepScreenOn;
            this.save(ReadingChange.Screen);
          }
        })
        SettingSwitch({
          corner: SettingCorner.MIDDLE,
          icon: $r('sys.symbol.play'),
          title: Translations.t('page_animation'),
          isOn: this.pageAnimation,
          onToggle: (v: boolean) => {
            this.pageAnimation = v;
            ReadingConfig.pageAnimation = this.pageAnimation;
            this.save();
          }
        })
        SettingSwitch({
          corner: SettingCorner.LAST,
          icon: $r('sys.symbol.info_circle'),
          title: Translations.t('show_page_info'),
          isOn: this.showPageInfo,
          onToggle: (v: boolean) => {
            this.showPageInfo = v;
            ReadingConfig.showPageInfo = this.showPageInfo;
            this.save();
          }
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      .divider({ strokeWidth: 0.5, color: $r('app.color.divider')})

      ListItemGroup({ header: this.groupHeader(Translations.t('section_zoom')) }) {
        SettingSwitch({
          corner: SettingCorner.FIRST,
          icon: $r('sys.symbol.magnifyingglass'),
          title: Translations.t('double_tap_zoom'),
          isOn: this.doubleTapZoom,
          onToggle: (v: boolean) => {
            this.doubleTapZoom = v;
            ReadingConfig.doubleTapZoom = this.doubleTapZoom;
            this.save();
          }
        })
        SettingSwitch({
          corner: SettingCorner.LAST,
          icon: $r('sys.symbol.hand_raised_fingers_spread'),
          title: Translations.t('pinch_zoom'),
          isOn: this.pinchZoom,
          onToggle: (v: boolean) => {
            this.pinchZoom = v;
            ReadingConfig.pinchZoom = this.pinchZoom;
            this.save();
          }
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      .divider({ strokeWidth: 0.5, color: $r('app.color.divider')})

      ListItemGroup({ header: this.groupHeader(Translations.t('section_preload')) }) {
        SettingSwitch({
          corner: SettingCorner.FIRST,
          icon: $r('sys.symbol.rectangle_stack'),
          title: Translations.t('auto_preload_next'),
          isOn: this.autoPreloadNext,
          onToggle: (v: boolean) => {
            this.autoPreloadNext = v;
            ReadingConfig.autoPreloadNext = this.autoPreloadNext;
            this.save(ReadingChange.Preload);
          }
        })
        SettingSelect({
          corner: SettingCorner.LAST,
          icon: $r('sys.symbol.list_number'),
          title: Translations.t('preload_chapter_count'),
          options: this.preloadCountLabels(),
          selectedIndex: this.preloadChapterCount - 1,
          onSelect: (index: number) => {
            this.preloadChapterCount = index + 1;
            ReadingConfig.preloadChapterCount = this.preloadChapterCount;
            this.save(ReadingChange.PreloadCount);
          }
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      .divider({ strokeWidth: 0.5, color: $r('app.color.divider')})

      ListItemGroup({ header: this.groupHeader(Translations.t('section_image')) }) {
        SettingSelect({
          corner: SettingCorner.FIRST,
          icon: $r('sys.symbol.camera'),
          title: Translations.t('image_quality'),
          options: this.imageQualityLabels(),
          selectedIndex: this.imageQuality,
          onSelect: (index: number) => {
            this.imageQuality = index;
            ReadingConfig.imageQuality = this.imageQuality;
            this.save();
          }
        })
        SettingSelect({
          corner: SettingCorner.LAST,
          icon: $r('sys.symbol.square_grid_2x2'),
          title: Translations.t('image_layout'),
          options: this.imageLayoutLabels(),
          selectedIndex: this.imageLayout,
          onSelect: (index: number) => {
            this.imageLayout = index;
            ReadingConfig.imageLayout = this.imageLayout;
            this.save();
          }
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

      .divider({ strokeWidth: 0.5, color: $r('app.color.divider')})

      ListItemGroup({ header: this.groupHeader(Translations.t('section_auto')) }) {
        SettingSelect({
          corner: SettingCorner.ALL,
          icon: $r('sys.symbol.timer'),
          title: Translations.t('auto_page_interval'),
          options: this.autoPageTimeLabels(),
          selectedIndex: AUTO_TIMES.indexOf(this.autoPageTime),
          onSelect: (index: number) => {
            this.autoPageTime = AUTO_TIMES[index];
            ReadingConfig.autoPageTime = this.autoPageTime;
            this.save(ReadingChange.Interval);
          }
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])

    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .width('100%')
    .height('100%')
    .constraintSize({ maxWidth: 760 })
    .contentEndOffset(this.inSheet ? 24 : 32)
    .contentStartOffset(this.inSheet ? 0 : this.topAvoid + 56)
    .padding({ left: 16, right: 16 })

  }
}
