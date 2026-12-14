# LGMP

基于 **WebGL2 SDF 实时液态玻璃（Liquid Glass）双层折射光学引擎** 与 **Android 原生跨厂商灵动岛架构（vivo OriginOS 7 原子岛 / 小米澎湃 OS 3 超级岛 / OPPO ColorOS 15–16 流体云）** 的轻量音乐播放器。

## 下载与使用

- **GitHub Releases 正式版安装包**：[LGMP v1.0.0 (`LGMP.apk`)](https://github.com/zaibuchihuoji/LGMP/releases/latest)
- **仓库内置签名安装包**：[`releases/LGMP.apk`](releases/LGMP.apk)
- **网页端单文件入口**：[`web/liquid_glass_music_player.html`](web/liquid_glass_music_player.html)

## 核心特性

1. **WebGL2 SDF 液态玻璃光学引擎与 60/120Hz 高刷物理交互**
   - 底栏三件套（悬浮迷你播放条、四标签导航栏、独立搜索球）基于 WebGL2 实时有向距离场（SDF）双层折射着色器与 480Hz 子步双弹簧运动引擎驱动，支持长按凸起水晶透镜、跨图标实时唇缘折射、向下滚动自动折叠成胶囊球。
   - 进度条与音量条配备 3 倍密度光线追踪液态水滴滑块（`drawGrip`），浮层菜单与辅助胶囊配备 2D 圆角矩形 SDF 斯涅尔位移透镜与光学散焦防透底设计。
   - 播放页支持基于 WebAudio `AnalyserNode`（`-82dB ~ -16dB` 宽动态范围）与鼓点包络驱动的 60fps 流体光效背景律动；全屏播放展开时底层 WebGL2 Dock 自动休眠，息屏或收起时 0% 后台渲染占用。
   - 支持网易云官方登录/凭证同步、双语歌词、YRC 逐字平滑扫光、K-Pop 罗马音对齐、歌词时间轴微调、10 档双向倍速（`0.8x–1.5x`）、横屏双栏舞台模式、5 段声学均衡器、IndexedDB 离线缓存、歌单多选与音乐云盘。

2. **跨厂商原生灵动岛与锁屏深度适配**
   - **vivo OriginOS 7 原子岛**：通过 `LiuliMediaBrowserService` 对接 `com.vivo.musicwidgetmix.support.service` 合作控制器，支持 `support_event = 4095L` 全量能力掩码、`HeartRating` 红心双向同步、`onGetRoot` 零重置握手、未缓存新歌 `0ms` 引导歌词与 WebAudio 声学输出延迟闭环锁相。
   - **小米澎湃 OS 3 超级岛**：支持 `MediaStyle` 媒体超级岛、免白名单 Android 16 `ProgressStyle` 实时歌词超级岛与 Shizuku 焦点双行歌词增强。
   - **OPPO ColorOS 15 / 16 流体云**：支持多轨实时歌词载荷与会话代数防抖同步。

## 目录结构

```text
LGMP/
├── web/
│   └── liquid_glass_music_player.html   # 单文件完整前端播放器源码
├── android/
│   ├── AndroidManifest.xml              # Android 组件与跨厂商灵动岛权限/服务声明
│   ├── assets/index.html                # WebView 内置前端资源（与 web/ 同步）
│   ├── res/                             # 自适应图标、通知栏矢量图标与主题样式
│   └── smali/                           # 原生 MediaSession / 跨厂商灵动岛桥接 / GZIP 网络层
├── scripts/
│   └── build_apk.py                     # 可复现 APK 编译、4 字节对齐与 V2/V3 签名脚本
└── releases/
    └── LGMP.apk                         # 已签名的 Android 安装包
```

## 从源码构建 APK

需要本地配置好 Android SDK 构建工具（`smali`、`aapt`、`zipalign`、`apksigner`、`keytool`）并设置 `ANDROID_SDK_ROOT`（或 `ANDROID_JAR`）：

```bash
python3 scripts/build_apk.py
```
