#!/usr/bin/env bash
set -euo pipefail

LANGUAGE="${CLAUDE_INSTALLER_LANGUAGE:-zh}"
AUTH_MODE="${CLAUDE_INSTALLER_AUTH_MODE:-prompt}"
API_KEY="${CLAUDE_INSTALLER_API_KEY:-}"
BASE_URL_MODE="${CLAUDE_INSTALLER_BASE_URL_MODE:-prompt}"
BASE_URL="${CLAUDE_INSTALLER_BASE_URL:-}"
HOMEBREW_CASK_API="https://formulae.brew.sh/api/cask/claude.json"
STATUS_FILE="$(mktemp "${TMPDIR:-/tmp}/liangai-claude-desktop-progress.html.XXXXXX")"

t() {
  local key="$1"
  case "${LANGUAGE}:${key}" in
    zh:title) echo "macOS 版 Claude Code 桌面版（Claude Desktop）+ CC Switch 一键安装配置" ;;
    zh:intro) echo "Anthropic 已将 Claude Code 桌面可视化工作区（Code 标签页）内置于 Claude.app。此脚本会安装 Claude Desktop（优先 Homebrew，无 Homebrew 时通过官方 Cask 元数据直连下载并校验）、安装 CC Switch（含 Claude Desktop 3P 切换面板），并写入本机配置。" ;;
    zh:auth_title) echo "请选择 Claude Code 桌面版的认证方式：" ;;
    zh:auth_official) echo "1. 官方登录/订阅：不写 API key，安装后打开 Claude.app 登录并切换到左侧 Code 标签页。适合 Pro/Max/Team/Enterprise。" ;;
    zh:auth_api) echo "2. Anthropic 官方 API Key：写入 ~/.claude/settings.json，配合 CC Switch 的 Claude Desktop 面板（或应用内 Developer -> Configure Third-Party Inference）启用 3P 模式。" ;;
    zh:auth_token) echo "3. 中转站/网关 Token/API key：写入 ~/.claude/settings.json，配合 CC Switch 的 Claude Desktop 面板一键导入与模型映射启用。" ;;
    zh:auth_prompt) echo "请输入 1、2 或 3，直接回车默认选择 1" ;;
    zh:api_prompt) echo "请粘贴 Anthropic 官方 API key" ;;
    zh:token_prompt) echo "请粘贴中转站/网关提供的 token 或 API key（将作为 Bearer Token 使用）" ;;
    zh:key_required) echo "选择 API key/token 认证时，API key/token 不能为空。只填写 Base URL 无法完成认证。" ;;
    zh:base_title) echo "请选择 API 服务地址：" ;;
    zh:base_official) echo "1. 官方默认地址：不写 ANTHROPIC_BASE_URL，使用 Anthropic 官方默认服务。" ;;
    zh:base_custom) echo "2. 自定义 Anthropic/Claude-compatible Base URL：适合中转站、反代或国内模型服务。请按服务商文档填写，不要盲目拼 /v1。" ;;
    zh:base_prompt) echo "请输入 1 或 2，直接回车默认选择 1" ;;
    zh:base_custom_prompt) echo "请输入自定义 Base URL（例如服务商给你的 Claude/Anthropic 地址）" ;;
    zh:base_invalid_scheme) echo "Base URL 必须以 https:// 开头。请复制服务商提供的 HTTPS 地址。" ;;
    zh:base_invalid_chars) echo "Base URL 含有空白、换行或 shell 特殊字符。为保护你的终端，脚本已停止；请只粘贴纯 HTTPS 地址。" ;;
    zh:claude_desktop) echo "安装 Claude Desktop（Claude.app，内置 Code 桌面工作区）" ;;
    zh:claude_brew) echo "检测到 Homebrew，使用 brew install --cask claude 安装官方桌面版。" ;;
    zh:claude_direct) echo "未检测到 Homebrew（或 Cask 安装受限），改为获取官方 Claude.app 安装包直连下载。" ;;
    zh:claude_url_invalid) echo "未能解析到受信任的 Anthropic 官方桌面安装包下载地址，请访问 https://claude.com/download 手动下载。" ;;
    zh:claude_sha_mismatch) echo "安装包 SHA256 校验未通过，为保护系统安全已中止安装。" ;;
    zh:claude_app_missing) echo "安装包内未找到 Claude.app。" ;;
    zh:ccswitch) echo "安装 CC Switch（含 Claude Desktop 3P 切换面板）" ;;
    zh:ccswitch_brew) echo "检测到 Homebrew，使用 brew install --cask cc-switch。" ;;
    zh:ccswitch_direct) echo "未检测到 Homebrew，改为直接下载 farion1231/cc-switch macOS Release。" ;;
    zh:download) echo "正在下载: $2" ;;
    zh:ccswitch_asset_missing) echo "没有在最新 GitHub Release 中找到 macOS zip。" ;;
    zh:ccswitch_app_missing) echo "下载包里没有找到 CC Switch.app。" ;;
    zh:json) echo "写入 ~/.claude.json 和 ~/.claude/settings.json" ;;
    zh:backup) echo "已有配置已备份: $2" ;;
    zh:done_official) echo "安装完成。已为你尝试启动 Claude.app，登录账号后点击左侧边栏的 Code 标签页即可开始使用。" ;;
    zh:done_key) echo "安装配置完成！提示：Claude 桌面版使用独立 3P 配置目录（~/Library/Application Support/Claude-3p/configLibrary/）。首次使用自定义 Key/中转站前，请先打开 CC Switch -> 切换到「Claude Desktop」面板 -> 一键从 Claude Code 导入并启用供应商（或在 Claude 菜单栏 Help -> Troubleshooting -> Enable Developer Mode 后进入 Developer -> Configure Third-Party Inference），重启 Claude.app 后直接进入 3P 模式打开 Code 标签页（切勿先登录免费网页账号）。" ;;
    zh:verify_fail) echo "未找到已安装的 Claude.app，请检查磁盘空间或访问 https://claude.com/download 重试。" ;;
    en:title) echo "Claude Code Desktop (Claude.app) + CC Switch one-click setup for macOS" ;;
    en:intro) echo "Anthropic includes the visual Claude Code workspace (Code tab) inside Claude.app. This script installs Claude Desktop (via Homebrew or direct verified download), installs CC Switch (with Claude Desktop 3P switcher), and writes local config." ;;
    en:auth_title) echo "Choose Claude Code Desktop authentication:" ;;
    en:auth_official) echo "1. Official login/subscription: no API key is written. Open Claude.app, sign in, and click the Code tab." ;;
    en:auth_api) echo "2. Official Anthropic API key: writes ~/.claude/settings.json for one-click import into CC Switch's Claude Desktop 3P panel (or in-app Developer -> Configure Third-Party Inference)." ;;
    en:auth_token) echo "3. Relay/gateway token/API key: writes ~/.claude/settings.json for one-click import & model mapping in CC Switch's Claude Desktop panel." ;;
    en:auth_prompt) echo "Enter 1, 2, or 3. Press Enter for 1" ;;
    en:api_prompt) echo "Paste the official Anthropic API key" ;;
    en:token_prompt) echo "Paste the relay/gateway token or API key. It will be used as a Bearer Token" ;;
    en:key_required) echo "API key/token is required for API key/token authentication. Base URL alone cannot authenticate requests." ;;
    en:base_title) echo "Choose the API base URL:" ;;
    en:base_official) echo "1. Official default: do not write ANTHROPIC_BASE_URL." ;;
    en:base_custom) echo "2. Custom Anthropic/Claude-compatible Base URL for relays, reverse proxies, or regional providers. Do not blindly append /v1." ;;
    en:base_prompt) echo "Enter 1 or 2. Press Enter for 1" ;;
    en:base_custom_prompt) echo "Enter the custom Base URL from your Claude/Anthropic-compatible provider" ;;
    en:base_invalid_scheme) echo "Base URL must start with https://. Paste the HTTPS URL from your provider." ;;
    en:base_invalid_chars) echo "Base URL contains whitespace, newlines, or shell metacharacters. To protect your terminal, setup stopped. Paste only the plain HTTPS URL." ;;
    en:claude_desktop) echo "Installing Claude Desktop (Claude.app with built-in Code workspace)" ;;
    en:claude_brew) echo "Homebrew detected; installing via brew install --cask claude." ;;
    en:claude_direct) echo "Homebrew unavailable; downloading the official Claude.app archive directly." ;;
    en:claude_url_invalid) echo "Could not resolve a trusted official Anthropic desktop download URL. Please download manually from https://claude.com/download." ;;
    en:claude_sha_mismatch) echo "Installer SHA256 verification failed; setup aborted." ;;
    en:claude_app_missing) echo "Claude.app was not found inside the downloaded archive." ;;
    en:ccswitch) echo "Installing CC Switch (includes Claude Desktop 3P switcher)" ;;
    en:ccswitch_brew) echo "Homebrew detected; using brew install --cask cc-switch." ;;
    en:ccswitch_direct) echo "Homebrew not found; downloading the farion1231/cc-switch macOS Release directly." ;;
    en:download) echo "Downloading: $2" ;;
    en:ccswitch_asset_missing) echo "Could not find a macOS zip in the latest GitHub Release." ;;
    en:ccswitch_app_missing) echo "CC Switch.app was not found in the downloaded archive." ;;
    en:json) echo "Writing ~/.claude.json and ~/.claude/settings.json" ;;
    en:backup) echo "Existing config backed up: $2" ;;
    en:done_official) echo "Setup complete. Launching Claude.app — sign in and click the Code tab in the sidebar." ;;
    en:done_key) echo "Setup complete! Note: Claude Desktop uses ~/Library/Application Support/Claude-3p/configLibrary/. Before signing in, open CC Switch -> Claude Desktop panel -> import & enable your provider (or use Help -> Troubleshooting -> Enable Developer Mode -> Developer -> Configure Third-Party Inference), then relaunch Claude.app into 3P mode and open the Code tab (do NOT sign into a free claude.ai account first)." ;;
    en:verify_fail) echo "Claude.app was not found after installation. Check disk space or download from https://claude.com/download." ;;
    *) echo "$key" ;;
  esac
}

