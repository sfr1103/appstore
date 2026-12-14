## Introduction

**VideoX** is a self-hosted video aggregation, navigation and playback platform — essentially a lightweight mix of a CMS site and Jellyfin. It unifies video sites, live TV, web-wide search and cloud-drive media in one interface, ships a built-in player engine, supports server-side transcoding with FFmpeg probing, and can mount a local video folder to build a TMDB-scraped media library.

## Features

- **Multi-source aggregation**: video sites, live TV (IPTV), web-wide search, cloud drives (AList/WebDAV)
- **Anywhere playback**: HLS/M3U8, FLV, MP4 and direct cloud-original playback
- **Smart transcoding**: server-side transcoding for different bandwidths and devices, with one-click FFmpeg install and probing
- **Local library**: mount a video folder and scrape TMDB metadata, with NFO, artwork and multi-level categories
- **STRM support**: first-class `.strm` file handling
- **Dual security locks**: a site-wide access password plus a separate admin password

## Usage

Once installed, open:

```
http://<server-ip>:<port>/
```

### Two mounts

| Container path | Purpose | Notes |
|---|---|---|
| `/app/backend/data` | Database, settings, image cache, transcode temp, FFmpeg | Mapped to `./data` under the install dir; **must persist** |
| `/media` | Your video folder | Fill the **absolute host path** into "Host media folder path" |

> The "Host media folder path" field takes a **real host path**, not a container path. If your videos are in `/www/videos`, enter `/www/videos`. It is mounted to `/media` in the container; then add `/media` as a media source under "Library / Local" in the admin panel to scan it.

### Initial password

**There is no password initially** — just open it. Right after first login, **be sure** to go to "Admin → Security Settings" and configure:

- **Site-wide access password**: once on, guests must authenticate even for the homepage
- **Admin password**: locks the admin area, favorites and playback history

### FFmpeg / transcoding

The image does **not** bundle FFmpeg. The first time transcoding is needed, click "one-click install" on the media tools page; it downloads FFmpeg into `data/bin` (i.e. host `./data/bin`) and keeps it afterwards. The download needs outbound internet.

### Ports

| Port | Purpose |
|---|---|
| 3100 (container) | Web UI + API, mapped by this package |

## Notes

- **Keep the data dir**: deleting `./data` wipes the database, settings and the downloaded FFmpeg.
- **Media permissions**: the container runs as root and normally can read/write; if the host folder has unusual ownership, scans may skip files due to permissions.
- **Do not expose it publicly without a password**: this service manages a media library and can run proxying and transcoding, so set a password first or keep it on the LAN.
- Video and live sources are added by you; the content is outside the program's control, so follow the relevant platform terms and local law.

## License

MIT License.
