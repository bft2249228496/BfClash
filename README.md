<p align="center">
  <b>简体中文</b> &nbsp;|&nbsp; <a href="README_en.md">English</a>
</p>

<p align="center">
  <img src="assets/images/icon.png" width="128" height="128" alt="BfClash Icon" style="border-radius: 28px;">
</p>

<h1 align="center">BfClash</h1>

<p align="center">
  <strong>A modern, elegant cross-platform Clash proxy client with Precision Telemetry aesthetics.</strong><br>
  一款基于 Flutter 与 ClashMeta 内核构建的现代化跨平台代理客户端，专为纯粹、高颜值与极致体验打造。
</p>

<p align="center">
  <a href="https://github.com/bft2249228496/BfClash/releases"><img src="https://img.shields.io/github/v/release/bft2249228496/BfClash?style=flat-square&color=10B981" alt="Latest Release"></a>
  <a href="https://github.com/bft2249228496/BfClash/releases"><img src="https://img.shields.io/github/downloads/bft2249228496/BfClash/total?style=flat-square&logo=github&color=0E7490" alt="Downloads"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/bft2249228496/BfClash?style=flat-square&color=334155" alt="License"></a>
</p>

---

> ### 📌 项目定位与免责声明
> 1. **个人定制项目。** 本项目基于 FlClash，按作者的个人偏好和审美定制，主要用于日常学习和使用。
> 2. **维护与支持。** 作者会视个人时间处理功能建议、问题修复和技术支持，相关事项不作承诺或保证。
> 3. **更新安排。** 版本发布和代码更新视作者的空闲时间和实际需要而定，暂无服务级别承诺、固定更新计划或长期路线图。
> 4. **欢迎 Fork。** 如果你有具体想法、需求或改进建议，欢迎 Fork 本仓库，并依据 GPL-3.0 许可证构建自己的版本。
> 5. **免责声明。** 本软件按现状提供，不附带任何形式的保证。作者不对因使用本软件而产生的损失或问题承担责任。

---

## 🌟 核心亮点 (Highlights)

- 🎨 **精密遥测双端美学 & 12 套精调主题矩阵**：内置 **Carbon（默认）、Amber、Glacier、Party、Slate、Dracula、Sakura、Sunset、Ocean、Obsidian、Ember、Neon** 共 12 套深浅双模式精密遥测主题，支持任意自定义取色一键切换；全主题统一遥测卡片骨架、专属渐变标题、节点协议简写徽章、4 格延迟信号柱与等宽对齐数值；Android 端支持 **4 套应用图标手动切换** 及 Android 13+ 系统主题图标。
- 🌐 **原生内置 Tailscale 组网**：直接集成 Tailscale（兼容官方与自建 Headscale），无需额外安装客户端或来回切换系统 VPN，即可与代理分流无缝共存、随时安全直连内网设备。
- 🧩 **内置本地 Sub-Store 引擎**：开箱自带 Sub-Store 订阅管理能力，在应用内直接完成多订阅聚合、格式转换、节点筛选与自定义脚本加工，全程本地运行、无需依赖第三方在线服务。
- 🔄 **应用内更新**：Windows 和 Android 支持自动检测版本、校验完整性并直接下载安装。macOS 通过 Sparkle 在应用内检查和安装更新。
- 🗂️ **服务商 / VPS 自定义拖拽排序**：支持按服务商及可识别的独立 VPS 自由拖拽排序，组内节点自动按测速延迟由低到高排列，海量节点管理井井有条。
- ⚡ **高性能 Mihomo 内核与跨平台支持**：基于 Flutter 3.x 与 Clash.Meta (Mihomo) 内核打造，支持 Windows（AMD64）、macOS（Apple 芯片）和 Android（ARM64 / ARMv7 / x86_64），提供订阅定时同步、WebDAV 云端备份恢复、分应用代理与精准访问控制。

---

## 🎨 主题画廊 (Theme Gallery · 12 Themes)

内置 **12 套精密遥测配色主题**（覆盖深色 / 浅色双模式，并支持任意自定义取色），每一套均针对桌面端与移动端完成了对比度、层次、专属渐变标题与主色图标的统一精调。点击任意截图可放大查看高清原图：

### 📱 移动端全套 12 主题画廊 (Mobile Dark · 4×3)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-carbon-dark.png" alt="Carbon dark" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 碳黑示波绿</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-amber-dark.png" alt="Amber dark" width="100%" /><br />
      <sub><b>Amber</b> · 黑金暖琥珀</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-glacier-dark.png" alt="Glacier dark" width="100%" /><br />
      <sub><b>Glacier</b> · 深海舰桥蓝</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-party-dark.png" alt="Party dark" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-slate-dark.png" alt="Slate dark" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-dracula-dark.png" alt="Dracula dark" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sakura-dark.png" alt="Sakura dark" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sunset-dark.png" alt="Sunset dark" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ocean-dark.png" alt="Ocean dark" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-obsidian-dark.png" alt="Obsidian dark" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ember-dark.png" alt="Ember dark" width="100%" /><br />
      <sub><b>Ember</b> · 绯焰熔岩</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-neon-dark.png" alt="Neon dark" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>☀️ 点击展开查看移动端全部 12 套浅色模式画廊 (Mobile Light · 4×3)</b></summary>
