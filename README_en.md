<p align="center">
  <a href="README.md">简体中文</a> &nbsp;|&nbsp; <b>English</b>
</p>

<p align="center">
  <img src="assets/images/icon.png" width="128" height="128" alt="BfClash Icon" style="border-radius: 28px;">
</p>

<h1 align="center">BfClash</h1>

<p align="center">
  <strong>A modern, cross-platform Clash proxy client crafted with Precision Telemetry aesthetics.</strong><br>
  Built with Flutter and the Clash.Meta (Mihomo) core for clarity, speed, and refined daily usability.
</p>

<p align="center">
  <a href="https://github.com/bft2249228496/BfClash/releases"><img src="https://img.shields.io/github/v/release/bft2249228496/BfClash?style=flat-square&color=10B981" alt="Latest Release"></a>
  <a href="https://github.com/bft2249228496/BfClash/releases"><img src="https://img.shields.io/github/downloads/bft2249228496/BfClash/total?style=flat-square&logo=github&color=0E7490" alt="Downloads"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/bft2249228496/BfClash?style=flat-square&color=334155" alt="License"></a>
</p>

---

> ### 📌 Project Notice & Disclaimer
> 1. **Personal Customization**: This project is a personal fork based on FlClash, customized according to the author's own preferences and design taste for daily use and learning.
> 2. **Maintenance & Support**: Feature requests, bug fixes, and technical support are handled strictly on a best-effort basis with no guarantees or SLA.
> 3. **Release Cadence**: Updates and releases depend on the author's availability and needs; there is no fixed schedule or long-term roadmap.
> 4. **Forks Welcome**: Feel free to fork this repository and build your own customized version under the GPL-3.0 license.
> 5. **Disclaimer**: This software is provided "AS IS", without warranty of any kind. The author assumes no liability for any damages or issues arising from its use.

---

## 🌟 Highlights

- 🎨 **Precision Telemetry UI & 12 Curated Themes**: Ships with 12 distinct dark/light theme pairs (**Carbon [Default], Amber, Glacier, Party, Slate, Dracula, Sakura, Sunset, Ocean, Obsidian, Ember, Neon**) plus custom color seeding, featuring unified telemetry cards, theme-matched gradient headers, compact protocol pills, 4-bar latency meters, tabular numeric readouts, and switchable Android app icons (including Android 13+ monochrome themed icon support).
- 🌐 **Built-in Tailscale Networking**: Native Tailscale integration (compatible with official Tailscale and self-hosted Headscale) lets you reach private LAN/mesh devices alongside proxy routing without installing a separate VPN client or toggling VPN slots.
- 🧩 **Embedded Local Sub-Store**: Built-in local Sub-Store engine for aggregating subscriptions, converting formats, filtering nodes, and running custom scripts directly inside the app—no external third-party backend required.
- 🔄 **In-App Updates**: Windows and Android automatically check for updates, verify downloads, and install them from the app. On macOS, Sparkle checks for and installs updates from within the app.
- 🗂️ **Custom Provider & VPS Drag-and-Drop Sorting**: Reorder proxy providers and individual VPS groups via drag-and-drop, with automatic latency-based sorting inside each group for effortless navigation across large node lists.
- ⚡ **High-Performance Mihomo Core & Cross-Platform Support**: Built with Flutter 3.x and Clash.Meta (Mihomo) for Windows (AMD64), macOS (Apple silicon), and Android (ARM64 / ARMv7 / x86_64), with scheduled subscription sync, WebDAV cloud backup, per-app proxy routing, and fine-grained access control.

---

## 🎨 Theme Gallery (12 Themes)

All **12 Precision Telemetry themes** (dark & light modes, plus custom color seeding) are tuned for contrast, surface hierarchy, gradient titles, and unified primary icons across mobile and desktop. Click any screenshot to view full size:

