<div>

[**简体中文**](README_zh_CN.md) | [**English**](README.md)

</div>

<p align="center">
  <img src="assets/images/icon.png" width="128" height="128" alt="BfClash Icon" style="border-radius: 28px;">
</p>

<h1 align="center">BfClash</h1>

<p align="center">
  <strong>A modern, elegant cross-platform Clash proxy client with Party neon aesthetics.</strong><br>
  一款基于 Flutter 与 ClashMeta 内核构建的现代化跨平台代理客户端，专为纯粹、高颜值与极致体验打造。
</p>

<p align="center">
  <a href="https://github.com/bft2249228496/BfClash/releases"><img src="https://img.shields.io/github/v/release/bft2249228496/BfClash?style=flat-square&color=818CF8" alt="Latest Release"></a>
  <a href="https://github.com/bft2249228496/BfClash/releases"><img src="https://img.shields.io/github/downloads/bft2249228496/BfClash/total?style=flat-square&logo=github&color=38BDF8" alt="Downloads"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/bft2249228496/BfClash?style=flat-square&color=C084FC" alt="License"></a>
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

- 🎨 **精密遥测双端美学 & 13 套精调主题矩阵 (Precision Telemetry & Themes)**：内置 **Carbon、Amber、Glacier、Party、Gemini、Slate、Dracula、Sakura、Sunset、Ocean、Obsidian、Ember、Neon** 共 13 套深浅双模式精密遥测主题，并支持任意自定义取色一键切换；全主题统一遥测卡片骨架、节点协议简写徽章、4 格信号强度柱、等宽对齐数值与主题主色图标。
- 📱 **多平台无缝体验 (Multi-Platform Support)**：基于 Flutter 3.x 驱动，完美适配 Android 各大主流手机架构（ARM64 / ARMv7 / x86_64）及桌面系统。
- ⚡ **高性能 ClashMeta 内核**：集成强大稳定的 Clash.Meta / Mihomo 核心，全面支持主流协议与分流规则，低内存占用与智能 GC。
- 🛡️ **纯粹安全、开箱即用**：支持订阅自动拉取与定时同步、WebDAV 云端数据同步、分应用代理与精准访问控制。

---

## 🎨 主题画廊 (Theme Gallery · 13 Themes)

内置 **13 套精密遥测配色主题**（覆盖深色 / 浅色双模式，并支持任意自定义取色），每一套均针对桌面端与移动端完成了对比度、层次与主色图标的统一精调。点击任意截图可放大查看高清原图：

### 📱 移动端全套 13 主题画廊 (Mobile · 13 Themes)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-carbon-dark.png" alt="Carbon Mobile Dark" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 碳黑示波绿</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-amber-dark.png" alt="Amber Mobile Dark" width="100%" /><br />
      <sub><b>Amber</b> · 黑金暖琥珀</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-glacier-dark.png" alt="Glacier Mobile Dark" width="100%" /><br />
      <sub><b>Glacier</b> · 深海舰桥蓝</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-party-dark.png" alt="Party Mobile Dark" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-gemini-dark.png" alt="Gemini Mobile Dark" width="100%" /><br />
      <sub><b>Gemini</b> · 星夜蓝紫</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-slate-dark.png" alt="Slate Mobile Dark" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-dracula-dark.png" alt="Dracula Mobile Dark" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sakura-dark.png" alt="Sakura Mobile Dark" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sunset-dark.png" alt="Sunset Mobile Dark" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ocean-dark.png" alt="Ocean Mobile Dark" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-obsidian-dark.png" alt="Obsidian Mobile Dark" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ember-dark.png" alt="Ember Mobile Dark" width="100%" /><br />
      <sub><b>Ember</b> · 琥珀余烬</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-neon-dark.png" alt="Neon Mobile Dark" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/proxies-mobile-amber-dark.png" alt="Amber Mobile Proxies" width="100%" /><br />
      <sub><b>节点列表</b> · 协议简写与信号柱</sub>
    </td>
    <td align="center" width="25%"></td>
    <td align="center" width="25%"></td>
  </tr>
</table>

