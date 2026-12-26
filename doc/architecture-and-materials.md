# JMComic HarmonyOS 组件与材质设计评审

基线为 master 的 `57c260e`（v1.2.1，versionCode 22）。以下路径默认从 [entry/src/main/ets](../ohos/entry/src/main/ets/) 开始。第 1 至 3 节保留改造前的评审，行号和组件统计对应此基线。第 4 节记录本轮实际实现。下方的本地链接指向当前工作区。

## 本轮改造结果

| 范围 | 已接入的实现 |
|---|---|
| 正文材质 | [JmSurface](../ohos/entry/src/main/ets/ui/material/JmSurface.ets) 在 SearchBar、DetailActionBar 和 ReaderProgressPanel 中使用，深浅色各新增 6 个资源 |
| 原生材质 | [NativeMaterial](../ohos/entry/src/main/ets/ui/material/NativeMaterial.ets) 负责标题栏、四个半模态和两个 HDS 底栏的材质配置 |
| 列表 | [ComicRow](../ohos/entry/src/main/ets/components/comic/ComicRow.ets) 用于六个页面。[PageStateView](../ohos/entry/src/main/ets/components/feedback/PageStateView.ets) 用于四个页面。[LoadMoreFooter](../ohos/entry/src/main/ets/components/feedback/LoadMoreFooter.ets) 用于六个页面 |
| 分页 | [ComicPagination](../ohos/entry/src/main/ets/data/model/ComicPagination.ets) 按当前查询的累计条数、空页和重复页判断结束。搜索使用已提交的关键词和排序。收藏和评论保留首屏估算与本地缓存 |
| 阅读 | [ReadingOptionsList](../ohos/entry/src/main/ets/components/settings/ReadingOptionsList.ets) 合并两套 14 项设置。ReaderTopBar 和 ReaderProgressPanel 只负责界面和事件。像素缓存移至 [data/cache](../ohos/entry/src/main/ets/data/cache/ReaderImageCache.ets) |
| 主题前景 | [ThemePalette](../ohos/entry/src/main/ets/ui/theme/ThemePalette.ets) 负责 9 种主题和固定深色阅读面板。主导航应用 WithTheme，默认按钮与开关使用系统色。参见[实测记录](ui/verification.md)。 |
| 验证 | 主源码 69 个文件，深浅色各 37 个颜色资源。完整 HAP 构建成功。13 项本地测试通过，含 5 项[查询与分页测试](../ohos/entry/src/test/ComicPagination.test.ets) |

### 真机回归记录

在 HUAWEI Pura 70（HarmonyOS 7.0.0，API 26.0.1）竖屏上覆盖安装签名 HAP，使用 DevEco Studio 设备投屏、ArkUI 检查器和真机 UI 测试核对。未发布。

- 搜索背板实测高度 44 vp、圆角 22 vp。详情页用前景内容确定封面区高度，三行标题下的操作栏不再伸出背景。深色蓝色标签在 `bg_fill` 上的理论对比度由 1.99 提高至 5.72。
- 连续阅读时，跳页、续读和图片加载后的定位以目标页为准，收到用户滚动时再跟踪首个可见项。检查器中 `readerStripPageN` 对应从 1 开始的连续列表序号。回归时同时检查页码、列表项和实际画面，末页受列表底部约束时允许上一页部分可见。
- 已验证滑块从第 10 页跳到第 21 页、退出后续读、连续滑动、工具栏开关和双击缩放还原。单章时隐藏前后章操作。点按容许位移为 8 vp，避免滑动松手误触翻页。横屏、平板、跨章预载、双指缩放和性能数据待补测。

**建议保留单 entry 和现有导航，先统一“一个界面上的哪一层负责绘制背景”。** 自定义内容可以放在系统支持的标题栏里获得原生光感，也可以在正文里共用自定义背板。阅读器要单独控制成本，优先保证白色漫画页上的文字对比度、拖动响应和滚动帧率。

## 1. 现有结构能支撑下一轮迭代

