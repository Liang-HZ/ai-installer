#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import process from "node:process";

const root = path.resolve(import.meta.dirname, "..");

const read = (relativePath) =>
  fs.readFileSync(path.join(root, relativePath), "utf8");

const scripts = {
  codexMac: read("macos/install-codex.sh"),
  codexLinux: read("linux/install-codex.sh"),
  codexCmd: read("windows/install-codex.cmd"),
  codexPs1: read("windows/install-codex.ps1"),
  claudeMac: read("macos/install-claude-code.sh"),
  claudeLinux: read("linux/install-claude-code.sh"),
  claudeCmd: read("windows/install-claude-code.cmd"),
  claudePs1: read("windows/install-claude-code.ps1"),
  codexAppMac: read("macos/install-codex-app.sh"),
  codexAppLinux: read("linux/install-codex-app.sh"),
  codexAppCmd: read("windows/install-codex-app.cmd"),
  codexAppPs1: read("windows/install-codex-app.ps1"),
  claudeDesktopMac: read("macos/install-claude-desktop.sh"),
  claudeDesktopLinux: read("linux/install-claude-desktop.sh"),
  claudeDesktopCmd: read("windows/install-claude-desktop.cmd"),
  claudeDesktopPs1: read("windows/install-claude-desktop.ps1"),
};

const failures = [];

function assertContains(name, source, needle, reason) {
  if (!source.includes(needle)) {
    failures.push(`${name}: 缺少 ${needle}；${reason}`);
  }
}

function assertNotContains(name, source, needle, reason) {
  if (source.includes(needle)) {
    failures.push(`${name}: 不应出现 ${needle}；${reason}`);
  }
}

function assertMatches(name, source, pattern, reason) {
  if (!pattern.test(source)) {
    failures.push(`${name}: 未匹配 ${pattern}；${reason}`);
  }
}

const all = Object.values(scripts).join("\n");

// === 1. CLI 脚本契约 ===
assertContains(
  "macos/install-codex.sh",
  scripts.codexMac,
  "https://chatgpt.com/codex/install.sh",
  "Codex macOS 必须复用 OpenAI 官方安装器"
);
assertContains(
  "linux/install-codex.sh",
  scripts.codexLinux,
  "https://chatgpt.com/codex/install.sh",
  "Codex Linux 必须复用 OpenAI 官方安装器"
);
assertContains(
  "windows/install-codex.cmd",
  scripts.codexCmd,
  "https://chatgpt.com/codex/install.ps1",
  "Codex Windows CMD 必须调用 OpenAI 官方 PowerShell 安装器"
);
assertContains(
  "windows/install-codex.ps1",
  scripts.codexPs1,
  "https://chatgpt.com/codex/install.ps1",
  "Codex Windows PowerShell 必须调用 OpenAI 官方安装器"
);

assertContains(
  "windows/install-codex.cmd",
  scripts.codexCmd,
  "Programs\\OpenAI\\Codex\\bin",
  "Codex Windows CMD 必须把官方独立安装目录 %LOCALAPPDATA%\\Programs\\OpenAI\\Codex\\bin 加入当前进程 PATH"
);
assertContains(
  "windows/install-codex.ps1",
  scripts.codexPs1,
  "Programs\\OpenAI\\Codex\\bin",
  "Codex Windows PowerShell 必须把官方独立安装目录 $env:LOCALAPPDATA\\Programs\\OpenAI\\Codex\\bin 加入当前进程 PATH"
);
assertContains(
  "windows/install-codex.cmd",
  scripts.codexCmd,
  "[windows]",
  "Codex Windows CMD 配置应包含 [windows] sandbox 回退配置，与 PowerShell 版一致"
);

