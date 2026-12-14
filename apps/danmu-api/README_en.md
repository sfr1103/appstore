## Introduction

**Danmu API** is a self-hosted danmaku (bullet comment) aggregation API server compatible with the **Dandanplay** search, detail and comment interfaces. It pulls comments from the public endpoints of iQIYI, Youku, Tencent, Mango, Bilibili, Migu, Renren, HanjuTV, Sohu, Leshi, Xigua, Bahamut, Animeko and more, merges and deduplicates them, and returns a unified format, so players can load danmaku automatically once pointed at this server. A built-in web console covers API testing, logs, cache and local danmaku management.

## Features

- **Many sources**: a dozen+ danmaku sources, ordered and enabled via `SOURCE_ORDER`
- **Dandanplay compatible**: implements the standard `/api/v2/search`, `match`, `bangumi` and `comment` endpoints
- **Merge and deduplicate**: multi-source merging, per-minute dedup, total limits, simplified/traditional and color conversion
- **Web console**: danmaku testing, manual matching, favorites, push, local danmaku upload, logs and system settings
- **Persistent cache**: search results, comments, favorites and schedules are cached under `.cache`

## Usage

Once installed, open the console:

```
http://<server-ip>:<port>/
```

- API: `http://<server-ip>:<port>/<TOKEN>/api/v2/search/anime?keyword=xxx`
- Players (Infuse / Forward / FongMi / NipaPlay, etc.) custom danmaku source: `http://<server-ip>:<port>/<TOKEN>`

> When `TOKEN` is the default `87654321` the path token can be omitted. **In production always replace it with a strong random string**, because the token appears as a URL path segment in access logs.

### Two tokens

| Variable | Purpose | Required |
|---|---|---|
| `TOKEN` | Normal API auth, also the URL path segment | Yes |
| `ADMIN_TOKEN` | System-management APIs (env, cache, logs, cookie) | Recommended |

When `ADMIN_TOKEN` is unset, the system-management endpoints return 401.

### Ports

The container listens on two ports:

- **9321**: main service (UI + API), mapped by this package
- **5321**: internal proxy, only used when `PROXY_URL` is configured and only reached from inside the container; **do not publish it**

### Persistence

- `./data/cache` → `/app/.cache`: search/comment cache, favorites, schedules, local danmaku
- `./data/config` → `/app/config`: on first start a fully commented `.env` template is generated here

**Favorites and their schedules live in `.cache`**; without the mount they are lost when the container is re-created.

### Advanced configuration

Beyond the 10 fields in the install form, `.env.example` exposes over a hundred tunables (proxy, cookies, AI matching, merge rules, title mapping, etc.). To change them: edit `<install-dir>/data/config/.env`, then the container hot-reloads — **no restart required**.

> Note: values written by the install form are system environment variables and take precedence over `.env`. For any field also present in the form, editing `.env` has no effect.

## License and disclaimer

This project is released under the ISC license. Danmaku data is fetched from public endpoints of the respective platforms, for personal study and self-use only. Please comply with each platform's terms of service and local law, and do not use it commercially or for large-scale scraping.