[工程配置](../ohos/build-profile.json5)中目标与兼容版本都是 26.0.0。[入口配置](../ohos/entry/src/main/resources/base/profile/main_pages.json)列出 LaunchPage、MainPage。MainPage 管理 Navigation 和四个 HdsTabs 页签，分别挂载 MePage、FavoritesContent、DiscoverPage、CategoryPage。[路由表](../ohos/entry/src/main/resources/base/profile/router_map.json)注册 15 个二级目的地。

| 主源码目录 | 文件数 | 物理行数 | 判断 |
|---|---:|---:|---|
| pages | 21 | 9,279 | 页面组织清楚。阅读器、详情页同时处理渲染和较多业务状态，适合按交互拆分 |
| components | 10 | 1,021 | 8 个 UI 组件、1 个设置样式辅助文件、1 个图片缓存类。控件已有复用，完整内容行和面板复用不足 |
| data | 13 | 5,232 | 请求、缓存、下载、数据库、偏好有分工。分页契约和缓存归属值得先整理 |
| common | 12 | 2,627 | 日志、路由、翻译、主题、阅读配置都在这里。建议把新增 UI 样式放到独立的 ui 目录 |
| entryability | 1 | 276 | 保留启动、窗口、安全区及系统配置职责 |
| 合计 | 57 | 18,435 | 包括空行与注释。测试目录另有 4 个 ETS 文件 |

按相对路径静态 import 构图，未发现文件级循环引用。仍有目录职责交叉。最明确的一处是 [CacheManager.ets](../ohos/entry/src/main/ets/data/cache/CacheManager.ets) 从 components 导入 ReaderImageCache。后者负责像素缓存、并发和读取，不渲染 UI。下次调整图片链路时把它移入 data/cache，保持原有缓存实例、限额、预取和清理语义。无需为调整目录同时重写下载队列。

### 先修会影响复用的行为差异

| 位置 | 从代码推导的风险 | 建议与验证 |
|---|---|---|
| [SearchPage.ets 第 168 行](../ohos/entry/src/main/ets/pages/SearchPage.ets) 和 [第 305 行](../ohos/entry/src/main/ets/pages/SearchPage.ets) | 搜索 A 后输入 B 但不提交，触底仍用当前输入请求下一页。输入变化没有更新 requestSeq，可能把 B 的第二页追加到 A | 分离输入草稿和已提交的关键词、排序。提交时保存查询快照并递增序号，翻页和重试读取快照。验证清空、切排序、数字 ID 回退和慢响应 |
| [JmApi.ets](../ohos/entry/src/main/ets/data/api/JmApi.ets) 第 693、710、725、984、1117 行 | 用本页返回条数当页容量。假设总数 45，每页 20，末页返回 5，会把总页数算为 9，触发额外请求 | 优先使用服务端可信分页信息。若只有总数，按同一查询累计已收到的原始条数判断结束，空页停止。固定页容量仅在接口保证时使用。测试 0、20、40、45 条和重复页 |
| [SearchPage.ets](../ohos/entry/src/main/ets/pages/SearchPage.ets) 与 [JmPromotePage.ets](../ohos/entry/src/main/ets/pages/JmPromotePage.ets) | 搜索追加失败会进入整屏错误分支，推荐分区追加失败则缺少明确提示 | 把首屏失败、已有内容刷新失败、追加失败分开。后两者保留内容，追加错误只在列表尾部重试 |
| [Database.ets](../ohos/entry/src/main/ets/data/database/Database.ets) 与 [EntryAbility.ets](../ohos/entry/src/main/ets/entryability/EntryAbility.ets) | 查询映射抛错可能跳过结果集关闭。同步 try/catch 也无法接住窗口接口返回的 Promise 拒绝 | 在持有结果集的调用层用 finally 关闭，窗口异步调用显式处理拒绝。避免在每次读列处吞异常 |

这些是静态审查的风险点，尚未通过线上接口或设备复现。建议将分页修正与视觉改动分开提交。

## 2. 组件复用清单

