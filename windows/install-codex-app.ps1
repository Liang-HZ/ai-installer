#Requires -Version 5.1

[CmdletBinding()]
param(
    [ValidateSet("prompt", "login", "api-key")]
    [string]$AuthMode = "prompt",
    [string]$ApiKey = "",
    [string]$BaseUrl = "",
    [ValidateSet("prompt", "openai", "custom")]
    [string]$BaseUrlMode = "prompt",
    [string]$Model = "",
    [ValidateSet("minimal", "low", "medium", "high", "xhigh")]
    [string]$ReasoningEffort = "high",
    [ValidateSet("elevated", "unelevated")]
    [string]$WindowsSandbox = "elevated",
    [ValidateSet("zh", "en")]
    [string]$Language = "zh",
    [switch]$LaunchApp
)

$ErrorActionPreference = "Stop"
$OpenAIBaseUrl = "https://api.openai.com/v1"
$MsixX64Url = "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-x64.msix"
$MsixArm64Url = "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-arm64.msix"
$MsixLicenseUrl = "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-License.xml"

if ($env:CODEX_INSTALLER_LANGUAGE -eq "zh" -or $env:CODEX_INSTALLER_LANGUAGE -eq "en") {
    $Language = $env:CODEX_INSTALLER_LANGUAGE
}
if ($env:CODEX_INSTALLER_AUTH_MODE -in @("prompt", "login", "api-key")) {
    $AuthMode = $env:CODEX_INSTALLER_AUTH_MODE
}
if ($env:CODEX_INSTALLER_BASE_URL_MODE -in @("prompt", "openai", "custom")) {
    $BaseUrlMode = $env:CODEX_INSTALLER_BASE_URL_MODE
}
if (-not [string]::IsNullOrWhiteSpace($env:CODEX_INSTALLER_API_KEY)) {
    $ApiKey = $env:CODEX_INSTALLER_API_KEY
}
if (-not [string]::IsNullOrWhiteSpace($env:CODEX_INSTALLER_BASE_URL)) {
    $BaseUrl = $env:CODEX_INSTALLER_BASE_URL
}
if (-not [string]::IsNullOrWhiteSpace($env:CODEX_INSTALLER_MODEL)) {
    $Model = $env:CODEX_INSTALLER_MODEL
}
if ($env:CODEX_INSTALLER_REASONING_EFFORT -in @("minimal", "low", "medium", "high", "xhigh")) {
    $ReasoningEffort = $env:CODEX_INSTALLER_REASONING_EFFORT
}