step() { printf '\n==> %s\n' "$1"; }
ok() { printf 'OK  %s\n' "$1"; }
warn() { printf 'WARN %s\n' "$1"; }

validate_base_url() {
  local value="$1"
  [[ "$value" == https://* ]] || fail "$(t base_invalid_scheme)"
  case "$value" in
    *[$' \t\r\n'\'\"\`\$\\\;\&\|\<\>\(\)\{\}]*)
      fail "$(t base_invalid_chars)"
      ;;
  esac
}

status_page() {
  local title="$1"
  local detail="$2"
  cat > "$STATUS_FILE" <<EOF
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta http-equiv="refresh" content="2">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Claude Desktop 安装进度</title>
  <style>
    body{margin:0;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI","Microsoft YaHei",sans-serif;background:#f6f7f9;color:#1e252e}
    .box{max-width:760px;margin:56px auto;padding:28px;background:#fff;border:1px solid #d9e0e8;border-radius:8px}
    .eyebrow{color:#147d64;font-weight:700;font-size:13px}h1{margin:10px 0 16px;font-size:32px}.detail{line-height:1.7;color:#596575}
    .bar{height:10px;background:#e8eef4;border-radius:99px;overflow:hidden;margin-top:24px}.bar span{display:block;width:68%;height:100%;background:#147d64}
    .hint{margin-top:20px;font-size:13px;color:#596575}code{background:#eef2f6;padding:2px 5px;border-radius:4px}
  </style>
</head>
<body><main class="box"><div class="eyebrow">Claude Desktop macOS Installer</div><h1>${title}</h1><p class="detail">${detail}</p><div class="bar"><span></span></div><p class="hint">此页面会自动刷新。安装完成后将自动安装 <code>Claude.app</code>（内置 <code>Code</code> 桌面工作区）与 <code>CC Switch</code>。</p></main></body>
</html>
EOF
}

open_status_page() {
  status_page "等待用户选择" "请选择官方登录、Anthropic API key 或中转站 Bearer Token。"
  open "$STATUS_FILE" >/dev/null 2>&1 || true
}

fail() {
  status_page "安装失败" "$1"
  echo "$1" >&2
  exit 1
}

ensure_macos() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    fail "This installer is for macOS only."
  fi
}

load_brew_path() {
  [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
  [[ -x /usr/local/bin/brew ]] && eval "$(/usr/local/bin/brew shellenv)"
}

has_homebrew() {
  load_brew_path
  command -v brew >/dev/null 2>&1
}

find_installed_claude_app() {
  if [[ -d "/Applications/Claude.app" ]]; then
    echo "/Applications/Claude.app"
  elif [[ -d "${HOME}/Applications/Claude.app" ]]; then
    echo "${HOME}/Applications/Claude.app"
  else
    echo ""
  fi
}

resolve_auth_mode() {
  case "$AUTH_MODE" in
    official) echo "official"; return ;;
    api-key) echo "api-key"; return ;;
    auth-token) echo "auth-token"; return ;;
  esac

  printf '\n%s\n' "$(t auth_title)"
  echo "$(t auth_official)"
  echo "$(t auth_api)"
  echo "$(t auth_token)"
  read -r -p "$(t auth_prompt): " choice
  case "${choice:-1}" in
    1) echo "official" ;;
    2) echo "api-key" ;;
    3) echo "auth-token" ;;
    *) echo "Invalid choice." >&2; exit 1 ;;
  esac
}

read_secret() {
  local auth="$1"
  [[ -n "$API_KEY" ]] && { echo "$API_KEY"; return; }
  if [[ "$auth" == "auth-token" ]]; then
    read -r -s -p "$(t token_prompt): " value
  else
    read -r -s -p "$(t api_prompt): " value
  fi
  printf '\n'
  [[ -n "$value" ]] || { echo "$(t key_required)" >&2; exit 1; }
  echo "$value"
}

resolve_base_url() {
  local auth="$1"
  if [[ "$auth" == "official" ]]; then
    echo ""
    return
  fi
  [[ -n "$BASE_URL" ]] && { validate_base_url "$BASE_URL"; echo "$BASE_URL"; return; }
  case "$BASE_URL_MODE" in
    official) echo ""; return ;;
    custom)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || { echo "Base URL is required." >&2; exit 1; }
      validate_base_url "$value"
      echo "$value"
      return
      ;;
  esac

  printf '\n%s\n' "$(t base_title)"
  echo "$(t base_official)"
  echo "$(t base_custom)"
  read -r -p "$(t base_prompt): " choice
  case "${choice:-1}" in
    1) echo "" ;;
    2)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || { echo "Base URL is required." >&2; exit 1; }
      validate_base_url "$value"
      echo "$value"
      ;;
    *) echo "Invalid choice." >&2; exit 1 ;;
  esac
}

