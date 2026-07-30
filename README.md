![Preview](https://cdn.lookin.work/public/style/images/independent/homepage/preview_en_1x.jpg "Preview")

# Introduction
You can inspect and modify views in iOS app via Lookin, just like UI Inspector in Xcode, or another app called Reveal.

Official Website：https://lookin.work/

# Integration Guide
To use Lookin macOS app, you need to integrate LookinServer (iOS Framework of Lookin) into your iOS project.

> **Warning**
Never integrate LookinServer in Release building configuration.

## via CocoaPods:
### Swift Project
`pod 'LookinServer', :subspecs => ['Swift'], :configurations => ['Debug']`
### Objective-C Project
`pod 'LookinServer', :configurations => ['Debug']`
## via Swift Package Manager:
`https://github.com/QMUI/LookinServer/`

# Repository
LookinServer: https://github.com/QMUI/LookinServer

macOS app: https://github.com/hughkli/Lookin/

# Codex Visual Edit
This fork adds an experimental Codex-assisted visual editing workflow to the macOS app.

- Click the Codex button in the toolbar to open the visual edit panel.
- Right-click a view in the preview area or hierarchy tree, then choose "Add to Codex Session" to insert an `@viewName` mention into the input box.
- Describe the UI change in natural language and press Enter to add it to the session. Use Shift + Enter for a new line.
- Add multiple controls and multiple edit messages, then click "Copy" to copy a compact prompt for Codex, or "Execute" to run Codex CLI directly.
- While Codex CLI is running, the panel shows concise progress and supports stopping the current task.

The direct execution mode requires Codex CLI, either from ChatGPT.app or from a `codex` executable available on the local machine. The first execution asks the user to choose the local iOS source directory that Codex should edit.

Privacy note: the feature sends the selected view hierarchy, runtime control metadata, user edit request, and local source path to the local Codex CLI process. Review the generated prompt before using it with private projects or third-party model providers.

# Tips
- How to display custom information in Lookin: https://bytedance.larkoffice.com/docx/TRridRXeUoErMTxs94bcnGchnlb
- How to display more member variables in Lookin: https://bytedance.larkoffice.com/docx/CKRndHqdeoub11xSqUZcMlFhnWe
- How to turn on Swift optimization for Lookin: https://bytedance.larkoffice.com/docx/GFRLdzpeKoakeyxvwgCcZ5XdnTb
- Documentation Collection: https://bytedance.larkoffice.com/docx/Yvv1d57XQoe5l0xZ0ZRc0ILfnWb

# Acknowledgements
https://qxh1ndiez2w.feishu.cn/docx/YIFjdE4gIolp3hxn1tGckiBxnWf

---
# 简介
Lookin 可以查看与修改 iOS App 里的 UI 对象，类似于 Xcode 自带的 UI Inspector 工具，或另一款叫做 Reveal 的软件。

官网：https://lookin.work/

# 安装 LookinServer Framework
如果这是你的 iOS 项目第一次使用 Lookin，则需要先把 LookinServer 这款 iOS Framework 集成到你的 iOS 项目中。

> **Warning**
记得不要在 AppStore 模式下集成 LookinServer。

## 通过 CocoaPods：

### Swift 项目
`pod 'LookinServer', :subspecs => ['Swift'], :configurations => ['Debug']`
### Objective-C 项目
`pod 'LookinServer', :configurations => ['Debug']`

## 通过 Swift Package Manager:
`https://github.com/QMUI/LookinServer/`

# 源代码仓库

iOS 端 LookinServer：https://github.com/QMUI/LookinServer

macOS 端软件：https://github.com/hughkli/Lookin/

# Codex 可视化编辑
此分支为 macOS 客户端增加了一个实验性的 Codex 辅助可视化编辑流程。

- 点击工具栏中的 Codex 按钮，打开可视化编辑浮窗。
- 在右侧预览区域或左侧层级树中右键某个控件，选择“Add to Codex Session”，即可把该控件以 `@viewName` 的形式加入输入框。
- 用自然语言描述 UI 修改需求，按 Enter 将其加入会话；Shift + Enter 用于换行。
- 可以连续添加多个控件和多条编辑需求，最后点击“复制”生成可粘贴给 Codex 的精简提示词，或点击“立即执行”直接调用 Codex CLI 修改源码。
- Codex CLI 执行过程中，浮窗会展示精简进度，并支持停止当前任务。

直接执行模式需要本机可用的 Codex CLI，可来自 ChatGPT.app 内置资源，也可以是命令行中可访问的 `codex` 可执行文件。首次执行时会要求用户选择需要被 Codex 修改的本地 iOS 源码目录。

隐私说明：该功能会把选中控件的层级信息、运行时控件元数据、用户编辑需求和本地源码路径传递给本机 Codex CLI 进程。用于私有项目或第三方模型服务前，请先确认生成的提示词内容符合你的安全要求。

# 技巧
- 如何在 Lookin 中展示自定义信息: https://bytedance.larkoffice.com/docx/TRridRXeUoErMTxs94bcnGchnlb
- 如何在 Lookin 中展示更多成员变量: https://bytedance.larkoffice.com/docx/CKRndHqdeoub11xSqUZcMlFhnWe
- 如何为 Lookin 开启 Swift 优化: https://bytedance.larkoffice.com/docx/GFRLdzpeKoakeyxvwgCcZ5XdnTb
- 文档汇总：https://bytedance.larkoffice.com/docx/Yvv1d57XQoe5l0xZ0ZRc0ILfnWb

# 鸣谢
https://qxh1ndiez2w.feishu.cn/docx/YIFjdE4gIolp3hxn1tGckiBxnWf
