## Introduction

**MoonTV (Lite)** is the lightweight branch of the original MoonTV, an out-of-the-box, cross-platform film and TV aggregation player. It aggregates search and playback across CMS sites, plays HLS in the browser with ArtPlayer, and syncs favorites and watch progress via Redis/Upstash. Leaner than the Enhanced (LunaTV/DecoTV) forks, it focuses on search, playback, favorites and series following.

## Features

- **Multi-source search**: one search quickly returns results from multiple sources
- **Smooth playback**: ArtPlayer + HLS.js in a responsive layout (desktop sidebar plus mobile bottom nav)
- **Favorites and progress sync**: across devices via Redis/Upstash
- **Series following**: one-click follow with total/unwatched episode counts
- **Video download**: M3U8 download with multi-thread acceleration (Chrome/Edge)
- **PWA**: offline cache, install to desktop/home screen

## Usage

Once installed, open:

```
http://<server-ip>:<port>/
```

Log in with the **admin username / password** you set at install time, then enter your own source configuration in the admin panel.

> **Note: this project deploys as an empty shell with no built-in video sources.** You must collect and enter your own sources in the admin "config file" (or `config.json`; standard Apple CMS V10 API supported).

### Two containers

| Container | Role |
|---|---|
| `moontv-orig-core` | Main app (Next.js), serves the web UI and API |
| `moontv-orig-redis` | Redis store for favorites, play records, etc. |

The app waits for the Redis healthcheck (`redis-cli ping`) before starting.

### Storage and persistence

- Storage type is fixed to **redis** (the bundled Redis service)
- Redis runs with AOF persistence (`--appendonly yes`); data lives in the named volume `moontv-orig-redis-data`
- **Do not delete this volume**, or favorites and play records are lost

> Tip: the upstream README marks redis storage as "some risk of data loss"; back up this volume regularly.

## Difference from the Enhanced version

This is the **original lightweight** branch, with fewer features than the LunaTV/DecoTV Enhanced forks: no built-in danmaku, PanSou netdisk search, or watch parties. It is meant to be simple and lean, focusing on search/playback/favorites/series following. For danmaku, netdisk search and watch parties, use LunaTV or DecoTV instead.

## More configuration

The project supports optional environment variables (site name, announcement, Upstash, etc.); see the upstream README. Add any you need to `moontv-orig-core.environment`.

## Security notes

- **Set a strong password** and keep public registration off
- For personal study and use only; do not publicly share your instance or use it commercially
- Aggregated media comes from third-party sites; this app stores no video, and legality depends on the sources and the user. Follow local law.

## Credits

Based on the MoonTV / LunaTV project; thanks to the original author and all contributors.