**优先提取重复内容，保留容器语义。** 例如漫画行的根节点用 Row，调用方保留 ListItem、LazyForEach、稳定 key、测试 ID 和滚动安全区。这样每周必看无需引入分页，发现页也能保留自己的 Refresh 和缓存。

| 现状 | 建议边界 |
|---|---|
| NetworkImage 已被 9 个页面调用，共 11 处。搜索、推荐分区、分类、每周必看、收藏、发现最新都有 80 × 110 封面、两行标题、可选作者 | 抽 `ComicRow`，输入 comicId、coverUrl、title、author 和 onOpen。复用 NetworkImage，保留失败点击重试。首页横向卡片和历史行尺寸、附加信息不同，暂不并入 |
| 多页重复加载、空态、错误、加载更多 | 抽 `PageStateView` 和 `LoadMoreFooter`。只有存在第二个相同分页契约时才共享控制器，保留 ArrayDataSource 实例，调用 replaceAll、addAll、clearData |
| 阅读设置页和阅读器半模态各有 5 个 SettingSelect、9 个 SettingSwitch | 先共享选项值、翻译键、显示顺序和转换，再共享 `ReadingOptionsList`。由宿主给出值和事件。复用 ReadingConfig 持久化，阅读器独有的模式切换、锚点恢复、音量键、常亮与预加载留给 ReaderPage |
| SettingItem、SettingSelect、SettingSwitch 等已经共用 SettingCorner，背景分别挂在 ListItem 或内部 Row | 提取共同的图标、标题、尾部插槽和行间距。保留专用控件事件。进入半模态时可选择透明或弱填充行，避免不透明行遮满系统背板 |
| SearchBar 已覆盖 3 个入口 | 维持输入、清空、排序、提交、入口点击契约。将外观独立到背景层，保留 TextInput 实例、光标、焦点和 itemId |
| [ReaderPage](../ohos/entry/src/main/ets/pages/reader/ReaderPage.ets) 共 2,579 行、40 个 @State、19 个 @Builder | 先拆进度面板、顶部工具栏、设置列表。页码、拖动阶段和章节事件由父组件协调。连续滚动、缩放和预加载暂时保留在原处 |
| [ComicDetailPage](../ohos/entry/src/main/ets/pages/ComicDetailPage.ets) 共 1,233 行、25 个 @State | 提取标题按钮、操作行、章节选择。保留单一 bindSheet 挂载点和 sheetKind，避免收藏与下载互相覆盖 |

六个漫画行可对照 [搜索](../ohos/entry/src/main/ets/pages/SearchPage.ets)、[推荐分区](../ohos/entry/src/main/ets/pages/JmPromotePage.ets)、[分类](../ohos/entry/src/main/ets/pages/JmCategoryPage.ets)、[每周必看](../ohos/entry/src/main/ets/pages/JmWeekPage.ets)、[收藏](../ohos/entry/src/main/ets/pages/FavoritesContent.ets)、[发现最新](../ohos/entry/src/main/ets/pages/DiscoverPage.ets)。阅读设置可对照 [独立页面](../ohos/entry/src/main/ets/pages/settings/ReadingSettings.ets)与[阅读器内设置](../ohos/entry/src/main/ets/pages/reader/ReaderPage.ets)。

### 目录按使用范围逐步引入

```text
ets/
  ui/material/
    SurfaceTokens.ets         圆角、描边、层级与资源引用
    SurfacePolicy.ets         由显示场景、偏好、设备能力决定绘制方式
    JmSurface.ets             正文背板和一个内容插槽
    NativeMaterial.ets        标题栏、HDS 页签、Sheet 各自的配置工厂
  components/
    comic/ComicRow.ets
    feedback/PageStateView.ets
    feedback/LoadMoreFooter.ets
    settings/ReadingOptionsList.ets
  pages/
    detail/DetailActionBar.ets
    reader/ReaderProgressPanel.ets
    reader/ReaderTopBar.ets
  data/cache/ReaderImageCache.ets
```

