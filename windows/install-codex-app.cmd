@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

set "MODEL=%CODEX_INSTALLER_MODEL%"
set "REASONING_EFFORT=high"
if not "%CODEX_INSTALLER_REASONING_EFFORT%"=="" set "REASONING_EFFORT=%CODEX_INSTALLER_REASONING_EFFORT%"
set "OPENAI_BASE_URL=https://api.openai.com/v1"
set "MSIX_X64_URL=https://persistent.oaistatic.com/codex-app-prod/ChatGPT-x64.msix"
set "MSIX_ARM64_URL=https://persistent.oaistatic.com/codex-app-prod/ChatGPT-arm64.msix"
set "MSIX_LICENSE_URL=https://persistent.oaistatic.com/codex-app-prod/ChatGPT-License.xml"
set "STATUS_FILE=%TEMP%\liangai-codex-app-progress.html"

call :status "等待用户选择" "请选择 ChatGPT 官方登录或 API key / 中转站模式。"
start "" "%STATUS_FILE%"

echo Windows 版 Codex App（ChatGPT 桌面版）一键安装配置
echo OpenAI 已将 Codex 桌面端整合进新版 ChatGPT 桌面应用（含 Chat / Work / Codex 工作区）。
echo 此脚本会安装桌面应用（优先 winget Microsoft Store 源，失败自动回退官方离线 MSIX），并写入 %%USERPROFILE%%\.codex 配置。
echo.
echo 请选择 Codex App 的使用方式：
echo 1. ChatGPT 官方登录/订阅：不写 API key，安装后从开始菜单打开 ChatGPT 登录并切换到 Codex。
echo 2. API key / 中转站 key：写入 auth.json、config.toml 与 Windows 用户环境变量。
set /p AUTH_CHOICE=请输入 1 或 2，直接回车默认选择 1: 
if "%AUTH_CHOICE%"=="" set "AUTH_CHOICE=1"
if not "%AUTH_CHOICE%"=="1" if not "%AUTH_CHOICE%"=="2" (
  echo 无效选择。
  exit /b 1
)

if "%AUTH_CHOICE%"=="2" (
  echo.
  set /p FINAL_API_KEY=请粘贴 OpenAI API key 或中转站 key（CMD 中会明文显示）: 
  if "!FINAL_API_KEY!"=="" (
    echo 选择 API key 模式时，key 不能为空。只填写 Base URL 无法认证。
    exit /b 1
  )
  echo.
  echo 请选择 API 服务地址：
  echo 1. OpenAI 官方 API（%OPENAI_BASE_URL%）
  echo 2. 自定义 OpenAI-compatible Base URL：适合中转站、反代、国内模型服务等，通常以 /v1 结尾。
  set /p BASE_CHOICE=请输入 1 或 2，直接回车默认选择 1: 
  if "!BASE_CHOICE!"=="" set "BASE_CHOICE=1"
  if "!BASE_CHOICE!"=="1" (
    set "FINAL_BASE_URL=%OPENAI_BASE_URL%"
  ) else if "!BASE_CHOICE!"=="2" (
    set /p FINAL_BASE_URL=请输入自定义 Base URL（例如 https://example.com/v1）: 
    if "!FINAL_BASE_URL!"=="" (
      echo Base URL 不能为空。
      exit /b 1
    )
    if /i not "!FINAL_BASE_URL:~0,8!"=="https://" (
      echo Base URL 必须以 https:// 开头。请复制服务商提供的 HTTPS 地址。
      exit /b 1
    )
  ) else (
    echo 无效选择。
    exit /b 1
  )
)

echo.
echo ==^> 检查或安装 Codex App（ChatGPT Windows 桌面应用）
call :status "安装 Codex App" "正在通过 winget 或 OpenAI 官方离线 MSIX 安装 ChatGPT 桌面应用。"
set "APP_READY=0"
where winget >nul 2>nul
if not errorlevel 1 (
  echo 正在尝试通过 winget（Microsoft Store ID: 9PLM9XGG6VKS）安装...
  winget install --id 9PLM9XGG6VKS -s msstore --accept-package-agreements --accept-source-agreements
  if not errorlevel 1 set "APP_READY=1"
)

