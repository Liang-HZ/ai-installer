#!/usr/bin/env bash
set -euo pipefail

LANGUAGE="${CODEX_INSTALLER_LANGUAGE:-zh}"
AUTH_MODE="${CODEX_INSTALLER_AUTH_MODE:-prompt}"
API_KEY="${CODEX_INSTALLER_API_KEY:-}"
BASE_URL_MODE="${CODEX_INSTALLER_BASE_URL_MODE:-prompt}"
BASE_URL="${CODEX_INSTALLER_BASE_URL:-}"
MODEL="${CODEX_INSTALLER_MODEL:-}"
REASONING_EFFORT="${CODEX_INSTALLER_REASONING_EFFORT:-high}"

OPENAI_BASE_URL="https://api.openai.com/v1"
CODEX_MAC_DMG_URL="https://persistent.oaistatic.com/codex-app-prod/ChatGPT.dmg"
STATUS_FILE="$(mktemp "${TMPDIR:-/tmp}/liangai-codex-app-progress.html.XXXXXX")"

t() {
  local key="$1"
  case "${LANGUAGE}:${key}" in
    zh:title) echo "macOS 版 Codex App（ChatGPT 桌面版）一键安装配置" ;;
    zh:intro) echo "OpenAI 已将 Codex 桌面端整合进新版 ChatGPT 桌面应用（含 Chat / Work / Codex 工作区）。此脚本会安装桌面应用（优先 Homebrew，否则直连官方 DMG），并写入 ~/.codex 配置。" ;;
    zh:auth_title) echo "请选择 Codex App 的使用方式：" ;;
    zh:auth_login) echo "1. ChatGPT 官方登录/订阅：不写 API key，安装后打开应用登录并切换到 Codex。适合 Plus/Pro/Business/Edu/Enterprise。" ;;
    zh:auth_key) echo "2. API key / 中转站 key：写入 ~/.codex/auth.json 与 ~/.codex/config.toml，支持官方或自定义 OpenAI-compatible Base URL。" ;;
    zh:auth_prompt) echo "请输入 1 或 2，直接回车默认选择 1" ;;
    zh:key_prompt) echo "请粘贴 OpenAI API key 或中转站 key" ;;
    zh:key_required) echo "选择 API key 模式时，key 不能为空。只填写 Base URL 无法认证。" ;;
    zh:base_title) echo "请选择 API 服务地址：" ;;
    zh:base_openai) echo "1. OpenAI 官方 API（https://api.openai.com/v1）" ;;
    zh:base_custom) echo "2. 自定义 OpenAI-compatible Base URL：适合中转站、反代、国内模型服务等，通常以 /v1 结尾。" ;;
    zh:base_prompt) echo "请输入 1 或 2，直接回车默认选择 1" ;;
    zh:base_custom_prompt) echo "请输入自定义 Base URL（例如 https://example.com/v1）" ;;
    zh:base_invalid_scheme) echo "Base URL 必须以 https:// 开头。请复制服务商提供的 HTTPS 地址。" ;;
    zh:base_invalid_chars) echo "Base URL 含有空白、换行或 shell 特殊字符。为保护你的终端，脚本已停止；请只粘贴纯 HTTPS 地址。" ;;
    zh:install_app) echo "安装 Codex App（ChatGPT.app）" ;;
    zh:app_brew) echo "检测到 Homebrew，使用 brew install --cask chatgpt 安装官方桌面版。" ;;
    zh:app_direct) echo "未检测到 Homebrew（或 Cask 安装受限），改为直接下载官方 ChatGPT.dmg。" ;;
    zh:download) echo "正在下载: $2" ;;
    zh:dmg_app_missing) echo "挂载的 DMG 中未找到 ChatGPT.app。" ;;
    zh:write_config) echo "写入 Codex 桌面与 CLI 共享配置（~/.codex/）" ;;
    zh:backup) echo "已有配置已备份: $2" ;;
    zh:done) echo "安装配置完成。已为你尝试启动 ChatGPT.app，打开后切换到顶部/侧边栏的 Codex 工作区即可使用。" ;;
    zh:login_done) echo "安装完成。已为你尝试启动 ChatGPT.app，登录 ChatGPT 账号后切换到 Codex 工作区即可使用。" ;;
    zh:curl_missing) echo "未找到 curl。macOS 正常应内置 curl；请先修复系统命令行工具后重试。" ;;
    zh:verify_fail) echo "未找到已安装的 ChatGPT.app，请检查磁盘空间或权限后重试。" ;;
    en:title) echo "Codex App (ChatGPT Desktop) one-click setup for macOS" ;;
    en:intro) echo "OpenAI merged the Codex desktop app into the unified ChatGPT Desktop app (Chat / Work / Codex workspaces). This script installs ChatGPT.app (via Homebrew or official DMG) and configures ~/.codex." ;;
    en:auth_title) echo "Choose how to use Codex App:" ;;
    en:auth_login) echo "1. ChatGPT login/subscription: no API key is written. Open the app, sign in, and switch to Codex." ;;
    en:auth_key) echo "2. API key / relay key: writes ~/.codex/auth.json and ~/.codex/config.toml with official or custom OpenAI-compatible Base URL." ;;
    en:auth_prompt) echo "Enter 1 or 2. Press Enter for 1" ;;
    en:key_prompt) echo "Paste the OpenAI API key or relay key" ;;
    en:key_required) echo "API key is required in API key mode. Base URL alone cannot authenticate requests." ;;
    en:base_title) echo "Choose the API base URL:" ;;
    en:base_openai) echo "1. Official OpenAI API (https://api.openai.com/v1)" ;;
    en:base_custom) echo "2. Custom OpenAI-compatible Base URL for relays, reverse proxies, or regional providers. Usually ends with /v1." ;;
    en:base_prompt) echo "Enter 1 or 2. Press Enter for 1" ;;
    en:base_custom_prompt) echo "Enter the custom Base URL, for example https://example.com/v1" ;;
    en:base_invalid_scheme) echo "Base URL must start with https://. Paste the HTTPS URL from your provider." ;;
    en:base_invalid_chars) echo "Base URL contains whitespace, newlines, or shell metacharacters. To protect your terminal, setup stopped. Paste only the plain HTTPS URL." ;;
    en:install_app) echo "Installing Codex App (ChatGPT.app)" ;;
    en:app_brew) echo "Homebrew detected; installing via brew install --cask chatgpt." ;;
    en:app_direct) echo "Installing directly from the official OpenAI ChatGPT.dmg." ;;
    en:download) echo "Downloading: $2" ;;
    en:dmg_app_missing) echo "ChatGPT.app was not found inside the mounted DMG." ;;
    en:write_config) echo "Writing shared Codex config (~/.codex/)" ;;
    en:backup) echo "Existing config backed up: $2" ;;
    en:done) echo "Setup complete. Launching ChatGPT.app — switch to the Codex workspace inside the app to start." ;;
    en:login_done) echo "Setup complete. Launching ChatGPT.app — sign in with ChatGPT and switch to the Codex workspace." ;;
    en:curl_missing) echo "curl was not found. Repair macOS command line tools and rerun this script." ;;
    en:verify_fail) echo "ChatGPT.app was not found after installation. Check disk space or permissions and retry." ;;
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

