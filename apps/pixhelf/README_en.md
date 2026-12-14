## Introduction

**Pixhelf** is a self-hosted photo and video gallery written in Rust, built for speed and low overhead — a lighter-weight take on Immich. Drop photos and videos on your own server and browse, search and organize them in the browser. It supports Chinese natural-language search and reverse image search.

## Features

- **Easy finding**: Chinese natural-language search (e.g. "sunset by the sea") plus reverse image search, with the model bundled in the image
- **Unified browsing**: images, videos, GIFs and live photos in one view, with the viewer preloading adjacent images
- **Daily organization**: albums, favorites, uploads and original downloads
- **Connect storage**: a local media folder, or OpenList external storage
- **Admin and public browsing**: create the admin on first visit, and optionally enable guest browsing

## Usage

Once installed, open:

```
http://<server-ip>:<port>/
```

**The first visit asks you to create an admin account; the password must be at least 15 characters.**

### Two mounts

| Container path | Purpose | Notes |
|---|---|---|
| `/data/pic` | Gallery originals | Mapped to `./pic` under the install dir, **read-write** (uploadable from the UI) |
| `/data/.pixhelf-data` | Accounts, settings, index, thumbnails | Mapped to `./data`, **must persist** |

> Put your photos/videos into `<install-dir>/pic/`; the gallery scans and indexes them in the background. Chinese search becomes available once indexing finishes.

### Uploads and permissions

The admin can upload files, manage accounts and connect OpenList from the UI. The gallery directory is read-write, so uploads land directly in `./pic`.

### About the data directory name (important)

Upstream renamed the data dir from `.pixhelf-cache` to **`.pixhelf-data`**. This package uses the new one. When migrating from an old deployment, stop the service and rename or remount the old `.pixhelf-cache` to the new `/data/.pixhelf-data` — **otherwise the binary detects the legacy dir and aborts on startup** (the guard is in the source).

### Public access

Use an HTTPS reverse proxy for public access. If the proxy is outside the Docker subnet, add these two variables (empty values are rejected, so only set them with real values):

```yaml
environment:
  PIXHELF_PUBLIC_URL: https://photos.example.com
  PIXHELF_TRUSTED_PROXIES: 172.16.0.0/12
```

## Backup

Back up both `./pic` (originals) and `./data` (accounts, settings, index, cache), plus the compose file. Stop the service first.

## License

The UI uses Preact, the server Axum, icons from Lucide and Chinese search via the Chinese-CLIP model; see `docs/THIRD_PARTY.md` upstream.
