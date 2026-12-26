import { NativeMaterial } from '../../ui/material/NativeMaterial';
// pages/settings/ReadingSettings.ets - 阅读设置 - NavDestination
// 主干为 List + ListItemGroup（分组 + 粘性标题 + 组内分割线）
import { DEFAULT_THEME_COLOR } from '../../common/Constants';
import { Translations } from '../../common/Translations';
import { ReadingConfig } from '../../common/ReadingConfig';
import { ReadingOptionsList } from '../../components/settings/ReadingOptionsList';
import { Logger } from '../../common/Logger';
import { PageTitle } from '../../components/PageTitle';

@Builder
export function ReadingSettingsBuilder(name: string, param: object) {
  ReadingSettings()
}

@Component
export struct ReadingSettings {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  @State title: string = Translations.t('reading_settings')
  @State ready: boolean = false

  aboutToAppear(): void {
    ReadingConfig.load().catch((error: Object) => {
      Logger.exception('ReadingSettings', 'load failed', error);
    }).finally(() => {
      this.ready = true;
    });
  }

  @Builder
  pageTitle() {
    PageTitle({ title: this.title, topAvoid: this.topAvoid })
  }

  build() {
    NavDestination() {
      if (this.ready) {
        ReadingOptionsList()
      }
    }
    .title({ builder: this.pageTitle(), height: this.topAvoid * 2 + 56 }, {
      barStyle: BarStyle.STACK,
      scrollEffectOptions: {
        scrollEffectType: ScrollEffectType.GRADUAL_BLUR
      },
      systemMaterial: NativeMaterial.title(true)
    })
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .hideTitleBar(false)
    .id('readingSettingsPage')
  }
}

