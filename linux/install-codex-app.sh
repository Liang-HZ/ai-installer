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

t() {
  local key="$1"
  case "${LANGUAGE}:${key}" in
    zh:title) echo "Linux 版 Codex App（ChatGPT 桌面版 Preview）一键安装配置" ;;
    zh:intro) echo "OpenAI 已推出 Linux 版 ChatGPT 桌面应用（含 Chat / Work / Codex 桌面工作区，支持 Ubuntu/Debian deb、Fedora rpm 与 Arch 官方脚本）。此脚本会安装桌面应用并写入 ~/.codex 配置。" ;;
    zh:auth_title) echo "请选择 Codex App 的使用方式：" ;;
    zh:auth_login) echo "1. ChatGPT 官方登录/订阅：不写 API key，安装后运行 chatgpt 登录并切换到 Codex。" ;;
    zh:auth_key) echo "2. API key / 中转站 key：写入 ~/.codex/auth.json 与 ~/.codex/config.toml，并配置官方或自定义 OpenAI-compatible Base URL。" ;;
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
    zh:install_app) echo "安装 Linux 版 Codex App（chatgpt 桌面包）" ;;
    zh:install_deps) echo "正在安装缺失的基础依赖: $2" ;;
    zh:deps_failed) echo "基础依赖安装失败或缺少 sudo/root 权限。" ;;
    zh:unsupported_distro) echo "OpenAI 官方 Linux 桌面版当前仅支持 Ubuntu/Debian（apt）、Fedora（dnf）与 Arch Linux（pacman）；其他发行版或无桌面服务器请改用 Codex CLI 脚本。" ;;
    zh:download) echo "正在下载: $2" ;;
    zh:write_config) echo "写入 Codex 共享配置（~/.codex/）" ;;
    zh:backup) echo "已有配置已备份: $2" ;;
    zh:done) echo "安装配置完成。可从应用菜单打开 ChatGPT（或在桌面终端运行 chatgpt），切换到 Codex 工作区即可使用。" ;;
    zh:login_done) echo "安装完成。可从应用菜单打开 ChatGPT（或在桌面终端运行 chatgpt），登录账号后切换到 Codex 工作区即可使用。" ;;
    zh:verify_fail) echo "未找到 chatgpt 命令，请检查包管理器输出后重试。" ;;
    en:title) echo "Codex App (ChatGPT Desktop Preview) one-click setup for Linux" ;;
    en:intro) echo "OpenAI provides the ChatGPT Desktop app for Linux (with Chat / Work / Codex workspaces for Ubuntu/Debian, Fedora, and Arch). This script installs the desktop package and writes ~/.codex config." ;;
    en:auth_title) echo "Choose how to use Codex App:" ;;
    en:auth_login) echo "1. ChatGPT login/subscription: no API key is written. Launch chatgpt after install, sign in, and switch to Codex." ;;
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
    en:install_app) echo "Installing Codex App for Linux (chatgpt desktop package)" ;;
    en:install_deps) echo "Installing missing base prerequisites: $2" ;;
    en:deps_failed) echo "Failed to install base prerequisites or missing sudo/root permissions." ;;
    en:unsupported_distro) echo "OpenAI's official Linux desktop preview currently supports Ubuntu/Debian (apt), Fedora (dnf), and Arch Linux (pacman) only; on other distros or headless servers, use the Codex CLI installer." ;;
    en:download) echo "Downloading: $2" ;;
    en:write_config) echo "Writing shared Codex config (~/.codex/)" ;;
    en:backup) echo "Existing config backed up: $2" ;;
    en:done) echo "Setup complete. Open ChatGPT from your application launcher (or run chatgpt) and switch to the Codex workspace." ;;
    en:login_done) echo "Setup complete. Open ChatGPT from your application launcher (or run chatgpt), sign in, and switch to the Codex workspace." ;;
    en:verify_fail) echo "chatgpt command was not found after installation. Check package manager output and retry." ;;
    *) echo "$key" ;;
  esac
}

step() { printf '\n==> %s\n' "$1"; }
ok() { printf 'OK  %s\n' "$1"; }
warn() { printf 'WARN %s\n' "$1"; }
fail() { echo "$1" >&2; exit 1; }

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

ensure_linux() {
  [[ "$(uname -s)" == "Linux" ]] || fail "This installer is for Linux only."
}

run_as_root() {
  if [[ "$(id -u)" -eq 0 ]]; then
    "$@"
    return
  fi
  command -v sudo >/dev/null 2>&1 || fail "$(t deps_failed)"
  sudo "$@"
}

ensure_prereqs() {
  if command -v curl >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
    return
  fi
  step "$(t install_deps "curl python3")"
  if command -v apt-get >/dev/null 2>&1; then
    run_as_root apt-get update
    run_as_root apt-get install -y curl python3 ca-certificates
  elif command -v dnf >/dev/null 2>&1; then
    run_as_root dnf install -y curl python3 ca-certificates
  elif command -v pacman >/dev/null 2>&1; then
    run_as_root pacman -Sy --noconfirm --needed curl python ca-certificates
  else
    fail "$(t unsupported_distro)"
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
    *) fail "Invalid choice." ;;
  esac
}