install_claude_direct() {
  command -v curl >/dev/null 2>&1 || fail "未找到 curl。macOS 正常应内置 curl；请先修复系统命令行工具后重试。"
  local meta parsed dl_url expected_sha tmp archive mnt extract app_src dest_dir actual_sha
  meta="$(curl -fsSL "$HOMEBREW_CASK_API")"
  parsed="$(ruby -rjson -e '
    data = JSON.parse(STDIN.read)
    url = data["url"].to_s
    sha = data["sha256"].to_s
    puts url
    puts sha
  ' <<< "$meta")"
  dl_url="$(printf '%s\n' "$parsed" | sed -n '1p')"
  expected_sha="$(printf '%s\n' "$parsed" | sed -n '2p')"

  case "$dl_url" in
    https://downloads.claude.ai/*|https://storage.googleapis.com/osprey-downloads-*|https://*.claude.ai/*)
      ;;
    *)
      fail "$(t claude_url_invalid)"
      ;;
  esac

  tmp="$(mktemp -d)"
  mnt="${tmp}/mnt"
  extract="${tmp}/extract"
  mkdir -p "$mnt" "$extract"
  trap 'hdiutil detach -quiet "'"$mnt"'" >/dev/null 2>&1 || true; rm -rf "'"$tmp"'"' RETURN

  if [[ "$dl_url" == *.dmg* ]]; then
    archive="${tmp}/Claude.dmg"
  else
    archive="${tmp}/Claude.zip"
  fi

  step "$(t download "$dl_url")"
  status_page "下载 Claude Desktop" "正在从 Anthropic 官方分发源下载 Claude.app 安装包。"
  curl -fL "$dl_url" -o "$archive"

  if [[ -n "$expected_sha" && "$expected_sha" != "no_check" ]]; then
    actual_sha="$(shasum -a 256 "$archive" | awk '{print $1}')"
    if [[ "$actual_sha" != "$expected_sha" ]]; then
      fail "$(t claude_sha_mismatch)"
    fi
  fi

  if [[ "$archive" == *.dmg ]]; then
    hdiutil attach -nobrowse -quiet -mountpoint "$mnt" "$archive"
    app_src="$(find "$mnt" -maxdepth 2 -type d -name 'Claude.app' -print -quit)"
  else
    /usr/bin/unzip -q "$archive" -d "$extract"
    app_src="$(find "$extract" -maxdepth 3 -type d -name 'Claude.app' -print -quit)"
  fi

  [[ -n "$app_src" ]] || fail "$(t claude_app_missing)"

  if [[ -w "/Applications" ]]; then
    dest_dir="/Applications"
  else
    dest_dir="${HOME}/Applications"
    mkdir -p "$dest_dir"
  fi

  rm -rf "${dest_dir}/Claude.app"
  cp -R "$app_src" "${dest_dir}/"
  xattr -dr com.apple.quarantine "${dest_dir}/Claude.app" >/dev/null 2>&1 || true
  ok "${dest_dir}/Claude.app"
}

