# AI 安装站 · ai-installer

> Codex 与 Claude Code（**CLI 终端版 & 桌面版 App**）一键安装。新手也能一行命令跑起来。
>
> 🌐 完整教程、形态切换与 FAQ：<https://install.liangai.org>
>
> 🇺🇸 [English](./README.en.md)

支持的工具与形态：

- **OpenAI Codex CLI**（复用官方独立安装器，零 Node.js 依赖）
- **OpenAI Codex App（ChatGPT 桌面版）**（统一桌面应用，含 `Chat / Work / Codex` 工作区，支持离线 MSIX/DMG 与 Linux deb/rpm/Arch，与 CLI 共享 `~/.codex` 配置）
- **Anthropic Claude Code CLI**（复用官方原生安装器 + CC Switch 配置管家，零 Node.js 依赖）
- **Anthropic Claude Code 桌面版（Claude Desktop）**（官方桌面版侧边栏内置 `Code` 可视化工作区，附带 CC Switch 支持桌面版 3P 网关与模型映射）

支持的认证方式（脚本运行时交互选择）：

- 官方账号登录 / 订阅
- 官方 API key（OpenAI / Anthropic）
- 中转站 / 网关 token + 自定义 Base URL（OpenAI-compatible / Claude-compatible）

---

## Windows

### Codex CLI（终端版）

```cmd
curl.exe -fL https://install.liangai.org/codex.cmd -o "%TEMP%\codex.cmd" && "%TEMP%\codex.cmd"
```

SHA256: `aebc8df3576c6a2000fdb1d2a162baa0a50b0cbfecc07e2e26413c60ea6eea4d`

### Claude Code（终端版）

```cmd
curl.exe -fL https://install.liangai.org/claude-code.cmd -o "%TEMP%\claude-code.cmd" && "%TEMP%\claude-code.cmd"
```

SHA256: `aa337e3550d808957fdd1d6d44ea6ecd5fe75d9f891a6219b6fc97b2648f47b6`

### Windows 桌面版 App（在安装站切换到「桌面版 App」一键复制）

| 桌面应用 | 站点脚本短链路径 | SHA256 |
| --- | --- | --- |
| Codex App（ChatGPT 桌面版） | `/codex-app.cmd`（仓库源码 `windows/install-codex-app.cmd`） | `a1b2059bc9cc7280a7e13a1f8c9d4c77570856282cd4cf4c8459f7750fd40123` |
| Claude Code 桌面版（Claude Desktop + CC Switch） | `/claude-desktop.cmd`（仓库源码 `windows/install-claude-desktop.cmd`） | `a6ef0314618243dc5cfb87c5fee4ab910cc28e43b968900478489ad2f756733b` |

[👉 查看 Windows 终端版与桌面版一键命令（install.liangai.org/?os=win）](https://install.liangai.org/?os=win)

---

## macOS

### Codex CLI（终端版）

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-macos.sh)"
```

SHA256: `f353767e2f4f281f58229ebe96eea55f4f066b88587f7302552621efbc5c2f1b`

### Claude Code（终端版）

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-macos.sh)"
```

SHA256: `efd029f86f0abaf996711e37828ffd27ef089d01d838bf870bacf4030692cd29`

### macOS 桌面版 App（在安装站切换到「桌面版 App」一键复制）

| 桌面应用 | 站点脚本短链路径 | SHA256 |
| --- | --- | --- |
| Codex App（`ChatGPT.app`） | `/codex-app-macos.sh`（仓库源码 `macos/install-codex-app.sh`） | `616786ba0028140d64a501128db04bd825d3796534bba75b90b34af923cc13af` |
| Claude Code 桌面版（`Claude.app` + CC Switch） | `/claude-desktop-macos.sh`（仓库源码 `macos/install-claude-desktop.sh`） | `73b7de6128acfe1c196c570c9a9400abac25e410c7ba56d0ccda3f39eedeebbb` |

[👉 查看 macOS 终端版与桌面版一键命令（install.liangai.org/?os=mac）](https://install.liangai.org/?os=mac)

---

## Linux

### Codex CLI（终端版）

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-linux.sh)"
```

SHA256: `0d2a41c136b0733230fc8ce717a97b2d325799eb9cd825397be3cc4e2d01baf3`

### Claude Code（终端版）

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-linux.sh)"
```

SHA256: `a76d8e5e65e33d5fa131a9426046622b86e681a354705c347c19226eff41d064`

### Linux 桌面版 App（在安装站切换到「桌面版 App」一键复制）

| 桌面应用 | 站点脚本短链路径 | SHA256 |
| --- | --- | --- |
| Codex App（Linux Preview · Ubuntu / Debian / Fedora / Arch） | `/codex-app-linux.sh`（仓库源码 `linux/install-codex-app.sh`） | `ce431c56523a55d56534cc7672ffda4c165f34151522f1e75c95bc8189500ffb` |
| Claude Code 桌面版（Linux Beta · Ubuntu 22.04+ / Debian 12+） | `/claude-desktop-linux.sh`（仓库源码 `linux/install-claude-desktop.sh`） | `6992a34dad9a34da820fa0a477c85f7c069f1ff204ede27946f40ca9c2ffa073` |

