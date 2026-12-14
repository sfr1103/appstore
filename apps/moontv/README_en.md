## Introduction

**MoonTV (LunaTV)** is an out-of-the-box, cross-platform film and TV aggregation player. It aggregates search and playback across CMS sites, plays HLS in the browser with ArtPlayer, and syncs favorites and watch progress via Kvrocks/Redis/Upstash, with live TV, danmaku, ad-skipping, TMDB/Douban metadata and a private library.

## Features

- **Multi-source search**: one search returns results from all sources at once, with custom sources and categories
- **Smooth playback**: ArtPlayer + HLS.js in a responsive layout (desktop sidebar plus mobile bottom nav)
- **Favorites and progress sync**: across devices via Kvrocks/Redis/Upstash
- **Live TV and danmaku**: multiple live sources; integrated dandanplay danmaku
- **Ad skipping**: automatically skips mid-roll ad segments (experimental)
- **Private library**: connect OpenList / Xiaoya Alist / Emby / Jellyfin

## Usage

Once installed, open:

```
http://<server-ip>:<port>/
```

Log in with the **admin username / password** you set at install time, then enter your own source configuration in the admin panel.

> **Note: this project deploys as an empty shell with no built-in video or live sources.** You must collect and enter your own sources in the admin "config file" panel (standard Apple CMS V10 API supported).

### Two containers

| Container | Role |
|---|---|
| `moontv-luna-core` | Main app (Next.js), serves the web UI and API |
| `moontv-luna-kvrocks` | Kvrocks store for favorites, play records, etc. |

The app waits for the Kvrocks healthcheck (`redis-cli -p 6666 ping`) before starting, with a 20s start buffer.

### Storage and persistence (important)

- Storage type is fixed to **kvrocks** (upstream-recommended)
- Kvrocks data lives in a **named volume** `moontv-luna-kvrocks-data`, bound to this instance
- **Do not delete this volume**, or favorites and play records are lost

> Why a named volume and not a host bind mount? Kvrocks keeps its config file `kvrocks.conf` inside the data dir `/var/lib/kvrocks`; mounting an empty host dir would **hide the config** and Kvrocks would fail to start. A fresh named volume is auto-populated from the image on first use, which is what the official compose does.

## More configuration

The project supports many optional environment variables (TMDB, danmaku, OpenList/Emby/Jellyfin, Douban proxy, etc.); see the upstream README. Add any you need to `moontv-luna-core.environment`.

## License and security notes

- **Important: this project is licensed under CC BY-NC-SA — non-commercial only**, and any derivative must keep the project link and use the same license.
- **Set a strong password** and keep public registration off.
- For personal study and use only; do not publicly share your instance.
- Aggregated media comes from third-party sites; this app stores no video, and legality depends on the sources and the user. Follow local law.

## Credits

Based on the MoonTV project; thanks to the original author and all contributors.
