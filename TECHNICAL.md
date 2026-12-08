# 技术说明

| 位置 | 职责 |
| --- | --- |
| `src/main.swift` | AppKit 菜单栏、Carbon 全局快捷键、屏幕录制权限、区域截图、剪贴板及文件识别入口 |
| `src/Table.swift` | Vision 识别、行列推断及 TSV 输出 |
| `src/Info.plist` | 应用标识、版本、图标文件和最低系统版本 |
| `assets/logo.png` | README 和 macOS 应用图标共用的原图，构建时生成 `AppIcon.icns`。 |
| `build.sh`、`tools/swift-tool.sh` | 本机架构构建及临时签名。遇到特定 Command Line Tools 重复模块定义时，构建脚本用项目内的临时覆盖文件，需本机有 Python 3。 |
| `tests/MakeFixture.swift`、`tests/check.sh` | 生成合成表格并逐字节对比预期 TSV |

Vision 以准确识别模式读取图片，按系统支持情况启用简体中文、繁体中文和美式英语。程序把文字框转换成像素坐标，用文字高度估计分行阈值，并把跨行的横向留白用于分列。每行输出相同数量的单元格。该方法基于文字位置，列之间缺少共同留白时，列可能合并。整行或整列留空时，图片里没有足够的文字定位该行或列。

应用调用 macOS 自带的 `screencapture` 框选截图。识别在后台队列完成，菜单状态和剪贴板在主线程更新。排查 OCR 时可直接识别图片并将 TSV 输出到终端。

```sh
'build/截图转表格.app/Contents/MacOS/ScreenshotToSheets' --recognize /path/to/table.png
```

## 交互验收

1. 打开已允许屏幕录制的应用，切到含有三列表格的窗口，按 **⇧⌥⌘G**。确认系统出现十字选区，拖选表格后，**▦…** 变为 **▦✓**。
2. 打开一张空白 Google Sheets，在 A1 单击后按 **⌘V**。核对表头分到 A1:C1、后续行与原图对应，空格保留为空、小数值正确。小数的尾零显示取决于 Google Sheets 的数字格式。
3. 再次触发框选并按 **Esc**，确认菜单显示「已取消框选」，上次的剪贴板内容仍可粘贴。
