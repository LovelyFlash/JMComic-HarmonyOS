import { NativeMaterial } from '../ui/material/NativeMaterial';
// pages/JmWeekPage.ets - 禁漫每周必看（周分类 × 类型 单页网格）- NavDestination
import { DEFAULT_THEME_COLOR } from '../common/Constants';
import { PageStateView } from '../components/feedback/PageStateView';
import { ComicRow } from '../components/comic/ComicRow';
import { Translations } from '../common/Translations';
import { NavUtil } from '../common/NavUtil';
import { Comic } from '../data/model/Comic';
import { JmApi, JmWeekCategory } from '../data/api/JmApi';
import { ArrayDataSource } from '../common/ArrayDataSource';
import { PageTitle } from '../components/PageTitle';

class WeekType {
  key: string = '';
  labelKey: string = '';
  constructor(key: string, labelKey: string) {
    this.key = key;
    this.labelKey = labelKey;
  }
}

@Builder
export function JmWeekPageBuilder(name: string, param: object) {
  JmWeekPage()
}

@Component
export struct JmWeekPage {
  @StorageProp('themeColor') themeColor: string = DEFAULT_THEME_COLOR
  @StorageProp('topAvoidHeight') topAvoid: number = 0
  @State categories: JmWeekCategory[] = []
  @State currentId: string = ''
  @State currentType: string = ''
  /** LazyForEach 数据源必须固定实例；刷新只走 replaceAll/clearData */
  private dataSource: ArrayDataSource<Comic> = new ArrayDataSource<Comic>()
  @State itemCount: number = 0
  /** 请求世代号：快速切换期数/类型时，迟到的旧响应直接丢弃 */
  private requestSeq: number = 0
  @State catLoading: boolean = true
  @State catError: string = ''
  @State loading: boolean = false
  @State error: string = ''
  

  aboutToAppear(): void {
    this.loadCategories();
  }

  private makeTypes(): WeekType[] {
    const list: WeekType[] = [];
    list.push(new WeekType('', 'all_types'));
    list.push(new WeekType('hanman', 'type_hanman'));
    list.push(new WeekType('manga', 'type_manga'));
    list.push(new WeekType('another', 'type_another'));
    return list;
  }

  private categoryOptions(): SelectOption[] {
    const opts: SelectOption[] = [];
    for (let i = 0; i < this.categories.length; i++) {
      opts.push({ value: this.categories[i].label });
    }
    return opts;
  }

  private categoryIndex(): number {
    for (let i = 0; i < this.categories.length; i++) {
      if (this.categories[i].id === this.currentId) {
        return i;
      }
    }
    return 0;
  }

  private currentCategoryLabel(): string {
    return this.categories.length > 0 ? this.categories[this.categoryIndex()].label : '';
  }

  /** 标题栏下拉按钮只显示期数（如「第265期」），完整年份与日期范围保留在下拉菜单中 */
  private currentCategoryShortLabel(): string {
    const label: string = this.currentCategoryLabel();
    const start: number = label.indexOf('第');
    const end: number = start >= 0 ? label.indexOf('期', start) : -1;
    return start >= 0 && end >= start ? label.substring(start, end + 1) : label;
  }

  private selectWeekCategory(index: number): void {
    if (index < 0 || index >= this.categories.length) {
      return;
    }
    const cat: JmWeekCategory = this.categories[index];
    if (cat.id !== this.currentId) {
      this.currentId = cat.id;
      this.loadComics();
    }
  }

  private typeOptions(): SelectOption[] {
    const types: WeekType[] = this.makeTypes();
    const opts: SelectOption[] = [];
    for (let i = 0; i < types.length; i++) {
      opts.push({ value: Translations.t(types[i].labelKey) });
    }
    return opts;
  }

  private typeIndex(): number {
    const types: WeekType[] = this.makeTypes();
    for (let i = 0; i < types.length; i++) {
      if (types[i].key === this.currentType) {
        return i;
      }
    }
    return 0;
  }

  private currentTypeLabel(): string {
    const types: WeekType[] = this.makeTypes();
    const idx: number = this.typeIndex();
    return types.length > 0 ? Translations.t(types[idx].labelKey) : '';
  }

  private selectWeekType(index: number): void {
    const types: WeekType[] = this.makeTypes();
    if (index < 0 || index >= types.length) {
      return;
    }
    const type: WeekType = types[index];
    if (type.key !== this.currentType) {
      this.currentType = type.key;
      this.loadComics();
    }
  }

  private async loadCategories(): Promise<void> {
    this.catLoading = true;
    this.catError = '';
    try {
      const cats = await JmApi.getWeekCategories();
      this.categories = cats;
      if (cats.length > 0) {
        this.currentId = cats[0].id;
        this.loadComics();
      }
    } catch (e) {
      this.catError = String(e);
      this.categories = [];
    }
    this.catLoading = false;
  }