if "%APP_READY%"=="0" (
  set "MSIX_URL=%MSIX_X64_URL%"
  if /i "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "MSIX_URL=%MSIX_ARM64_URL%"
  echo winget / Microsoft Store 未能完成安装，自动回退下载 OpenAI 官方离线 MSIX: !MSIX_URL!
  call :status "下载官方离线 MSIX" "正在从 OpenAI 官方源下载 ChatGPT.msix（体积约 1GB，请耐心等待）。"
  set "TMP_APP_DIR=%TEMP%\codex-app-%RANDOM%%RANDOM%"
  mkdir "!TMP_APP_DIR!" >nul
  curl.exe -fL "!MSIX_URL!" -o "!TMP_APP_DIR!\ChatGPT.msix"
  if errorlevel 1 (
    call :status "安装失败" "官方离线 MSIX 下载失败，请检查网络连接。"
    echo 官方离线 MSIX 下载失败。
    exit /b 1
  )
  curl.exe -fL "%MSIX_LICENSE_URL%" -o "!TMP_APP_DIR!\ChatGPT-License.xml" >nul 2>nul
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='!TMP_APP_DIR!\ChatGPT.msix'; $l='!TMP_APP_DIR!\ChatGPT-License.xml'; $isAdmin=([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator); if($isAdmin -and (Test-Path $l)){ try { Add-AppxProvisionedPackage -Online -PackagePath $p -LicensePath $l -Regions all | Out-Null } catch { Add-AppxPackage -Path $p } } else { Add-AppxPackage -Path $p }"
  if errorlevel 1 (
    call :status "安装失败" "ChatGPT.msix 部署失败，请右键以管理员身份运行后重试。"
    echo ChatGPT.msix 部署失败。
    exit /b 1
  )
  rmdir /s /q "!TMP_APP_DIR!" >nul 2>nul
)

echo.
echo ==^> 写入 Codex 桌面与 CLI 共享配置
call :status "写入配置" "正在写入 %USERPROFILE%\.codex\config.toml。"
set "CODEX_HOME=%USERPROFILE%\.codex"
if not exist "%CODEX_HOME%" mkdir "%CODEX_HOME%"
set "CONFIG_PATH=%CODEX_HOME%\config.toml"
if exist "%CONFIG_PATH%" (
  copy "%CONFIG_PATH%" "%CONFIG_PATH%.bak-%DATE:/=-%-%TIME::=-%" >nul
)

type nul > "%CONFIG_PATH%"
if not "%MODEL%"=="" (
  >> "%CONFIG_PATH%" echo model = "%MODEL%"
)

if "%AUTH_CHOICE%"=="1" (
  >> "%CONFIG_PATH%" echo model_reasoning_effort = "%REASONING_EFFORT%"
  >> "%CONFIG_PATH%" echo approval_policy = "on-request"
  >> "%CONFIG_PATH%" echo sandbox_mode = "workspace-write"
  >> "%CONFIG_PATH%" echo.
  >> "%CONFIG_PATH%" echo [windows]
  >> "%CONFIG_PATH%" echo sandbox = "elevated"
) else (
  setx OPENAI_API_KEY "!FINAL_API_KEY!" >nul
  setx OPENAI_BASE_URL "!FINAL_BASE_URL!" >nul
  set "AUTH_JSON=%CODEX_HOME%\auth.json"
  if exist "!AUTH_JSON!" copy "!AUTH_JSON!" "!AUTH_JSON!.bak-%DATE:/=-%-%TIME::=-%" >nul
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$k=$env:FINAL_API_KEY; $o=[ordered]@{OPENAI_API_KEY=$k}; Set-Content -Path '%CODEX_HOME%\auth.json' -Value ($o | ConvertTo-Json) -Encoding UTF8"
  >> "%CONFIG_PATH%" echo model_provider = "oneclick_openai_compatible"
  >> "%CONFIG_PATH%" echo model_reasoning_effort = "%REASONING_EFFORT%"
  >> "%CONFIG_PATH%" echo approval_policy = "on-request"
  >> "%CONFIG_PATH%" echo sandbox_mode = "workspace-write"
  >> "%CONFIG_PATH%" echo cli_auth_credentials_store = "file"
  >> "%CONFIG_PATH%" echo.
  >> "%CONFIG_PATH%" echo [windows]
  >> "%CONFIG_PATH%" echo sandbox = "elevated"
  >> "%CONFIG_PATH%" echo.
  >> "%CONFIG_PATH%" echo [model_providers.oneclick_openai_compatible]
  >> "%CONFIG_PATH%" echo name = "One-click OpenAI-compatible provider"
  >> "%CONFIG_PATH%" echo base_url = "!FINAL_BASE_URL!"
  >> "%CONFIG_PATH%" echo env_key = "OPENAI_API_KEY"
  >> "%CONFIG_PATH%" echo wire_api = "responses"
)

echo.
call :status "安装完成" "Codex App（ChatGPT 桌面应用）与配置已就绪。请从开始菜单打开 ChatGPT 并切换到 Codex 工作区。"
echo 安装配置完成！请从 Windows 开始菜单打开 ChatGPT 应用，并切换到顶部/侧边栏的 Codex 工作区开始使用。
exit /b 0

:status
set "STATUS_TITLE=%~1"
set "STATUS_DETAIL=%~2"
> "%STATUS_FILE%" echo ^<!doctype html^>
>> "%STATUS_FILE%" echo ^<html lang="zh-CN"^>^<head^>^<meta charset="utf-8"^>^<meta http-equiv="refresh" content="2"^>^<meta name="viewport" content="width=device-width, initial-scale=1"^>^<title^>Codex App 安装进度^</title^>
>> "%STATUS_FILE%" echo ^<style^>body{margin:0;font-family:Segoe UI,Microsoft YaHei,sans-serif;background:#f6f7f9;color:#1e252e}.box{max-width:760px;margin:56px auto;padding:28px;background:#fff;border:1px solid #d9e0e8;border-radius:8px}.eyebrow{color:#147d64;font-weight:700;font-size:13px}h1{margin:10px 0 16px;font-size:32px}.detail{line-height:1.7;color:#596575}.bar{height:10px;background:#e8eef4;border-radius:99px;overflow:hidden;margin-top:24px}.bar span{display:block;width:68%;height:100%;background:#147d64}.hint{margin-top:20px;font-size:13px;color:#596575}code{background:#eef2f6;padding:2px 5px;border-radius:4px}^</style^>
>> "%STATUS_FILE%" echo ^</head^>^<body^>^<main class="box"^>^<div class="eyebrow"^>Codex App Windows CMD Installer^</div^>^<h1^>%STATUS_TITLE%^</h1^>^<p class="detail"^>%STATUS_DETAIL%^</p^>^<div class="bar"^>^<span^>^</span^>^</div^>^<p class="hint"^>安装完成后可从 Windows 开始菜单打开 ^<code^>ChatGPT^</code^> 并切换到 ^<code^>Codex^</code^> 工作区。^</p^>^</main^>^</body^>^</html^>
exit /b 0
