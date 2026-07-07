# 🦞 Zero11

![License](https://img.shields.io/badge/License-MIT-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Windows%2011-blue)

**The zero-junk Windows 11 builder.** Script-only, AI-ready.

Zero11 is a script-only toolkit to forge a clean Windows 11 Pro image.
Strips Copilot / Xbox / OneDrive / bloatware, integrates dev tools + OpenClaw AI.
Supports both CN (Feishu/WeCom) and INT (Discord/Slack) IM wiring.

> **Zero binaries.** No ISO, no EXE, no EULA violation. Just automation.

## ✨ Features

- 🚫 **Zero Bloat**: Removes Copilot, Xbox, OneDrive, sticky notes, etc.
- 🛠️ **Dev Ready**: Git (winget + Tsinghua mirror fallback), Node.js, VSCode, OpenClaw, OpenCode.
- 🤖 **AI Native**: Pre-wired for [OpenClaw](https://openclaw.ai) — CN build (Feishu/WeCom), INT build (Discord/Slack).
- 🔒 **Secure**: SHA256 checksum on every download. No repackaged binaries.
- 🌏 **Dual templates**: `Urls.template.cn.txt` / `Urls.template.intl.txt`.

## 🚀 Quick Start

```bash
git clone https://github.com/yourname/Zero11.git
cd Zero11/src
# copy a template as Urls.txt, fill hashes
cp Urls.template.cn.txt Urls.txt   # CN user
# cp Urls.template.intl.txt Urls.txt   # INT user
```

Edit `Urls.txt` (paste download URLs + SHA256 from your local installs).

Then as **Admin**:

```powershell
.\Build.ps1
```

Output ISO: `D:\Win11_Pro_Custom.iso`

## 📂 Structure

```
Zero11/
├── src/                     # PowerShell scripts + templates
│   ├── Build.ps1
│   ├── Get-Software.ps1
│   ├── Urls.template.cn.txt
│   └── Urls.template.intl.txt
├── guides/
│   ├── OpenClaw-Setup.cn.md
│   └── OpenClaw-Setup.intl.md
```

## 🇨🇳 CN Mirror

国内用户（GitHub 抖时）：https://gitcode.net/yourname/Zero11  
Release zip 境内直下。

## ⚠️ Disclaimer

- You must provide your own legal Windows 11 ISO.
- All software links point to official sources. No binaries hosted here.
- User is responsible for local compliance when configuring 3rd-party IMs.
- Due to compliance restrictions, support for certain region-restricted software is not provided.

## 📜 License

MIT.
