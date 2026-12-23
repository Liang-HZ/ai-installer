#!/usr/bin/env bash
set -euo pipefail

LANGUAGE="${CLAUDE_INSTALLER_LANGUAGE:-zh}"
AUTH_MODE="${CLAUDE_INSTALLER_AUTH_MODE:-prompt}"
API_KEY="${CLAUDE_INSTALLER_API_KEY:-}"
BASE_URL_MODE="${CLAUDE_INSTALLER_BASE_URL_MODE:-prompt}"
BASE_URL="${CLAUDE_INSTALLER_BASE_URL:-}"
CLAUDE_LINUX_KEY_URL="https://downloads.claude.ai/claude-desktop/key.asc"
CLAUDE_LINUX_APT_URL="https://downloads.claude.ai/claude-desktop/apt/stable"
CLAUDE_LINUX_GPG_FPR="31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE"

t() {
  local key="$1"
  case "${LANGUAGE}:${key}" in
    zh:title) echo "Linux 版 Claude Code 桌面版（Claude Desktop Beta）+ CC Switch 一键安装配置" ;;
    zh:intro) echo "此脚本通过 Anthropic 官方签名 APT 源安装 claude-desktop（内置 Chat / Cowork / Claude Code），同时安装 CC Switch（含 Claude Desktop 3P 切换面板）并写入本机配置。注：官方 Linux 桌面版当前仅支持 Ubuntu 22.04+ / Debian 12+（amd64 / arm64）。" ;;
    zh:unsupported_distro) echo "Anthropic 官方 Claude Desktop Linux Beta 当前仅支持基于 Debian/Ubuntu（apt + dpkg，libc6 >= 2.34）的发行版；Fedora/RHEL/Arch 等系统请使用 Claude Code CLI 版一键安装脚本。" ;;
    zh:auth_title) echo "请选择 Claude Code 桌面版的认证方式：" ;;
    zh:auth_official) echo "1. 官方登录/订阅：运行 claude-desktop 登录账号后点击侧边栏 Code 标签页即可。" ;;
    zh:auth_api) echo "2. Anthropic 官方 API Key：写入 ~/.claude/settings.json，配合 CC Switch 的 Claude Desktop 面板启用 3P 模式。" ;;
    zh:auth_token) echo "3. 中转站/网关 Token/API key：写入 ~/.claude/settings.json，配合 CC Switch 的 Claude Desktop 面板（支持第三方模型映射）启用。" ;;
    zh:auth_prompt) echo "请输入 1、2 或 3，直接回车默认选择 1" ;;
    zh:api_prompt) echo "请粘贴 Anthropic 官方 API key" ;;
    zh:token_prompt) echo "请粘贴中转站/网关提供的 token 或 API key（将作为 Bearer Token 使用）" ;;
    zh:key_required) echo "选择 API key/token 认证时，API key/token 不能为空。只填写 Base URL 无法完成认证。" ;;
    zh:base_title) echo "请选择 API 服务地址：" ;;
    zh:base_official) echo "1. 官方默认地址：不写 ANTHROPIC_BASE_URL，使用 Anthropic 官方默认服务。" ;;
    zh:base_custom) echo "2. 自定义 Anthropic/Claude-compatible Base URL：适合中转站、反代或国内模型服务。请按服务商文档填写，不要盲目拼 /v1。" ;;
    zh:base_prompt) echo "请输入 1 或 2，直接回车默认选择 1" ;;
    zh:base_custom_prompt) echo "请输入自定义 Base URL（例如 https://example.com）" ;;
    zh:base_invalid_scheme) echo "Base URL 必须以 https:// 开头。请复制服务商提供的 HTTPS 地址。" ;;
    zh:base_invalid_chars) echo "Base URL 含有空白、换行或 shell 特殊字符。为保护你的终端，脚本已停止；请只粘贴纯 HTTPS 地址。" ;;
    zh:claude_desktop) echo "配置 Anthropic 官方 APT 源并安装 claude-desktop" ;;
    zh:gpg_mismatch) echo "Anthropic APT 签名密钥校验未通过，为保护系统安全已中止安装。" ;;
    zh:ccswitch) echo "安装 CC Switch（含 Claude Desktop 3P 切换面板）" ;;
    zh:install_deps) echo "正在安装缺失的基础依赖: $2" ;;
    zh:deps_failed) echo "基础依赖安装失败或缺少 sudo/root 权限。" ;;
    zh:ccswitch_asset_missing) echo "没有在最新 GitHub Release 中找到适合当前 Linux 架构的 CC Switch deb 资产。" ;;
    zh:download) echo "正在下载: $2" ;;
    zh:json) echo "写入 ~/.claude.json 和 ~/.claude/settings.json" ;;
    zh:backup) echo "已有配置已备份: $2" ;;
    zh:done_official) echo "安装完成。请以普通桌面用户打开 Claude（或运行 claude-desktop），登录后点击左侧边栏的 Code 标签页即可。" ;;
    zh:done_key) echo "安装配置完成！提示：Claude 桌面版使用独立 3P 配置目录（~/.config/Claude-3p/configLibrary/）。首次启动前请先打开 CC Switch -> 切换到「Claude Desktop」面板 -> 一键从 Claude Code 导入并启用供应商，再以普通用户启动 claude-desktop 打开 Code 标签页（切勿先登录免费网页账号）。" ;;
    zh:verify_fail) echo "未找到 claude-desktop 命令，请检查 apt 输出或系统 glibc 版本（需 Ubuntu 22.04+ / Debian 12+）。" ;;
    en:title) echo "Claude Code Desktop (Claude Desktop Beta) + CC Switch one-click setup for Linux" ;;
    en:intro) echo "This script configures Anthropic's signed APT repository to install claude-desktop (Chat / Cowork / Claude Code), installs CC Switch, and writes local config. Official Linux Desktop Beta requires Ubuntu 22.04+ or Debian 12+ (amd64 / arm64)." ;;
    en:unsupported_distro) echo "Anthropic's official Claude Desktop Linux Beta currently supports Debian/Ubuntu (apt + dpkg, libc6 >= 2.34) only; on Fedora/RHEL/Arch, use the Claude Code CLI installer instead." ;;
    en:auth_title) echo "Choose Claude Code Desktop authentication:" ;;
    en:auth_official) echo "1. Official login/subscription: launch claude-desktop, sign in, and click the Code tab." ;;
    en:auth_api) echo "2. Official Anthropic API key: writes ~/.claude/settings.json for one-click import into CC Switch's Claude Desktop 3P panel." ;;
    en:auth_token) echo "3. Relay/gateway token/API key: writes ~/.claude/settings.json for one-click import & model mapping in CC Switch's Claude Desktop panel." ;;
    en:auth_prompt) echo "Enter 1, 2, or 3. Press Enter for 1" ;;
    en:api_prompt) echo "Paste the official Anthropic API key" ;;
    en:token_prompt) echo "Paste the relay/gateway token or API key. It will be used as a Bearer Token" ;;
    en:key_required) echo "API key/token is required for API key/token authentication. Base URL alone cannot authenticate requests." ;;
    en:base_title) echo "Choose the API base URL:" ;;
    en:base_official) echo "1. Official default: do not write ANTHROPIC_BASE_URL." ;;
    en:base_custom) echo "2. Custom Anthropic/Claude-compatible Base URL for relays, reverse proxies, or regional providers. Do not blindly append /v1." ;;
    en:base_prompt) echo "Enter 1 or 2. Press Enter for 1" ;;
    en:base_custom_prompt) echo "Enter the custom Base URL, for example https://example.com" ;;
    en:base_invalid_scheme) echo "Base URL must start with https://. Paste the HTTPS URL from your provider." ;;
    en:base_invalid_chars) echo "Base URL contains whitespace, newlines, or shell metacharacters. To protect your terminal, setup stopped. Paste only the plain HTTPS URL." ;;
    en:claude_desktop) echo "Configuring Anthropic signed APT repo and installing claude-desktop" ;;
    en:gpg_mismatch) echo "Anthropic APT signing key fingerprint verification failed; setup aborted." ;;
    en:ccswitch) echo "Installing CC Switch (includes Claude Desktop 3P switcher)" ;;
    en:install_deps) echo "Installing missing base prerequisites: $2" ;;
    en:deps_failed) echo "Failed to install base prerequisites or missing sudo/root permissions." ;;
    en:ccswitch_asset_missing) echo "Could not find a CC Switch deb asset for this Linux architecture in the latest GitHub Release." ;;
    en:download) echo "Downloading: $2" ;;
    en:json) echo "Writing ~/.claude.json and ~/.claude/settings.json" ;;
    en:backup) echo "Existing config backed up: $2" ;;
    en:done_official) echo "Setup complete. Launch Claude from your desktop launcher (or run claude-desktop as a non-root user), sign in, and click the Code tab." ;;
    en:done_key) echo "Setup complete! Note: Claude Desktop uses ~/.config/Claude-3p/configLibrary/. Open CC Switch -> Claude Desktop panel -> import your Claude Code provider & apply, then launch claude-desktop as a non-root user and open the Code tab (do NOT sign into a free claude.ai account first)." ;;
    en:verify_fail) echo "claude-desktop command was not found. Check apt output or verify Ubuntu 22.04+ / Debian 12+." ;;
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

