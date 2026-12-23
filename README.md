# AI 安装站 · ai-installer

> Codex 和 Claude Code 一键安装。新手也能 30 秒跑起来。
>
> 🌐 完整教程和 FAQ：<https://install.liangai.org>
>
> 🇺🇸 [English](./README.en.md)

支持的工具：

- **OpenAI Codex CLI**（复用官方独立安装器，零 Node.js 依赖）
- **Anthropic Claude Code**（复用官方原生安装器 + CC Switch 配置管家，零 Node.js 依赖）

支持的认证方式（脚本运行时让你选）：

- 官方账号登录 / 订阅
- 官方 API key（OpenAI / Anthropic）
- 中转站 / 网关 token + 自定义 Base URL（OpenAI-compatible / Claude-compatible）

---

## Windows

### Codex CLI

```cmd
curl.exe -fL https://install.liangai.org/codex.cmd -o "%TEMP%\codex.cmd" && "%TEMP%\codex.cmd"
```

SHA256: `aebc8df3576c6a2000fdb1d2a162baa0a50b0cbfecc07e2e26413c60ea6eea4d`

### Claude Code

```cmd
curl.exe -fL https://install.liangai.org/claude-code.cmd -o "%TEMP%\claude-code.cmd" && "%TEMP%\claude-code.cmd"
```

SHA256: `aa337e3550d808957fdd1d6d44ea6ecd5fe75d9f891a6219b6fc97b2648f47b6`

[👉 查看详情和常见问题（install.liangai.org/?os=win）](https://install.liangai.org/?os=win)

---

## macOS

### Codex CLI

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-macos.sh)"
```

SHA256: `f353767e2f4f281f58229ebe96eea55f4f066b88587f7302552621efbc5c2f1b`

### Claude Code

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-macos.sh)"
```

SHA256: `efd029f86f0abaf996711e37828ffd27ef089d01d838bf870bacf4030692cd29`

[👉 查看详情和常见问题（install.liangai.org/?os=mac）](https://install.liangai.org/?os=mac)

---

## Linux

### Codex CLI

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-linux.sh)"
```

SHA256: `0d2a41c136b0733230fc8ce717a97b2d325799eb9cd825397be3cc4e2d01baf3`

### Claude Code

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-linux.sh)"
```

SHA256: `a76d8e5e65e33d5fa131a9426046622b86e681a354705c347c19226eff41d064`

[👉 查看详情和常见问题（install.liangai.org/?os=linux）](https://install.liangai.org/?os=linux)

---

## 常见问题

### 装完 `codex` / `claude` 命令找不到？

- **Windows**：关掉当前终端，**新开**一个 CMD 或 PowerShell。脚本写入的 PATH 在新进程才生效。
- **macOS**：关掉当前 Terminal，新开一个；或者运行 `source ~/.zshrc`。
- **Linux**：新开终端，或运行 `source ~/.bashrc` / `source ~/.zshrc`。

### 还需要先装 Node.js 或 Git 吗？

- **无需 Node.js**：Codex 与 Claude Code 均已全面采用官方独立原生二进制安装器。
- **Windows 上的 Git for Windows**：Claude Code 原生 Windows 模式现已将 Git for Windows 设为可选（未安装时会自动回退使用原生 PowerShell 工具）。本脚本检测到 `winget` 时仍会自动安装 Git Bash 以获得完整 Bash 工具体验；无 `winget` 时也不会中断安装。

### 怎么填中转站的 Base URL？

脚本运行到「选择 API 服务地址」时选 `2`（自定义 Base URL），按服务商文档填：

- **Codex / OpenAI-compatible**：通常需要 `/v1` 结尾。例：`https://example.com/v1`。
- **Claude Code / Claude-compatible**：通常**不要**自己加 `/v1`。例：`https://example.com`。

### 怎么校验脚本未被篡改？

下载脚本后对比 SHA256：

- **Windows**：`certutil -hashfile codex.cmd SHA256`
- **macOS / Linux**：`shasum -a 256 codex-macos.sh`

输出与本 README 列出的 SHA256 一致即未被篡改。

### 怎么卸载？

**Codex**：
- 官方独立安装（本脚本默认）：
  - macOS / Linux：`rm -f ~/.local/bin/codex ~/.local/bin/codex-code-mode-host && rm -rf ~/.codex/packages/standalone`
  - Windows（PowerShell）：`Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Programs\OpenAI\Codex", "$env:USERPROFILE\.codex\packages\standalone" -ErrorAction SilentlyContinue`
- 若曾通过包管理器安装：`brew uninstall --cask codex` 或 `npm uninstall -g @openai/codex`

**Claude Code**：
- 官方原生安装（本脚本默认）：
  - macOS / Linux：`rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude`
  - Windows（PowerShell）：`Remove-Item -Force "$env:USERPROFILE\.local\bin\claude.exe" -ErrorAction SilentlyContinue; Remove-Item -Recurse -Force "$env:USERPROFILE\.local\share\claude" -ErrorAction SilentlyContinue`
- 若曾通过包管理器安装：`brew uninstall --cask claude-code`、`winget uninstall Anthropic.ClaudeCode` 或 `npm uninstall -g @anthropic-ai/claude-code`
- CC Switch：macOS 执行 `brew uninstall --cask cc-switch` 或将 `CC Switch.app` 拖到废纸篓；Windows 删除 `%LOCALAPPDATA%\Programs\CCSwitch`；Linux 卸载 `cc-switch` 包或删除 `~/.local/bin/cc-switch.AppImage`

### 脚本失败了在哪报 bug？

GitHub Issues：<https://github.com/Liang-HZ/ai-installer/issues>

报告时附上：

- 操作系统版本
- 脚本最后输出的 5–10 行（**不要贴 key/token**）
- 你选的认证方式

[更多问题 → install.liangai.org/#faq](https://install.liangai.org/#faq)

---

## 安全说明

- **不内置任何 key/token**：脚本运行时由你自己输入。
- **不转发任何 API 请求**：本仓库和 install.liangai.org **不**做任何 API 中转，所有请求直接发给你选的 API 服务。
- **SHA256 公开**：所有 hash 在本 README 和 install.liangai.org 同步公布。
- **全部源码在本仓库**：欢迎自查每一行。

---

## 关注作者

- 小红书：`@AI动不动就超限`（[主页](https://xhslink.com/m/AxR4QhwEOBP)）
- 公众号：`AI动不动就超限`

更新和踩坑笔记会在两个平台同步。

## License

[MIT](./LICENSE) © 2026 Liang-HZ
