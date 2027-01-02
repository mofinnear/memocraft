# MemoCraft

[![macOS 13+ Universal](https://img.shields.io/badge/macOS-13.0%2B%20Universal-3B82F6?logo=apple)](https://github.com/mofinnear/memocraft/releases)
[![License: AEL-1.0](https://img.shields.io/badge/License-AEL--1.0-2ea44f)](LICENSE)

**Lightweight native macOS Markdown memo & `#tag` note app** with instant local storage, image paste & drag-and-drop attachments, and a distraction-free Arctic Desk layout.

轻量级原生 macOS 轻笺笔记应用——打开即写、实时原子保存、`#标签` 自动归类、支持 `⌘V` 粘贴截图与拖拽图片附件、纯净专注模式，数据 100% 本地纯文本 `.md` 存储。

---

## Features / 核心特性

- **Original Arctic Desk Layout（原创冰川桌面双栏布局）**：顶部 `#标签` 胶囊筛选栏 + 紧凑笔记卡片列 + 悬浮宣纸编辑区，支持亮色/暗色自适应与一键专注模式（`⌘\`）。
- **Instant Plain-Text Storage（纯文本实时原子落盘）**：所有笔记以标准 `.md` 实时保存在 `~/Documents/MemoCraft`，退出/切窗自动全量 flush，原子自动保存防丢字、不锁定数据。
- **Clipboard Screenshot & Image Attachments（截图粘贴与拖拽插图）**：支持 `⌘V` 直接粘贴剪贴板截图/网页图片、拖拽图片文件或 `⇧⌘I` 选择插图，自动归档到 `attachments/` 并带降采样缩略图条与孤儿附件自动清理。
- **Smart `#tag` & Live Markdown Preview（智能标签与实时预览）**：自动跳过代码块、纯数字与十六进制颜色值，支持 `⇧⌘P` 切换 Markdown 预览、全文即时搜索、置顶与回收站，内置 5 国语言（English / 简体中文 / 繁體中文 / 日本語 / 한국어）。

---

## Keyboard Shortcuts / 快捷键

| Shortcut | Action |
| :--- | :--- |
| `⌘N` | New Note |
| `⌘O` | Open `.md` / `.txt` File |
| `⌘S` | Flush Save Now |
| `⌘E` | Export Active Note |
| `⌘V` | Paste Text or Screenshot Image |
| `⇧⌘I` | Insert Image from Finder |
| `⌘\` | Toggle Zen / Focus Mode |
| `⇧⌘P` | Toggle Markdown Preview |
| `⌘=` / `⌘-` | Increase / Decrease Font Size |

---

## Installation / 安装方式

### Download Release DMG
1. Download `memocraft-<version>-macos-universal.dmg` from [GitHub Releases](https://github.com/mofinnear/memocraft/releases).
2. Open the DMG and drag **MemoCraft.app** into `/Applications`.
3. Because MemoCraft is currently community ad-hoc signed, right-click **MemoCraft.app → Open** on first launch, or run:
   ```bash
   xattr -dr com.apple.quarantine /Applications/MemoCraft.app
   ```

### Build from Source / 从源码编译
Requires macOS 13.0+ with Xcode Command Line Tools (`swiftc`, `lipo`, `sips`, `iconutil`):
```bash
./build_memocraft.sh               # Build & install to /Applications/MemoCraft.app
./build_memocraft.sh --release     # Package dist/memocraft-<ver>-macos-universal.dmg + SHA256SUMS.txt
```

---

## ArtCraft Launcher Community Metadata

- **Bundle ID**: `io.github.mofinnear.memocraft`
- **Version**: `1.3.1`
- **Architecture**: Universal (`arm64` + `x86_64`), `LSMinimumSystemVersion = 13.0`
- **Release Assets**: `memocraft-<version>-macos-universal.dmg`, `SHA256SUMS.txt`
- **License**: [AEL-1.0](https://github.com/mofinnear/ai-equilibrium-license) (see [LICENSE](LICENSE))