ensure_debian_linux() {
  [[ "$(uname -s)" == "Linux" ]] || fail "This installer is for Linux only."
  if ! command -v apt-get >/dev/null 2>&1 || ! command -v dpkg >/dev/null 2>&1; then
    fail "$(t unsupported_distro)"
  fi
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
  local packages=()
  command -v curl >/dev/null 2>&1 || packages+=("curl")
  command -v gpg >/dev/null 2>&1 || packages+=("gnupg")
  command -v python3 >/dev/null 2>&1 || packages+=("python3")
  if [[ "${#packages[@]}" -gt 0 ]]; then
    step "$(t install_deps "${packages[*]}")"
    run_as_root apt-get update
    run_as_root apt-get install -y "${packages[@]}" ca-certificates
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
    *) fail "Invalid choice." ;;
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
  [[ -n "$value" ]] || fail "$(t key_required)"
  echo "$value"
}

resolve_base_url() {
  local auth="$1"
  [[ "$auth" == "official" ]] && { echo ""; return; }
  [[ -n "$BASE_URL" ]] && { validate_base_url "$BASE_URL"; echo "$BASE_URL"; return; }
  case "$BASE_URL_MODE" in
    official) echo ""; return ;;
    custom)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || fail "Base URL is required."
      validate_base_url "$value"
      echo "$value"; return ;;
  esac
  printf '\n%s\n' "$(t base_title)"
  echo "$(t base_official)"
  echo "$(t base_custom)"
  read -r -p "$(t base_prompt): " choice
  case "${choice:-1}" in
    1) echo "" ;;
    2)
      read -r -p "$(t base_custom_prompt): " value
      [[ -n "$value" ]] || fail "Base URL is required."
      validate_base_url "$value"
      echo "$value" ;;
    *) fail "Invalid choice." ;;
  esac
}