只在一处使用的小布局先保留局部 @Builder。出现跨页复用、独立交互或需隔离状态更新时再提取 @Component。延续项目 V1，输入用 @Prop，事件用显式类型回调，组合用 @BuilderParam。ui/material 不导入业务页面、JmApi、Settings 或导航。目录树只列出建议的变化，现有路由入口可以保持原路径。

## 3. 自定义组件怎样使用高级材质

### 先看组件挂在哪里

[module.json5](../ohos/entry/src/main/module.json5) 已启用应用级 UIMaterial。通用属性 `.systemMaterial(...)` 只在 Navigation、NavDestination 的标题栏和横向 Tabs 的底部 TabBar 中生效。放在普通 Stack 里的悬浮 Row，即使恰好贴着屏幕顶部，也仍然属于正文。把 Row 封装成自定义组件，或改用属性修改器，都不会改变这个条件。[华为通用属性说明](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-references/ts-universal-attributes-image-effect/)

| 宿主 | 做法 | 要验什么 |
|---|---|---|
| 自定义标题按钮、分段选择器 | 在 .title() 的构建函数中放自定义内容，对内部实际的 Button 或一组按钮的 Row 设置系统材质 | 标题 options 主要作用于系统返回键和非自定义菜单，不能假定所有自定义子节点都已自动获得材质 |
| 主页与阅读器 HdsTabs | 继续使用 barFloatingStyle 的 systemMaterialEffect。默认改为 ADAPTIVE，只有明确要求固定档位时才查询支持类型并选择档位 | HDS 和 ArkUI 的材质枚举不同。现有两处都固定为 EXQUISITE，需实测低算力和持续阅读场景 |
| bindSheet 半模态 | 由 SheetOptions.systemMaterial 显式设置，内容组件只管布局。保留各页面 detents、preferType、关闭回调和安全区 | 对比系统材质单独启用和仅用 blurStyle 两种配置，按设备选一路。不能仅凭两个字段同时出现就判定必然叠加或失效 |
| Select、Toggle、Slider 等 | 先核对控件自带的适配能力，再决定是否自绘背景。控件本身和包住它的 Row 分别判断 | 选中态、禁用态、键盘操作、菜单与滑块对比度 |
| 普通正文、浮层、卡片 | 用 JmSurface 统一表达需求，选择背景模糊、静态半透明填充或实色 | 这里的自定义外观不能保证复刻系统折射、反色和光感交互 |

原生能力依据见[组件适配沉浸光感](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-immersive-light-sense-component-adaptation/)、[HDS 材质配置](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ui-design-hds-component-material/)及[材质差异说明](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-immersive-light-sense-faq/)。

### 把视觉意图与绘制方式分开

页面只声明用途，例如“媒体操作栏”“搜索输入框”“阅读进度面板”。宿主知道自己是否真的在标题栏或系统弹层中。普通正文组件没有选择原生标题栏材质的开关，从接口上避免误用。初期实现可以很小。

