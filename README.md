# LGMP

基于 **WebGL2 SDF 实时液态玻璃（Liquid Glass）双层折射光学引擎** 与 **Android 原生跨厂商灵动岛架构（vivo OriginOS 7 原子岛 / 小米澎湃 OS 3 超级岛 / OPPO ColorOS 15–16 流体云）** 的轻量多平台音乐播放器。

## 下载与使用

- **GitHub Releases 正式版安装包**：[LGMP (`LGMP.apk`)](https://github.com/zaibuchihuoji/LGMP/releases/latest)
- **仓库内置签名安装包**：[`releases/LGMP.apk`](releases/LGMP.apk)
- **Windows PC 轻量桌面端（.NET 8 + WebView2）**：[`desktop-win/`](desktop-win/)（一键构建安装：`powershell -ExecutionPolicy Bypass -File desktop-win/install.ps1`）
- **网页端单文件入口**：[`web/liquid_glass_music_player.html`](web/liquid_glass_music_player.html)

## 核心特性

1. **Windows PC 原生旗舰桌面端与 WebGL2 3D PV 级动态字效沉浸剧场（v2.0.0）**
   - **经典桌面三区工作台 + 晶透浅色 / 深海流光蓝双主题 + 100% 零白边无痕八向缩放**：左侧固定导航与歌单树（内置 `+ 导入` 一键跨平台公开歌单链接/短链/ID 免登录导入，支持网易云、QQ 音乐、酷狗）、顶部带 `< / >` 历史回溯（支持鼠标侧键 `XButton1/2`）与一键主题切换的毛玻璃顶栏、底部含实时进度悬停歌词微预览、声学空间状态徽标、音质切换胶囊（`标准 / 极高 / 无损`）、倍速/睡眠定时胶囊与滚轮调音的常驻控台，并完整支持列表原生鼠标右键菜单、曲库多平台筛选芯片、标准播放页歌词行悬停时间戳精准跳转与 `?` 快捷键速查面板。
   - **WebGL2 流光丝绸星环天幕 ✕ PV 级破壁双刃动态字效与三维穿云十二大导演剧场（快捷键 `I` / 切换风格 `C` / 翻译 `T`）**：底层采用 **流光丝绸波浪帷幕（Gossamer Caustic Silk Curtains）、星际日冕天际弧（副歌喷发频谱极光冕流）与演唱字追焦丁达尔体积光束** 着色器；前景搭载 **胶片双刃错位咬合（`shutter-slice`）、刀锋地平线破壁升起（`slit-riser`）、三维折页景深旋入（`prism-unfold`）** 三大 PV 动态入场物理、`34px vs 132px` 巨物海报尺度反差、**巨型主词笔画内嵌流动双色极光材质**、**逐字 3D Z 轴迎面声浪弹射** 以及 **近/中/远三层景深穿云走廊（光学散景 + 烟墨消散）**，内置 **巨幕蒙太奇、宽银幕画幅（2.39:1 变形宽银幕呼吸画幅框）、天际水影（整句实时湖面光学倒影）、星图轨迹、阶梯画报、钟摆诗章、星环弧字、东方诗卷、对角呼应、凝墨手稿、空间折角、副歌交响** 十二大导演剧场与 4 倍超采样零毛边空心字。
   - **发烧级五档「声学空间模式（Spatial & Timbre DSP）」**：基于 WebAudio 原生构建 **原声直通、录音棚近场、黑胶胆机（2x 过采样偶次谐波软膝饱和）、音乐厅宽声场（1.35s 双声道脉冲卷积 + Haas 宽声场）、深夜人声** 五档空间音色引擎，并配备暂停/续播 `90ms` 防爆音柔顺微渐变。
   - **纯 C# 本地无损曲库持久化、资源管理器真实路径拖拽与 Win11 任务栏缩略图控台**：内置零依赖流式解析器（`LocalAudioTagReader`），支持直接从 Windows 资源管理器拖入音频文件、整个音乐文件夹或 `.lrc` 歌词并永久持久化磁盘路径，原生解析 MP3/WAV (`ID3v2`)、FLAC (`STREAMINFO`/`VORBIS_COMMENT`/`PICTURE`)、M4A (`MP4 Atoms`)、OGG/Opus 标签与内嵌高清封面；支持 Windows 11 任务栏悬停缩略图 `⏮ / ▶|⏸ / ⏭` 原生播控、Per-Monitor V2 高分屏矢量描边桌面悬浮歌词（`Ctrl+Alt+L`）及系统托盘全局热键。

2. **移动端 & 平板端全栈深色外观、歌词字号排版定制与 3D 沉浸歌词剧场**
   - **四态全栈外观主题（`晶透浅色` / `曜石纯黑 OLED` / `深海流光` / `跟随系统`）**：首屏 `0ms` 防闪白同步、Android 原生状态栏深浅图标实时联动（`AndroidBridge.setLightStatusBar`），以及 WebGL2 SDF 液态玻璃底栏折射在纯黑/深海模式下的高透暗色调谐；支持在「我的」页顶栏月亮图标、播放页 `...` 菜单及「设置 -> 外观主题与歌词显示」中一键秒切。
   - **全维度歌词字号与排版引擎（`80%–155%` 无级缩放）**：在播放页歌词顶栏 `Aa` 浮层与设置页双向实时联动，支持主歌词 `80%–155%` 无级滑杆与 `A− / A+` 微调、双语译文独立字号（`紧凑 / 标准 / 醒目`）、歌词对齐（`居左 / 居中 / 居右`）、字体气质（`现代黑体 / 电影宋体`）、行间疏密（`紧凑 / 舒适 / 宽松`）与远距歌词 Apple Music 级光学景深散焦虚化。
   - **移动端 & 平板端自适应 3D 沉浸歌词剧场**：在手机竖屏、手机横屏（支持顶栏一键触发 `AndroidBridge.setLandscapeMode` 横竖巨幕旋转）与平板大屏上原生搭载 Apple Music Sing 级宁静封面散景光场着色器与 **巨幕蒙太奇、宽银幕画幅（2.39:1 变形画幅）、天际水影（实时湖面倒影）、星图轨迹、东方诗卷（传统竖排宋体卷轴）、阶梯画报、钟摆诗章、星环弧字** 八大自适应导演剧场 + `✦ 智能导演` 自动轮换，支持单指轻触纯享无遮挡画面、左右滑动切换剧场、双指捏合无级缩放沉浸字号与 Android 物理返回键退回播放页。

3. **WebGL2 SDF 液态玻璃光学引擎与 60/120Hz 高刷物理交互**
   - 底栏三件套（悬浮迷你播放条、四标签导航栏、独立搜索球）基于 WebGL2 实时有向距离场（SDF）双层折射着色器与 480Hz 子步双弹簧运动引擎驱动，支持长按凸起水晶透镜、跨图标实时唇缘折射、向下滚动自动折叠成胶囊球。
   - 进度条与音量条配备 3 倍密度光线追踪液态水滴滑块（`drawGrip`），浮层菜单与辅助胶囊配备 2D 圆角矩形 SDF 斯涅尔位移透镜与光学散焦防透底设计。
   - 播放页支持基于 WebAudio `AnalyserNode`（`-82dB ~ -16dB` 宽动态范围）与鼓点包络驱动的 60fps 流体光效背景律动；全屏播放或 3D 沉浸剧场展开时底层 WebGL2 Dock 自动休眠，息屏或收起时 0% 后台渲染占用。

4. **三平台聚合曲库、离线缓存与高保真声学链路**
   - 支持 **网易云音乐、QQ 音乐、酷狗音乐** 三平台内嵌扫码登录、歌单与「我喜欢的音乐」双向同步、全网聚合搜索、跨重启播放队列完整恢复。
   - 内置 Android 原生流媒体 CORS / `Range` 字节流代理（`SafeWebViewClient`），使三平台无损/高码率音频流均无缝接入 WebAudio 5 段均衡器与 60fps 频谱律动，并支持三平台曲目 IndexedDB 离线缓存（含音频二进制、封面快照与双语/逐字歌词）。
   - 支持双语歌词、YRC / KRC 逐字平滑扫光、K-Pop 罗马音对齐、歌词时间轴微调、10 档双向倍速（`0.8x–1.5x`）、横屏双栏舞台模式、与其他媒体同时混音播放（`ConcurrentAudioPlayer`）。

5. **平板端与折叠屏大屏全栈自适应**
   - **Web 前端大屏重构**：彻底解除手机单栏宽度限制，在平板与折叠屏上全视口铺满；首页 3D CoverFlow 随视口自动展翼增宽，音乐库搜索结果、我的歌单与歌单详情页升级为 2–3 列自适应网格，私人漫游升级为「左黑胶唱机舞台 + 右漫游足迹」双栏工作台。
   - **平板横竖屏分态液态玻璃导航体系**：平板横屏（`w >= 720 && w > h`）下采用 iPhone Duo / iOS 27 风格的极简纯图标右侧竖向液态玻璃窄胶囊（`52×208px` + 下方 `48×48px` 搜索球），底部迷你播放条居中拉长至 `780×62px`；平板竖屏与 8.8 寸小平板/折叠屏（`w >= 600` 且非横屏右侧竖栏）下采用单行三胶囊融合底栏（`[四栏导航] [迷你播放器] [搜索球]` 同行对齐），中等窄竖屏（`500px–599px`）下采用限宽紧凑双行底栏，全尺寸均保留上一首/播放/下一首完整控制键；WebGL2 SDF 实时折射着色器原生支持横竖双向胶囊与凸起水滴透镜拖拽物理，手机端（`< 500px`）保持原版比例零改动。
   - **iPadOS 级双栏全屏播放舞台**：平板横屏/宽屏下自动呈现「左侧大尺寸呼吸封面 + 控台 / 右侧实时逐字双语歌词（或云村评论）」双栏同屏舞台，竖屏自动回归大尺寸居中排布。
   - **Android 原生平板/折叠屏支持**：支持自由旋转、分屏（Split-Screen）、自由窗口与折叠屏展开不断流播放（`resizeableActivity` + 完整 `configChanges`），平板退出横屏模式时自动还原传感器方向不锁死竖屏。

6. **跨厂商原生灵动岛与锁屏深度适配**
   - **vivo OriginOS 7 原子岛**：通过 `LiuliMediaBrowserService` 对接 `com.vivo.musicwidgetmix.support.service` 合作控制器，支持 `support_event = 4095L` 全量能力掩码、`HeartRating` 红心双向同步、`onGetRoot` 零重置握手、未缓存新歌 `0ms` 引导歌词与 WebAudio 声学输出延迟闭环锁相。
   - **小米澎湃 OS 3 超级岛**：支持 `MediaStyle` 媒体超级岛、免白名单 Android 16 `ProgressStyle` 实时歌词超级岛与 Shizuku 焦点双行歌词增强（内置启动/退出 XMSF 网络规则自动自愈保护）。
   - **OPPO ColorOS 15 / 16 流体云**：支持多轨实时歌词载荷与会话代数防抖同步。

## 包名与共存说明（重要）

为了在不依赖 Root 的前提下直接命中 vivo OriginOS 原子岛、小米澎湃 OS 超级岛及 OPPO ColorOS 流体云的系统级媒体白名单，默认安装包采用 `com.apple.android.music` 作为应用包名：

- 如果手机上已安装官方 **Apple Music**，由于 Android 包名与签名校验机制，安装本 APK 前需先卸载官方 Apple Music，否则系统会提示「签名不一致 / 安装包冲突」。
- 若你需要与官方 Apple Music 共存，可在自行构建时通过环境变量指定自定义包名（注意更换包名后部分厂商 ROM 的系统级白名单灵动岛特性可能受限）：
  ```bash
  LGMP_PACKAGE_NAME=com.liquidglass.music python3 scripts/build_apk.py
  ```

## 目录结构

```text
LGMP/
├── web/
│   └── liquid_glass_music_player.html   # 单文件完整前端播放器源码
├── desktop-win/
│   ├── MainForm.cs / LocalServer.cs     # Windows 桌面无边框宿主、本地流/CORS 代理与持久化曲库服务
│   ├── LocalAudioTagReader.cs           # 纯 C# 零依赖 ID3v2 / FLAC / M4A / OGG 标签与内嵌封面流式解析器
│   ├── DesktopLyricForm.cs              # Per-Monitor V2 高分屏矢量描边桌面悬浮歌词窗
│   ├── Assets/                          # PC 桌面三区桥接层、双主题样式与 WebGL2 3D 沉浸歌词剧场着色器
│   └── install.ps1                      # 一键构建、安装与创建桌面/开始菜单快捷方式脚本
├── android/
│   ├── AndroidManifest.xml              # Android 组件与跨厂商灵动岛权限/服务声明
│   ├── assets/index.html                # WebView 内置前端资源（构建时与 web/ 自动同步）
│   ├── res/                             # 自适应图标、通知栏矢量图标与主题样式
│   └── smali/                           # 原生 MediaSession / 灵动岛桥接 / 流媒体代理与网络层
├── scripts/
│   └── build_apk.py                     # 跨平台可复现 APK 编译、4 字节对齐与 V1/V2/V3 签名脚本
└── releases/
    └── LGMP.apk                         # 已签名的 Android 安装包
```

## 从源码构建 APK

支持在 **Windows / macOS / Linux** 下直接构建，需要本地安装 JDK 11+ 与 Android SDK Build-Tools（脚本会自动探测默认 SDK 路径，也可通过 `ANDROID_SDK_ROOT` 与 `SMALI_JAR` 指定）：

```bash
# 若系统已安装 smali CLI：
python3 scripts/build_apk.py

# 或通过 SMALI_JAR 指定 smali fat jar（Windows PowerShell 示例）：
$env:SMALI_JAR="path\to\smali-2.5.2.jar"
python scripts/build_apk.py
```
