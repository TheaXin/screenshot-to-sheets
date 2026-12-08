# v1.0.1 截图转表格

- Finder 中的应用图标使用浅薄荷绿取景框和表格 Logo。
- Apple 芯片 Mac 下载 `ScreenshotToSheets-v1.0.1-macos-arm64.zip`。Intel Mac 下载源码包并按 README 构建。
- 应用包采用临时签名，未经过 Apple 公证。

# v1.0.0 截图转表格

首版包含全局快捷键 **⇧⌥⌘G**、菜单栏区域框选、Apple Vision 本地识别以及 TSV 剪贴板。支持识别系统可用的简体中文、繁体中文和英语。建议使用文字清晰、列间留白明显的单行单元格表格。

- `ScreenshotToSheets-v1.0.0-macos-arm64.zip` 为 Apple 芯片 Mac 的应用包，采用临时签名，未经过 Apple 公证。
- `ScreenshotToSheets-v1.0.0-source.zip` 包含 Swift 源码、构建脚本、测试和文档。Intel Mac 可按 README 自行构建。
- 已在 Apple 芯片 Mac 上使用合成表格验证繁体中文与英文混排、三列、空单元格和小数。
