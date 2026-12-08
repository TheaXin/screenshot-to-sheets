# 截图转表格

<img src="assets/logo.png" width="144" height="144" alt="截图转表格 Logo">

Mac 菜单栏工具。按 **⇧⌥⌘G** 框选屏幕上的表格，用 Apple Vision 在本机识别文字并复制成 TSV。回到 Google Sheets，选中起始单元格，按 **⌘V** 粘贴。

## 安装

1. Apple 芯片 Mac 从[发布页](https://github.com/TheaXin/screenshot-to-sheets/releases/latest)下载并解压 `ScreenshotToSheets-v1.0.1-macos-arm64.zip`，把「截图转表格.app」拖进「应用程序」，然后双击打开。Intel Mac 可按下方步骤从源码构建。
2. 首次打开时，如果 macOS 拦截，核对下载来源后，在「系统设置 → 隐私与安全性」找到该应用的「仍要打开」。安装包采用临时签名，未经过 Apple 公证。[Apple 打开应用说明](https://support.apple.com/zh-cn/102445)
3. 菜单栏出现 **▦** 后，按 **⇧⌥⌘G**。首次用到框选时，在「系统设置 → 隐私与安全性 → 屏幕与系统音频录制」允许「截图转表格」，然后退出并重新打开应用。

应用将最低系统版本声明为 macOS 13。本版本的本机测试使用 Apple 芯片和 macOS 26。

## 使用

- 按 **⇧⌥⌘G** 后拖动鼠标，只框选表格区域。按 **Esc** 可取消。快捷键被占用时，可从 **▦** 菜单选择「框选并复制表格」。
- 图标显示 **▦✓** 后，在 Google Sheets 单击一个起始单元格，再按 **⌘V**。图标显示 **▦!** 时，点击图标查看提示。
- 表格文字清晰、每格一行且列间有明显留白时效果最好。粘贴后核对数字与空格位置。合并单元格、格内换行和整行或整列空白需要手工补齐。编号的前导零等显示格式可先在 Google Sheets 将目标区域设为纯文本。
- 截图在本机临时目录中处理，处理结束时删除。识别无需联网。复制成功会替换当前剪贴板内容。

## 从源码构建和验证

安装 Xcode Command Line Tools 后，在项目目录运行。

```sh
./build.sh
./tests/check.sh
open -g 'build/截图转表格.app'
```

脚本按本机架构编译并临时签名。合成图测试比较完整 TSV，覆盖繁体中文、英文、三列、空单元格和小数。测试无需屏幕录制权限。交互测试和处理流程见[技术说明](TECHNICAL.md)，版本内容见[发布说明](RELEASE_NOTES.md)。

## 参考

[ocrmac](https://github.com/straussmaximilian/ocrmac) 是 Maximilian Strauss 开发的 MIT 许可 Python 包。本项目参考它用 Apple Vision 提取文字及位置的思路，以 Swift 独立实现；快捷键、区域框选、表格推断及 TSV 剪贴板由本项目实现。项目未包含 ocrmac 的源码或依赖。
