## Introduction

**ruTorrent** pairs rTorrent (a powerful command-line BitTorrent client) with ruTorrent (a web UI), so you can search, add, monitor and manage torrents right in the browser. Packaged and maintained by LinuxServer.io, with PUID/PGID user mapping to keep host/container file permissions clean.

## Features

- **Web management**: add/pause/remove torrents in the browser and watch progress, speed, seeding and connection details
- **Rich plugins**: bundles autotools, ratio, scheduler, RSS, seedingtime and more
- **Permission mapping**: PUID/PGID map the container process to a host user
- **Multi-arch**: supports amd64, arm64 and armv7
- **Persistence**: config and downloads mount at ./config and ./downloads
- **BT/DHT ports**: exposes 51413/tcp and 6881/udp for inbound peers

## Usage

Once installed, open:

```
http://<server-ip>:<web-port>/
```

The default web port is **80**. If your host already uses 80 (e.g. Nginx), change the "Web UI Port" at install time (e.g. 8080); the container still listens on 80 internally.

> On first run it creates `completed`, `incoming` and `watched` subfolders under the download dir.

### Ports

| Port | Purpose | Published |
|---|---|---|
| 80 (container) | ruTorrent web UI | Yes (this package) |
| 51413/tcp | BitTorrent inbound peers (seeding) | Yes (this package) |
| 6881/udp | DHT network | Yes (this package) |
| **5000 (container)** | **rtorrent scgi control port** | **No (see below)** |

**About port 5000**: it is the internal scgi control channel between rtorrent and ruTorrent (PHP) over localhost inside the container, with **no authentication**. Publishing it to the host/network would let anyone control all your torrents without a password, so this package does **not** map it — both processes run in the same container and use localhost, which is sufficient.

### About PUID / PGID

This package fixes PUID/PGID at **1000** (matching the official 1Panel qbittorrent app), which suits common Linux hosts.

> If `./config` and `./downloads` live in dirs owned by a different UID/GID, you may hit permission errors. In that case edit the compose and set PUID/PGID to the actual UID/GID of your host dirs (check with `id username`).

## ruTorrent settings persistence

Changes made in ruTorrent's Settings panel apply only until rtorrent restarts; after a restart, settings revert to `/config/rtorrent/rtorrent.rc`. Edit that file for persistent changes.

## ⚠️ Important: image is deprecated

**linuxserver/rutorrent was marked DEPRECATED on 2025-03-22**, and its README recommends migrating to [crazy-max/docker-rtorrent-rutorrent](https://github.com/crazy-max/docker-rtorrent-rutorrent).

This package still uses the current linuxserver image (works, but no longer updated). For long-term use, plan a migration to crazy-max's image — the `/config` and `/downloads` layout is similar, but some config specifics may need adjustment.

## Security notes

- **BitTorrent uses upload bandwidth and connections**; comply with local law and copyright, and only download content you have the right to obtain.
- For public exposure, put the web UI behind an authenticated reverse proxy, or keep it on the LAN / VPN.
- Never publish port 5000.

## License

The image is maintained by LinuxServer.io; ruTorrent is its open-source web UI.