install_claude_desktop() {
  step "$(t claude_desktop)"
  status_page "安装 Claude Desktop" "正在检查或安装 Claude.app（内置 Claude Code 桌面工作区）。"
  local existing
  existing="$(find_installed_claude_app)"
  if [[ -n "$existing" ]]; then
    ok "$existing"
    return
  fi

  if has_homebrew; then
    ok "$(t claude_brew)"
    if brew install --cask claude; then
      existing="$(find_installed_claude_app)"
      [[ -n "$existing" ]] && { ok "$existing"; return; }
    fi
  fi

  warn "$(t claude_direct)"
  install_claude_direct
}

install_ccswitch() {
  step "$(t ccswitch)"
  status_page "安装 CC Switch" "正在检查或安装 CC Switch（含 Claude Desktop 3P 切换面板）。"
  if has_homebrew; then
    ok "$(t ccswitch_brew)"
    if brew list --cask cc-switch >/dev/null 2>&1; then
      brew upgrade --cask cc-switch
    else
      brew install --cask cc-switch
    fi
    return
  fi

  warn "$(t ccswitch_direct)"
  command -v curl >/dev/null 2>&1 || fail "未找到 curl。macOS 正常应内置 curl；请先修复系统命令行工具后重试。"
  [[ -x /usr/bin/unzip ]] || fail "未找到 /usr/bin/unzip，无法解压 CC Switch 官方 zip。"
  local api asset_url tmp extract app_path dest_dir
  api="$(curl -fsSL https://api.github.com/repos/farion1231/cc-switch/releases/latest)"
  asset_url="$(printf '%s' "$api" | grep -Eo 'https://[^"]+CC-Switch-[^"]+-macOS\.zip' | head -n 1 || true)"
  if [[ -z "$asset_url" ]]; then
    fail "$(t ccswitch_asset_missing)"
  fi

  tmp="$(mktemp -d)"
  extract="${tmp}/extract"
  mkdir -p "$extract"
  step "$(t download "$asset_url")"
  curl -fL "$asset_url" -o "${tmp}/cc-switch-macos.zip"
  /usr/bin/unzip -q "${tmp}/cc-switch-macos.zip" -d "$extract"
  app_path="$(find "$extract" -type d -name 'CC Switch.app' -print -quit)"
  if [[ -z "$app_path" ]]; then
    fail "$(t ccswitch_app_missing)"
  fi

  dest_dir="${HOME}/Applications"
  mkdir -p "$dest_dir"
  rm -rf "${dest_dir}/CC Switch.app"
  cp -R "$app_path" "$dest_dir/"
  ok "${dest_dir}/CC Switch.app"
}