install_claude_desktop() {
  step "$(t claude_desktop)"
  if command -v claude-desktop >/dev/null 2>&1; then
    ok "$(command -v claude-desktop)"
    return
  fi

  local deb_arch
  deb_arch="$(dpkg --print-architecture)"
  case "$deb_arch" in
    amd64|arm64) ;;
    *) fail "Unsupported architecture for claude-desktop: $deb_arch" ;;
  esac

  local tmp_key
  tmp_key="$(mktemp)"
  trap 'rm -f "'"$tmp_key"'"' RETURN
  curl -fsSL "$CLAUDE_LINUX_KEY_URL" -o "$tmp_key"

  local fpr
  fpr="$(gpg --with-colons --show-keys "$tmp_key" 2>/dev/null | awk -F: '/^fpr:/ {print $10; exit}')"
  if [[ "$fpr" != "$CLAUDE_LINUX_GPG_FPR" ]]; then
    fail "$(t gpg_mismatch)"
  fi

  run_as_root mkdir -p /usr/share/keyrings
  run_as_root cp "$tmp_key" /usr/share/keyrings/claude-desktop-archive-keyring.asc
  run_as_root chmod 644 /usr/share/keyrings/claude-desktop-archive-keyring.asc

  printf 'deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] %s stable main\n' "$CLAUDE_LINUX_APT_URL" \
    | run_as_root tee /etc/apt/sources.list.d/claude-desktop.list >/dev/null

  run_as_root apt-get update
  run_as_root apt-get install -y claude-desktop
}

