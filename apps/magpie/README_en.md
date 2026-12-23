## Introduction

magpie pools every plan you already pay for — Claude, ChatGPT, Copilot, GLM Coding Plan, Kimi Code and more — behind one local gateway, so Claude Code, Codex, Claude Desktop and other coding agents can use any model, and the next plan takes over when one runs out.

The container runs in **gateway mode**: there are no agents inside it to wire up, it just serves the gateway and the browser UI.

- Site: <https://usemagpie.ai>
- Source: <https://github.com/yetone/magpie>
- Docker docs: <https://usemagpie.ai/docs/docker>

## Faster pulls in mainland China

The default is the Nanjing University mirror `ghcr.nju.edu.cn`, which is the fastest from mainland China. If that mirror is unreachable, each compose file carries a commented `ghcr.io` line right below the image — swap `image:` for it, same path and tag:

```yaml
image: ghcr.nju.edu.cn/yetone/magpie:0.1.7195
```

`ghcr.nju.edu.cn` (Nanjing University) is a transparent reverse proxy of `ghcr.io`; the `0.1.7195` manifest was verified to resolve there. Setting a registry mirror in 1Panel's container settings works the same way.

## Ports

| Port | Purpose |
|---|---|
| `3425` | The gateway agents call. Point their Base URL here; requests go to `/v1` and may speak OpenAI Chat Completions, OpenAI Responses, Anthropic Messages or Gemini, translated to whichever vendor serves the model, streaming and tool calls included |
| `3430` | The browser UI. It also answers the gateway's `/v1` routes, so a reverse proxy only needs this one port |

## First visit

The UI needs its key in the address:

```
http://<server-ip>:3430/?k=<the Web UI key you entered at install time>
```

The key is traded for a cookie and dropped from the address bar; the browser stays signed in for 400 days. **Leave the key blank and it changes on every start, invalidating the link and the session**, so keep the one you set (the default is `magpie-web-key-please-change` — change it).

## For your agents

1. UI → Gateway, create a gateway key (`sk-magpie-key-…`), optionally limited by model, spend or quota;
2. On the machine running the agent, set its Base URL to `http://<server-ip>:3425` and use that key;
3. A request arriving from outside the container without an enabled gateway key gets 401, so step 1 is not optional.

Other containers on the same `1panel-network` can use `http://magpie:3425` directly.

## Security

**Anyone with the UI link can change magpie and read every key in it.** Therefore:

- do not publish `3430` to the internet; reach it over an SSH tunnel (`ssh -L 3430:127.0.0.1:3430 root@server`) or a VPN;
- if it must be public, put TLS in front (Caddy or similar) or set `MAGPIE_TLS_CERT` / `MAGPIE_TLS_KEY`;
- expose `3425` only to the machines that need to call it.

## Subscriptions and CLIs

- ChatGPT, Claude and similar sign-ins redirect to `localhost` **on your own computer**, which the container cannot receive: copy the whole callback address out of the browser into the sign-in's Callback URL field;
- a Claude subscription is answered through Claude Code, which the image does not ship. The UI offers to download Anthropic's own build, verifies its SHA-256 and keeps it in `/config/cache`, refreshing it every six hours; pin a version with `DISABLE_AUTOUPDATER=1`;
- Grok (SuperGrok) signs in through xAI's Grok Build CLI, installed to `/config/home/.grok` on first use;
- the CLI works too: `docker exec -it <container> magpie provider add …`, `magpie accounts add codex`, `magpie claude-code install`.

## Data

`./data` is mounted at `/config` and holds providers, keys, sign-ins, plugins and usage, so a new image keeps them. The image runs as uid `65532`; `scripts/init.sh` hands the directory to that uid before first start, otherwise writes fail with EACCES.

## Updating

The repo follows upstream tags automatically each week. In the panel use App Store → Local → Update app list, then open the app and pick the newer version. Installed instances are never upgraded on their own.