<br />

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-carbon-light.png" alt="Carbon light" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 钛银机械</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-amber-light.png" alt="Amber light" width="100%" /><br />
      <sub><b>Amber</b> · 暖砂墨绿</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-glacier-light.png" alt="Glacier light" width="100%" /><br />
      <sub><b>Glacier</b> · 冰川电青</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-party-light.png" alt="Party light" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-slate-light.png" alt="Slate light" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-dracula-light.png" alt="Dracula light" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sakura-light.png" alt="Sakura light" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sunset-light.png" alt="Sunset light" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ocean-light.png" alt="Ocean light" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-obsidian-light.png" alt="Obsidian light" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ember-light.png" alt="Ember light" width="100%" /><br />
      <sub><b>Ember</b> · 绯焰熔岩</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-neon-light.png" alt="Neon light" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
  </tr>
</table>

</details>

### 🖥️ 桌面端全套 12 主题画廊 (Desktop Dark · 3×4)

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/carbon-dark.png" alt="Carbon dark" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 碳黑示波绿</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/amber-dark.png" alt="Amber dark" width="100%" /><br />
      <sub><b>Amber</b> · 黑金暖琥珀</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/glacier-dark.png" alt="Glacier dark" width="100%" /><br />
      <sub><b>Glacier</b> · 深海舰桥蓝</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/party-dark.png" alt="Party dark" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/slate-dark.png" alt="Slate dark" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/dracula-dark.png" alt="Dracula dark" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/sakura-dark.png" alt="Sakura dark" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sunset-dark.png" alt="Sunset dark" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ocean-dark.png" alt="Ocean dark" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/obsidian-dark.png" alt="Obsidian dark" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ember-dark.png" alt="Ember dark" width="100%" /><br />
      <sub><b>Ember</b> · 绯焰熔岩</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/neon-dark.png" alt="Neon dark" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>☀️ 点击展开查看桌面端全部 12 套浅色模式画廊 (Desktop Light · 3×4)</b></summary>
<br />

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/carbon-light.png" alt="Carbon light" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 钛银机械</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/amber-light.png" alt="Amber light" width="100%" /><br />
      <sub><b>Amber</b> · 暖砂墨绿</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/glacier-light.png" alt="Glacier light" width="100%" /><br />
      <sub><b>Glacier</b> · 冰川电青</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/party-light.png" alt="Party light" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/slate-light.png" alt="Slate light" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/dracula-light.png" alt="Dracula light" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/sakura-light.png" alt="Sakura light" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sunset-light.png" alt="Sunset light" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ocean-light.png" alt="Ocean light" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/obsidian-light.png" alt="Obsidian light" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ember-light.png" alt="Ember light" width="100%" /><br />
      <sub><b>Ember</b> · 绯焰熔岩</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/neon-light.png" alt="Neon light" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
  </tr>
</table>

</details>
---

## 📥 快速下载 (Download & Install)

你可以前往 [GitHub Releases](https://github.com/bft2249228496/BfClash/releases) 获取各平台的最新预编译安装包：

| 平台 / 架构 | 安装包类型 | 适用设备说明 |
| :--- | :--- | :--- |
| **Windows (AMD64)** | `.exe` / `.zip` | Windows 10 / 11 64 位桌面端（支持应用内直接更新） |
| **macOS (ARM64)** | `.dmg` / `.zip` | 搭载 Apple 芯片的 Mac（macOS 12 或更高版本） |
| **Android (ARM64)** | `.apk` | 推荐主流绝大多数现代 64 位安卓机型 |
| **Android (ARMv7)** | `.apk` | 适用于老旧 32 位安卓机型或特定嵌入式设备 |
| **Android (x86_64)** | `.apk` | 适用于 PC 安卓模拟器、虚拟机或 x86 平板 |

在 Mac 上，打开 `BfClash-<版本>-macos-arm64.dmg`，将 BfClash 拖入「应用程序」文件夹。使用 `.zip` 时，解压后将 `BfClash.app` 移入「应用程序」。

---

## 🛠️ 项目架构与技术栈 (Tech Stack)

- **UI 框架**：[Flutter](https://flutter.dev/) (Material 3 + BfClash 自研 Party 霓虹视觉系统)
- **状态管理**：[Riverpod](https://riverpod.dev/) (高效响应式单向数据流)
- **底层内核**：[Clash.Meta (Mihomo)](https://github.com/MetaCubeX/mihomo) (Go / Rust 桥接动态库)
- **自动化构建**：GitHub Actions 6 阶段矩阵交叉编译与自动 Release 部署

---

## 👨💻 作者与维护者 (Author)

- **开发者**：不负 ([@bft2249228496](https://github.com/bft2249228496))

---

## 🙏 鸣谢与上游 (Credits & Upstream)

- **[FlClash](https://github.com/chen08209/FlClash)**：本项目 UI 架构与客户端底座基于 FlClash 深度定制与流光重构，感谢原作者 @chen08209 及所有贡献者的卓越工作。
- **[Mihomo (Clash.Meta)](https://github.com/MetaCubeX/mihomo)**：高性能代理与路由内核。

---

## 📄 开源许可证 (License)

本项目基于 [GPL-3.0 License](LICENSE) 开源。
