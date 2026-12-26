# JMComic HarmonyOS

禁漫天堂（JMComic / 18comic）的鸿蒙原生漫画阅读器，基于 ArkTS / ArkUI 开发，支持 HarmonyOS NEXT（API 26+）。

> 本项目对照 [JMComic-Crawler-Python](https://github.com/hect0x7/JMComic-Crawler-Python)（`jm_toolkit.py` / `jm_config.py`）与 [PicaComic](https://github.com/wgh136/PicaComic) 实现，API 加解密、图片反打乱算法均与参考实现逐行对齐。

## v1.3.0

普通页面避让状态栏和底部系统手势区，状态栏透明、标题栏模糊覆盖状态栏，列表可透出滚动内容；搜索标题栏与系统返回键自适应排布，首页继续阅读直接进入对应章节与页码，详情展开 / 收起包含标签；详情缓存同步保存收藏状态，收藏页支持取消收藏并同步清理缓存。此版本也整合了主题、大字号、跨章慢图、断网续读、下载恢复和目录迁移修复。 [发布说明](doc/releases/v1.3.0.md) · [安全区验收](doc/ui/safe-area-verification.md)

## 目录

- [声明](#声明)
- [项目简介](#项目简介)
- [功能特性](#功能特性)
- [项目架构总览](#项目架构总览)
- [技术栈](#技术栈)
- [模块目录说明](#模块目录说明)
- [核心模块深度解析](#核心模块深度解析)
- [数据流](#数据流)
- [权限说明](#权限说明)
- [构建配置](#构建配置)
- [安装调试](#安装调试)
- [开发指引](#开发指引)
- [反馈](#反馈)
- [致谢](#致谢)
- [许可证](#许可证)

## 声明

- 本项目是**开源学习与技术研究**项目，与禁漫天堂（JMComic / 18comic）官方无任何关联，未获其授权。
- 漫画内容的版权归版权方 / 原作者所有，本项目不存储、不分发任何漫画内容；请勿将本项目用于传播、盈利等商业用途。
- API 对接与算法实现对照以下开源参考项目完成，若有侵权请提 Issue 或联系仓库维护者，将第一时间处理：
  - [JMComic-Crawler-Python](https://github.com/hect0x7/JMComic-Crawler-Python)
  - [PicaComic](https://github.com/wgh136/PicaComic)
- 本项目按 "AS IS" 提供，不作任何明示或暗示的担保；因使用本项目产生的任何风险与责任，由使用者自行承担。
- 请遵守所在地区的法律法规，未满 18 周岁者禁止使用。

## 项目简介

JMComic HarmonyOS 是一款运行在 HarmonyOS NEXT 上的单漫画源（JM）漫画客户端，覆盖「浏览 → 搜索 → 详情 → 阅读 → 收藏」完整链路，重点投入阅读器的沉浸体验与渲染性能。

| 项目 | 说明 |
|------|------|
| 包名 | `com.jmcomic.harmony` |
| 当前版本 | 1.3.0（versionCode 23） |
| 目标 API | 26（HarmonyOS NEXT） |
| 开发语言 / UI 框架 | ArkTS / ArkUI 声明式（Stage 模型，单 `entry` HAP 模块） |
| 设备类型 | phone / tablet / 2in1 |
| 第三方运行时依赖 | 无（`oh-package.json5` dependencies 为空） |
| 参考基准 | JMComic-Crawler-Python（加解密 / 反打乱）、PicaComic（客户端交互） |

## 功能特性

**浏览与发现**
- 最新漫画、分类浏览、每周必看、推荐专题、热搜词搜索、作品 ID 精确搜索与搜索历史
- 发现页分区横滑列表（连载更新 / 推荐本本 / 去码全彩化等），主页、最新双 Tab
- 收藏页与发现页本地列表缓存：冷启动 / 弱网先展示缓存内容再后台刷新，请求失败保留缓存列表；修复禁漫主页退出重进后空白
- 首页继续阅读卡直接解析章节目录并跳转到上次阅读的章节与页码，不再先进入详情页；章节记录失效时回退首章

**账号与收藏**
- JM 账号登录、自动签到、多文件夹收藏夹（含收藏夹选择面板）
- 收藏页系统标题栏 + 收藏夹下拉（新建 / 删除），支持下拉刷新首屏；每行提供取消收藏按钮并支持长按确认，取消后同步移除列表、收藏夹缓存与详情缓存，返回收藏页时静默刷新最新列表
- 历史记录、下载记录、账号管理，均由 SQLite 持久化；首页历史缩略图即时刷新，历史列表显示作者，我的页提供历史 / 下载卡片（封面横滑，图片显示可在设置中关闭）；历史支持长按删除单条与标题栏一键清空（均带确认）

**下载与离线**
- 章节真实下载：选章下载、暂停 / 继续 / 重试与页级进度，后台长时任务，删除记录自动清理文件并联动清理图片缓存
- 下载写入系统 Download 目录：文件管理器直接可见，无需额外权限；旧沙箱下载数据启动后自动迁移，读取与删除新旧目录全覆盖
- 离线阅读：图片列表随下载持久化，断网可读已下载章节；章节加载本地优先秒切，离线快速失败，不再等待网络超时转圈
- 详情本地秒开：下载时自动缓存详情 / 封面 / 前 3 页评论（可关），浏览过的评论页逐页缓存离线可回看，支持「离线优先」跳过联网刷新；收藏状态随详情缓存保存，旧缓存在联网时自动补验
- 图片持久缓存：封面/缩略图与阅读页图统一先走本地缓存再加载网络，缓存常驻，仅超容量挡位上限时按最近使用时间淘汰（阅读页图先淘汰、缩略图最后淘汰），阅读中漫画资源受保护不受淘汰影响
- 相关推荐离线可用：浏览即缓存相关推荐数据与封面，断网重进详情页可展示；封面未缓存的条目不显示，避免灰块占位
- 阅读页图片加载稳定：下载 30 秒超时 + 可见页优先的后台并发调度，单张异常图不再导致整页永久转圈
- 缓存管理：缓存 / 下载占用展示，缓存上限挡位（不限 / 500 MB / 200 MB / 100 MB / 50 MB），清理缓存带确认与释放量提示

**在线阅读**
- 六种阅读模式：从左至右 / 从右至左 / 从上至下 / 连续滚动 / 双页 / 双页反向
- 多种翻页方式（点按 / 音量键 / 自动翻页 / 双指缩放）、双击缩放、书签页码信息
- 单页 / 双页 / 连续三模式 `LazyForEach` 惰性构建，切章不再整章节点重建
- 连续滚动稳定：手势护栏 + 漂移欠账补偿 + 前瞻预热，消除图片加载引起的滑动跳动

**沉浸体验**
- 沉浸式详情页：封面模糊大图 + 深浅自适应渐变遮罩全屏延伸，悬浮光感材质标题栏
- 详情页信息栏：名称栏完整展示 ID / 作者 / 更新日期，简介、名称 / 作者与标签可通过胶囊按钮展开 / 收起，标签点击直达搜索
- 统一 `SearchBar` 搜索栏（首页 / 搜索入口 / 搜索结果页），描边 + 投影 + 排序下拉内嵌搜索栏；搜索页与搜索入口页标题栏为无文字自适应搜索栏，与系统返回键共同占满宽度
- 全屏安全区：状态栏与底部手势指示条背景透明，列表内容可延伸至状态栏后方，标题栏渐变模糊覆盖状态栏；普通标题页保留系统返回键；首页悬浮页签与阅读器保持沉浸布局
- 阅读器工具栏：顶部悬浮漫画 / 章节标题，底部 HdsTabs 四按钮（自动翻页 / 章节 / 进度 / 设置），进度按钮为圆环图标，打开工具栏自动展开进度面板，进度条下提供上一章 / 下一章按钮
- 阅读器边界交互：连续滚动模式整份列表下拉刷新式位移，松手达阈值切章；翻页模式显示过渡页提示，再次点击对应区域切章
- 章节预载：可预载下一章页列表与首屏图片（1-2 章可设），翻页模式命中缓存直接进入下一章，连续模式自动拼接下一章实现跨章无缝滚动，超出设置的预载数据自动销毁
- 阅读器内状态栏全程隐藏（打开菜单 / 半模态不恢复，退出自动还原）
- 详情页点击即转场（章节图片由阅读器异步自取、loading 反馈、失败可重试）

**图片与网络**
- 图片反打乱：内置 JM 分段打乱逆向重组（scramble 解码），按 `jm_toolkit.py` 的 `get_num` 计算分段数、`decode_and_save` 整段逆序重组像素
- 双网络栈图片下载：http 栈失败或返回反爬页时自动切换系统下载服务栈重试
- 动态域名：内置列表 → 远端配置（密文下发，24h 更新）→ 备用列表多级回退，图床分流可切换
- 图片线路测速与自动切换：启动自动测速（24h 保鲜）与阅读失败兜底，手动测速弹窗展示全部节点速度并切换最快图床，线路延迟实时显示

**个性化与其它**
- 深色模式：跟随系统 / 禁用 / 启用；多套预设主题色
- 繁体转简体：全局转换开关（默认开），接口与本地数据全链路繁转简
- 中文 / 英文国际化
- 独立启动页（首帧显示 + 历史数据预热 + 600ms 最短展示）
- 应用内更新日志（关于页，按版本倒序展示历史更新内容）
- 漫画评论与回复查看、点赞 / 分享 / 下载入口

## 项目架构总览

单模块（`entry`）Stage 模型应用，UI 页全部挂在 `Navigation` + `NavDestination` 体系内，自下而上分为四层：

```
┌──────────────────────────────────────────────────────────────┐
│ UI 层  pages/ + components/                                  │
│   LaunchPage → MainPage(底部 4 Tab: 主页/收藏/发现/分类)     │
│   DiscoverPage · SearchPage · CategoryPage · ComicDetailPage │
│   reader/ReaderPage · history/download/account…              │
│   settings/* · ReaderImage/NetworkImage/Setting*              │
├──────────────────────────────────────────────────────────────┤
│ 状态层  AppStorage + ArrayDataSource                         │
│   @StorageProp(themeColor/darkMode…)                         │
│   ArrayDataSource（LazyForEach 数据源，replaceAll / addAll）  │
├──────────────────────────────────────────────────────────────┤
│ 数据层  data/                                                 │
│   api/JmApi（加解密客户端）· database/Database（SQLite）      │
│   preferences/Settings（键值）· model/（Comic、Chapter…）      │
├──────────────────────────────────────────────────────────────┤
│ 基础层  common/                                               │
│   Network（双栈 HTTP）· JmImage（反打乱管线）· Constants      │
│   Logger · ThemeManager · Translations · ReadingConfig        │
│   NavUtil · ArrayDataSource                                   │
└──────────────────────────────────────────────────────────────┘
```

- **路由**：`main_pages.json` 仅含 `LaunchPage`（首帧）与 `MainPage`；其余 15 个页面通过 `router_map.json`（`buildFunction` 声明式路由）注册，由 `NavUtil.push(name, params)` 跳转。
- **启动流**：`LaunchPage` 首帧 → `Database.queryHistory()` 预热 → 600ms 最短展示 → `MainPage`；`setupWindow` 幂等，启动页与主页共用。
- **全局状态**：主题色 / 深色策略走 `AppStorage`，组件用 `@StorageProp` 响应；列表状态由各页面持有的 `ArrayDataSource` 管理。

## 技术栈

| 类别 | 选型 | 说明 |
|------|------|------|
| 语言 | ArkTS | TypeScript 方向的鸿蒙语言，全程严格类型（禁 `any` / `unknown`） |
| UI 框架 | ArkUI 声明式 | Stage 模型 `UIAbility`，`Navigation` + `NavDestination` 页面体系 |
| 状态管理 | V1（`@State` / `@Prop` / `@StorageLink` / `@StorageProp`） | 不与 V2 混用 |
| 网络 | `@ohos.net.http` | 统一收敛在 `common/Network.ets`（get / getWithStatus / getBytes / getBytesViaDownload / post） |
| 关系型数据库 | `@ohos.data.relationalStore` | SQLite `pica_comic.db`，安全级别 S1 |
| 键值存储 | `@ohos.data.preferences` | `data/preferences/Settings.ets` 封装的设置项 |
| 图片 | Image Kit（`@kit.ImageKit`） | 解码显式 `desiredPixelFormat: RGBA_8888`，ReaderImage 像素 LRU（12 张 / 96MB 预算） |
| 加密 | `@ohos.security.cryptoFramework` + 纯 ArkTS md5 | AES256-ECB 数据解密；md5Hex 已与 Python/Node hashlib 逐位对拍 |
| 日志 | `@ohos.hilog` | `Logger.ets` 按 TAG 过滤，发布版默认 INFO（排障可 `setLevel(DEBUG)`） |
| 材质 | `systemMaterial` 沉浸光感 | API 26 UIMaterial，见[核心模块深度解析](#核心模块深度解析) §5 |
| 构建 | hvigor（DevEco Studio / devecocli） | `modelVersion 5.0.0`，`assembleHap --mode module` |
| 单元测试 | `@ohos/hypium` 1.0.19 | devDependency，随 DevEco 模板生成 |
| 运行时第三方依赖 | **无** | 全部能力基于系统 Kit |

## 模块目录说明

```
JMComic-HarmonyOS/
├── README.md / LICENSE / agent.md     -- 项目文档（agent.md 为开发规范与工程要点）
├── scripts/
│   ├── build-verify.ps1               -- 构建验证：文件 → UTF-8 → 版本/颜色/翻译/路由一致性 → ArkTS/数据源规则 → hvigor
│   └── code-audit.ps1                 -- 代码质量审计：ForEach/LazyForEach、硬编码色、any、emoji 图标等统计
└── ohos/                              -- DevEco 工程根（构建在此执行）
    ├── AppScope/
    │   ├── app.json5                  -- 应用级配置：包名、版本、targetAPIVersion
    │   └── resources/                 -- 应用级字符串（app_name、权限 reason 等）
    ├── build-profile.json5            -- 签名、SDK 版本、product（default）配置
    ├── oh-package.json5               -- 依赖声明（运行时为空，devDep hypium）
    ├── hvigorfile.ts / hvigor/        -- 构建脚本与缓存
    └── entry/                         -- 唯一 HAP 模块（entry 类型）
        └── src/main/
            ├── module.json5           -- 权限、ability、routerMap、UIMaterial metadata
            ├── resources/
            │   ├── base/element/      -- 浅色颜色令牌 color.json、字符串
            │   ├── dark/element/      -- 深色颜色令牌（同名自动切换）
            │   └── profile/           -- main_pages.json、router_map.json
            └── ets/
                ├── entryability/      -- EntryAbility：窗口配置、状态栏、避让区广播
                ├── common/            -- 12 个基础模块（见下表）
                ├── data/
                │   ├── api/           -- JmApi.ets：禁漫 API 客户端；JmCrypto.ets：md5/token/base64/AES
                │   ├── database/      -- Database.ets：SQLite 封装
                │   ├── download/      -- DownloadManager.ets：章节下载队列（系统下载目录落盘与旧数据迁移、后台任务/进度/离线页列表）
                │   ├── cache/         -- ImageCache.ets：图片持久缓存（先缓存后网络）；DetailCache.ets：已下载详情/封面/多页评论本地缓存；ListCache.ets：收藏/发现列表首屏缓存；CacheManager.ets：占用统计/挡位淘汰/清理
                │   ├── preferences/   -- Settings.ets：键值存储封装
                │   └── model/         -- Chapter / Comic / ReaderParam
                ├── components/        -- 10 个复用组件
                ├── pages/             -- 16 个业务页面
                │   ├── reader/        -- ReaderPage.ets：阅读器
                │   └── settings/      -- SettingsPage / ReadingSettings / JmSettings / AboutPage
```

**`common/` 基础模块**

| 文件 | 职责 |
|------|------|
| `Constants.ets` | JM 密钥 / 域名 / UA（`ApiConstants`）、`SettingsKeys`、数据库常量、默认主题色 |
| `Network.ets` | HTTP 封装：文本 get/post、二进制 getBytes、下载栈 getBytesViaDownload、Cookie |
| `JmImage.ets` | 图片管线：请求头、魔数嗅探、分段数计算、decode、recombine（反打乱） |
| `Logger.ets` | hilog 封装与 TAG 过滤 |
| `ThemeManager.ets` | 深色策略（system / enabled / disabled）、主题色持久化、`windowBackground` 取值口 |
| `Translations.ets` | 中英文案（`Translations.t(key)`） |
| `ReadingConfig.ets` | 阅读配置（模式 / 翻页 / 缩放等） |
| `NavUtil.ets` | 路由跳转工具（push / replace / back / openJmComic） |
| `ArrayDataSource.ets` | `IDataource` 实现：`replaceAll`（整体替换）/ `addAll`（逐索引批量追加）/ `clearData` |
| `Changelog.ets` | 应用内更新日志数据（`ReleaseNote` 倒序，关于页展示） |
| `ToastUtil.ets` | Toast 统一封装（`UIContext.getPromptAction().showToast`） |

**`ui/` 视觉与控件**

- `material/NativeMaterial` 集中处理标题按钮、半模态与自适应 HDS 页签配置。
- `material/JmSurface` 为正文提供共享背板。搜索栏、详情操作组和阅读进度面板通过 SurfaceRole 选择样式。
- `controls/JmActionButton` 提供图标、单行标签、无障碍文本与按压反馈。

**`components/` 复用组件**

- `comic/ComicRow` 复用封面、标题和作者，宿主保留列表、稳定 key 和导航事件。
- `feedback/PageStateView` 处理首屏加载、错误和空态。`feedback/LoadMoreFooter` 处理追加加载和失败重试。
- `settings/ReadingOptionsList` 供独立阅读设置与阅读器半模态共用。阅读器响应模式、音量键和预载等变更。

- 搜索类：`SearchBar`（按钮态 / 输入态 + 描边投影 + 可选排序下拉）
- 图片类：`NetworkImage`（封面，无需反打乱）、`ReaderImage`（阅读器图片：下载 → 解码 → 反打乱，失败可重试）。像素 LRU、并发队列与预取位于 `data/cache/ReaderImageCache`
- 设置类：`SettingItem` / `SettingSwitch` / `SettingSelect` / `SettingCheckItem` / `SettingInfoItem` / `SettingCommon`

## 核心模块深度解析

### 1. JmApi —— API 客户端与加解密

加解密实现拆在 `JmCrypto.ets`（md5 / token / base64 / AES），`JmApi` 负责请求、域名与会话。对照 `jm_toolkit.py` 的 `JmCryptoTool` 与 `jm_config.py` 密钥参数实现：

- **请求 token**：普通接口 `md5Hex(time + APP_TOKEN_SECRET)`；`/chapter_view_template` 必须使用 `md5Hex(time + APP_TOKEN_SECRET_2)`，混用会 403。
- **响应解密**：响应 `data` 字段为 Base64 密文 → key = `md5Hex(time + APP_DATA_SECRET)`（time 与请求头一致）→ AES256-ECB 解密 → 按 Python 语义 `data[:-data[-1]]` 去尾部 padding → UTF-8 解码。
- **域名密文**：`ts` 传空串，key = `md5Hex(API_DOMAIN_SERVER_SECRET)`，解密前先去掉头部非 ASCII 字符。
- **scramble_id**：GET `/chapter_view_template?id={photoId}`，正则抓取 `var scramble_id = (\d+);`，失败回退 `220980`。
- **域名策略三级回退**：内置域名列表 → 远端域名列表（密文下发，24h 自动更新）→ 备用回退列表；图床分流（`JM_IMG_URLS` + 默认 host）可在 JM 设置页切换。
- **主要接口**：`/latest`、`/search`、`/album`（详情 + 章节）、`/chapter`（章节图片文件名）、`/hot_tags`、`/week` + `/week/filter`、`/categories`、`/login`、`/favorite`、`/check_in`、评论相关。
- APP 版本默认 `2.1.7`（`jm_config.py`），运行时可被远端 `version.json` 覆盖。

### 2. JmImage —— 图片反打乱管线

```
URL → Network.getBytes(http 栈) → 魔数嗅探(looksLikeImage)
   → 失败则 getBytesViaDownload(系统下载栈) → 再嗅探
   → Image Kit decode(RGBA_8888) → JmImage.recombine(反打乱) → PixelMap → Image
```

- **分段数 `getSegmentationNum`**：`aid < scrambleId → 0`；`< 268850 → 10`；否则 `md5(aid + 文件名去扩展名)` 的**末字符取 ASCII 码**，`< 421926 → ord % 10 * 2 + 2`，否则 `ord % 8 * 2 + 2`。
- **反打乱 `recombine`**：对齐 `decode_and_save` / `_segmentationPicture` / `stitch_img` —— 源图按 `floor(h / num)` 切段、末段附带 `h % num` 余数行；目标图从末段开始**整段逆序**贴合，**段内不旋转**；全量读像素后重建 PixelMap（显式 `srcPixelFormat: RGBA_8888`）。
- **坑位**：`createPixelMap()` 默认 `editable: false`，不能对解码产物原地 `writePixels`，必须重建。
- **缓存与 GIF**：`ReaderImageCache` 像素 LRU（12 张 / 96MB 预算，按 URL）；GIF 跳过反打乱直接显示。

### 3. ReaderPage —— 阅读器

- **进入与切章（push-first）**：详情页 `startReading` 同步转场（`NavUtil.push` 传 `images=[]`），阅读器自取首章（`silent` 模式：不弹 toast、不落盘防覆盖进度），取图完成后再做续读检查；失败置 `chapterError` → 内容层「错误 + 重试」遮罩。
- **本地优先与离线快速失败**：`loadChapter` 先读已下载章节的 `pages.json` 直接渲染（切章 / 大跨度跳页不再等网络）；未下载且 `Network.isOnline()` 判定离线时直接快速失败回退，不再死等请求超时 + 域名探测（`selectDomain` 同步加 12s 兜底与拒绝处理，杜绝永久挂起转圈）。
- **三模式 LazyForEach**：单页 / 双页 Swiper 与连续 List 的数据源 `singleSource` / `dualSource` / `stripSource` 均为 `ArrayDataSource.replaceAll`，切章 / 进入只创建 visible + cachedCount 节点（原 ForEach eager 构建一帧重建 50–120 个页面节点是掉帧主因）。
- **状态栏全程隐藏**：进入后 400ms（跨过 push 转场）隐藏、退出恢复，世代号 `statusBarGen` 防乱序；打开工具栏 / 半模态**不恢复**状态栏（恢复会回写 `topAvoidHeight` → `@StorageProp` 整树重渲染导致图片错位），工具栏 padding 直接联动 `topAvoidHeight`。
- **连续滚动稳定**：List 原生纵向滚动 + `cachedCount` 预建屏外节点；锚点 `scrollToIndex` + 80/400ms 两次重校；护栏期间屏蔽页码上报；进度 500ms 防抖落盘、退出前强制 flush。
- **连续模式缩放平移**：缩放由 `List.scale` 承担，纵向保持原生连续滚动；放大后单指横向拖动通过外层 Stack `translate(x)` 平移，范围按视口宽度与缩放值夹紧，双击复位同时清空平移。
- **expandSafeArea 整链**：图片 → 占位 Column → ListItem → 内层 List 全链设置，且滚动容器必须 `clip(false)`，否则出现避让缺口。
- **热路径 I/O 全异步**：本地命中探测（`localHit`）、`pages.json` 读写、图片原子落盘、封面读写、缓存统计与淘汰统一走 Promise 版 `fs`；仅一次性的旧目录迁移保留同步实现，并主动 `setTimeout(0)` 让出事件循环。
- 阅读器 PixelMap LRU 缓存（12 张 / 96MB 预算），诊断日志 TAG=`ReaderPage`（`fetchMs` / `totalMs` / `strip anchor`…）。

### 4. 列表渲染性能 —— LazyForEach 与 ArrayDataSource

- 长列表 / 网格一律 `LazyForEach` + `ArrayDataSource`（历史、下载、评论、每周榜单、收藏、发现、详情章节网格）：
  - **数据整体替换**（重新拉取）：保持同一数据源实例，调用 `dataSource.replaceAll(data)`；禁止 `this.dataSource = new ArrayDataSource(data)` 重建实例；
  - **清空**：`dataSource.clearData()`；
  - **追加加载**：`dataSource.addAll(newItems)`（批量通知由数据源内部处理）；
  - **就地刷新**（章节排序、展开全部）：`chapterSource.replaceAll(list)`。
- 空态/数量 UI 优先用独立 `@State itemCount`，在 `replaceAll/addAll/clearData` 后同步更新；若页面已有加载态等状态在同一时序触发重渲，也可使用 `dataSource.totalCount()`。列表尾部可挂静态 footer `ListItem`（模板参考 `JmPromotePage`）。
- `ForEach` / `LazyForEach` 必须提供**稳定 key**（如 `historyRow{id}`、章节 `id + order`）；`@Prop` / `@State` 属性级绑定在 LazyForEach 节点创建后仍生效，因此高亮 / 主题色可安全绑定。

### 5. 沉浸光感材质（systemMaterial）

主线目标与兼容版本均为 API 26，entry 模块通过 `ohos.arkui.UIMaterial.state` 启用材质。通用 `.systemMaterial()` 仅用于 Navigation 或 NavDestination 标题栏内的节点，以及横向 Tabs 的底部 TabBar。发现页分段栏和详情页按钮走标题栏路径。HdsTabs 使用自适应档。系统半模态按设备支持情况选用系统材质或标准背景模糊。

正文使用 `JmSurface`，示例见 [DetailActionBar](ohos/entry/src/main/ets/pages/detail/DetailActionBar.ets)。每组控件只绘制一块背板，已有模糊背景的封面区使用静态半透明底。阅读进度面板固定深色，只有支持沉浸光感的高算力设备才启用该区域的背景模糊。长列表和漫画图片不参与实时模糊。

### 6. Network —— 双网络栈与降级

- 文本统一 `get` / `post`，二进制 `getBytes`（ARRAY_BUFFER）；全局统一走 `Network` 封装，页面不得直接 `http.createHttp()`。
- 图片字节优先 http 栈，失败或嗅探到非图片字节（反爬页）自动切 `getBytesViaDownload`（系统下载服务栈）重试。
- Cookie 统一维护（登录态依赖），域内 `getCookie(host)`。

### 7. Database / Settings —— 持久化

- SQLite `pica_comic.db`（S1）5 张表：`history`（阅读进度与作者，author 列幂等迁移）、`downloads`（下载记录）、`download_chapters`（下载章节）、`comic_cache`（详情缓存，评论为多页 v2 包装）、`image_cache`（图片持久缓存元数据，含漫画归因），`Database.init` 后 `CREATE TABLE IF NOT EXISTS`，并为历史/下载/缓存热查询建立索引。
- `Settings.ets` 封装 preferences：深色 / 主题色 / 语言 / 阅读相关 / JM 域名与账号等键值（`SettingsKeys` 统一定义）。

### 8. ThemeManager 与国际化

- 颜色一律 `$r('app.color.*')` 资源令牌，`base/element/color.json` 与 `dark/element/color.json` 同名定义，深浅切换由系统资源限定词目录自动完成，**组件内不做任何模式判断**。
- 深色策略 `setDarkModePolicy('system' | 'enabled' | 'disabled')` → `setColorMode(NOT_SET | DARK | LIGHT)`；品牌色 `setThemeColor` 持久化 + `AppStorage('themeColor')`。
- 状态栏图标色按有效深浅状态由 `EntryAbility.systemBarNotifier` 设置。
- `Translations.t(key)` 提供中英文案，语言设置可切换。

## 数据流

**① 网络请求流（API）**

```
页面(@State/ArrayDataSource)
  → JmApi.xxx()
      ├─ 组装 time + md5 token 请求头（区分 TOKEN / TOKEN_2）
      └─ 域名选择：内置 → 远端(密文, 24h 缓存) → 回退列表
  → Network.get/post（@ohos.net.http）
  → 响应 data(Base64) → AES256-ECB 解密 → 去尾部 padding → JSON.parse
  → Model（Comic/Chapter…）
  → 回写 @State 或 new ArrayDataSource(data) / addAll
  → LazyForEach 局部刷新 → UI
```

**② 图片流（阅读器）**

```
ReaderImage(onAppear/预热窗口)
  → Network.getBytes(http 栈, 带 Referer/UA)
  → 魔数嗅探 → 非图片 → getBytesViaDownload(下载栈) 重试
  → JmImage.decode(RGBA_8888) → JmImage.recombine(分段逆序反打乱)
  → PixelMap LRU(12) 命中则直接复用
  → Image(PixelMap) 渲染（占位比例缓存，高度不跳变）
```

**③ 持久化流**

```
写：收藏 / 历史 / 下载操作 → Database(SQLite pica_comic.db)
    阅读进度 → strip 500ms 防抖 + 退出 flush → Database.updateReadingProgress
    设置项 / 收藏与发现列表首屏 → Settings(preferences；列表走 ListCache)
读：启动 LaunchPage → Database.queryHistory() 预热 → MainPage 各 Tab 按需查询
    收藏 / 发现页 → ListCache 先展示首屏缓存 → 后台请求刷新
    阅读器进入 → getReadingProgress → 续读弹窗
```

**④ 导航流**

```
NavUtil.push('comicDetail', { comicId, title, source })
  → router_map.json 解析 → buildFunction 构建 NavDestination
  → 页面内再 push（reader / comments / settings …）
  → back 栈逐层返回；底部 Tab 由 MainPage(Swiper + TabBar) 承载
```

## 权限说明

`ohos/entry/src/main/module.json5` 声明的权限及用途：

| 权限 | 类型 | 用途 |
|------|------|------|
| `ohos.permission.INTERNET` | normal | 访问 JM API 与图床，下载漫画图片 |
| `ohos.permission.GET_NETWORK_INFO` | normal | 读取网络连接状态，用于在线 / 离线提示与请求失败引导 |
| `ohos.permission.KEEP_BACKGROUND_RUNNING` | normal | 保证下载等任务在应用退到后台时可持续运行 |

> 下载写入系统 `Download` 目录通过 `DocumentViewPicker` 授权，无需 `READ_MEDIA` / `WRITE_MEDIA` 权限；应用不读取相册。

## 构建配置

**应用级（`ohos/AppScope/app.json5`）**

```json5
{
  bundleName: "com.jmcomic.harmony",
  versionCode: 23,
  versionName: "1.3.0",
  targetAPIVersion: 26
}
```

**工程级（`ohos/build-profile.json5`）**

- `products[0]`（`default`）：`compatibleSdkVersion: '26.0.0'`、`targetSdkVersion: '26.0.0'`、`runtimeOS: 'HarmonyOS'`、`strictMode.caseSensitiveCheck: true`
- `signingConfigs.default`：HarmonyOS 调试签名材料（自动创建的 debug 证书，路径位于 `~/.ohos/config/`），产物即为可安装的 `entry-default-signed.hap`
- `modules`：仅 `entry` 单模块

**模块级（`entry/src/main/module.json5`）**

- `mainElement: EntryAbility`，`deviceTypes: [phone, tablet, 2in1]`
- `pages: $profile:main_pages`（LaunchPage / MainPage）、`routerMap: $profile:router_map`（15 条声明式路由）
- metadata：`ohos.arkui.UIMaterial.state = enable`（沉浸光感总开关）

**依赖（`ohos/oh-package.json5`）**：`modelVersion 5.0.0`；运行时依赖为空，仅 devDependency `@ohos/hypium 1.0.19`。

**校验脚本（仓库根 `scripts/`）**

| 脚本 | 作用 |
|------|------|
| `build-verify.ps1` | 文件清单 → 严格 UTF-8/U+FFFD → 版本三处一致性 → base/dark 颜色令牌 → 翻译四段一致性 → router_map 页面与 buildFunction → ArkTS/固定数据源规则 → `hvigorw assembleHap` 构建；任一失败 `exit 1`；`-SkipBuild` 供 CI 只跑静态检查 |
| `.github/workflows/static-check.yml` | GitHub Actions：每次 push / PR 在 Windows runner 执行 `build-verify.ps1 -SkipBuild` |
| `test-local.ps1` | 本地 hypium 单元测试（无需设备）：`hvigorw test -p module=entry` |
| `code-audit.ps1` | 统计 ForEach vs LazyForEach、硬编码色、嵌套三元、emoji 图标、SVG 引用、编码错误等质量指标 |

## 安装调试

**环境要求**

- DevEco Code / devecocli 1.3.x（或 DevEco Studio 自带 hvigor）
- HarmonyOS SDK（API 26+）
- HarmonyOS NEXT 真机或模拟器

**获取安装包**：前往 [Releases](https://github.com/LovelyFlash/JMComic-HarmonyOS/releases) 下载 HAP：

- `entry-default-signed.hap` —— 已签名（Debug 证书），设备开启开发者模式后可直接安装
- `entry-default-unsigned.hap` —— 未签名，可用自己的证书重新签名后安装

**构建与运行**（在 `ohos/` 目录下）：

```powershell
devecocli build            # 构建 HAP
devecocli run              # 构建 + 安装 + 启动（自动选择设备）
devecocli run --skip-build # 跳过构建，部署已有产物
devecocli run --uninstall  # 先卸载再装（解决签名不一致）
devecocli device list      # 查看已连接设备
devecocli build clean      # 清理构建产物
```

**仅编译验证**（不安装，查编译错误；在 `ohos/` 目录下）：

```powershell
$env:PATH = "D:\DevEco Studio\tools\node;" + $env:PATH
$env:DEVECO_SDK_HOME = "D:\DevEco Studio\sdk"
& "D:\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap --mode module -p product=default --no-daemon
```

既有 deprecated / showToast / 2in1 警告可忽略，`ArkTS:ERROR` 为真实错误；增量编译约 15s。

**调试命令**：

```powershell
devecocli log --keyword JmImage --from 5m        # 图片管线日志（recombine ok/skip、non-image bytes）
devecocli log --keyword ReaderPage --from 5m     # 阅读器滚动诊断日志
devecocli log --keyword JmApi --from 5m          # API/token/解密日志
devecocli log --crash --bundle-name com.jmcomic.harmony  # 崩溃日志
devecocli log clear                              # 复现问题前清空 hilog
devecocli ui screenshot --path ./shot.png        # 截图
devecocli ui layout --format json                # UI 树检查
```

> 注意：真机锁屏时 `devecocli run` 启动会报 `10106102`，需先解锁屏幕。

## 开发指引

**1. 环境与本地校验**

```powershell
# 仓库根目录：一键校验（编码 / 版本 / 颜色 / 翻译 / 路由 / ArkTS / 构建）
powershell -File scripts\build-verify.ps1
# 仅静态检查（CI 同款）
powershell -File scripts\build-verify.ps1 -SkipBuild
# 本地单元测试（翻译、数据源、分页与查询、JmCrypto，无需设备）
powershell -File scripts\test-local.ps1
# 代码质量统计
powershell -File scripts\code-audit.ps1
```

**2. ArkTS 编码规范**

1. 禁止 `globalThis`，使用模块级变量代替；
2. 禁止 `any` / `unknown`，必须显式声明类型；
3. 禁止对象字面量类型，使用 `class` 或 `interface`；
4. `import` 必须在文件顶部；
5. 类型断言用 `as` 而非 `!`；异步 `async/await + try-catch`，Promise 结果必须 await 后再取属性。

**3. 颜色与主题规范**

1. UI 颜色一律 `$r('app.color.*')` 资源令牌（base / dark 同名自动切换），禁止硬编码色值（阅读器固定色、图片遮罩等独立令牌除外）；
2. 新增颜色必须在 `base/element/color.json` 与 `dark/element/color.json` **同时**定义；
3. `themeColor` 仅作偏好键。默认原生控件继承系统色，其他预设交给 WithTheme，自定义前景与背景通过 ThemePalette 解析。见 [UI 设计方案](doc/ui/README.md) 与[验收记录](doc/ui/verification.md)。
4. 不要为颜色变化挂状态（禁止 `@StorageProp('isDarkMode')` 触发重绘），资源切换无需逻辑；
5. 系统 API 需要具体色值时，唯一取值口是 `ThemeManager.windowBackground`。

**4. 组件与性能规范**

1. 使用 `@Component` + V1 状态管理，禁止与 V2 混用；
2. 图片必须指定占位 / 错误态；
3. `ForEach` / `LazyForEach` 必须提供稳定 key；
4. 长列表 / 网格一律 `LazyForEach` + `ArrayDataSource`（见[核心模块深度解析](#核心模块深度解析) §4）；
5. HTTP 一律走 `Network`，SQLite 走 `Database`，键值走 `Settings`，日志走 `Logger`。

**5. 新增页面**

1. 在 `resources/base/profile/router_map.json` 注册 `name` / `pageSourceFile` / `buildFunction`；
2. 页面组件内实现 `export function XxxPageBuilder()` 构建入口；
3. 用 `NavUtil.push('xxx', params)` 跳转（参数经 `pageParam` 接收）。

**6. 新增设置项**

1. `common/Constants.ets` 的 `SettingsKeys` 加键；
2. `pages/settings/` 对应页面加 UI：设置行放进 `ListItemGroup`（组标题 + 每项 `ListItem` + 圆角与 `divider`），多选用 `SettingSelect`、开关用 `SettingSwitch`；
3. `data/preferences/Settings.ets` 读写。

**7. 问题排查**

```powershell
devecocli log clear
# 复现问题后：
devecocli log --keyword JmImage --from 2m    # 图片不显示：recombine ok/skip、non-image bytes、load failed
devecocli log --keyword ReaderPage --from 2m # 滚动跳动：strip first index / anchor / guard released
devecocli log --keyword JmApi --from 2m      # 请求失败：token、时间戳、AES 解密
```

**8. 版本发布流程（维护者）**

1. 功能 / 修复以 `feat(x):`、`fix(x):`、`perf(x):` 单独提交，**与版本提交分离**；
2. 同步 `AppScope/app.json5`、`Constants.APP_VERSION` 和 `Changelog.releases`。把清单版本改动放入最后的 `chore(release): vX.Y.Z` 提交。
3. 运行 `scripts\build-verify.ps1` 产出签名 / 未签名 HAP；
4. `git fetch --tags` 后打轻量 tag 指向 chore 提交，推送分支 + tag；
5. `gh release create <tag> <signed.hap> <unsigned.hap> --title "JMComic HarmonyOS vX.Y.Z" --notes-file <UTF-8 说明>`。

## 反馈

- 提交 Issue：[github.com/LovelyFlash/JMComic-HarmonyOS/issues](https://github.com/LovelyFlash/JMComic-HarmonyOS/issues)
- 报告问题时请尽量附带：
  1. 设备型号与 HarmonyOS 版本（设置 → 关于本机）；
  2. 应用版本（设置 → 关于，versionCode）；
  3. 复现步骤与预期 / 实际表现；
  4. 相关日志：`devecocli log clear` 后复现，再执行 `devecocli log --keyword <TAG> --from 2m`（图片问题用 `JmImage` / `ReaderImage`，滚动问题用 `ReaderPage`，接口问题用 `JmApi`），或 `--crash --bundle-name com.jmcomic.harmony`。
- 功能建议与 PR 同样欢迎；涉及主题色 / 结构性改动请先开 Issue 讨论。

## 致谢

- [JMComic-Crawler-Python](https://github.com/hect0x7/JMComic-Crawler-Python) —— API 加解密与图片解码参考实现
- [PicaComic](https://github.com/wgh136/PicaComic) —— 图片反打乱与客户端交互参考实现
- [HarmonyOS SDK](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5) —— 鸿蒙开发文档

## 许可证

本项目基于 **MIT License** 开源，详见 [LICENSE](LICENSE)。

```
MIT License
Copyright (c) 2026 LovelyFlash
```

在保留上述版权声明与许可声明的前提下，可自由地使用、复制、修改、合并、发布、分发、再许可及售卖本软件的副本。