### 📱 Mobile Gallery (Dark · 4×3)

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-carbon-dark.png" alt="Carbon dark" width="100%" /><br />
      <sub><b>Carbon</b> <i>(Default)</i> · Oscilloscope Emerald</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-amber-dark.png" alt="Amber dark" width="100%" /><br />
      <sub><b>Amber</b> · Obsidian Gold</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-glacier-dark.png" alt="Glacier dark" width="100%" /><br />
      <sub><b>Glacier</b> · Deep Bridge Cyan</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-party-dark.png" alt="Party dark" width="100%" /><br />
      <sub><b>Party</b> · Obsidian Indigo</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-slate-dark.png" alt="Slate dark" width="100%" /><br />
      <sub><b>Slate</b> · Graphite Silver</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-dracula-dark.png" alt="Dracula dark" width="100%" /><br />
      <sub><b>Dracula</b> · Neon Violet</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sakura-dark.png" alt="Sakura dark" width="100%" /><br />
      <sub><b>Sakura</b> · Soft Blossom</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sunset-dark.png" alt="Sunset dark" width="100%" /><br />
      <sub><b>Sunset</b> · Warm Horizon</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ocean-dark.png" alt="Ocean dark" width="100%" /><br />
      <sub><b>Ocean</b> · Sea Salt Blue</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-obsidian-dark.png" alt="Obsidian dark" width="100%" /><br />
      <sub><b>Obsidian</b> · Aurora Teal</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ember-dark.png" alt="Ember dark" width="100%" /><br />
      <sub><b>Ember</b> · Crimson Lava</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-neon-dark.png" alt="Neon dark" width="100%" /><br />
      <sub><b>Neon</b> · Cyber Magenta</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>☀️ Expand Mobile Light Mode Gallery (12 Themes · 4×3)</b></summary>
<br />

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-carbon-light.png" alt="Carbon light" width="100%" /><br />
      <sub><b>Carbon</b> <i>(Default)</i> · Titanium Mechanical</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-amber-light.png" alt="Amber light" width="100%" /><br />
      <sub><b>Amber</b> · Warm Sand & Pine</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-glacier-light.png" alt="Glacier light" width="100%" /><br />
      <sub><b>Glacier</b> · Glacier Cyan & Contrast Rail</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-party-light.png" alt="Party light" width="100%" /><br />
      <sub><b>Party</b> · Obsidian Indigo</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-slate-light.png" alt="Slate light" width="100%" /><br />
      <sub><b>Slate</b> · Graphite Silver</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-dracula-light.png" alt="Dracula light" width="100%" /><br />
      <sub><b>Dracula</b> · Neon Violet</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sakura-light.png" alt="Sakura light" width="100%" /><br />
      <sub><b>Sakura</b> · Soft Blossom</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-sunset-light.png" alt="Sunset light" width="100%" /><br />
      <sub><b>Sunset</b> · Warm Horizon</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ocean-light.png" alt="Ocean light" width="100%" /><br />
      <sub><b>Ocean</b> · Sea Salt Blue</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-obsidian-light.png" alt="Obsidian light" width="100%" /><br />
      <sub><b>Obsidian</b> · Aurora Teal</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-ember-light.png" alt="Ember light" width="100%" /><br />
      <sub><b>Ember</b> · Crimson Lava</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/images/themes/mobile-neon-light.png" alt="Neon light" width="100%" /><br />
      <sub><b>Neon</b> · Cyber Magenta</sub>
    </td>
  </tr>
</table>

</details>

### 🖥️ Desktop Gallery (Dark · 3×4)

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/carbon-dark.png" alt="Carbon dark" width="100%" /><br />
      <sub><b>Carbon</b> <i>(Default)</i> · Oscilloscope Emerald</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/amber-dark.png" alt="Amber dark" width="100%" /><br />
      <sub><b>Amber</b> · Obsidian Gold</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/glacier-dark.png" alt="Glacier dark" width="100%" /><br />
      <sub><b>Glacier</b> · Deep Bridge Cyan</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/party-dark.png" alt="Party dark" width="100%" /><br />
      <sub><b>Party</b> · Obsidian Indigo</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/slate-dark.png" alt="Slate dark" width="100%" /><br />
      <sub><b>Slate</b> · Graphite Silver</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/dracula-dark.png" alt="Dracula dark" width="100%" /><br />
      <sub><b>Dracula</b> · Neon Violet</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/sakura-dark.png" alt="Sakura dark" width="100%" /><br />
      <sub><b>Sakura</b> · Soft Blossom</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sunset-dark.png" alt="Sunset dark" width="100%" /><br />
      <sub><b>Sunset</b> · Warm Horizon</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ocean-dark.png" alt="Ocean dark" width="100%" /><br />
      <sub><b>Ocean</b> · Sea Salt Blue</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/obsidian-dark.png" alt="Obsidian dark" width="100%" /><br />
      <sub><b>Obsidian</b> · Aurora Teal</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ember-dark.png" alt="Ember dark" width="100%" /><br />
      <sub><b>Ember</b> · Crimson Lava</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/neon-dark.png" alt="Neon dark" width="100%" /><br />
      <sub><b>Neon</b> · Cyber Magenta</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>☀️ Expand Desktop Light Mode Gallery (12 Themes · 3×4)</b></summary>
