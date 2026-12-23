## 产品介绍

magpie 把已经付费的各种 AI 套餐（Claude、ChatGPT、Copilot、GLM Coding Plan、Kimi Code 等）汇成一个本地网关，让 Claude Code、Codex、Claude Desktop 等编码智能体任选模型，某个套餐额度用尽时自动切到下一个。

容器里跑的是 **网关模式**：容器内没有要配置的智能体，它只对外提供网关和管理页。

- 官网：<https://usemagpie.ai>
- 源码：<https://github.com/yetone/magpie>
- Docker 文档：<https://usemagpie.ai/docs/docker>

## 国内拉取镜像

默认走南京大学反代 `ghcr.nju.edu.cn`，国内直连最快。若镜像站不可用，compose 里镜像行下面备了一行 `ghcr.io` 注释，把它换回 `image:` 即可，路径与 tag 完全一致：

```yaml
image: ghcr.nju.edu.cn/yetone/magpie:0.1.7195
```

南京大学镜像站（`ghcr.nju.edu.cn`）是对 `ghcr.io` 的透明反代，实测 `0.1.7195` 的 manifest 能正常返回。也可以在 1Panel 的容器设置里配镜像加速地址，效果一样。

## 端口

| 端口 | 用途 |
|---|---|
| `3425` | 网关。智能体把 Base URL 指到这里，请求走 `/v1`，同时支持 OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Gemini 三种格式，并按目标厂商转译（含流式与工具调用） |
| `3430` | 浏览器管理页。它同时应答网关的 `/v1` 路由，所以挂反向代理时只映射这一个口就够 |

## 首次访问

管理页需要密钥，打开时要带在地址上：

```
http://<服务器IP>:3430/?k=安装时填的管理页密钥
```

登录后密钥换成 Cookie 并从地址栏消失，浏览器保持登录 400 天。**密钥留空或改动，登录态与旧链接都会失效**，所以安装时填的那个密钥（默认 `magpie-web-key-please-change`，请改掉）要记住。

## 给智能体用

1. 管理页 → Gateway，创建一个网关密钥（`sk-magpie-key-…`），可限制模型、额度或花费；
2. 在跑智能体的那台机器上把 Base URL 指向 `http://<服务器IP>:3425`，密钥填上一步生成的；
3. 容器内没有可用密钥时，外部请求一律 401，所以第一步不能跳过。

在 1Panel 里同一个 `1panel-network` 的其它容器可以直接用 `http://magpie:3425`。

## 安全提示

**拿到管理页链接的人可以改动 magpie 并看到里面所有的 key。** 所以：

- 不要把 `3430` 直接暴露到公网；远程用时走 SSH 隧道（`ssh -L 3430:127.0.0.1:3430 root@服务器`）或 VPN；
- 必须对外时，用反向代理套 HTTPS（Caddy 等），或给容器配 `MAGPIE_TLS_CERT` / `MAGPIE_TLS_KEY`；
- 网关端口 `3425` 对需要调用它的机器开放即可，不必全网可达。

## 订阅登录与 CLI

- ChatGPT / Claude 等订阅登录会跳回 **你自己电脑** 的 `localhost`，容器收不到。把浏览器地址栏里的整条回调地址复制到管理页的 Callback URL 里即可；
- Claude 订阅走 Claude Code，镜像里没带。管理页会提示并自行下载 Anthropic 官方构建，校验 SHA-256 后放在 `/config/cache`，之后每六小时自检更新；要锁版本就设 `DISABLE_AUTOUPDATER=1`；
- Grok（SuperGrok）走 xAI 的 Grok Build CLI，登录时会自动装到 `/config/home/.grok`；
- 命令行也能管理：`docker exec -it <容器名> magpie provider add …`、`magpie accounts add codex`、`magpie claude-code install`。

## 数据

`./data` 挂到容器的 `/config`：供应商、密钥、登录态、插件、用量统计都在里面，升级镜像不丢。镜像以 uid `65532` 运行，`scripts/init.sh` 会在首次启动前把该目录交给这个 uid，否则写入会报 EACCES。

## 更新

仓库每周自动跟进上游镜像新版本；在面板里「应用商店 → 本地 → 更新应用列表」后，进应用详情选新版本升级即可。已安装实例不会自动升级。
