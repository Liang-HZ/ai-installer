#!/usr/bin/env node
import process from "node:process";

const failures = [];

async function assertRedirectingSource(name, url, expectedFirstLocationPrefixes, expectedFinalPrefixes) {
  const firstPrefixes = Array.isArray(expectedFirstLocationPrefixes)
    ? expectedFirstLocationPrefixes
    : [expectedFirstLocationPrefixes];

  const firstResponse = await fetch(url, { redirect: "manual" });
  const location = firstResponse.headers.get("location") ?? "";
  if (firstResponse.status < 300 || firstResponse.status > 399) {
    failures.push(`${name}: ${url} 第一跳不是重定向，返回 HTTP ${firstResponse.status}`);
    return;
  }
  if (!firstPrefixes.some((prefix) => location.startsWith(prefix))) {
    failures.push(
      `${name}: 第一跳 ${location} 不在预期官方前缀 (${firstPrefixes.join(", ")}) 下`
    );
  }

  const response = await fetch(url, { redirect: "follow" });
  if (!response.ok) {
    failures.push(`${name}: ${url} 返回 HTTP ${response.status}`);
    return;
  }
  await response.arrayBuffer();
  if (!expectedFinalPrefixes.some((prefix) => response.url.startsWith(prefix))) {
    failures.push(`${name}: 最终地址 ${response.url} 不在预期官方下载前缀中`);
  }
}

async function assertReachableHeadOrRange(name, url) {
  let response = await fetch(url, { method: "HEAD", redirect: "follow" });
  if (response.status === 405 || response.status === 403) {
    response = await fetch(url, {
      method: "GET",
      headers: { Range: "bytes=0-63" },
      redirect: "follow",
    });
  }
  if (!response.ok && response.status !== 206) {
    failures.push(`${name}: ${url} 不可达，返回 HTTP ${response.status}`);
  }
  try {
    await response.body?.cancel();
  } catch {}
}

// === 1. CLI 官方安装器 ===
await assertRedirectingSource(
  "Codex CLI macOS/Linux 官方安装器",
  "https://chatgpt.com/codex/install.sh",
  ["https://releases.openai.com/codex/", "https://github.com/openai/codex/releases/"],
  [
    "https://releases.openai.com/codex/",
    "https://github.com/openai/codex/releases/",
    "https://release-assets.githubusercontent.com/",
  ]
);
await assertRedirectingSource(
  "Codex CLI Windows 官方安装器",
  "https://chatgpt.com/codex/install.ps1",
  ["https://releases.openai.com/codex/", "https://github.com/openai/codex/releases/"],
  [
    "https://releases.openai.com/codex/",
    "https://github.com/openai/codex/releases/",
    "https://release-assets.githubusercontent.com/",
  ]
);
await assertRedirectingSource(
  "Claude Code macOS/Linux 官方安装器",
  "https://claude.ai/install.sh",
  "https://downloads.claude.ai/claude-code-releases/",
  ["https://downloads.claude.ai/claude-code-releases/"]
);
await assertRedirectingSource(
  "Claude Code Windows PowerShell 官方安装器",
  "https://claude.ai/install.ps1",
  "https://downloads.claude.ai/claude-code-releases/",
  ["https://downloads.claude.ai/claude-code-releases/"]
);
await assertRedirectingSource(
  "Claude Code Windows CMD 官方安装器",
  "https://claude.ai/install.cmd",
  "https://downloads.claude.ai/claude-code-releases/",
  ["https://downloads.claude.ai/claude-code-releases/"]
);

// === 2. 桌面版（Codex App & Claude Desktop）官方分发源 ===
await assertReachableHeadOrRange(
  "Codex App macOS 官方 DMG",
  "https://persistent.oaistatic.com/codex-app-prod/ChatGPT.dmg"
);
await assertReachableHeadOrRange(
  "Codex App Windows x64 离线 MSIX",
  "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-x64.msix"
);
await assertReachableHeadOrRange(
  "Codex App Windows ARM64 离线 MSIX",
  "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-arm64.msix"
);
await assertReachableHeadOrRange(
  "Codex App Windows MSIX 许可证",
  "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-License.xml"
);
await assertReachableHeadOrRange(
  "Codex App Linux amd64 deb",
  "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb"
);
await assertReachableHeadOrRange(
  "Codex App Linux x86_64 rpm",
  "https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.x86_64.rpm"
);
await assertReachableHeadOrRange(
  "Codex App Linux Arch 官方脚本",
  "https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh"
);
await assertReachableHeadOrRange(
  "Claude Desktop Linux 官方 APT GPG 公钥",
  "https://downloads.claude.ai/claude-desktop/key.asc"
);

const brewClaudeResponse = await fetch("https://formulae.brew.sh/api/cask/claude.json");
if (!brewClaudeResponse.ok) {
  failures.push(`Homebrew Cask claude.json API 返回 HTTP ${brewClaudeResponse.status}`);
} else {
  const cask = await brewClaudeResponse.json();
  const dlUrl = String(cask.url ?? "");
  if (
    !dlUrl.startsWith("https://downloads.claude.ai/") &&
    !dlUrl.startsWith("https://storage.googleapis.com/osprey-downloads-")
  ) {
    failures.push(`Homebrew Cask claude.json 下载地址异常: ${dlUrl}`);
  } else {
    await assertReachableHeadOrRange("Claude Desktop macOS 官方安装包", dlUrl);
  }
}

// === 3. CC Switch Release 资产 ===
const releaseResponse = await fetch("https://api.github.com/repos/farion1231/cc-switch/releases/latest", {
  headers: { "User-Agent": "liangai-installer-contract-check" },
});
if (!releaseResponse.ok) {
  failures.push(`CC Switch latest Release API 返回 HTTP ${releaseResponse.status}`);
} else {
  const release = await releaseResponse.json();
  const names = new Set(release.assets.map((asset) => asset.name));
  const requiredPatterns = [
    /^CC-Switch-v.+-macOS\.zip$/,
    /^CC-Switch-v.+-Windows-Portable\.zip$/,
    /^CC-Switch-v.+-Linux-x86_64\.deb$/,
    /^CC-Switch-v.+-Linux-arm64\.deb$/,
    /^CC-Switch-v.+-Linux-x86_64\.rpm$/,
    /^CC-Switch-v.+-Linux-arm64\.rpm$/,
    /^CC-Switch-v.+-Linux-x86_64\.AppImage$/,
    /^CC-Switch-v.+-Linux-arm64\.AppImage$/,
  ];

  for (const pattern of requiredPatterns) {
    if (![...names].some((name) => pattern.test(name))) {
      failures.push(`CC Switch ${release.tag_name}: 缺少资产 ${pattern}`);
    }
  }
}

if (failures.length) {
  console.error("官方来源 live check 失败：");
  for (const failure of failures) {
    console.error(`- ${failure}`);
  }
  process.exit(1);
}

console.log("官方来源 live check 通过（CLI + 桌面版 + CC Switch 全部在线可达）。");
process.exit(0);