$Messages = @{
    zh = @{
        OkPrefix = "完成"
        WarnPrefix = "警告"
        Title = "Windows 版 Codex App（ChatGPT 桌面版）一键安装配置"
        Intro = "OpenAI 已将 Codex 桌面端整合进新版 ChatGPT 桌面应用（含 Chat / Work / Codex 工作区）。此脚本会安装桌面应用（优先 winget Microsoft Store 源，失败或无商店环境自动回退官方离线 MSIX），并写入 ~/.codex 配置。"
        AuthMenuTitle = "请选择 Codex App 的使用方式："
        AuthMenuLogin = "1. ChatGPT 官方登录/订阅：不写 API key，安装后从开始菜单打开 ChatGPT 登录并切换到 Codex。"
        AuthMenuApiKey = "2. API key / 中转站 key：写入 ~/.codex/auth.json、~/.codex/config.toml 与用户环境变量。"
        AuthMenuPrompt = "请输入 1 或 2，直接回车默认选择 1"
        AuthInvalidChoice = "无效选择。请输入 1 或 2。"
        UsingLogin = "将使用 ChatGPT 官方登录模式，不写 API key。"
        UsingApiKey = "将使用 API key / 中转站 key 模式。"
        InstallApp = "检查或安装 Codex App（ChatGPT Windows 桌面应用）"
        AppAlready = "检测到已安装 ChatGPT/Codex 桌面包: {0}"
        TryWingetStore = "正在通过 winget（Microsoft Store ID: 9PLM9XGG6VKS）安装官方桌面应用"
        WingetFallback = "winget / Microsoft Store 安装未就绪，自动回退下载 OpenAI 官方离线 MSIX 安装包: {0}"
        AppInstalled = "Codex App（ChatGPT 桌面应用）已安装就绪。"
        ApiKeyPlaceholder = "需要 API key。"
        ApiKeyPrompt = "请粘贴 Codex 使用的 API key"
        ApiKeyRequired = "API key 不能为空。"
        BaseUrlMenuTitle = "请选择 Codex 连接的 API 服务地址："
        BaseUrlMenuOpenAI = "1. OpenAI 官方 API（{0}）"
        BaseUrlMenuCustom = "2. 自定义 OpenAI-compatible 地址：适合中转站、反代、国内模型服务等，通常以 /v1 结尾。"
        BaseUrlMenuPrompt = "请输入 1 或 2，直接回车默认选择 1"
        BaseUrlCustomPrompt = "请输入自定义 Base URL（例如 https://example.com/v1）"
        BaseUrlInvalidChoice = "无效选择。请输入 1 或 2。"
        BaseUrlInvalidScheme = "Base URL 必须以 https:// 开头。请复制服务商提供的 HTTPS 地址。"
        BaseUrlInvalidChars = "Base URL 含有空白、换行或特殊控制字符。请只粘贴纯 HTTPS 地址。"
        BaseUrlUsingOpenAI = "将使用 OpenAI 官方 API: {0}"
        BaseUrlUsingCustom = "将使用自定义 API 地址: {0}"
        BaseUrlCustomHint = "请确认该地址是 OpenAI-compatible 接口；多数服务要求以 /v1 结尾。"
        BaseUrlRequired = "自定义 Base URL 不能为空。"
        WriteConfig = "正在写入 Codex 桌面与 CLI 共享配置"
        BaseUrlMissing = "BaseUrl 不能为空。"
        ConfigBackup = "已有文件已备份: {0}"
        ConfigWritten = "配置已写入: {0}"
        EnvSet = "已写入 ~/.codex/auth.json 及 Windows 用户环境变量: OPENAI_API_KEY, OPENAI_BASE_URL"
        SetupComplete = "安装配置完成。"
        NextStep = "请从 Windows 开始菜单打开 ChatGPT 应用，进入顶部/侧边栏的 Codex 工作区开始使用。"
    }
    en = @{
        OkPrefix = "OK"
        WarnPrefix = "WARN"
        Title = "Codex App (ChatGPT Desktop) one-click setup for Windows"
        Intro = "OpenAI merged the Codex desktop app into the unified ChatGPT Desktop app (Chat / Work / Codex). This script installs the app (via winget MS Store or official offline MSIX fallback) and configures ~/.codex."
        AuthMenuTitle = "Choose how to use Codex App:"
        AuthMenuLogin = "1. ChatGPT login/subscription: no API key is written. Open ChatGPT from Start Menu, sign in, and switch to Codex."
        AuthMenuApiKey = "2. API key / relay key: writes ~/.codex/auth.json, ~/.codex/config.toml, and Windows user environment variables."
        AuthMenuPrompt = "Enter 1 or 2. Press Enter for 1"
        AuthInvalidChoice = "Invalid choice. Enter 1 or 2."
        UsingLogin = "Using ChatGPT login mode; no API key will be written."
        UsingApiKey = "Using API key / relay key mode."
        InstallApp = "Checking or installing Codex App (ChatGPT Windows Desktop)"
        AppAlready = "Detected installed ChatGPT/Codex Appx package: {0}"
        TryWingetStore = "Installing via winget (Microsoft Store ID: 9PLM9XGG6VKS)"
        WingetFallback = "winget / Microsoft Store unavailable; falling back to official OpenAI offline MSIX: {0}"
        AppInstalled = "Codex App (ChatGPT Desktop) is installed."
        ApiKeyPlaceholder = "API key is required."
        ApiKeyPrompt = "Paste the API key for Codex"
        ApiKeyRequired = "API key is required."
        BaseUrlMenuTitle = "Choose the API base URL Codex should use:"
        BaseUrlMenuOpenAI = "1. Official OpenAI API ({0})"
        BaseUrlMenuCustom = "2. Custom OpenAI-compatible URL for relays, proxies, or regional providers. Usually ends with /v1."
        BaseUrlMenuPrompt = "Enter 1 or 2. Press Enter for 1"
        BaseUrlCustomPrompt = "Enter the custom Base URL, for example https://example.com/v1"
        BaseUrlInvalidChoice = "Invalid choice. Enter 1 or 2."
        BaseUrlInvalidScheme = "Base URL must start with https://. Paste the HTTPS URL from your provider."
        BaseUrlInvalidChars = "Base URL contains whitespace, newlines, or shell metacharacters. Paste only the plain HTTPS URL."
        BaseUrlUsingOpenAI = "Using official OpenAI API: {0}"
        BaseUrlUsingCustom = "Using custom API base URL: {0}"
        BaseUrlCustomHint = "Make sure this is an OpenAI-compatible endpoint; many services require a /v1 suffix."
        BaseUrlRequired = "Custom Base URL is required."
        WriteConfig = "Writing shared Codex configuration"
        BaseUrlMissing = "BaseUrl is missing."
        ConfigBackup = "Existing file backed up: {0}"
        ConfigWritten = "Config written: {0}"
        EnvSet = "Wrote ~/.codex/auth.json and Windows user environment variables: OPENAI_API_KEY, OPENAI_BASE_URL"
        SetupComplete = "Setup complete."
        NextStep = "Open ChatGPT from the Windows Start Menu and switch to the Codex workspace."
    }
}