assertContains(
  "macos/install-claude-code.sh",
  scripts.claudeMac,
  "https://claude.ai/install.sh",
  "Claude Code macOS 必须复用 Anthropic 官方安装器"
);
assertContains(
  "linux/install-claude-code.sh",
  scripts.claudeLinux,
  "https://claude.ai/install.sh",
  "Claude Code Linux 必须复用 Anthropic 官方安装器"
);
assertContains(
  "windows/install-claude-code.cmd",
  scripts.claudeCmd,
  "https://claude.ai/install.cmd",
  "Claude Code Windows CMD 必须复用 Anthropic 官方 CMD 安装器"
);
assertContains(
  "windows/install-claude-code.ps1",
  scripts.claudePs1,
  "https://claude.ai/install.ps1",
  "Claude Code Windows PowerShell 必须复用 Anthropic 官方安装器"
);
assertNotContains(
  "windows/install-claude-code.cmd",
  scripts.claudeCmd,
  "Anthropic.ClaudeCode",
  "Windows Claude CLI 不再把 winget 包当主安装来源"
);
assertNotContains(
  "windows/install-claude-code.ps1",
  scripts.claudePs1,
  "Anthropic.ClaudeCode",
  "Windows Claude CLI 不再把 winget 包当主安装来源"
);

// === 2. 桌面版（Codex App & Claude Desktop）契约 ===
assertContains(
  "macos/install-codex-app.sh",
  scripts.codexAppMac,
  "brew install --cask chatgpt",
  "Codex App macOS 必须支持新版统一 ChatGPT 桌面版 cask（非已弃用的 codex-app）"
);
assertContains(
  "macos/install-codex-app.sh",
  scripts.codexAppMac,
  "https://persistent.oaistatic.com/codex-app-prod/ChatGPT.dmg",
  "Codex App macOS 无 Homebrew 时必须回退 OpenAI 官方 ChatGPT.dmg"
);
assertContains(
  "linux/install-codex-app.sh",
  scripts.codexAppLinux,
  "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb",
  "Codex App Linux 必须支持 OpenAI 官方 Debian/Ubuntu deb 源"
);
assertContains(
  "linux/install-codex-app.sh",
  scripts.codexAppLinux,
  "https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.x86_64.rpm",
  "Codex App Linux 必须支持 OpenAI 官方 Fedora rpm 源"
);
assertContains(
  "linux/install-codex-app.sh",
  scripts.codexAppLinux,
  "https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh",
  "Codex App Linux 必须支持 OpenAI 官方 Arch 安装脚本"
);
for (const [name, source] of [
  ["windows/install-codex-app.cmd", scripts.codexAppCmd],
  ["windows/install-codex-app.ps1", scripts.codexAppPs1],
]) {
  assertContains(name, source, "9PLM9XGG6VKS", "Codex App Windows 必须使用含 Codex 的新版 Store ID（非旧版 9NT1R1C2HH7J）");
  assertNotContains(name, source, "9NT1R1C2HH7J", "不得使用不含 Codex 工作区的旧版 ChatGPT Classic Store ID");
  assertContains(
    name,
    source,
    "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-x64.msix",
    "Codex App Windows 必须包含 OpenAI 官方离线 MSIX 回退源"
  );
}

assertContains(
  "macos/install-claude-desktop.sh",
  scripts.claudeDesktopMac,
  "brew install --cask claude",
  "Claude Desktop macOS 必须支持官方 Homebrew cask claude"
);
assertContains(
  "macos/install-claude-desktop.sh",
  scripts.claudeDesktopMac,
  "https://formulae.brew.sh/api/cask/claude.json",
  "Claude Desktop macOS 无 Homebrew 时必须通过官方 Cask 元数据获取并校验安装包"
);
assertContains(
  "linux/install-claude-desktop.sh",
  scripts.claudeDesktopLinux,
  "https://downloads.claude.ai/claude-desktop/key.asc",
  "Claude Desktop Linux 必须使用 Anthropic 官方 APT 签名公钥"
);
assertContains(
  "linux/install-claude-desktop.sh",
  scripts.claudeDesktopLinux,
  "31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE",
  "Claude Desktop Linux 必须校验 Anthropic 官方 GPG 指纹"
);
assertContains(
  "linux/install-claude-desktop.sh",
  scripts.claudeDesktopLinux,
  "https://downloads.claude.ai/claude-desktop/apt/stable",
  "Claude Desktop Linux 必须配置 Anthropic 官方签名 APT 仓库"
);
for (const [name, source] of [
  ["windows/install-claude-desktop.cmd", scripts.claudeDesktopCmd],
  ["windows/install-claude-desktop.ps1", scripts.claudeDesktopPs1],
]) {
  assertContains(
    name,
    source,
    "Anthropic.Claude",
    "Claude Desktop Windows 必须使用官方 Anthropic.Claude winget 包"
  );
  assertContains(
    name,
    source,
    "Windows-Portable.zip",
    "Claude Desktop Windows 必须安装 CC Switch Portable 版以支持 3P Desktop 切换"
  );
}