shell_quote() {
  printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

toml_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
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
  <title>Codex App 安装进度</title>
  <style>
    body{margin:0;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI","Microsoft YaHei",sans-serif;background:#f6f7f9;color:#1e252e}
    .box{max-width:760px;margin:56px auto;padding:28px;background:#fff;border:1px solid #d9e0e8;border-radius:8px}
    .eyebrow{color:#147d64;font-weight:700;font-size:13px}h1{margin:10px 0 16px;font-size:32px}.detail{line-height:1.7;color:#596575}
    .bar{height:10px;background:#e8eef4;border-radius:99px;overflow:hidden;margin-top:24px}.bar span{display:block;width:68%;height:100%;background:#147d64}
    .hint{margin-top:20px;font-size:13px;color:#596575}code{background:#eef2f6;padding:2px 5px;border-radius:4px}
  </style>
</head>
<body><main class="box"><div class="eyebrow">Codex App macOS Installer</div><h1>${title}</h1><p class="detail">${detail}</p><div class="bar"><span></span></div><p class="hint">此页面会自动刷新。安装完成后将自动启动 <code>ChatGPT.app</code>（内含 Codex 工作区）。</p></main></body>
</html>
EOF
}

open_status_page() {
  status_page "等待用户选择" "请选择 ChatGPT 官方登录或 API key / 中转站模式。"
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

find_installed_app() {
  if [[ -d "/Applications/ChatGPT.app" ]]; then
    echo "/Applications/ChatGPT.app"
  elif [[ -d "${HOME}/Applications/ChatGPT.app" ]]; then
    echo "${HOME}/Applications/ChatGPT.app"
  else
    echo ""
  fi
}

resolve_auth_mode() {
  case "$AUTH_MODE" in
    login|official) echo "login"; return ;;
    api-key|key) echo "api-key"; return ;;
  esac

  printf '\n%s\n' "$(t auth_title)"
  echo "$(t auth_login)"
  echo "$(t auth_key)"
  read -r -p "$(t auth_prompt): " choice
  case "${choice:-1}" in
    1) echo "login" ;;
    2) echo "api-key" ;;
    *) echo "Invalid choice." >&2; exit 1 ;;
  esac
}

read_api_key() {
  if [[ -n "$API_KEY" ]]; then
    echo "$API_KEY"
    return
  fi
  read -r -s -p "$(t key_prompt): " value
  printf '\n'
  [[ -n "$value" ]] || { echo "$(t key_required)" >&2; exit 1; }
  echo "$value"
}

resolve_base_url() {
  if [[ -n "$BASE_URL" ]]; then
    validate_base_url "$BASE_URL"
    echo "$BASE_URL"
    return
  fi
  case "$BASE_URL_MODE" in
    openai|official) echo "$OPENAI_BASE_URL"; return ;;
    custom)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || { echo "Base URL is required." >&2; exit 1; }
      validate_base_url "$value"
      echo "$value"
      return
      ;;
  esac

  printf '\n%s\n' "$(t base_title)"
  echo "$(t base_openai)"
  echo "$(t base_custom)"
  read -r -p "$(t base_prompt): " choice
  case "${choice:-1}" in
    1) echo "$OPENAI_BASE_URL" ;;
    2)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || { echo "Base URL is required." >&2; exit 1; }
      validate_base_url "$value"
      echo "$value"
      ;;
    *) echo "Invalid choice." >&2; exit 1 ;;
  esac
}