  private async loadComics(): Promise<void> {
    const seq: number = ++this.requestSeq;
    this.loading = true;
    this.error = '';
    try {
      const list: Comic[] = await JmApi.getWeekComics(this.currentId, this.currentType);
      if (seq !== this.requestSeq) {
        return;
      }
      this.dataSource.replaceAll(list);
      this.itemCount = list.length;
    } catch (e) {
      if (seq === this.requestSeq) {
        this.error = String(e);
        this.dataSource.clearData();
        this.itemCount = 0;
      }
    } finally {
      if (seq === this.requestSeq) {
        this.loading = false;
      }
    }
  }

  /** 期数选择：作为 .title 自定义标题的一部分，位于标题文字右侧 */
  @Builder
  weekCategorySelect() {
    if (this.categories.length > 0) {
      // 与 SettingsPage 的 SettingSelect 下拉样式保持一致：无胶囊底色，14fp 次要文字色
      Select(this.categoryOptions())
        .selected(this.categoryIndex())
        .value(this.currentCategoryShortLabel())
        .font({ size: 14 })
        .fontColor($r('app.color.text_secondary'))
        .selectedOptionBgColor($r('app.color.bg_fill'))
        .selectedOptionFontColor($r('app.color.text_primary'))
        .selectedOptionFont({ weight: FontWeight.Bold })
        .optionFontColor($r('app.color.text_primary'))
        .menuBackgroundColor($r('app.color.bg_elevated'))
        .menuAlign(MenuAlignType.END)
        .height(44)
        .constraintSize({ maxWidth: 112 })
        .onSelect((index: number) => {
          this.selectWeekCategory(index);
        })
    }
  }

  /** 分类选择：全部 / 韩漫 / 日漫 / 其它，同样放在 .title 内 */
  @Builder
  weekTypeSelect() {
    Select(this.typeOptions())
      .selected(this.typeIndex())
      .value(this.currentTypeLabel())
      .font({ size: 14 })
      .fontColor($r('app.color.text_secondary'))
      .selectedOptionBgColor($r('app.color.bg_fill'))
      .selectedOptionFontColor($r('app.color.text_primary'))
      .selectedOptionFont({ weight: FontWeight.Bold })
      .optionFontColor($r('app.color.text_primary'))
      .menuBackgroundColor($r('app.color.bg_elevated'))
      .menuAlign(MenuAlignType.END)
      .height(44)
      .constraintSize({ maxWidth: 80 })
      .onSelect((index: number) => {
        this.selectWeekType(index);
      })
  }

  @Builder
  pageTitle() {
    PageTitle({ title: Translations.t('week_recommendation'), topAvoid: this.topAvoid }) {
      this.weekSelectors()
    }
  }

  /** 标题栏右侧菜单区：两个下拉共享系统菜单背板材质 */
  @Builder
  weekSelectors() {
    Row({ space: 8 }) {
      this.weekCategorySelect()
      this.weekTypeSelect()
    }
    .height(56)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  comicRows() {
    List({ space: 1 }) {
      LazyForEach(this.dataSource, (comic: Comic) => {
        ListItem() {
          ComicRow({
            comicId: comic.id, coverUrl: comic.coverUrl, title: comic.title, author: comic.author,
            onOpen: () => { NavUtil.openJmComic(comic.id, comic.title); }
          })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .id('jmWeekComic' + comic.id)
      }, (comic: Comic) => comic.id)
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .layoutWeight(1)
    .divider({ strokeWidth: 0.5, color: $r('app.color.divider') })
    .edgeEffect(EdgeEffect.Spring)
    .scrollBar(BarState.Off)
    .contentStartOffset(this.topAvoid + 56)
    .contentEndOffset(32)

    .id('jmWeekComicRows')
  }

  build() {
    NavDestination() {
      
        Column({ space: 0 }) {
          if (this.catLoading || this.catError.length > 0) {
            PageStateView({
              busy: this.catLoading, errorText: this.catError,
              onRetry: () => { void this.loadCategories(); }
            }).layoutWeight(1)
          } else if (this.loading || this.error.length > 0 || this.itemCount === 0) {
            PageStateView({
              busy: this.loading, errorText: this.error,
              onRetry: () => { void this.loadComics(); }
            }).layoutWeight(1)
          } else {
            this.comicRows()
          }
        }
        .width('100%').height('100%')
        // STACK 标题栏悬浮在内容之上：内容从状态栏下方 + 标题栏高度之后开始，避免被标题栏遮挡

      
    }

    .title({ builder: this.pageTitle(), height: this.topAvoid * 2 + 56 }, {
      barStyle: BarStyle.STACK,
      scrollEffectOptions: {
        scrollEffectType: ScrollEffectType.GRADUAL_BLUR
      },
      systemMaterial: NativeMaterial.title(true)
    })
    .hideTitleBar(false)
    .backgroundColor($r('app.color.bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