// === 3. CC Switch 与通用安全/兼容约束 ===
assertContains(
  "macos/install-claude-code.sh",
  scripts.claudeMac,
  "brew install --cask cc-switch",
  "CC Switch macOS Homebrew 路线必须使用官方 README 推荐 cask"
);
assertContains(
  "macos/install-claude-desktop.sh",
  scripts.claudeDesktopMac,
  "brew install --cask cc-switch",
  "Claude Desktop macOS 必须同步安装 CC Switch"
);
assertContains(
  "windows/install-claude-code.ps1",
  scripts.claudePs1,
  "Windows-Portable.zip",
  "CC Switch Windows 无管理员安装路线必须使用官方 Release 资产"
);
assertMatches(
  "linux/install-claude-code.sh",
  scripts.claudeLinux,
  /Linux-(x86_64|arm64)\.(deb|rpm|AppImage)/,
  "Linux Claude 管家必须覆盖 CC Switch 官方 Linux Release 资产"
);
assertContains(
  "linux/install-claude-code.sh",
  scripts.claudeLinux,
  "https://api.github.com/repos/farion1231/cc-switch/releases/latest",
  "CC Switch Linux 必须从官方 GitHub Release 读取资产"
);

for (const [name, source] of [
  ["macos/install-codex.sh", scripts.codexMac],
  ["linux/install-codex.sh", scripts.codexLinux],
  ["windows/install-codex.cmd", scripts.codexCmd],
  ["windows/install-codex.ps1", scripts.codexPs1],
  ["macos/install-codex-app.sh", scripts.codexAppMac],
  ["linux/install-codex-app.sh", scripts.codexAppLinux],
  ["windows/install-codex-app.cmd", scripts.codexAppCmd],
  ["windows/install-codex-app.ps1", scripts.codexAppPs1],
]) {
  assertNotContains(name, source, "@openai/codex@latest", "不能把 npm 作为一键安装主路径");
  assertNotContains(name, source, "unknown-linux-gnu", "官方 Linux standalone 资产是 musl，不是 gnu");
  assertNotContains(
    name,
    source,
    "gpt-5.5",
    "gpt-5.5 已在 Codex ChatGPT 登录侧退役，默认不应硬编码过时模型"
  );
  assertContains(name, source, "OPENAI_BASE_URL", "Codex API key 模式必须继续写入 Base URL");
}

for (const [name, source] of [
  ["macos/install-codex.sh", scripts.codexMac],
  ["linux/install-codex.sh", scripts.codexLinux],
  ["macos/install-codex-app.sh", scripts.codexAppMac],
  ["linux/install-codex-app.sh", scripts.codexAppLinux],
]) {
  assertContains(name, source, "validate_base_url", "安全检查不能回退");
  assertContains(name, source, "shell_quote", "shell 写入必须单引号保护");
}

for (const [name, source] of [
  ["macos/install-claude-code.sh", scripts.claudeMac],
  ["linux/install-claude-code.sh", scripts.claudeLinux],
  ["macos/install-claude-desktop.sh", scripts.claudeDesktopMac],
  ["linux/install-claude-desktop.sh", scripts.claudeDesktopLinux],
]) {
  assertContains(name, source, "validate_base_url", "Claude shell 脚本必须校验 Base URL");
}

if (/PLACEHOLDER_(OPENAI|CLAUDE|BASE_URL)/.test(all)) {
  failures.push("脚本仍包含 PLACEHOLDER_* 默认值；远程一键安装不应要求页面替换占位符");
}

if (failures.length) {
  console.error("安装管家契约检查失败：");
  for (const failure of failures) {
    console.error(`- ${failure}`);
  }
  process.exit(1);
}

console.log("安装管家契约检查通过（共 16 个脚本：8 CLI + 8 桌面版）。");
