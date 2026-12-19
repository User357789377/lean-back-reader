# Lean-Back Reader · 适合躺在椅背上看的阅读器

[中文说明](#中文说明) | [English](#english) | [✨ 在线体验 / Live Demo](https://user357789377.github.io/lean-back-reader/)

---

## 中文说明

一个**零依赖、纯本地单文件**的暖光 Markdown 阅读器，专为「**往椅背上一靠、离屏幕远一点看长文**」而设计。

平时在 Gemini / ChatGPT / Claude 里看长篇回答、读长文章时，往椅子靠背一靠就觉得字太小、排版太挤；只靠浏览器 `Cmd +` 放大又容易把整个界面挤变形。复制一下，切到这里按 `Cmd + V`（或 `Ctrl + V`），立刻变成暖色调大字阅读纸 ✨

不管你是普通笔记本屏幕、外接显示器，还是 **带鱼屏（Ultrawide）**，都能调到最舒服的阅读比例（带鱼屏下开左侧大纲或双栏书页会格外爽）。

### ✨ 核心亮点
- **为远距离靠背姿势而生**：默认 `25px` 有分量感的字体，字号最高可调至 `40px`，行距与版心栏宽实时滑动调节。
- **三套暖色调护眼主题**：**暖羊皮纸 / 奶油拿铁 / 深夜暖灯**，柔和对比不刺眼，拒绝冷白发虚。
- **普通屏 & 带鱼屏都顺手**：默认居中阅读纸张 + 左侧自动生成大纲目录；宽屏支持 **📖 双栏书页模式**；缩成半屏窗口贴在 AI 对话旁时，目录自动收起不挤正文。
- **纯净零干扰**：按 `H` 一键收起顶部工具栏；零后台常驻进程，打开即用，用完即关。
- **2.0 沉浸阅读辅助**：
  - **翻页阅读对齐线**：往下滚轮翻页超过一截时，自动在翻页前最后一行留下贯穿纸张的暖色对齐线，防跳串接上下文。
  - **羽毛笔 `🪶` & 小白云书签 `⏸`**：全页 `🪶` 光标；划选文字按 `B` 或点 `🪶 书签` 插上一朵小白云（跨刷新保留，仅替换文本时清空）。
  - **羊皮纸手写 `Note` & 揉纸团**：单击小白云展开手绘羊皮纸，羽毛笔蘸墨落笔写批注并自动记入今日日志；移除书签时会伴随揉纸音效揉成纸团扔掉 ✨
- **按日期自动归档日志**：每次贴入内容都会按天留档（后续覆盖也不会丢）：
  - **Chrome / Edge / Arc**：可绑定本地文件夹，每次粘贴自动追加写入 `YYYY-MM-DD.txt`。
  - **Safari / 任意浏览器**：自动按日期暂存在浏览器内，可随时回看重读或一键导出当天 `.txt`。
  - **macOS 备忘录联动**：可选配合 `macos/` 脚本，一键将剪贴板按日期存入 Apple 备忘录的 `ReaderLog` 文件夹。

### 🚀 快速使用
1. **直接在线用**：打开 [https://user357789377.github.io/lean-back-reader/](https://user357789377.github.io/lean-back-reader/) 即可使用（所有内容均在你的浏览器本地渲染，不上传任何服务器）。
2. **离线单文件用**：下载 `index.html`，双击用任意浏览器打开即可离线使用。

### ⌨️ 常用快捷键
| 快捷键 | 功能 |
| :--- | :--- |
| `Cmd / Ctrl + V` | 直接粘贴并渲染新内容 |
| `+` / `-` | 放大 / 缩小字号 |
| `T` | 切换暖色护眼主题 |
| `O` | 显示 / 隐藏左侧文章目录 |
| `H` | 进入 / 退出纯净阅读模式 |
| `B` | 在划选文字处插入小白云书签 |

### 🍎 可选：打包为 macOS 应用程序 & 联动 Apple 备忘录
如果你是 Mac 用户，想直接从「应用程序 / 聚焦搜索」打开，且不希望桌面上堆零散文件：
```bash
chmod +x macos/build-app.sh
./macos/build-app.sh
```
脚本会在 `/Applications/` 生成一个零后台常驻的原生 **`Lean-Back Reader.app`**（带暖光台灯图标）。
如需配合 Apple 备忘录按日期归档，可在 macOS「快捷指令」中新建一个「运行 Shell 脚本」动作，调用：
```bash
/usr/bin/osascript "/Applications/Lean-Back Reader.app/Contents/Resources/save-reader-log.applescript"
```

---

## English

A **zero-dependency, single-file** warm-toned Markdown reader built for **leaning back in your chair and reading long-form text comfortably from a distance**.

When reading long AI responses (Gemini, ChatGPT, Claude) or lengthy articles, leaning back makes standard text feel too small and cramped—and browser zoom (`Cmd +`) often breaks the surrounding UI. Just copy the text, switch here, and press `Cmd + V` (or `Ctrl + V`) to turn it into a clean, warm, large-print reading page.

Works great on standard laptops and monitors—and feels even better on **ultrawide displays** with its floating outline and optional dual-column magazine layout.

### ✨ Highlights
- **Built for lean-back distance**: Starts at a bold, legible `25px` and scales smoothly up to `40px`, with live sliders for line height and column width.
- **Three warm eye-friendly themes**: **Warm Parchment**, **Cream Latte**, and **Warm Night Lamp**—soft contrast with no harsh glare.
- **Great on any screen, extra nice on ultrawide**: Centered reading paper with an auto-generated table of contents on the left, optional **dual-column mode** for wide windows, and automatic sidebar collapse when snapped side-by-side.
- **Zero bloat, zero background processes**: Pure HTML/CSS/JS in a single file. Press `H` for distraction-free Zen Mode.
- **2.0 Reading Companion**:
  - **Page-Turn Alignment Line**: Automatically leaves a full-width warm line under the last line you were reading before scrolling down, preventing lost context.
  - **Quill Cursor `🪶` & Cloud Bookmarks**: Select any text and press `B` (or click `🪶 书签`) to place a fluffy white cloud marker that persists across reloads until the text is replaced.
  - **Parchment `Note` & Paper Crumple**: Click a cloud to open an unrolled parchment note with handwritten typography and ink-dipping quill animation (saved straight to your daily reading log), or crumple it into a tossed paper ball with sound when removing.
- **Daily reading log**: Every pasted item is archived by date so nothing is lost when you paste something new:
  - **Chrome / Edge / Arc**: Bind a local folder to automatically append entries to `YYYY-MM-DD.txt`.
  - **Safari / Any browser**: Automatically stores daily history locally in-browser with one-click `.txt` export.
  - **macOS Apple Notes integration**: Optional AppleScript to append clipboard text into daily notes inside your `ReaderLog` folder in Apple Notes.

### 🚀 Quick Start
- **Use Online**: Open [https://user357789377.github.io/lean-back-reader/](https://user357789377.github.io/lean-back-reader/) (100% client-side; your text never leaves your browser).
- **Use Offline**: Download `index.html` and open it in any browser.

### ⌨️ Keyboard Shortcuts
| Shortcut | Action |
| :--- | :--- |
| `Cmd / Ctrl + V` | Paste and render immediately |
| `+` / `-` | Increase / decrease font size |
| `T` | Cycle warm themes |
| `O` | Toggle table of contents |
| `H` | Toggle Zen Mode (hide toolbar) |

### 🍎 Optional: Build Native macOS `.app` Bundle
On macOS, run:
```bash
chmod +x macos/build-app.sh
./macos/build-app.sh
```
This builds a lightweight, zero-background `/Applications/Lean-Back Reader.app` with a custom warm desk lamp icon and bundled Apple Notes archival script.

---

## License
MIT
