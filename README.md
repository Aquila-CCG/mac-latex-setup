# Mac LaTeX Setup

在 macOS 上配置 MacTeX、VS Code LaTeX Workshop 和中英文统计学报告示例。

从 Releases 下载 `mac-latex-setup.zip`，解压后双击 `Setup.command`。脚本会安装缺少的 VS Code 和 MacTeX，并复用已有安装。VS Code 安装到 `~/Applications`。安装 MacTeX 时可能需要管理员授权。默认工作区为 `~/Documents/Academic-Workspace`。

如需通过 Codex 使用，将解压后的目录放入 `~/.codex/skills/`，在对话中调用 `$mac-latex-setup`。终端也可直接运行 `/bin/bash scripts/setup.sh`。
