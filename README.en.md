# AI 安装站 · ai-installer

> One-line install for Codex and Claude Code (**CLI Terminal & Desktop App editions**). Beginner-friendly — running in one line.
>
> 🌐 Full guide, edition switcher, and FAQ: <https://install.liangai.org>
>
> 🇨🇳 [中文](./README.md)

Supported tools & editions:

- **OpenAI Codex CLI** (via official standalone installer — zero Node.js dependency)
- **OpenAI Codex App (ChatGPT Desktop)** (unified desktop app with `Chat / Work / Codex` workspaces, offline MSIX/DMG fallback, Linux deb/rpm/Arch packages, and shared `~/.codex` config)
- **Anthropic Claude Code CLI** (via official native installer + CC Switch manager — zero Node.js dependency)
- **Anthropic Claude Code Desktop (Claude Desktop)** (official desktop app with built-in visual `Code` tab + CC Switch for one-click 3P gateway & model mapping)

Supported auth methods (interactive prompt at runtime):

- Official login / subscription
- Official API key (OpenAI / Anthropic)
- Gateway / proxy token with custom Base URL (OpenAI-compatible / Claude-compatible)

---

## Windows

### Codex CLI (Terminal)

```cmd
curl.exe -fL https://install.liangai.org/codex.cmd -o "%TEMP%\codex.cmd" && "%TEMP%\codex.cmd"
```

SHA256: `aebc8df3576c6a2000fdb1d2a162baa0a50b0cbfecc07e2e26413c60ea6eea4d`

### Claude Code (Terminal)

```cmd
curl.exe -fL https://install.liangai.org/claude-code.cmd -o "%TEMP%\claude-code.cmd" && "%TEMP%\claude-code.cmd"
```

SHA256: `aa337e3550d808957fdd1d6d44ea6ecd5fe75d9f891a6219b6fc97b2648f47b6`

### Windows Desktop Apps (Switch to "Desktop App" on install.liangai.org to copy)

| Desktop App | Short Path on Site | SHA256 |
| --- | --- | --- |
| Codex App (ChatGPT Desktop) | `/codex-app.cmd` (`windows/install-codex-app.cmd`) | `a1b2059bc9cc7280a7e13a1f8c9d4c77570856282cd4cf4c8459f7750fd40123` |
| Claude Code Desktop (Claude Desktop + CC Switch) | `/claude-desktop.cmd` (`windows/install-claude-desktop.cmd`) | `a6ef0314618243dc5cfb87c5fee4ab910cc28e43b968900478489ad2f756733b` |

[👉 Details and FAQ (install.liangai.org/?os=win)](https://install.liangai.org/?os=win)

---

## macOS

### Codex CLI (Terminal)

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-macos.sh)"
```

SHA256: `f353767e2f4f281f58229ebe96eea55f4f066b88587f7302552621efbc5c2f1b`

### Claude Code (Terminal)

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-macos.sh)"
```

SHA256: `efd029f86f0abaf996711e37828ffd27ef089d01d838bf870bacf4030692cd29`

### macOS Desktop Apps (Switch to "Desktop App" on install.liangai.org to copy)

| Desktop App | Short Path on Site | SHA256 |
| --- | --- | --- |
| Codex App (`ChatGPT.app`) | `/codex-app-macos.sh` (`macos/install-codex-app.sh`) | `616786ba0028140d64a501128db04bd825d3796534bba75b90b34af923cc13af` |
| Claude Code Desktop (`Claude.app` + CC Switch) | `/claude-desktop-macos.sh` (`macos/install-claude-desktop.sh`) | `73b7de6128acfe1c196c570c9a9400abac25e410c7ba56d0ccda3f39eedeebbb` |

[👉 Details and FAQ (install.liangai.org/?os=mac)](https://install.liangai.org/?os=mac)

---

## Linux

### Codex CLI (Terminal)

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-linux.sh)"
```

SHA256: `0d2a41c136b0733230fc8ce717a97b2d325799eb9cd825397be3cc4e2d01baf3`

### Claude Code (Terminal)

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-linux.sh)"
```

SHA256: `a76d8e5e65e33d5fa131a9426046622b86e681a354705c347c19226eff41d064`

### Linux Desktop Apps (Switch to "Desktop App" on install.liangai.org to copy)

| Desktop App | Short Path on Site | SHA256 |
| --- | --- | --- |
| Codex App (Linux Preview · Ubuntu / Debian / Fedora / Arch) | `/codex-app-linux.sh` (`linux/install-codex-app.sh`) | `ce431c56523a55d56534cc7672ffda4c165f34151522f1e75c95bc8189500ffb` |
| Claude Code Desktop (Linux Beta · Ubuntu 22.04+ / Debian 12+) | `/claude-desktop-linux.sh` (`linux/install-claude-desktop.sh`) | `6992a34dad9a34da820fa0a477c85f7c069f1ff204ede27946f40ca9c2ffa073` |