read_api_key() {
  [[ -n "$API_KEY" ]] && { echo "$API_KEY"; return; }
  read -r -s -p "$(t key_prompt): " value
  printf '\n'
  [[ -n "$value" ]] || fail "$(t key_required)"
  echo "$value"
}

resolve_base_url() {
  [[ -n "$BASE_URL" ]] && { validate_base_url "$BASE_URL"; echo "$BASE_URL"; return; }
  case "$BASE_URL_MODE" in
    openai|official) echo "$OPENAI_BASE_URL"; return ;;
    custom)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || fail "Base URL is required."
      validate_base_url "$value"
      echo "$value"; return ;;
  esac
  printf '\n%s\n' "$(t base_title)"
  echo "$(t base_openai)"
  echo "$(t base_custom)"
  read -r -p "$(t base_prompt): " choice
  case "${choice:-1}" in
    1) echo "$OPENAI_BASE_URL" ;;
    2)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || fail "Base URL is required."
      validate_base_url "$value"
      echo "$value" ;;
    *) fail "Invalid choice." ;;
  esac
}

install_codex_app() {
  step "$(t install_app)"
  if command -v chatgpt >/dev/null 2>&1; then
    ok "$(command -v chatgpt)"
    return
  fi

  local machine deb_arch rpm_arch tmp url pkg
  machine="$(uname -m)"
  case "$machine" in
    x86_64|amd64)
      deb_arch="amd64"
      rpm_arch="x86_64"
      ;;
    aarch64|arm64)
      deb_arch="arm64"
      rpm_arch="aarch64"
      ;;
    *)
      fail "Unsupported architecture: $machine"
      ;;
  esac

  tmp="$(mktemp -d)"
  trap 'rm -rf "'"$tmp"'"' RETURN

  if command -v apt-get >/dev/null 2>&1 && command -v dpkg >/dev/null 2>&1; then
    if [[ "$deb_arch" == "amd64" ]]; then
      url="https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb"
    else
      url="https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_arm64.deb"
    fi
    pkg="${tmp}/chatgpt_${deb_arch}.deb"
    step "$(t download "$url")"
    curl -fL "$url" -o "$pkg"
    run_as_root apt-get update
    run_as_root apt-get install -y "$pkg"
  elif command -v dnf >/dev/null 2>&1 && command -v rpm >/dev/null 2>&1; then
    if [[ "$rpm_arch" == "x86_64" ]]; then
      url="https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.x86_64.rpm"
    else
      url="https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.aarch64.rpm"
    fi
    pkg="${tmp}/chatgpt.${rpm_arch}.rpm"
    step "$(t download "$url")"
    curl -fL "$url" -o "$pkg"
    run_as_root dnf install -y "$pkg"
  elif command -v pacman >/dev/null 2>&1; then
    url="https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh"
    pkg="${tmp}/install-arch.sh"
    step "$(t download "$url")"
    curl --proto '=https' --tlsv1.2 -fL "$url" -o "$pkg"
    run_as_root bash "$pkg"
  else
    fail "$(t unsupported_distro)"
  fi
}

write_shell_exports() {
  local key="$1"
  local base_url="$2"
  local rc="${HOME}/.bashrc"
  [[ -n "${ZSH_VERSION:-}" ]] && rc="${HOME}/.zshrc"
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
}

write_auth_json() {
  local key="$1"
  local auth_file="${HOME}/.codex/auth.json"
  if [[ -f "$auth_file" ]]; then
    local backup="${auth_file}.bak-$(date +%Y%m%d-%H%M%S)"
    cp "$auth_file" "$backup"
    ok "$(t backup "$backup")"
  fi
  python3 - "$auth_file" "$key" <<'PY'
import json, sys
path, key = sys.argv[1:]
try:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
except Exception:
    data = {}
if not isinstance(data, dict):
    data = {}
data["OPENAI_API_KEY"] = key
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write("\n")
PY
  chmod 600 "$auth_file" >/dev/null 2>&1 || true
}

write_config() {
  local auth="$1"
  local key="${2:-}"
  local base_url="${3:-}"
  step "$(t write_config)"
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

verify_codex_app() {
  command -v chatgpt >/dev/null 2>&1 || fail "$(t verify_fail)"
  ok "$(command -v chatgpt)"
}

main() {
  echo "$(t title)"
  echo "$(t intro)"
  ensure_linux
  ensure_prereqs
  local auth key base_url
  auth="$(resolve_auth_mode)"
  if [[ "$auth" == "api-key" ]]; then
    key="$(read_api_key)"
    base_url="$(resolve_base_url)"
  fi
  install_codex_app
  write_config "$auth" "${key:-}" "${base_url:-}"
  verify_codex_app
  if [[ "$auth" == "login" ]]; then
    echo "$(t login_done)"
  else
    echo "$(t done)"
  fi
}

main "$@"
