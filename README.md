# Mac LaTeX Setup

在 macOS 上搭建可本地编译的 LaTeX 学术写作环境。安装脚本会检测 MacTeX 或 TeX Live、VS Code 和 LaTeX Workshop，按需补装组件，并编译一份中英双语统计学示例报告。可以双击运行，也可以作为 Codex Skill 调用。

## 快速开始

1. 从 [GitHub Releases](https://github.com/Aquila-CCG/mac-latex-setup/releases/latest) 下载 `mac-latex-setup.zip` 并解压。
2. 双击解压目录中的 `Setup.command`。安装 MacTeX 或补齐系统级宏包时，按终端提示完成管理员授权。安装包下载和扩展安装需要网络。
3. 完成后，在 VS Code 中打开整个 `~/Documents/Academic-Workspace` 文件夹。首次可通过命令面板（`⌘⇧P`）运行 **LaTeX Workshop: View LaTeX PDF file**，在右侧打开预览。
4. 在 `main.tex` 改一处标题并保存。右侧 PDF 随编译更新，输出位于 `build/main.pdf`。

如果 Finder 阻止运行，可以在终端进入解压目录，用 Bash 启动同一个安装脚本：

~~~sh
/bin/bash scripts/setup.sh
~~~

## 安装行为

| 组件 | 已有安装 | 缺少组件 |
| --- | --- | --- |
| MacTeX / TeX Live | 优先使用 `/Library/TeX/texbin`，也能识别 PATH 中的 TeX | 从 CTAN 下载完整 MacTeX，检查安装包签名，再由 macOS 安装器安装 |
| 常用宏包与工具 | 检查 XeLaTeX、latexmk、Biber、中文字体和模板所需宏包 | 使用当前发行版的 `tlmgr` 补齐 |
| VS Code | 使用已有的 `code` 或应用自带 CLI | 下载并验证 Microsoft 签名的应用，安装到 `~/Applications` |
| LaTeX Workshop | 复用已有扩展 | 通过 VS Code CLI 安装 |

脚本把编译和预览设置写入新工作区。它使用显式 TeX 路径，通过 latexmk 调用 XeLaTeX 和 Biber，保存时将 PDF 输出到 `build/`。全局 VS Code 设置和 shell 配置保持原样。Git 和 GitHub 可以按需用于版本管理，本地编译无需登录。

## 命令行选项

以下命令在解压目录中运行：

~~~sh
# 只检查环境
/bin/bash scripts/setup.sh --check

# 新建指定位置的工作区
/bin/bash scripts/setup.sh "$HOME/Documents/LaTeX-Report"
~~~

目标目录已存在时，脚本保留现有文件，并在临时副本中验证示例编译。要获得一份新的示例项目，请指定尚不存在的目录。

## 作为 Codex Skill 使用

将完整的 `mac-latex-setup` 文件夹放入 `~/.codex/skills/`。保留 `SKILL.md`、`scripts/` 和 `assets/` 的目录结构，然后在新对话中输入：

> 用 $mac-latex-setup 搭建这台 Mac 的 LaTeX 环境，编译示例，并告诉我如何打开右侧 PDF 预览。

也可以提供自己的模板路径，请 Codex 新建独立报告项目，按模板要求选择编译器并检查输出。

## 示例项目

~~~text
Academic-Workspace/
├── main.tex                 主文件，包含标题、作者和章节入口
├── preamble.tex             导言区，集中管理宏包
├── sections/                数据、方法、结果与讨论
├── figures/                 矢量图及其 LaTeX 源码
├── references.bib           BibLaTeX 文献数据库
├── .vscode/settings.json    保存构建与右侧预览配置
└── build/main.pdf           编译生成的报告
~~~

示例包含中英文、编号公式、三线表、图片、交叉引用和参考文献。脚本会检查 PDF 和 Biber 输出，并检查编译日志中的缺字和未解析引用。

## 常见问题

- **保存后 PDF 仍显示旧内容。** 确认预览的是 `build/main.pdf`，并在 VS Code 的 **输出 → LaTeX Workshop** 查看编译命令。旧项目里的 `% !TeX program` 注释可能使扩展直接调用编译器，把 PDF 写到项目根目录。示例工作区已关闭这类注释对构建配方的覆盖。
- **`tlmgr` 提示本地 TeX Live 比远程仓库旧。** 检查本地发行年份，选择同年份的 TeX Live 历史仓库，或升级整套 TeX Live 后重试。
- **终端编译正常，但 VS Code 找不到编译器。** 将项目文件夹整体打开，确认工作区加载了 `.vscode/settings.json`，其中的 `latexmk` 绝对路径与脚本检测到的 TeX 路径一致。
- **脚本停在权限提示。** 在 Mac 的 Terminal 中运行脚本，并在系统提示时完成授权。设备由组织管理时，系统级软件安装可能需要管理员协助。

## 验证范围

已在预装 MacTeX、VS Code 和 LaTeX Workshop 的 Mac 上验证工作区创建、重复运行、中文和文献编译。全新 Mac 上的 MacTeX 与 VS Code 安装分支尚未端到端实测。

遇到问题时，可在 [Issues](https://github.com/Aquila-CCG/mac-latex-setup/issues) 提供 macOS 版本、`--check` 输出和失败步骤的日志。