[👉 Details and FAQ (install.liangai.org/?os=linux)](https://install.liangai.org/?os=linux)

---

## FAQ

### `codex` / `claude` command not found after install?

- **Windows**: close the current terminal and open a **new** CMD or PowerShell window so the updated PATH takes effect.
- **macOS**: close the current Terminal and open a new one, or run `source ~/.zshrc`.
- **Linux**: open a new terminal, or run `source ~/.bashrc` / `source ~/.zshrc`.
- **Desktop Apps**: launch `ChatGPT` (switch to the `Codex` workspace) or `Claude` (click the `Code` tab) from Applications / Start Menu.

### How do I use a custom API key or gateway in Claude Desktop?

Claude Desktop does not read `ANTHROPIC_BASE_URL` from `~/.claude/settings.json`; instead, it uses its dedicated 3P configuration directory (`Claude-3p/configLibrary/`):

1. Our desktop script installs **CC Switch** alongside Claude Desktop and writes your credentials to `~/.claude/settings.json`.
2. **Before signing into a free claude.ai account**, open **CC Switch** → switch to the **`Claude Desktop`** panel → import and enable your provider from Claude Code (supports non-Claude model mapping); or use `Help -> Troubleshooting -> Enable Developer Mode` → `Developer -> Configure Third-Party Inference` inside Claude Desktop.
3. Relaunch Claude Desktop into 3P mode and open the `Code` tab.

### Which Linux distributions are supported for Desktop Apps?

- **Codex App (ChatGPT Linux Preview)**: Ubuntu 24.04+ / Debian 13 (`.deb`), Fedora 43+ (`.rpm`), and Arch Linux (`install-arch.sh`).
- **Claude Desktop Linux Beta**: Anthropic's signed APT repository currently supports **Ubuntu 22.04+ and Debian 12+** (`amd64` / `arm64`; launch `claude-desktop` as a non-root desktop user). For other distros or headless servers, use the CLI installers.

### Do I need Node.js or Git installed beforehand?

- **No Node.js required**: Both Codex and Claude Code (CLI and Desktop) use official standalone native packages.
- **Git for Windows**: Optional for Windows Claude Code (it falls back to its built-in PowerShell tool when Git Bash is absent). Our Windows scripts auto-install Git for Windows when `winget` is available for full Bash tool & hook support.

### How do I fill in the gateway/proxy Base URL?

When the script asks "choose API endpoint", pick `2` (custom Base URL):

- **Codex / OpenAI-compatible**: usually ends with `/v1`. e.g. `https://example.com/v1`.
- **Claude Code / Claude-compatible**: usually **do not** append `/v1`. e.g. `https://example.com`.

### How do I verify the script wasn't tampered with?

After download:

- **Windows**: `certutil -hashfile codex.cmd SHA256`
- **macOS / Linux**: `shasum -a 256 codex-macos.sh`

Compare with the SHA256 listed above. If they match, the script is intact.

### How do I uninstall?

**Codex CLI & Codex App**:
- CLI standalone install:
  - macOS / Linux: `rm -f ~/.local/bin/codex ~/.local/bin/codex-code-mode-host && rm -rf ~/.codex/packages/standalone`
  - Windows (PowerShell): `Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Programs\OpenAI\Codex", "$env:USERPROFILE\.codex\packages\standalone" -ErrorAction SilentlyContinue`
- Codex App Desktop:
  - macOS: `brew uninstall --cask chatgpt` or remove `/Applications/ChatGPT.app`
  - Windows: Uninstall `ChatGPT` in Installed Apps (or `Get-AppxPackage *OpenAI.ChatGPT-Desktop* | Remove-AppxPackage`)
  - Linux: `sudo apt remove chatgpt` / `sudo dnf remove chatgpt` / `sudo pacman -R chatgpt`

**Claude Code CLI & Claude Desktop**:
- CLI native install:
  - macOS / Linux: `rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude`
  - Windows (PowerShell): `Remove-Item -Force "$env:USERPROFILE\.local\bin\claude.exe" -ErrorAction SilentlyContinue; Remove-Item -Recurse -Force "$env:USERPROFILE\.local\share\claude" -ErrorAction SilentlyContinue`
- Claude Desktop:
  - macOS: `brew uninstall --cask claude` or remove `/Applications/Claude.app`
  - Windows: `winget uninstall Anthropic.Claude` (or `"%LOCALAPPDATA%\AnthropicClaude\Update.exe" --uninstall -s`)
  - Linux: `sudo apt remove claude-desktop && sudo rm -f /etc/apt/sources.list.d/claude-desktop.list`
- CC Switch: `brew uninstall --cask cc-switch` or remove `CC Switch.app` on macOS; delete `%LOCALAPPDATA%\Programs\CCSwitch` on Windows; uninstall `cc-switch` package or delete `~/.local/bin/cc-switch.AppImage` on Linux.

### Where to report bugs?

GitHub Issues: <https://github.com/Liang-HZ/ai-installer/issues>

Please include:

- OS version and edition (CLI / Desktop)
- The last 5–10 lines of script output (**do not paste your key/token**)
- The auth mode you selected

[More FAQs → install.liangai.org/#faq](https://install.liangai.org/#faq)

---

## Security Notes

- **No keys or tokens baked in**: the script asks you to enter them at runtime.
- **No API forwarding**: this repo and install.liangai.org do **not** proxy any API request. All requests go directly to the API endpoint you chose.
- **SHA256 published**: hashes for all 12 entrypoint scripts are listed in this README and on install.liangai.org.
- **Full source in this repo**: every line is yours to inspect.

---

## Follow the maker

- Xiaohongshu (rednote): `@AI动不动就超限` ([profile](https://xhslink.com/m/AxR4QhwEOBP))
- WeChat Official Account: `AI动不动就超限`

Updates and field notes are posted to both platforms.

## License

[MIT](./LICENSE) © 2026 Liang-HZ