function T {
    param([string]$Key, [Parameter(ValueFromRemainingArguments = $true)][object[]]$Args)
    $template = $Messages[$Language][$Key]
    if ($null -eq $template) { throw "Missing message: $Language.$Key" }
    if ($Args -and $Args.Count -gt 0) { return [string]::Format($template, $Args) }
    return $template
}

function Write-Step { param([string]$Message) Write-Host ""; Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Ok { param([string]$Message) Write-Host ("{0}  {1}" -f (T "OkPrefix"), $Message) -ForegroundColor Green }
function Write-Warn { param([string]$Message) Write-Host ("{0} {1}" -f (T "WarnPrefix"), $Message) -ForegroundColor Yellow }

function Test-ValidBaseUrl {
    param([string]$Value)
    if (-not $Value.StartsWith("https://", [System.StringComparison]::OrdinalIgnoreCase)) {
        throw (T "BaseUrlInvalidScheme")
    }
    if ($Value -match '[\s"' + "'" + '`$;|&<>(){}\\]') {
        throw (T "BaseUrlInvalidChars")
    }
}

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-InstalledCodexDesktopApp {
    try {
        $pkg = Get-AppxPackage -ErrorAction SilentlyContinue | Where-Object {
            $_.Name -match "OpenAI\.ChatGPT-Desktop|OpenAI\.Codex"
        } | Select-Object -First 1
        return $pkg
    }
    catch {
        return $null
    }
}

function Install-CodexDesktopApp {
    Write-Step (T "InstallApp")
    $existing = Get-InstalledCodexDesktopApp
    if ($null -ne $existing) {
        Write-Ok (T "AppAlready" $existing.PackageFullName)
        return
    }

    $winget = Get-Command "winget" -ErrorAction SilentlyContinue
    if ($null -ne $winget) {
        Write-Step (T "TryWingetStore")
        $global:LASTEXITCODE = 0
        try {
            & winget install --id 9PLM9XGG6VKS -s msstore --accept-package-agreements --accept-source-agreements
            if ($LASTEXITCODE -eq 0) {
                Write-Ok (T "AppInstalled")
                return
            }
        }
        catch {}
    }

    $msixUrl = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { $MsixArm64Url } else { $MsixX64Url }
    Write-Warn (T "WingetFallback" $msixUrl)

    $tempDir = Join-Path $env:TEMP ("codex-app-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $tempDir | Out-Null
    try {
        $msixPath = Join-Path $tempDir "ChatGPT.msix"
        & curl.exe -fL $msixUrl -o $msixPath
        if ($LASTEXITCODE -ne 0) {
            Invoke-WebRequest -Uri $msixUrl -OutFile $msixPath
        }

        if (Test-IsAdmin) {
            $licensePath = Join-Path $tempDir "ChatGPT-License.xml"
            & curl.exe -fL $MsixLicenseUrl -o $licensePath
            if ($LASTEXITCODE -ne 0) {
                Invoke-WebRequest -Uri $MsixLicenseUrl -OutFile $licensePath
            }
            try {
                Add-AppxProvisionedPackage -Online -PackagePath $msixPath -LicensePath $licensePath -Regions all | Out-Null
            }
            catch {
                Add-AppxPackage -Path $msixPath
            }
        }
        else {
            Add-AppxPackage -Path $msixPath
        }
        Write-Ok (T "AppInstalled")
    }
    finally {
        Remove-Item -Recurse -Force $tempDir -ErrorAction SilentlyContinue
    }
}

function Resolve-AuthMode {
    if ($AuthMode -eq "login") { Write-Ok (T "UsingLogin"); return "login" }
    if ($AuthMode -eq "api-key") { Write-Ok (T "UsingApiKey"); return "api-key" }

    Write-Host ""
    Write-Host (T "AuthMenuTitle") -ForegroundColor Cyan
    Write-Host (T "AuthMenuLogin")
    Write-Host (T "AuthMenuApiKey")
    $choice = Read-Host (T "AuthMenuPrompt")
    if ([string]::IsNullOrWhiteSpace($choice) -or $choice -eq "1") { Write-Ok (T "UsingLogin"); return "login" }
    if ($choice -eq "2") { Write-Ok (T "UsingApiKey"); return "api-key" }
    throw (T "AuthInvalidChoice")
}

function Read-ApiKeyIfNeeded {
    if ($ApiKey) { return $ApiKey }
    Write-Warn (T "ApiKeyPlaceholder")
    $secure = Read-Host (T "ApiKeyPrompt") -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
    finally { if ($bstr -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) } }
    if ([string]::IsNullOrWhiteSpace($plain)) { throw (T "ApiKeyRequired") }
    return $plain
}

function Resolve-BaseUrl {
    if ($BaseUrl) {
        Test-ValidBaseUrl $BaseUrl
        Write-Ok (T "BaseUrlUsingCustom" $BaseUrl)
        Write-Warn (T "BaseUrlCustomHint")
        return $BaseUrl
    }
    if ($BaseUrlMode -eq "openai") { Write-Ok (T "BaseUrlUsingOpenAI" $OpenAIBaseUrl); return $OpenAIBaseUrl }
    if ($BaseUrlMode -eq "custom") {
        $customBaseUrl = Read-Host (T "BaseUrlCustomPrompt")
        if ([string]::IsNullOrWhiteSpace($customBaseUrl)) { throw (T "BaseUrlRequired") }
        Test-ValidBaseUrl $customBaseUrl
        Write-Ok (T "BaseUrlUsingCustom" $customBaseUrl)
        Write-Warn (T "BaseUrlCustomHint")
        return $customBaseUrl
    }

    Write-Host ""
    Write-Host (T "BaseUrlMenuTitle") -ForegroundColor Cyan
    Write-Host (T "BaseUrlMenuOpenAI" $OpenAIBaseUrl)
    Write-Host (T "BaseUrlMenuCustom")
    $choice = Read-Host (T "BaseUrlMenuPrompt")
    if ([string]::IsNullOrWhiteSpace($choice) -or $choice -eq "1") { Write-Ok (T "BaseUrlUsingOpenAI" $OpenAIBaseUrl); return $OpenAIBaseUrl }
    if ($choice -eq "2") {
        $customBaseUrl = Read-Host (T "BaseUrlCustomPrompt")
        if ([string]::IsNullOrWhiteSpace($customBaseUrl)) { throw (T "BaseUrlRequired") }
        Test-ValidBaseUrl $customBaseUrl
        Write-Ok (T "BaseUrlUsingCustom" $customBaseUrl)
        Write-Warn (T "BaseUrlCustomHint")
        return $customBaseUrl
    }
    throw (T "BaseUrlInvalidChoice")
}

function Escape-TomlString {
    param([string]$Value)
    return $Value.Replace('\', '\\').Replace('"', '\"')
}

function Write-CodexConfig {
    param([string]$FinalAuthMode, [string]$FinalApiKey, [string]$FinalBaseUrl)

    Write-Step (T "WriteConfig")
    $codexHome = Join-Path $env:USERPROFILE ".codex"
    New-Item -ItemType Directory -Force -Path $codexHome | Out-Null

    $configPath = Join-Path $codexHome "config.toml"
    if (Test-Path $configPath) {
        $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $bak = "$configPath.bak-$stamp"
        Copy-Item $configPath $bak -Force
        Write-Ok (T "ConfigBackup" $bak)
    }

    $modelLine = ""
    if (-not [string]::IsNullOrWhiteSpace($Model)) {
        $escapedModel = Escape-TomlString $Model
        $modelLine = "model = `"$escapedModel`"`r`n"
    }

    if ($FinalAuthMode -eq "login") {
        $config = @"
${modelLine}model_reasoning_effort = "$ReasoningEffort"
approval_policy = "on-request"
sandbox_mode = "workspace-write"

[windows]
sandbox = "$WindowsSandbox"
"@
        Set-Content -Path $configPath -Value $config -Encoding UTF8
        Write-Ok (T "ConfigWritten" $configPath)
        return
    }

    if ([string]::IsNullOrWhiteSpace($FinalBaseUrl)) { throw (T "BaseUrlMissing") }

    $authJsonPath = Join-Path $codexHome "auth.json"
    if (Test-Path $authJsonPath) {
        $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
        $authBak = "$authJsonPath.bak-$stamp"
        Copy-Item $authJsonPath $authBak -Force
        Write-Ok (T "ConfigBackup" $authBak)
    }
    $authObj = [ordered]@{ OPENAI_API_KEY = $FinalApiKey }
    Set-Content -Path $authJsonPath -Value ($authObj | ConvertTo-Json) -Encoding UTF8

    $providerId = "oneclick_openai_compatible"
    $escapedBaseUrl = Escape-TomlString $FinalBaseUrl
    $config = @"
${modelLine}model_provider = "$providerId"
model_reasoning_effort = "$ReasoningEffort"
approval_policy = "on-request"
sandbox_mode = "workspace-write"
cli_auth_credentials_store = "file"

[windows]
sandbox = "$WindowsSandbox"

[model_providers.$providerId]
name = "One-click OpenAI-compatible provider"
base_url = "$escapedBaseUrl"
env_key = "OPENAI_API_KEY"
wire_api = "responses"
"@
    Set-Content -Path $configPath -Value $config -Encoding UTF8

    [Environment]::SetEnvironmentVariable("OPENAI_API_KEY", $FinalApiKey, "User")
    [Environment]::SetEnvironmentVariable("OPENAI_BASE_URL", $FinalBaseUrl, "User")
    $env:OPENAI_API_KEY = $FinalApiKey
    $env:OPENAI_BASE_URL = $FinalBaseUrl

    Write-Ok (T "ConfigWritten" $configPath)
    Write-Ok (T "EnvSet")
}

Write-Host (T "Title") -ForegroundColor White
Write-Host (T "Intro")

$finalAuthMode = Resolve-AuthMode
if ($finalAuthMode -eq "api-key") {
    $finalBaseUrl = Resolve-BaseUrl
    $finalApiKey = Read-ApiKeyIfNeeded
}
Install-CodexDesktopApp
Write-CodexConfig -FinalAuthMode $finalAuthMode -FinalApiKey $finalApiKey -FinalBaseUrl $finalBaseUrl

Write-Host ""
Write-Host (T "SetupComplete") -ForegroundColor Green
Write-Host (T "NextStep") -ForegroundColor White
