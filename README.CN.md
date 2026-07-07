# 🦞 Zero11

![License](https://img.shields.io/badge/License-MIT-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Windows%2011-blue)

**零废件 Win11 构建脚本 · 纯脚本分发 · AI 就绪**

Zero11 是一套纯脚本工具，用于从官方 Win11 ISO 构建干净的专业版镜像——
砍掉 Copilot / Xbox / OneDrive / 便签等，集成开发工具 + OpenClaw AI，
预置飞书/企微（国内模板）或 Discord/Slack（国际模板）接入钩子。

> **零二进制。** 不发 ISO、不发 EXE，EULA 安全。

## ✨ 特性

- 🚫 **零废件**：砍 Copilot、Xbox、OneDrive、便签等
- 🛠️ **开发就绪**：Git（winget 主 + 清华镜像备）、Node.js、VSCode、OpenClaw、OpenCode
- 🤖 **AI 原生**：OpenClaw 预置，国内飞书/企微、国际 Discord/Slack
- 🔒 **校验安全**：每个下载 SHA256 校验，不被劫持
- 🌏 **双模板**：`Urls.template.cn.txt` / `Urls.template.intl.txt`

## 🚀 快速开始

```bash
git clone https://gitcode.net/yourname/Zero11.git
cd Zero11/src
# 复制模板为 Urls.txt，填 Hash
cp Urls.template.cn.txt Urls.txt   # 国内用户
```

编辑 `Urls.txt`，填入你本地下好的安装包 SHA256（PowerShell 里 `Get-FileHash 文件名.exe -Algorithm SHA256`）。

**管理员 PowerShell** 运行：

```powershell
.\Build.ps1
```

输出 ISO：`D:\Win11_Pro_Custom.iso`

## 📂 结构

```
Zero11/
├── src/                      # 脚本 + 模板
├── guides/                   # OpenClaw 接入指南
```

## 🌐 Upstream

国际用户 / 源码主仓：https://github.com/yourname/Zero11

## ⚠️ 声明

- 需自备正版 Win11 专业版 ISO。
- 所有软件链接指向官方源，本项目不托管任何二进制。
- 配置第三方 IM 时请遵守所在地法律法规，本项目不支持任何违规软件配置。
- 因合规限制，部分地域受限软件不予支持。

## 📜 License

MIT.
