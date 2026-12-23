# AI 安装站 · ai-installer

> One-line install for Codex and Claude Code. Beginner-friendly — running in 30 seconds.
>
> 🌐 Full guide and FAQ: <https://install.liangai.org>
>
> 🇨🇳 [中文](./README.md)

Supported tools:

- **OpenAI Codex CLI** (via official standalone installer — zero Node.js dependency)
- **Anthropic Claude Code** (via official native installer + CC Switch manager — zero Node.js dependency)

Supported auth methods (you pick at install time):

- Official login / subscription
- Official API key (OpenAI / Anthropic)
- Gateway / proxy token with custom Base URL (OpenAI-compatible / Claude-compatible)

---

## Windows

### Codex CLI

```cmd
curl.exe -fL https://install.liangai.org/codex.cmd -o "%TEMP%\codex.cmd" && "%TEMP%\codex.cmd"
```

SHA256: `aebc8df3576c6a2000fdb1d2a162baa0a50b0cbfecc07e2e26413c60ea6eea4d`

### Claude Code

```cmd
curl.exe -fL https://install.liangai.org/claude-code.cmd -o "%TEMP%\claude-code.cmd" && "%TEMP%\claude-code.cmd"
```

SHA256: `aa337e3550d808957fdd1d6d44ea6ecd5fe75d9f891a6219b6fc97b2648f47b6`

[👉 Details and FAQ (install.liangai.org/?os=win)](https://install.liangai.org/?os=win)

---

## macOS

### Codex CLI

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-macos.sh)"
```

SHA256: `f353767e2f4f281f58229ebe96eea55f4f066b88587f7302552621efbc5c2f1b`

### Claude Code

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-macos.sh)"
```

SHA256: `efd029f86f0abaf996711e37828ffd27ef089d01d838bf870bacf4030692cd29`

[👉 Details and FAQ (install.liangai.org/?os=mac)](https://install.liangai.org/?os=mac)

---

## Linux

### Codex CLI

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/codex-linux.sh)"
```

SHA256: `0d2a41c136b0733230fc8ce717a97b2d325799eb9cd825397be3cc4e2d01baf3`

### Claude Code

```bash
/bin/bash -c "$(curl -fsSL https://install.liangai.org/claude-code-linux.sh)"
```

SHA256: `a76d8e5e65e33d5fa131a9426046622b86e681a354705c347c19226eff41d064`

[👉 Details and FAQ (install.liangai.org/?os=linux)](https://install.liangai.org/?os=linux)

---

## FAQ

### `codex` / `claude` command not found after install?

- **Windows**: close the current terminal and open a **new** CMD or PowerShell window. The PATH the script wrote only takes effect in new processes.
- **macOS**: close the current Terminal and open a new one, or run `source ~/.zshrc`.
- **Linux**: open a new terminal, or run `source ~/.bashrc` / `source ~/.zshrc`.

### Do I need Node.js or Git installed beforehand?

- **No Node.js required**: Both Codex and Claude Code use official standalone native binary installers.
- **Git for Windows**: Optional for native Windows Claude Code (it falls back to its built-in PowerShell tool when Git Bash is absent). Our Windows script still auto-installs Git for Windows when `winget` is available for full Bash tool support, without aborting setup if `winget` is missing.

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

**Codex**:
- Official standalone install (default):
  - macOS / Linux: `rm -f ~/.local/bin/codex ~/.local/bin/codex-code-mode-host && rm -rf ~/.codex/packages/standalone`
  - Windows (PowerShell): `Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Programs\OpenAI\Codex", "$env:USERPROFILE\.codex\packages\standalone" -ErrorAction SilentlyContinue`
- Package manager installs: `brew uninstall --cask codex` or `npm uninstall -g @openai/codex`

**Claude Code**:
- Official native install (default):
  - macOS / Linux: `rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude`
  - Windows (PowerShell): `Remove-Item -Force "$env:USERPROFILE\.local\bin\claude.exe" -ErrorAction SilentlyContinue; Remove-Item -Recurse -Force "$env:USERPROFILE\.local\share\claude" -ErrorAction SilentlyContinue`
- Package manager installs: `brew uninstall --cask claude-code`, `winget uninstall Anthropic.ClaudeCode`, or `npm uninstall -g @anthropic-ai/claude-code`
- CC Switch: `brew uninstall --cask cc-switch` or drag `CC Switch.app` to Trash on macOS; delete `%LOCALAPPDATA%\Programs\CCSwitch` on Windows; uninstall the `cc-switch` deb/rpm package or delete `~/.local/bin/cc-switch.AppImage` on Linux.

### Where to report bugs?

GitHub Issues: <https://github.com/Liang-HZ/ai-installer/issues>

Please include:

- OS version
- The last 5–10 lines of script output (**do not paste your key/token**)
- The auth mode you selected

[More FAQs → install.liangai.org/#faq](https://install.liangai.org/#faq)

---

## Security Notes

- **No keys or tokens baked in**: the script asks you to enter them at runtime.
- **No API forwarding**: this repo and install.liangai.org do **not** proxy any API request. All requests go directly to the API endpoint you chose.
- **SHA256 published**: all hashes are listed in this README and on install.liangai.org.
- **Full source in this repo**: every line is yours to inspect.

---

## Follow the maker

- Xiaohongshu (rednote): `@AI动不动就超限` ([profile](https://xhslink.com/m/AxR4QhwEOBP))
- WeChat Official Account: `AI动不动就超限`

Updates and field notes are posted to both platforms.

## License

[MIT](./LICENSE) © 2026 Liang-HZ
