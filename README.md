# LGMP

基于 **iOS 26 五层单边折射液态玻璃（Liquid Glass）** 光学设计与 **Android 原生 MediaSession / vivo OriginOS 7 原子岛合作控制器（`vivomusicmix`）** 的轻量音乐播放器。

## 下载与使用

- **GitHub Releases 正式版安装包**：[LGMP v1.0.0 (`LGMP.apk`)](https://github.com/zaibuchihuoji/LGMP/releases/latest)
- **仓库内置签名安装包**：[`releases/LGMP.apk`](releases/LGMP.apk)
- **网页端单文件入口**：[`web/liquid_glass_music_player.html`](web/liquid_glass_music_player.html)

## 核心特性

1. **iOS 26 Liquid Glass 光学交互与 1–120Hz LTPO 自适应能效**
   - 锁定浅色基底（`#F5F5F7`）与 Apple Music 经典绯红主色（`#FA233B`），在悬浮迷你播放条、底部导航栏与独立搜索球实现五层单边折射液态玻璃。
   - 播放页支持基于 WebAudio `AnalyserNode` 实时频谱与鼓点包络驱动的流光背景律动，收起播放页或息屏时自动断连渲染回路（暂停/闲置态 0% CPU/GPU 占用）。
   - 支持双语歌词、YRC 逐字平滑扫光、K-Pop 罗马音对齐、歌词时间轴微调、10 档双向倍速（`0.8x–1.5x`）、横屏舞台模式、IndexedDB 离线缓存与网易云歌单/云盘/心动模式。

2. **vivo OriginOS 7 原子岛与锁屏深度适配**
   - 通过 `LiuliMediaBrowserService` 映射 `com.vivo.musicwidgetmix.support.service` 合作控制器通道，注入 `support_event = 4095L` 全量能力掩码、`HeartRating` 红心收藏双向同步、播放列表浏览树（`vivomusicmix_current_list` / `vivomusicmix_favorite_list`）及 `vivomusicmix.extra.lrc_change` 整首歌词推送。
   - **不可变曲目元数据隔离**：严格固定 `MediaMetadata` 真实歌名/歌手/专辑，逐行通知栏歌词独立走 `refreshNotificationOnly()`，避免后台 WebView 冻结后原子岛歌词重置或卡在首行。
   - **全生命周期握手与声学输出延迟锁相**：在 `暂停 -> 播放`、`onGetRoot`、`onLoadChildren`、以及播放中上滑回桌面（`KeepAliveWebView.onWindowVisibilityChanged`）节点执行无封面抖动的 `LrcConfirmTask` 握手；实时扣除 WebAudio `baseLatency + outputLatency` 硬件缓冲延迟，起播 `0.000s` 主线程预填充对齐 + `85ms` 闭环相位锁定。

## 目录结构

```text
LGMP/
├── web/
│   └── liquid_glass_music_player.html   # 单文件完整前端播放器源码
├── android/
│   ├── AndroidManifest.xml              # Android 组件与 vivomusicmix 服务声明
│   ├── assets/index.html                # WebView 内置前端资源（与 web/ 同步）
│   ├── res/                             # 自适应图标、通知栏矢量图标与主题样式
│   └── smali/                           # 原生 MediaSession / 原子岛桥接 / GZIP 网络层
├── scripts/
│   └── build_apk.py                     # 可复现 APK 编译、4字节对齐与 V2/V3 签名脚本
└── releases/
    └── LGMP.apk                         # 已签名的 Android 安装包
```

## 从源码构建 APK

需要本地配置好 Android SDK 构建工具（`smali`、`aapt`、`zipalign`、`apksigner`、`keytool`）并设置 `ANDROID_SDK_ROOT`（或 `ANDROID_JAR`）：

```bash
python3 scripts/build_apk.py
```