install_from_dmg() {
  command -v curl >/dev/null 2>&1 || fail "$(t curl_missing)"
  local tmp dmg mnt app_src dest_dir
  tmp="$(mktemp -d)"
  dmg="${tmp}/ChatGPT.dmg"
  mnt="${tmp}/mnt"
  mkdir -p "$mnt"

  step "$(t download "$CODEX_MAC_DMG_URL")"
  status_page "下载 Codex App" "正在从 OpenAI 官方源下载 ChatGPT.dmg（体积约 500MB+，请耐心等待）。"
  curl -fL "$CODEX_MAC_DMG_URL" -o "$dmg"

  hdiutil attach -nobrowse -quiet -mountpoint "$mnt" "$dmg"
  trap 'hdiutil detach -quiet "'"$mnt"'" >/dev/null 2>&1 || true; rm -rf "'"$tmp"'"' RETURN

  app_src="$(find "$mnt" -maxdepth 2 -type d -name 'ChatGPT.app' -print -quit)"
  if [[ -z "$app_src" ]]; then
    fail "$(t dmg_app_missing)"
  fi

  if [[ -w "/Applications" ]]; then
    dest_dir="/Applications"
  else
    dest_dir="${HOME}/Applications"
    mkdir -p "$dest_dir"
  fi

  rm -rf "${dest_dir}/ChatGPT.app"
  cp -R "$app_src" "${dest_dir}/"
  xattr -dr com.apple.quarantine "${dest_dir}/ChatGPT.app" >/dev/null 2>&1 || true
  ok "${dest_dir}/ChatGPT.app"
}

install_codex_app() {
  step "$(t install_app)"
  status_page "安装 Codex App" "正在检查或安装 ChatGPT.app（内置 Codex 桌面版）。"

  local existing
  existing="$(find_installed_app)"
  if [[ -n "$existing" ]]; then
    ok "$existing"
    return
  fi

  if has_homebrew; then
    ok "$(t app_brew)"
    if brew install --cask chatgpt; then
      existing="$(find_installed_app)"
      [[ -n "$existing" ]] && { ok "$existing"; return; }
    fi
  fi

  warn "$(t app_direct)"
  install_from_dmg
}

