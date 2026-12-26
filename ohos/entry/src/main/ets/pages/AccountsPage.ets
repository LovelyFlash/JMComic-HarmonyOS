import { NativeMaterial } from '../ui/material/NativeMaterial';
// pages/AccountsPage.ets - 禁漫账号页（登录/签到/登出）- NavDestination
import { ThemePalette } from '../ui/theme/ThemePalette';
import { Translations } from '../common/Translations';
import { JmApi } from '../data/api/JmApi';
import { ToastUtil } from '../common/ToastUtil';
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { PageTitle } from '../components/PageTitle';

@Builder
export function AccountsPageBuilder(name: string, param: object) {
  AccountsPage()
}

@Component
export struct AccountsPage {
  @State account: string = ''
  @State password: string = ''
  @State loading: boolean = false
  @State loggedIn: boolean = false
  @State userName: string = ''
  @State userId: string = ''
  @State checkingIn: boolean = false
  
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  @StorageProp('jmAccountChanged') @Watch('onAccountChanged') jmAccountChanged: number = 0

  aboutToAppear(): void {
    this.refreshLoginState();
  }

  /** 登录态变更（含启动恢复、自动重登）时刷新本页 */
  private onAccountChanged(): void {
    this.refreshLoginState();
  }

  private refreshLoginState(): void {
    this.loggedIn = JmApi.isLoggedIn();
    this.userName = JmApi.getUserName();
    this.userId = JmApi.getUserId();
  }

  async doLogin(): Promise<void> {
    if (this.account.length === 0 || this.password.length === 0) {
      ToastUtil.show(Translations.t('input_account_password'), 1500);
      return;
    }
    this.loading = true;
    try {
      await JmApi.login(this.account, this.password);
      this.refreshLoginState();
      ToastUtil.show(Translations.t('login_success'), 1500);
    } catch (e) {
      ToastUtil.failDetail('login_failed', e);
    }
    this.loading = false;
  }

  async doLogout(): Promise<void> {
    try {
      await JmApi.logout();
    } catch (e) {
      // 忽略登出网络错误
    }
    this.refreshLoginState();
    ToastUtil.show(Translations.t('logout_success'), 1500);
  }

  async doCheckIn(): Promise<void> {
    if (this.checkingIn) {
      return;
    }
    this.checkingIn = true;
    try {
      const msg: string = await JmApi.dailyChk();
      this.getUIContext().showAlertDialog({
        title: Translations.t('check_in'),
        message: msg,
        confirm: {
          value: Translations.t('confirm'),
          action: () => {
          }
        }
      });
    } catch (e) {
      this.getUIContext().showAlertDialog({
        title: Translations.t('check_in'),
        message: `${Translations.t('check_in_failed')}: ${String(e)}`,
        confirm: {
          value: Translations.t('confirm'),
          action: () => {
          }
        }
      });
    }
    this.checkingIn = false;
  }

  @Builder
  profileCard() {
    Column({ space: 16 }) {
      Row({ space: 16 }) {
        Stack() {
          SymbolGlyph($r('sys.symbol.person'))
            .fontSize(36)
            .fontColor([ThemePalette.foreground(this.themeColor)])
        }
        .width(64).height(64)
        .borderRadius(32)
        .backgroundColor(ThemePalette.action(this.themeColor))

        Column({ space: 6 }) {
          Text(this.userName.length > 0 ? this.userName : Translations.t('jm_name'))
            .fontSize(19).fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .constraintSize({ maxWidth: '80%' })
          if (this.userId.length > 0) {
            Text(`UID: ${this.userId}`)
              .fontSize(13).fontColor($r('app.color.text_secondary'))
          }
          Text(Translations.t('jm_name'))
            .fontSize(11).fontColor($r('app.color.text_secondary'))
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor($r('app.color.bg_fill'))
            .borderRadius(8)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      if (this.checkingIn) {
        Row({ space: 8 }) {
          LoadingProgress().width(20).height(20)
          Text(Translations.t('check_in'))
            .fontSize(14).fontColor($r('app.color.text_secondary'))
        }
      } else {
        Button(Translations.t('check_in'))
          .width('100%').height(44)
          .fontSize(15)
          .buttonStyle(ButtonStyleMode.EMPHASIZED)
          .onClick(() => {
            this.doCheckIn();
          })
      }

      Button(Translations.t('logout'))
        .width('100%').height(44)
        .fontSize(15)
        .backgroundColor($r('app.color.danger'))
        .fontColor($r('app.color.text_on_brand'))
        .onClick(() => {
          this.doLogout();
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_fill'))
    .borderRadius(16)
    .id('profileCard')
  }

  @Builder
  loginForm() {
    Column({ space: 16 }) {
      Text(Translations.t('jm_name'))
        .fontSize(19).fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      TextInput({ placeholder: Translations.t('username') })
        .width('100%').height(46)
        .fontSize(15)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_secondary'))
        .backgroundColor($r('app.color.bg_fill'))
        .borderRadius(12)
        .onChange((v: string) => {
          this.account = v;
        })

      TextInput({ placeholder: Translations.t('password') })
        .width('100%').height(46)
        .fontSize(15)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_secondary'))
        .type(InputType.Password)
        .backgroundColor($r('app.color.bg_fill'))
        .borderRadius(12)
        .onChange((v: string) => {
          this.password = v;
        })

      if (this.loading) {
        LoadingProgress().width(32).height(32)
      } else {
        Button(Translations.t('login'))
          .width('100%').height(46)
          .fontSize(16)
          .buttonStyle(ButtonStyleMode.EMPHASIZED)
          .borderRadius(23)
          .onClick(() => {
            this.doLogin();
          })
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.bg_fill'))
    .borderRadius(16)
    .id('loginForm')
  }

  @Builder
  pageTitle() {
    PageTitle({ title: Translations.t('account'), topAvoid: this.topAvoid })
  }

  build() {
    NavDestination() {
      Column() {
        Scroll() {
          Column({ space: 16 }) {
            if (this.loggedIn) {
              this.profileCard()
            } else {
              this.loginForm()
            }
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .contentStartOffset(this.topAvoid + 72)
        .contentEndOffset(32)
        .width('100%').layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)

      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .width('100%').height('100%')

    }
    .title({ builder: this.pageTitle(), height: this.topAvoid * 2 + 56 }, {
      barStyle: BarStyle.STACK,
      backgroundColor: Color.Transparent,
      systemMaterial: NativeMaterial.title(true)
    })
    .hideTitleBar(false)
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