backup_file() {
  local path="$1"
  if [[ -f "$path" ]]; then
    local backup="${path}.bak-$(date +%Y%m%d-%H%M%S)"
    cp "$path" "$backup"
    ok "$(t backup "$backup")"
  fi
}

write_json_config() {
  local auth="$1"
  local secret="${2:-}"
  local base_url="${3:-}"
  step "$(t json)"
  status_page "写入配置" "正在写入 ~/.claude.json 和 ~/.claude/settings.json。"
  mkdir -p "${HOME}/.claude"
  touch "${HOME}/.claude.json"
  [[ -s "${HOME}/.claude.json" ]] || printf '{}\n' > "${HOME}/.claude.json"
  touch "${HOME}/.claude/settings.json"
  [[ -s "${HOME}/.claude/settings.json" ]] || printf '{}\n' > "${HOME}/.claude/settings.json"
  backup_file "${HOME}/.claude.json"
  backup_file "${HOME}/.claude/settings.json"

  ruby -rjson -e '
    claude_json, settings_json, auth, secret, base_url = ARGV
    def read_json(path)
      JSON.parse(File.read(path))
    rescue
      {}
    end
    cj = read_json(claude_json)
    cj["hasCompletedOnboarding"] = true
    File.write(claude_json, JSON.pretty_generate(cj) + "\n")

    settings = read_json(settings_json)
    settings["env"] = settings["env"].is_a?(Hash) ? settings["env"] : {}
    env = settings["env"]
    env.delete("ANTHROPIC_API_KEY")
    env.delete("ANTHROPIC_AUTH_TOKEN")
    env.delete("ANTHROPIC_BASE_URL")
    if auth == "api-key"
      env["ANTHROPIC_API_KEY"] = secret
    elsif auth == "auth-token"
      env["ANTHROPIC_AUTH_TOKEN"] = secret
    end
    env["ANTHROPIC_BASE_URL"] = base_url unless base_url.nil? || base_url.empty?
    settings["permissions"] = {"allow" => [], "deny" => []} unless settings["permissions"].is_a?(Hash)
    File.write(settings_json, JSON.pretty_generate(settings) + "\n")
  ' "${HOME}/.claude.json" "${HOME}/.claude/settings.json" "$auth" "$secret" "$base_url"
}

