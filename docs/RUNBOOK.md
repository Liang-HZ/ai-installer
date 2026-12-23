# RUNBOOK — ai-installer

## 给 agent 的速览

- 本仓库 (`Liang-HZ/ai-installer`) 是 Claude Code / Codex（**CLI 终端版 + 桌面版 App**）三端一键安装脚本的**唯一真源（source of truth）**。
- 本仓库**不部署到任何服务器或平台**，没有自己的构建/发布 CI。
- 下游消费方是 **`Liang-HZ/ai-cli-installers-page`**（`install.liangai.org` 展示页所在仓库）：它的 CI 会 `checkout` 本仓库，用 `tools/build-site.sh` 里的映射表把脚本拷贝过去、重新计算 SHA256，再注入到页面上供用户 `curl` 下载。
- **改动本仓库任何脚本的文件名或路径之前，必须先去 `ai-cli-installers-page/tools/build-site.sh` 核对映射表**，否则下游 CI 会因为找不到文件而报错。
- 本仓库内 `tools/check-installer-contracts.mjs`、`tools/check-official-sources-live.mjs` 是**本地契约检查脚本**（非 CI，需要手动运行），用来确保 16 个脚本仍然复用官方安装器/官方包源、没有内置占位符密钥等约束没有被破坏。

## 架构一页

本仓库 = 脚本源码仓库，无构建、无部署、无发布产物。它只是被 `ai-cli-installers-page` 仓库的 CI 拉取消费。

脚本清单（与 `ai-cli-installers-page/tools/build-site.sh` 映射表比对结果：**一致**，共 16 个脚本文件：8 个 CLI 终端版 + 8 个桌面版 App）：

| 形态 | 平台 | 脚本文件 | 用途 |
| --- | --- | --- | --- |
| CLI | macOS | `macos/install-claude-code.sh` | 安装 Claude Code CLI + CC Switch（优先 Homebrew，否则直连 macOS 应用），写入认证方式与可选 `ANTHROPIC_BASE_URL` |
| CLI | macOS | `macos/install-codex.sh` | 复用 OpenAI 官方独立安装器 (`https://chatgpt.com/codex/install.sh`) 安装 Codex CLI，写入认证方式与可选 `OPENAI_BASE_URL` |
| CLI | Linux | `linux/install-claude-code.sh` | 安装 Claude Code CLI + CC Switch 官方 Linux Release 资产（deb/rpm/AppImage），写入配置 |
| CLI | Linux | `linux/install-codex.sh` | 复用 OpenAI 官方独立安装器，同 macOS 版本逻辑 |
| CLI | Windows | `windows/install-claude-code.cmd` | CMD 版一键安装入口，复用 Anthropic 官方 CMD 安装器 (`https://claude.ai/install.cmd`)，按需配置 Git for Windows / CC Switch |
| CLI | Windows | `windows/install-claude-code.ps1` | PowerShell 版，复用 Anthropic 官方安装器 (`https://claude.ai/install.ps1`) + CC Switch `Windows-Portable.zip` |
| CLI | Windows | `windows/install-codex.cmd` | CMD 版，调用 OpenAI 官方 PowerShell 安装器 (`https://chatgpt.com/codex/install.ps1`) |
| CLI | Windows | `windows/install-codex.ps1` | PowerShell 版，直接调用 OpenAI 官方安装器 |
| 桌面版 | macOS | `macos/install-codex-app.sh` | 安装新版统一 ChatGPT 桌面版（`ChatGPT.app`，含 `Codex` 工作区；优先 `brew install --cask chatgpt`，否则直连官方 `ChatGPT.dmg`），共享 `~/.codex/` 配置 |
| 桌面版 | macOS | `macos/install-claude-desktop.sh` | 安装 Claude Desktop（`Claude.app`，内置 `Code` 标签页；优先 `brew install --cask claude`，否则通过官方 Cask 元数据直连下载并校验 SHA256）+ CC Switch（含 Claude Desktop 3P 面板） |
| 桌面版 | Linux | `linux/install-codex-app.sh` | 安装 OpenAI Linux 桌面版 Preview（`chatgpt`，覆盖 Ubuntu/Debian `.deb`、Fedora `.rpm`、Arch `install-arch.sh`），写入 `~/.codex/` 配置 |
| 桌面版 | Linux | `linux/install-claude-desktop.sh` | 校验官方 GPG 指纹 `31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE`，配置 Anthropic 签名 APT 源安装 `claude-desktop`（Ubuntu 22.04+ / Debian 12+）+ CC Switch `.deb` |
| 桌面版 | Windows | `windows/install-codex-app.cmd` | CMD 版，优先 `winget install --id 9PLM9XGG6VKS -s msstore`，失败自动回退 OpenAI 官方离线 `ChatGPT-{x64,arm64}.msix`，写入 `.codex` 配置 |
| 桌面版 | Windows | `windows/install-codex-app.ps1` | PowerShell 版 Codex App 桌面安装器（Store + 官方离线 MSIX 双路回退） |
| 桌面版 | Windows | `windows/install-claude-desktop.cmd` | CMD 版，通过 `winget install -e --id Anthropic.Claude` 安装官方桌面版 + Git for Windows（可选）+ CC Switch Portable |
| 桌面版 | Windows | `windows/install-claude-desktop.ps1` | PowerShell 版 Claude Desktop + CC Switch 安装器 |