1. **原生路径**由标题栏、页签、半模态分别封装。ArkUI 的 getMaterialInfo() 用于读应用配置，isImmersiveMaterialSupported() 用于判断设备支持，getGlobalMaterialLevel() 用于读档位。三者都不能判断当前节点的宿主。能力判断失败时保留可读底色。不要在每个列表行查询能力。
2. **动态磨砂**只给有内容从背后经过的小面积浮层。优先用 backgroundBlurStyle 选择标准厚度。需要独立控制半径、饱和度、亮度、混色时，改用 backgroundEffect。不要在同一个背板同时叠加两种背景模糊。文字和图标保持清晰，避免在整个控件上调用 .blur()。[高效使用模糊](https://developer.huawei.com/consumer/cn/doc/HarmonyOS-Guides/ui-use-blur-efficiently/)
3. **静态质感**用于已有模糊封面、纯色底或频繁滚动区域。组合半透明填充、上缘微亮渐变、细描边和柔和外阴影。外壳负责阴影，内层负责圆角裁剪。装饰层不接收触摸，交互由真实按钮或输入框承担。按压时可短暂调整高光强度，避免追踪每一帧触摸坐标。
4. **实色兜底**用于高对比需求、背景不可控、设备能力不足或关闭效果时。普通内容用 bg_surface 或 bg_elevated，阅读器采用固定深色资源与 text_on_reader。自定义效果单独控制，不能把系统不支持光感当成自动改用高成本实时模糊的理由。

如果目标是有明显边缘折射的玻璃，可先拿详情页已解码的封面做局部原型。该背景来源可控，可以按封面的裁剪、缩放位置映射纹理，比较边缘折射和仅绘制轮廓高光的差异。普通组件的 materialFilter 是滤镜入口，不能借它把任意内容区变成系统光感宿主。这里不建议添加持续截取阅读页、回读像素、再上传纹理的通路。[滤镜绘制顺序](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-attributes-filter-effect/)

### 在现有页面中落地

| 页面和定位 | 具体调整 |
|---|---|
| [详情页标题](../ohos/entry/src/main/ets/pages/ComicDetailPage.ets) | 现有两个 40 vp 按钮是自定义 UI 使用原生材质的例子。抽成 JmTitleIconButton，保持 .title() 宿主。第 72 行固定蓝色赋色改为资源或移除额外染色，验收藏状态和浅色封面 |
| [详情页操作行](../ohos/entry/src/main/ets/pages/ComicDetailPage.ets) | **第一个试点。** 封面背景在第 563 行已模糊。评论、分享、点赞、下载四个透明按钮共用一块静态背板，保留 72 vp 行高、按钮反馈和 heroActionRow 标识。先不增加第二次模糊。开始阅读保留品牌色 |
| [发现页分段栏](../ohos/entry/src/main/ets/pages/DiscoverPage.ets) | **原生对照。** titleSwitcher 已在 .title() 内。只给包住两段的内层 Row 尝试 THIN，外层保留位置偏移，选中段继续使用主题色。不要把顶部和左侧留白算进背板 |
| [SearchBar](../ohos/entry/src/main/ets/components/SearchBar.ets) | 现实现为透明背景、描边、硬编码阴影。将阴影改为资源。首页入口和两个输入页默认用静态填充。搜索结果在搜索框下方顺序排布，模糊看不到列表穿过。确实想做悬浮搜索时，再选标题栏自定义布局或正文重叠布局，并给列表预留首行偏移 |
| [阅读器进度](../ohos/entry/src/main/ets/pages/reader/ReaderPage.ets) | progressPanel 当前是透明底，白字可能压在白页上。先给面板整体用 reader_overlay，保留滑块与章节键。若仍不足再加深遮罩。只对这一小块评估动态磨砂，不处理整屏、ReaderImage 和点击手势层 |
| [阅读器返回键](../ohos/entry/src/main/ets/pages/reader/ReaderPage.ets) | 当前为遮罩色加阴影，页面隐藏标题栏。保留该结构，避免为一个按钮改变全屏、安全区、状态栏和返回逻辑 |
| [主页](../ohos/entry/src/main/ets/pages/MainPage.ets) 与 [阅读器底栏](../ohos/entry/src/main/ets/pages/reader/ReaderPage.ets) | 共享 HDS 材质配置，分别保留导航与命令行为、选中态、底部间距 |
| [详情](../ohos/entry/src/main/ets/pages/ComicDetailPage.ets)、[阅读器](../ohos/entry/src/main/ets/pages/reader/ReaderPage.ets)、[收藏](../ohos/entry/src/main/ets/pages/FavoritesContent.ets)、[设置](../ohos/entry/src/main/ets/pages/settings/SettingsPage.ets) 的半模态 | 前两处同时写了 blurStyle 和 systemMaterial，收藏未显式配置材质，设置使用 blurStyle。先统一每种背景的选择规则，再分别回归开关及关闭回调。阅读器关闭时必须更新音量键订阅 |

## 4. 当前组件的接入方法

在正文中用一个背板承载一组操作。以下示例的内容替换为调用方自己的控件。实际调用见 [DetailActionBar](../ohos/entry/src/main/ets/pages/detail/DetailActionBar.ets) 与 [ReaderProgressPanel](../ohos/entry/src/main/ets/pages/reader/ReaderProgressPanel.ets)。

```ts
JmSurface({ surfaceRole: SurfaceRole.MediaActions, cornerSize: 22 }) {
  Row() {
    // 放置按钮，事件由宿主接收。
  }
  .width('100%')
}
```

| SurfaceRole | 背景与约束 |
|---|---|
| Card | 实色 bg_surface，作为默认背景 |
| Search | search_surface 和 divider，输入节点保持原位 |
| MediaActions | action_surface_tint 与 action_surface_edge，适用于已有模糊的封面背景 |
| ReaderProgress | reader_panel 与 reader_panel_edge，固定深色底。仅开启沉浸光感且为高算力档时使用局部背景模糊 |

组件宽度跟随父容器，内容通过一个无参 @BuilderParam 插槽传入。搜索栏的输入、清除与排序事件保留在 SearchBar 内。详情页按钮由 [JmActionButton](../ohos/entry/src/main/ets/ui/controls/JmActionButton.ets) 提供图标、标签和按压响应。材质映射暂时集中在 JmSurface 内部，尚未增加独立的用户偏好或全局设置。

在实际标题栏内使用 NativeMaterial.title() 配置内层 Row 或 Button，参考 [DiscoverPage](../ohos/entry/src/main/ets/pages/DiscoverPage.ets)。没有材质时保留底色。半模态单独使用 NativeMaterial.sheet()，不支持时回退到标准背景模糊。HDS 页签调用 NativeMaterial.tabs()，保留各自的事件与底边距。

## 5. 实施与验收

| 批次 | 交付范围 | 验收重点 |
|---|---|---|
| 1 | 详情操作行静态背板、发现标题栏原生对照、阅读进度深色遮罩 | 深浅模式，纯白、纯黑、高饱和封面，长标题，大字号，点赞和下载状态。切换效果不改变触控区域 |
| 2 | HDS 自适应档、四处半模态的配置策略、SearchBar 样式资源 | 手机竖屏、平板横屏、分屏。检查菜单和键盘焦点、首行位置、底部按钮、关闭后的音量键与状态栏 |
| 3 | 搜索查询快照及分页边界测试。独立提交 ComicRow 和 LoadMoreFooter | 先迁移搜索与推荐，再迁移其他四页。验证刷新、追加失败、切排序、离线缓存、长列表滚动、重进页面与封面重试 |
| 4 | 共享阅读设置与拆分阅读器工具栏 | 两个入口逐项核对 14 个设置。切换六种模式、边界切章、预加载、双指缩放后横移、滑块拖动和退出恢复 |

**真机对比方法**　固定同一设备、刷新率、亮度和本地章节，先预热图片缓存，再分别测原版、静态背板、局部实时模糊。每组重复相同的滚动和开关工具栏操作，记录帧耗时 P95、掉帧、内存峰值和持续阅读温升。检查 hilog 中是否出现新的 `Material inactive: out of scope`。若动态方案没有可见收益或明显增加掉帧，保留静态方案。日志没有告警也需要看实际显示效果。

**改造前的检查结果**　仓库 build-verify.ps1 -SkipBuild 通过，22 组深浅颜色、277 个翻译键和 15 个路由条目一致。DevEco MCP 覆盖全部 57 个主源码文件，报告 0 个错误、92 个警告、1 条信息。警告包括 48 条异常处理、36 条未使用声明、8 条 List 尺寸建议。List 已用 layoutWeight 的位置要结合父布局判断，不能批量填满屏高。另有 [ReaderPage 第 1542 行](../ohos/entry/src/main/ets/pages/reader/ReaderPage.ets) 的 onScroll 弃用提示。test-local.ps1 的 8 项测试全部通过，覆盖翻译、ArrayDataSource 和 JmCrypto。本轮改造后的结果见文档开头。