[👉 查看 Linux 终端版与桌面版一键命令（install.liangai.org/?os=linux）](https://install.liangai.org/?os=linux)

---

## 常见问题

### 装完 `codex` / `claude` 命令找不到？

- **Windows**：关掉当前终端，**新开**一个 CMD 或 PowerShell。脚本写入的 PATH 在新进程才生效。
- **macOS**：关掉当前 Terminal，新开一个；或者运行 `source ~/.zshrc`。
- **Linux**：新开终端，或运行 `source ~/.bashrc` / `source ~/.zshrc`。
- **桌面版**：直接从系统「应用程序 / 开始菜单」打开 `ChatGPT`（切换到 `Codex` 工作区）或 `Claude`（切换到 `Code` 标签页）。

### Claude 桌面版（Claude Desktop）怎么用中转站或自定义 API Key？

Claude 桌面版不会直接读取 `~/.claude/settings.json` 中的 `ANTHROPIC_BASE_URL`，而是使用独立的 3P 配置目录（`Claude-3p/configLibrary/`）：

1. 运行本仓库桌面版脚本后，已在你本机同时装好 **CC Switch** 并把配置写入 `~/.claude/settings.json`。
2. **首次登录前**（切勿先登录免费 `claude.ai` 网页账号），打开 **CC Switch** → 切换到 **「Claude Desktop」** 面板 → 一键从 Claude Code 导入并启用供应商（支持第三方模型映射）；或者在 Claude 登录页菜单 `Help -> Troubleshooting -> Enable Developer Mode` 后进入 `Developer -> Configure Third-Party Inference` 保存并重启。
3. 重启 Claude 桌面版后直接进入 3P 模式，点击左侧 `Code` 标签页即可使用。

### Linux 桌面版支持哪些发行版？

- **Codex App（ChatGPT Linux Preview）**：官方支持 Ubuntu 24.04+ / Debian 13（`.deb`）、Fedora 43+（`.rpm`）与 Arch Linux（官方 `install-arch.sh`）。
- **Claude Desktop Linux Beta**：Anthropic 官方签名 APT 仓库当前仅支持 **Ubuntu 22.04+ 与 Debian 12+**（`amd64` / `arm64`，需以普通桌面用户启动 `claude-desktop`）。其他发行版或无图形界面的服务器请使用 CLI 终端版脚本。

### 还需要先装 Node.js 或 Git 吗？

- **无需 Node.js**：Codex 与 Claude Code 的 CLI 及桌面版均采用官方独立原生安装包。
- **Windows 上的 Git for Windows**：Claude Code 原生 Windows 模式已将 Git for Windows 设为可选（未安装时自动回退原生 PowerShell 工具）。本脚本检测到 `winget` 时仍会自动安装 Git Bash 以支持完整 Bash 工具与 Hooks。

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

**Codex CLI & Codex App**：
- CLI 官方独立安装：
  - macOS / Linux：`rm -f ~/.local/bin/codex ~/.local/bin/codex-code-mode-host && rm -rf ~/.codex/packages/standalone`
  - Windows（PowerShell）：`Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Programs\OpenAI\Codex", "$env:USERPROFILE\.codex\packages\standalone" -ErrorAction SilentlyContinue`
- Codex App 桌面版：
  - macOS：`brew uninstall --cask chatgpt` 或删除 `/Applications/ChatGPT.app`
  - Windows：在「设置 -> 应用 -> 已安装的应用」中卸载 `ChatGPT`（或 PowerShell `Get-AppxPackage *OpenAI.ChatGPT-Desktop* | Remove-AppxPackage`）
  - Linux：`sudo apt remove chatgpt` / `sudo dnf remove chatgpt` / `sudo pacman -R chatgpt`

**Claude Code CLI & Claude Desktop**：
- CLI 官方原生安装：
  - macOS / Linux：`rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude`
  - Windows（PowerShell）：`Remove-Item -Force "$env:USERPROFILE\.local\bin\claude.exe" -ErrorAction SilentlyContinue; Remove-Item -Recurse -Force "$env:USERPROFILE\.local\share\claude" -ErrorAction SilentlyContinue`
- Claude Desktop 桌面版：
  - macOS：`brew uninstall --cask claude` 或删除 `/Applications/Claude.app`
  - Windows：`winget uninstall Anthropic.Claude`（或 `"%LOCALAPPDATA%\AnthropicClaude\Update.exe" --uninstall -s`）
  - Linux：`sudo apt remove claude-desktop && sudo rm -f /etc/apt/sources.list.d/claude-desktop.list`
- CC Switch：macOS 执行 `brew uninstall --cask cc-switch` 或删除 `CC Switch.app`；Windows 删除 `%LOCALAPPDATA%\Programs\CCSwitch`；Linux 卸载 `cc-switch` 包或删除 `~/.local/bin/cc-switch.AppImage`

### 脚本失败了在哪报 bug？

GitHub Issues：<https://github.com/Liang-HZ/ai-installer/issues>

报告时附上：

- 操作系统版本与安装形态（CLI / 桌面版）
- 脚本最后输出的 5–10 行（**不要贴 key/token**）
- 你选的认证方式

[更多问题 → install.liangai.org/#faq](https://install.liangai.org/#faq)

---

## 安全说明

- **不内置任何 key/token**：脚本运行时由你自己输入。
- **不转发任何 API 请求**：本仓库和 install.liangai.org **不**做任何 API 中转，所有请求直接发给你选的 API 服务。
- **SHA256 公开**：全部 12 个一键入口脚本的 hash 在本 README 和 install.liangai.org 同步公布。
- **全部源码在本仓库**：欢迎自查每一行。

---

## 关注作者

- 小红书：`@AI动不动就超限`（[主页](https://xhslink.com/m/AxR4QhwEOBP)）
- 公众号：`AI动不动就超限`

更新和踩坑笔记会在两个平台同步。

## License

[MIT](./LICENSE) © 2026 Liang-HZ
