## Introduction

**DecoTV** is an out-of-the-box, cross-platform film and TV aggregation site built on the latest LunaTV (formerly KatelyaTV). It aggregates search and playback across CMS sites, plays HLS in the browser with ArtPlayer, and adds multi-audio switching, web casting, favorites sync, user registration, danmaku, netdisk search, server-side FFmpeg download, live TV, Douban/TMDB metadata and a private library.

## Features

- **Multi-source aggregation**: one search aggregates multiple CMS sites, with custom sources and categories
- **Smooth playback**: built-in ArtPlayer + HLS.js with multi-audio switching and Google Cast
- **Favorites and progress sync**: across devices via Kvrocks/Redis/Upstash
- **Danmaku and netdisk search**: integrated dandanplay danmaku; remote PanSou nodes
- **Private library**: connect OpenList / Xiaoya Alist / Emby / Jellyfin
- **Live TV and download**: multiple live sources; browser segmented download and server-side FFmpeg

## Usage

Once installed, open:

```
http://<server-ip>:<port>/
```

Log in with the **admin username / password** you set at install time, then go to `/admin` and enter your own source configuration.

> **Note: this project deploys as an empty shell with no built-in video or live sources.** You must collect and enter your own sources in the admin "config file" panel (standard Apple CMS V10 API supported).

### Two containers

| Container | Role |
|---|---|
| `decotv-core` | Main app (Next.js), serves the web UI and API |
| `decotv-kvrocks` | Kvrocks store for favorites, play records, users, etc. |

The app waits for Kvrocks (`depends_on`) before starting.

### Storage and persistence (important)

- Storage type is fixed to **kvrocks** (the bundled Kvrocks service, upstream-recommended)
- Kvrocks data lives in a **named volume** `kvrocks-data`, bound to this instance
- **Do not delete this volume**, or favorites, play records and users are all lost

> Why a named volume and not a host bind mount? Kvrocks keeps its config file `kvrocks.conf` inside the data dir `/var/lib/kvrocks`; mounting an empty host dir would **hide the config** and Kvrocks would fail to start. A fresh named volume is auto-populated from the image on first use, which is what the official compose does.

### Reverse proxy

Use an HTTPS reverse proxy for public access and forward the protocol headers, otherwise Secure cookies break under HTTPS. Nginx example:

```nginx
proxy_set_header Host $http_host;
proxy_set_header X-Forwarded-Host $http_host;
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
```

## More configuration

The project supports many optional environment variables (TMDB, danmaku credentials, OpenList/Emby/Jellyfin, FFmpeg download, Douban proxy, etc.); most can also be set in `/admin`. Add any you need to `decotv-core.environment`.

## Security notes

- **Set a strong password** and keep public registration off
- For personal study and use only; do not publicly share your instance or use it commercially
- Aggregated media comes from third-party sites; this app stores no video, and legality depends on the sources and the user. Follow local law.

## License

MIT License.