install_ccswitch() {
  step "$(t ccswitch)"
  local machine cc_arch api asset_url tmp package_path
  machine="$(uname -m)"
  case "$machine" in
    x86_64|amd64) cc_arch="x86_64" ;;
    aarch64|arm64) cc_arch="arm64" ;;
    *) fail "Unsupported architecture: $machine" ;;
  esac

  api="$(curl -fsSL https://api.github.com/repos/farion1231/cc-switch/releases/latest)"
  asset_url="$(printf '%s' "$api" | grep -Eo "https://[^\"]+CC-Switch-v[^\"]+-Linux-${cc_arch}\\.deb" | head -n 1 || true)"
  [[ -n "$asset_url" ]] || fail "$(t ccswitch_asset_missing)"

  tmp="$(mktemp -d)"
  trap 'rm -rf "'"$tmp"'"' RETURN
  package_path="${tmp}/cc-switch.deb"
  step "$(t download "$asset_url")"
  curl -fL "$asset_url" -o "$package_path"
  if ! run_as_root dpkg -i "$package_path"; then
    run_as_root apt-get install -f -y
  fi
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
  mkdir -p "${HOME}/.claude"
  [[ -s "${HOME}/.claude.json" ]] || printf '{}\n' > "${HOME}/.claude.json"
  [[ -s "${HOME}/.claude/settings.json" ]] || printf '{}\n' > "${HOME}/.claude/settings.json"
  backup_file "${HOME}/.claude.json"
  backup_file "${HOME}/.claude/settings.json"

  python3 - "$HOME/.claude.json" "$HOME/.claude/settings.json" "$auth" "$secret" "$base_url" <<'PY'
import json, sys
claude_json, settings_json, auth, secret, base_url = sys.argv[1:]
def read_json(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {}
cj = read_json(claude_json)
cj["hasCompletedOnboarding"] = True
with open(claude_json, "w", encoding="utf-8") as f:
    json.dump(cj, f, ensure_ascii=False, indent=2)
    f.write("\n")
settings = read_json(settings_json)
env = settings.get("env")
if not isinstance(env, dict):
    env = {}
settings["env"] = env
for key in ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "ANTHROPIC_BASE_URL"):
    env.pop(key, None)
if auth == "api-key":
    env["ANTHROPIC_API_KEY"] = secret
elif auth == "auth-token":
    env["ANTHROPIC_AUTH_TOKEN"] = secret
if base_url:
    env["ANTHROPIC_BASE_URL"] = base_url
if not isinstance(settings.get("permissions"), dict):
    settings["permissions"] = {"allow": [], "deny": []}
with open(settings_json, "w", encoding="utf-8") as f:
    json.dump(settings, f, ensure_ascii=False, indent=2)
    f.write("\n")
PY
}

verify_claude_desktop() {
  command -v claude-desktop >/dev/null 2>&1 || fail "$(t verify_fail)"
  ok "$(command -v claude-desktop)"
}

main() {
  echo "$(t title)"
  echo "$(t intro)"
  ensure_debian_linux
  ensure_prereqs
  local auth secret base_url
  auth="$(resolve_auth_mode)"
  if [[ "$auth" != "official" ]]; then
    secret="$(read_secret "$auth")"
  fi
  base_url="$(resolve_base_url "$auth")"
  install_claude_desktop
  install_ccswitch
  write_json_config "$auth" "${secret:-}" "$base_url"
  verify_claude_desktop
  if [[ "$auth" == "official" ]]; then
    echo "$(t done_official)"
  else
    echo "$(t done_key)"
  fi
}

main "$@"
