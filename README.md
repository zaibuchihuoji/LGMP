# LGMP

基于 **WebGL2 SDF 实时液态玻璃（Liquid Glass）双层折射光学引擎** 与 **Android 原生跨厂商灵动岛架构（vivo OriginOS 7 原子岛 / 小米澎湃 OS 3 超级岛 / OPPO ColorOS 15–16 流体云）** 的轻量多平台音乐播放器。

## 下载与使用

- **GitHub Releases 正式版安装包**：[LGMP (`LGMP.apk`)](https://github.com/zaibuchihuoji/LGMP/releases/latest)
- **仓库内置签名安装包**：[`releases/LGMP.apk`](releases/LGMP.apk)
- **网页端单文件入口**：[`web/liquid_glass_music_player.html`](web/liquid_glass_music_player.html)

## 核心特性

1. **WebGL2 SDF 液态玻璃光学引擎与 60/120Hz 高刷物理交互**
   - 底栏三件套（悬浮迷你播放条、四标签导航栏、独立搜索球）基于 WebGL2 实时有向距离场（SDF）双层折射着色器与 480Hz 子步双弹簧运动引擎驱动，支持长按凸起水晶透镜、跨图标实时唇缘折射、向下滚动自动折叠成胶囊球。
   - 进度条与音量条配备 3 倍密度光线追踪液态水滴滑块（`drawGrip`），浮层菜单与辅助胶囊配备 2D 圆角矩形 SDF 斯涅尔位移透镜与光学散焦防透底设计。
   - 播放页支持基于 WebAudio `AnalyserNode`（`-82dB ~ -16dB` 宽动态范围）与鼓点包络驱动的 60fps 流体光效背景律动；全屏播放展开时底层 WebGL2 Dock 自动休眠，息屏或收起时 0% 后台渲染占用。

2. **三平台聚合曲库、离线缓存与高保真声学链路**
   - 支持 **网易云音乐、QQ 音乐、酷狗音乐** 三平台内嵌扫码登录、歌单与「我喜欢的音乐」双向同步、全网聚合搜索、跨重启播放队列完整恢复。
   - 内置 Android 原生流媒体 CORS / `Range` 字节流代理（`SafeWebViewClient`），使三平台无损/高码率音频流均无缝接入 WebAudio 5 段均衡器与 60fps 频谱律动，并支持三平台曲目 IndexedDB 离线缓存（含音频二进制、封面快照与双语/逐字歌词）。
   - 支持双语歌词、YRC / KRC 逐字平滑扫光、K-Pop 罗马音对齐、歌词时间轴微调、10 档双向倍速（`0.8x–1.5x`）、横屏双栏舞台模式、与其他媒体同时混音播放（`ConcurrentAudioPlayer`）。

3. **平板端与折叠屏大屏全栈自适应**
   - **Web 前端大屏重构**：彻底解除手机单栏宽度限制，在平板与折叠屏上全视口铺满；首页 3D CoverFlow 随视口自动展翼增宽，音乐库搜索结果、我的歌单与歌单详情页升级为 2–3 列自适应网格，私人漫游升级为「左黑胶唱机舞台 + 右漫游足迹」双栏工作台。
   - **平板横竖屏分态液态玻璃导航体系**：平板横屏（`w >= 720 && w > h`）下采用 iPhone Duo / iOS 27 风格的极简纯图标右侧竖向液态玻璃窄胶囊（`52×208px` + 下方 `48×48px` 搜索球），底部迷你播放条居中拉长至 `780×62px`；平板竖屏与 8.8 寸小平板/折叠屏（`w >= 600` 且非横屏右侧竖栏）下采用单行三胶囊融合底栏（`[四栏导航] [迷你播放器] [搜索球]` 同行对齐），中等窄竖屏（`500px–599px`）下采用限宽紧凑双行底栏，全尺寸均保留上一首/播放/下一首完整控制键；WebGL2 SDF 实时折射着色器原生支持横竖双向胶囊与凸起水滴透镜拖拽物理，手机端（`< 500px`）保持原版比例零改动。
   - **iPadOS 级双栏全屏播放舞台**：平板横屏/宽屏下自动呈现「左侧大尺寸呼吸封面 + 控台 / 右侧实时逐字双语歌词（或云村评论）」双栏同屏舞台，竖屏自动回归大尺寸居中排布。
   - **Android 原生平板/折叠屏支持**：支持自由旋转、分屏（Split-Screen）、自由窗口与折叠屏展开不断流播放（`resizeableActivity` + 完整 `configChanges`），平板退出横屏模式时自动还原传感器方向不锁死竖屏。

4. **跨厂商原生灵动岛与锁屏深度适配**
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
