## Introduction

**MoonTVPlus** is an enhanced fork of MoonTV, a self-hosted film and TV aggregation player. It aggregates search and playback across multiple CMS video sources, plays HLS in the browser with ArtPlayer, and adds external players, Anime4K super-resolution, danmaku, Douban reviews, magnet search, WebTV, airing subscriptions, offline download and multi-person watch parties.

## Features

- **Multi-source aggregation**: one search aggregates multiple CMS sites with merged results, plus custom sources and categories
- **Smooth playback**: built-in ArtPlayer + HLS.js, with jump-out to PotPlayer / VLC / MPV and other external players
- **Video super-resolution**: WebGPU-based Anime4K real-time SR (1.5x-4x)
- **Danmaku and reviews**: danmaku search/match/load with blocking; Douban short reviews
- **Extra features**: magnet search, WebTV, airing subscriptions, offline download, private library (OpenList/Emby)
- **Watch parties**: multi-person sync viewing, progress sync, screen sharing, live chat and voice

## Usage

Once installed, open:

```
http://<server-ip>:<port>/
```

Log in with the **admin username / password** you set at install time, then add your own source configuration in the admin panel.

> **Note: this project deploys as an empty shell with no built-in video sources or live channels.** You must collect and enter your own sources in the admin "config file" panel (standard Apple CMS V10 API format supported).

### Two containers

This package ships two services that are created together:

| Container | Role |
|---|---|
| `moontv-core` | Main app (Next.js), serves the web UI and API |
| `moontv-redis` | Redis store for play records, favorites and more |

The app waits for the Redis healthcheck (`depends_on` + `healthcheck`) before starting, with no manual step.

### Storage and persistence

- Storage type is fixed to **redis** (the bundled Redis service)
- Redis runs with AOF persistence; data lives under `./data` in the install dir
- **Keep `./data`**, otherwise a restart loses play records and favorites

### Watch room

Watch room is enabled by default with the built-in server (`WATCH_ROOM_SERVER_TYPE=internal`), and voice uses the `webrtc-fallback` strategy (P2P first, fall back to server relay). To disable, set `WATCH_ROOM_ENABLED` to `false` in the compose.

## More configuration

The project supports over a hundred environment variables (TMDB, danmaku backend, Telegram bot, TVBox, offline download, Douban proxy, etc.); see the upstream README. Add any you need to `moontv-core.environment` in the compose.

## Security notes

- **Set a strong password** and disable public registration
- For personal study and use only; do not publicly share your instance or use it commercially
- Aggregated media comes from third-party sites; this app stores no video, and legality depends on the sources and the user. Follow local law.

## License

MIT License.