<details>
<summary><b>☀️ 点击展开查看移动端全部 13 套浅色模式画廊 (Mobile Light · 13 Themes)</b></summary>
<br />

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-carbon-light.png" alt="Carbon Mobile Light" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 钛银机械</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-amber-light.png" alt="Amber Mobile Light" width="100%" /><br />
      <sub><b>Amber</b> · 暖砂墨绿</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-glacier-light.png" alt="Glacier Mobile Light" width="100%" /><br />
      <sub><b>Glacier</b> · 冰川电青</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-party-light.png" alt="Party Mobile Light" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-gemini-light.png" alt="Gemini Mobile Light" width="100%" /><br />
      <sub><b>Gemini</b> · 星夜蓝紫</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-slate-light.png" alt="Slate Mobile Light" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-dracula-light.png" alt="Dracula Mobile Light" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sakura-light.png" alt="Sakura Mobile Light" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sunset-light.png" alt="Sunset Mobile Light" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ocean-light.png" alt="Ocean Mobile Light" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-obsidian-light.png" alt="Obsidian Mobile Light" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ember-light.png" alt="Ember Mobile Light" width="100%" /><br />
      <sub><b>Ember</b> · 琥珀余烬</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-neon-light.png" alt="Neon Mobile Light" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
    <td align="center" width="25%"></td>
    <td align="center" width="25%"></td>
    <td align="center" width="25%"></td>
  </tr>
</table>

</details>

### 🖥️ 桌面端全套 13 主题深色画廊 (Desktop Dark · 13 Themes)

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/carbon-dark.png" alt="Carbon Dark" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 碳黑示波绿</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/amber-dark.png" alt="Amber Dark" width="100%" /><br />
      <sub><b>Amber</b> · 黑金暖琥珀</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/glacier-dark.png" alt="Glacier Dark" width="100%" /><br />
      <sub><b>Glacier</b> · 深海舰桥蓝</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/party-dark.png" alt="Party Dark" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/gemini-dark.png" alt="Gemini Dark" width="100%" /><br />
      <sub><b>Gemini</b> · 星夜蓝紫</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/slate-dark.png" alt="Slate Dark" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/dracula-dark.png" alt="Dracula Dark" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sakura-dark.png" alt="Sakura Dark" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sunset-dark.png" alt="Sunset Dark" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/ocean-dark.png" alt="Ocean Dark" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/obsidian-dark.png" alt="Obsidian Dark" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ember-dark.png" alt="Ember Dark" width="100%" /><br />
      <sub><b>Ember</b> · 琥珀余烬</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/neon-dark.png" alt="Neon Dark" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
    <td align="center" width="33%"></td>
    <td align="center" width="33%"></td>
  </tr>
</table>

<details>
<summary><b>☀️ 点击展开查看桌面端全部 13 套浅色模式画廊 (Desktop Light · 13 Themes)</b></summary>
<br />

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/carbon-light.png" alt="Carbon Light" width="100%" /><br />
      <sub><b>Carbon</b> <i>(默认)</i> · 钛银机械</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/amber-light.png" alt="Amber Light" width="100%" /><br />
      <sub><b>Amber</b> · 暖砂墨绿</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/glacier-light.png" alt="Glacier Light" width="100%" /><br />
      <sub><b>Glacier</b> · 冰川电青</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/party-light.png" alt="Party Light" width="100%" /><br />
      <sub><b>Party</b> · 黑曜派对</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/gemini-light.png" alt="Gemini Light" width="100%" /><br />
      <sub><b>Gemini</b> · 星夜蓝紫</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/slate-light.png" alt="Slate Light" width="100%" /><br />
      <sub><b>Slate</b> · 极客石墨</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/dracula-light.png" alt="Dracula Light" width="100%" /><br />
      <sub><b>Dracula</b> · 霓虹暗紫</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sakura-light.png" alt="Sakura Light" width="100%" /><br />
      <sub><b>Sakura</b> · 柔和樱霞</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sunset-light.png" alt="Sunset Light" width="100%" /><br />
      <sub><b>Sunset</b> · 落日暖橘</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/ocean-light.png" alt="Ocean Light" width="100%" /><br />
      <sub><b>Ocean</b> · 清透海盐</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/obsidian-light.png" alt="Obsidian Light" width="100%" /><br />
      <sub><b>Obsidian</b> · 极光黑曜</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ember-light.png" alt="Ember Light" width="100%" /><br />
      <sub><b>Ember</b> · 琥珀余烬</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/neon-light.png" alt="Neon Light" width="100%" /><br />
      <sub><b>Neon</b> · 霓虹赛博</sub>
    </td>
    <td align="center" width="33%"></td>
    <td align="center" width="33%"></td>
  </tr>
</table>

</details>

---

## 📥 快速下载 (Download & Install)

你可以前往 [GitHub Releases](https://github.com/bft2249228496/BfClash/releases) 获取各平台的最新预编译安装包：

| 平台 / 架构 | 安装包类型 | 适用设备说明 |
| :--- | :--- | :--- |
| **Android (ARM64)** | `.apk` | 推荐主流绝大多数现代 64 位安卓机型 |
| **Android (ARMv7)** | `.apk` | 适用于老旧 32 位安卓机型或特定嵌入式设备 |
| **Android (x86_64)** | `.apk` | 适用于 PC 安卓模拟器、虚拟机或 x86 平板 |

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