<br />

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/carbon-light.png" alt="Carbon light" width="100%" /><br />
      <sub><b>Carbon</b> <i>(Default)</i> · Titanium Mechanical</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/amber-light.png" alt="Amber light" width="100%" /><br />
      <sub><b>Amber</b> · Warm Sand & Pine</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/glacier-light.png" alt="Glacier light" width="100%" /><br />
      <sub><b>Glacier</b> · Glacier Cyan & Contrast Rail</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/party-light.png" alt="Party light" width="100%" /><br />
      <sub><b>Party</b> · Obsidian Indigo</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/slate-light.png" alt="Slate light" width="100%" /><br />
      <sub><b>Slate</b> · Graphite Silver</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/dracula-light.png" alt="Dracula light" width="100%" /><br />
      <sub><b>Dracula</b> · Neon Violet</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/sakura-light.png" alt="Sakura light" width="100%" /><br />
      <sub><b>Sakura</b> · Soft Blossom</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/sunset-light.png" alt="Sunset light" width="100%" /><br />
      <sub><b>Sunset</b> · Warm Horizon</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ocean-light.png" alt="Ocean light" width="100%" /><br />
      <sub><b>Ocean</b> · Sea Salt Blue</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/themes/obsidian-light.png" alt="Obsidian light" width="100%" /><br />
      <sub><b>Obsidian</b> · Aurora Teal</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/ember-light.png" alt="Ember light" width="100%" /><br />
      <sub><b>Ember</b> · Crimson Lava</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/images/themes/neon-light.png" alt="Neon light" width="100%" /><br />
      <sub><b>Neon</b> · Cyber Magenta</sub>
    </td>
  </tr>
</table>

</details>

---

## 📥 Download & Install

Grab the latest prebuilt installers from [GitHub Releases](https://github.com/bft2249228496/BfClash/releases):

| Platform / Arch | Package | Recommended For |
| :--- | :--- | :--- |
| **Windows (AMD64)** | `.exe` / `.zip` | Windows 10 / 11 64-bit desktop |
| **macOS (ARM64)** | `.dmg` / `.zip` | Apple silicon Macs running macOS 12 or later |
| **Android (ARM64)** | `.apk` | Most modern 64-bit Android phones and tablets |
| **Android (ARMv7)** | `.apk` | Legacy 32-bit Android devices |
| **Android (x86_64)** | `.apk` | PC Android emulators, VMs, or x86 tablets |

On a Mac, open `BfClash-<version>-macos-arm64.dmg` and drag BfClash into Applications. If you download the `.zip`, extract it and move `BfClash.app` into Applications.

---

## 🛠️ Tech Stack

- **UI Framework**: [Flutter](https://flutter.dev/) (Material 3 + BfClash Precision Telemetry visual system)
- **State Management**: [Riverpod](https://riverpod.dev/)
- **Proxy Core**: [Clash.Meta (Mihomo)](https://github.com/MetaCubeX/mihomo) (Go / Rust native bridge)
- **CI / CD**: GitHub Actions cross-platform build & automated Release pipeline

---

## 👨‍💻 Author & Credits

- **Author**: 不负 ([@bft2249228496](https://github.com/bft2249228496))
- **[FlClash](https://github.com/chen08209/FlClash)**: Upstream UI architecture and client foundation.
- **[Mihomo (Clash.Meta)](https://github.com/MetaCubeX/mihomo)**: High-performance proxy and routing core.

---

## 📄 License

Released under the [GPL-3.0 License](LICENSE).