write_shell_exports() {
  local key="$1"
  local base_url="$2"
  local rc="${HOME}/.zshrc"
  touch "$rc"
  local start="# >>> liangai codex installer >>>"
  local end="# <<< liangai codex installer <<<"
  local tmp
  tmp="$(mktemp)"
  sed "/${start}/,/${end}/d" "$rc" > "$tmp"
  cat >> "$tmp" <<EOF
${start}
export OPENAI_API_KEY=$(shell_quote "$key")
export OPENAI_BASE_URL=$(shell_quote "$base_url")
${end}
EOF
  mv "$tmp" "$rc"
  export OPENAI_API_KEY="$key"
  export OPENAI_BASE_URL="$base_url"
  launchctl setenv OPENAI_API_KEY "$key" >/dev/null 2>&1 || true
  launchctl setenv OPENAI_BASE_URL "$base_url" >/dev/null 2>&1 || true
}

write_auth_json() {
  local key="$1"
  local auth_file="${HOME}/.codex/auth.json"
  if [[ -f "$auth_file" ]]; then
    local backup="${auth_file}.bak-$(date +%Y%m%d-%H%M%S)"
    cp "$auth_file" "$backup"
    ok "$(t backup "$backup")"
  fi
  ruby -rjson -e '
    path, key = ARGV
    data = begin
      JSON.parse(File.read(path))
    rescue
      {}
    end
    data = {} unless data.is_a?(Hash)
    data["OPENAI_API_KEY"] = key
    File.write(path, JSON.pretty_generate(data) + "\n")
  ' "$auth_file" "$key"
  chmod 600 "$auth_file" >/dev/null 2>&1 || true
}

write_config() {
  local auth="$1"
  local key="${2:-}"
  local base_url="${3:-}"
  step "$(t write_config)"
  status_page "写入配置" "正在写入 ~/.codex/config.toml 与认证信息。"
  mkdir -p "${HOME}/.codex"
  local config="${HOME}/.codex/config.toml"
  if [[ -f "$config" ]]; then
    local backup="${config}.bak-$(date +%Y%m%d-%H%M%S)"
    cp "$config" "$backup"
    ok "$(t backup "$backup")"
  fi

  : > "$config"
  if [[ -n "$MODEL" ]]; then
    printf 'model = "%s"\n' "$(toml_escape "$MODEL")" >> "$config"
  fi

  if [[ "$auth" == "login" ]]; then
    cat >> "$config" <<EOF
model_reasoning_effort = "$(toml_escape "$REASONING_EFFORT")"
approval_policy = "on-request"
sandbox_mode = "workspace-write"
EOF
    return
  fi

  write_shell_exports "$key" "$base_url"
  write_auth_json "$key"
  cat >> "$config" <<EOF
model_provider = "oneclick_openai_compatible"
model_reasoning_effort = "$(toml_escape "$REASONING_EFFORT")"
approval_policy = "on-request"
sandbox_mode = "workspace-write"
cli_auth_credentials_store = "file"

[model_providers.oneclick_openai_compatible]
name = "One-click OpenAI-compatible provider"
base_url = "$(toml_escape "$base_url")"
env_key = "OPENAI_API_KEY"
wire_api = "responses"
EOF
}

verify_and_launch() {
  local app_path
  app_path="$(find_installed_app)"
  [[ -n "$app_path" ]] || fail "$(t verify_fail)"
  open "$app_path" >/dev/null 2>&1 || true
}

main() {
  echo "$(t title)"
  echo "$(t intro)"
  open_status_page
  ensure_macos
  local auth key base_url
  auth="$(resolve_auth_mode)"
  if [[ "$auth" == "api-key" ]]; then
    key="$(read_api_key)"
    base_url="$(resolve_base_url)"
  fi
  install_codex_app
  write_config "$auth" "${key:-}" "${base_url:-}"
  verify_and_launch
  if [[ "$auth" == "login" ]]; then
    status_page "完成" "安装完成。已启动 ChatGPT.app，请登录并在应用内切换到 Codex 工作区。"
    echo "$(t login_done)"
  else
    status_page "完成" "安装配置完成。已启动 ChatGPT.app，请在应用内切换到 Codex 工作区开始使用。"
    echo "$(t done)"
  fi
}

main "$@"
