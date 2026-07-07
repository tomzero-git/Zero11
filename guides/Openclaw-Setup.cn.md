# 🦞 OpenClaw 飞书 / 企微接入（国内）

装完进桌面，OpenClaw 已 `npm i -g openclaw@latest`，daemon 也装好了。
飞书/企微/Discord/Slack 全走 **WebSocket 长连接**，OpenClaw gateway 主动建连，**无需公网 IP、无需 ngrok、无需 Webhook 地址**[1,11](@ref)。

## 1. init

```powershell
openclaw init
```

- 语言：中文
- 模型：Copilot（省 API 费）或 Claude
- 装 daemon：`openclaw onboard --install-daemon`
- 启动 gateway：`openclaw gateway`（daemon 模式下 `openclaw start` 也行）

## 2. 飞书（Feishu）

1. 飞书开放平台 → 企业自建应用 → 记 `App ID`（cli_xxx）和 `App Secret`
2. 权限管理勾：`im:message`、`im:message:send_as_bot`、`im:chat:readonly`
3. 事件订阅 → **选「使用长连接接收事件」**（WebSocket 模式，非 HTTP）→ 加 `im.message.receive_v1`
4. 版本管理 → 发布（必须发布才收得到消息）
5. PowerShell：`openclaw channels add feishu` → 填 App ID / App Secret
6. 群里 @机器人 "今天 GitHub 有啥热门 AI 项目"

> 💡 Lark（飞书国际版）同协议，配置时 `domain: "lark"`，其余步骤完全一致[4](@ref)。

## 3. 企业微信（WeCom，2025-03 升级后 WS 模式）

> ⚠️ 企微 2025-03 后智能机器人切 WS 长连接，凭证体系变了：
> - **旧 Webhook 模式**：Token + EncodingAESKey（已废弃，别再填这个）
> - **新 WS 模式**：BotID + Secret（长连接专用）[11,2](@ref)

步骤：

1. 企微管理后台 → 应用管理 → 创建应用（或智能机器人）→ 记 **BotID** + **Secret**
2. 开「接收消息 → AI Bot」→ 选 **API 模式 → 长连接**
3. PowerShell：`openclaw plugins install @wecom/wecom-openclaw-plugin`（老版本要先装，新版默认带）[5](@ref)
4. `openclaw channels add wecom` → 填 BotID / Secret / CorpID
5. 企微里 @机器人 即可，流式逐字回（finish=true 结束）[11](@ref)

> 💡 家里没公网 IP 的完美场景——WS 由内往外建连，防火墙穿透，企微文档原话[2](@ref)。

## 4. 查最新信息

`@小龙虾 今天 AI 圈有啥新闻` → OpenClaw 用模型自带 web search 回你。