verify_and_launch() {
  local auth="$1"
  local app_path
  app_path="$(find_installed_claude_app)"
  [[ -n "$app_path" ]] || fail "$(t verify_fail)"
  if [[ "$auth" == "official" ]]; then
    open "$app_path" >/dev/null 2>&1 || true
  elif [[ -d "/Applications/CC Switch.app" ]]; then
    open "/Applications/CC Switch.app" >/dev/null 2>&1 || true
  elif [[ -d "${HOME}/Applications/CC Switch.app" ]]; then
    open "${HOME}/Applications/CC Switch.app" >/dev/null 2>&1 || true
  fi
}

main() {
  echo "$(t title)"
  echo "$(t intro)"
  open_status_page
  ensure_macos
  local auth secret base_url
  auth="$(resolve_auth_mode)"
  if [[ "$auth" != "official" ]]; then
    secret="$(read_secret "$auth")"
  fi
  base_url="$(resolve_base_url "$auth")"
  install_claude_desktop
  install_ccswitch
  write_json_config "$auth" "${secret:-}" "$base_url"
  verify_and_launch "$auth"
  if [[ "$auth" == "official" ]]; then
    status_page "完成" "安装完成。已启动 Claude.app，请登录账号后点击左侧边栏的 Code 标签页。"
    echo "$(t done_official)"
  else
    status_page "完成" "安装配置完成。已打开 CC Switch，请在「Claude Desktop」面板一键导入并启用供应商后再启动 Claude.app 进入 Code 标签页。"
    echo "$(t done_key)"
  fi
}

main "$@"
