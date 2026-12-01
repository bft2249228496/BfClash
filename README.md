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

- 🎨 **精密遥测双端美学 & 多主题切换 (Precision Telemetry & Themes)**：除完整保留原有的黑曜派对（Party）、Gemini、Obsidian 等 10 套经典主题外，新增 **Carbon（碳黑示波 · 钛银机械）**、**Amber（黑金暖珀 · 暖砂墨绿）**、**Glacier（深海舰桥 · 冰川电青+深色反差侧栏）** 三套深浅成对精密遥测主题，支持全部预设与自定义取色一键切换。
- 📱 **多平台无缝体验 (Multi-Platform Support)**：基于 Flutter 3.x 驱动，完美适配 Android 各大主流手机架构（ARM64 / ARMv7 / x86_64）及桌面系统。
- ⚡ **高性能 ClashMeta 内核**：集成强大稳定的 Clash.Meta / Mihomo 核心，全面支持主流协议与分流规则，低内存占用与智能 GC。
- 🛡️ **纯粹安全、开箱即用**：支持订阅自动拉取与定时同步、WebDAV 云端数据同步、分应用代理与精准访问控制。

---

## 🎨 主题预览 (Theme Showcase)

软件内置三套全新精密遥测配色体系（均支持深色/浅色自由切换，并完整保留原有的 Party / Gemini / Slate 等全部主题预设）：

| 主题预设 | 深色模式特征 | 浅色模式特征 |
| :--- | :--- | :--- |
| **Carbon** *(默认)* | 碳黑示波绿（`#0B0E11` + `#10B981`） | 钛银机械（`#E2E7EC` + `#111827`） |
| **Amber** | 黑金暖琥珀（`#14110E` + `#F59E0B`） | 暖砂墨绿（`#EDEAE2` + `#115E59`） |
| **Glacier** | 深海舰桥蓝（`#071019` + `#06B6D4`） | 冰川电青 + 桌面深海反差侧栏（`#D8E3EE` + `#0E7490` / `#0F172A`） |

### 深色模式对比 (Dark Mode)

![BfClash Dark Themes Preview](docs/images/themes-dark-preview.svg)

### 浅色模式对比 (Light Mode)

![BfClash Light Themes Preview](docs/images/themes-light-preview.svg)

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
