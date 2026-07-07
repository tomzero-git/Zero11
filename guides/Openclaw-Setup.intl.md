# 🦞 OpenClaw Channels Setup (INT)

After OOBE, OpenClaw is already `npm i -g openclaw@latest`.
All IM channels use **WebSocket long-connect** — OpenClaw gateway dials out,
**no public IP / ngrok / Webhook URL needed**[1,11](@ref).

> 💡 Check currently supported IMs on your version:
> ```powershell
> openclaw channel list
> ```
> (Typical: discord, slack, feishu, wecom. List evolves with OpenClaw.)

## Prereq
- Gateway: `openclaw init` → model (Claude API key / Copilot GitHub Pro) → `openclaw onboard --install-daemon`
- Just needs egress to internet, no ingress.

## 1. Discord

1. Discord Developer Portal → New App → Bot → Token
2. `openclaw channels add discord` → paste token
3. In server: `/invite` bot → `@bot what's new in AI today`

## 2. Slack

1. Slack API → Create App → Bot Token
2. `openclaw channels add slack` → paste credentials
3. In channel: `@OpenClaw summarize today's AI news`

## 3. Lark (Feishu intl)

Same protocol as Feishu, different domain[4,10](@ref):

1. https://open.larksuite.com/app → create enterprise app → copy App ID / App Secret
2. Event subscription → **Long connection (WebSocket)** → add `im.message.receive_v1`
3. `openclaw channels add feishu` → when asked, set `domain: "lark"` (or env `FEISHU_DOMAIN=larksuite`)
4. Same `openclaw.json` schema as Feishu.

## 4. WhatsApp

> 💡 OpenClaw connects via **QR login to your personal WhatsApp**, no Business API application needed[7](@ref).
> (If you need multi-user / official business presence, that's outside OpenClaw's scope.)

1. `openclaw channels add whatsapp`
2. Scan QR with your phone's WhatsApp → linked
3. Chat in WhatsApp, OpenClaw replies.

## 5. WeCom (Windows-only, reference)

See the CN guide — WeCom plugin uses BotID+Secret WS since 2025-03,
CorpID + BotID + Secret, no ngrok[11,2](@ref).

---

**Web search**: all channels use the model's built-in web search (Claude/Copilot both have it).
Just ask `@bot ...` and it'll fetch.