所有脚本运行时才向用户交互式索取 API key / token，**不含任何硬编码密钥**，也不做任何 API 请求转发。

## 消费契约（原"部署路径"）

`ai-cli-installers-page` 如何消费本仓库：

1. `ai-cli-installers-page` 的 CI（在它自己仓库内）`checkout` 本仓库到构建环境。
2. 运行 `tools/build-site.sh`：脚本里有一份"本仓库路径 → 页面命名"的 16 条映射表（例如 `macos/install-claude-code.sh` → `install-claude-code-macos.sh`、`macos/install-codex-app.sh` → `install-codex-app-macos.sh`），把本仓库脚本原样拷贝到构建产物目录。
3. `tools/inject-hashes.mjs` 对 12 个短链入口脚本（6 个 CLI + 6 个桌面版 `.cmd`/`.sh`）重新计算 SHA256，注入到 `install.liangai.org` 页面 `dist/app.js`（本仓库 README 里的 SHA256 为手工同步展示值，见 `README.md` / `README.en.md`）。
4. 页面上的 `curl` 命令直接从 `install.liangai.org` 拉取这份拷贝（经 Cloudflare Pages `_redirects` 200 重写），SHA256 用于用户自行校验脚本未被篡改。

**改脚本前必须做的核对：**

- **不能随意改名或删除**本仓库现有的 16 个脚本文件路径——下游 `build-site.sh` 的映射表是硬编码路径，路径不存在会导致下游 CI 直接报错"缺少 xxx"。
- 如果确实需要新增脚本、改名或调整目录结构，必须**同时**去 `ai-cli-installers-page` 仓库更新 `tools/build-site.sh`、`tools/inject-hashes.mjs`、`_redirects` 与 `app.js`，两边应同批次推送，避免下游 CI 在窗口期内构建失败。
- 脚本内容（非路径）的修改不需要通知下游做映射表变更，但下游页面上展示的 SHA256（以及本仓库 README 里的 SHA256）在下一次下游构建后会自动变化——记得在本仓库 `README.md` / `README.en.md` 里手工同步新的 SHA256。

## secrets 名称清单

本仓库**没有 `.github/workflows`，无 CI/CD，不涉及任何 secrets**。脚本运行时向用户索取的 API key/token 由用户在自己机器上输入，从不写入本仓库、不上传、不经过任何本仓库控制的服务器。

## 契约校验

脚本改动后按以下步骤校验：

1. **静态语法检查**：对全部 `.sh` 脚本执行 `bash -n macos/*.sh linux/*.sh`，确认无语法错误且均具备可执行权限（`chmod +x`）。
2. **运行本仓库自带的契约检查脚本**：
   - `node tools/check-installer-contracts.mjs` — 检查全部 16 个脚本仍然复用官方安装器/官方分发源、无 `PLACEHOLDER_*`、无退役模型硬编码、`shell_quote`/`validate_base_url`/GPG 指纹校验等安全防护齐全。
   - `node tools/check-official-sources-live.mjs` — 在线访问全部 CLI 安装器、桌面版官方包源与 CC Switch Release API，确认均正常可达。
3. **同步 `ai-cli-installers-page` 与本仓 README SHA256**。
