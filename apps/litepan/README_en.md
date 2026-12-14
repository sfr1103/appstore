## Introduction

**LitePan** is a multi-cloud-drive aggregation and management tool. It manages 115, 123, Baidu, Quark, Guangya, China Mobile, China Telecom and WebDAV storage from one interface, and provides a WebDAV endpoint, STRM generation for Emby / Jellyfin, 302 direct-link playback, cache retention and FUSE local mounting.

## Features

- **Multi-drive aggregation**: manage multiple accounts and see every drive in one interface.
- **302 direct-link playback**: playback redirects to the real direct link, so traffic never passes through the server: fast start, smooth seeking, no local bandwidth use.
- **STRM and scraping**: generates `.strm` files and writes nfo plus artwork for Emby / Jellyfin, with TMDB-driven organise flows.
- **WebDAV service**: exposes a WebDAV mount that clients such as Infuse and VidHub can stream from directly.
- **Cache retention**: silently refreshes directory caches on a schedule, lowering provider risk-control flags and making listings feel local.
- **Cross-drive transfer**: instant transfer between drives where supported, falling back to upload otherwise.
- **Task chaining**: chain organise, STRM generation, scraping and library refresh into one automated flow.

## Notes

- **First login**: the default username and password are both `admin`. The panel forces a password change on first login; **features stay locked until it is done**.
- **The privileged settings are required, not optional.** This package runs with `privileged: true`, `pid: "host"` and a `/dev/fuse` device mount because the FUSE local-mount feature calls `unmount` / `fusermount` and reads `/proc/self/mountinfo`. Removing any of them breaks local mounting.
- **Three ports**:
  | Port | Purpose |
  |---|---|
  | 5211 | Web panel and WebDAV endpoint |
  | 42069/tcp, 42069/udp | Built-in magnet offline-download listener |
  If you change the magnet ports in the panel settings, update the mappings to match.
- **Directories**: `data` holds the database and caches, `strm` holds generated STRM / NFO / artwork, `mounts` is the FUSE mount point and must use `shared` propagation, otherwise the host and other containers cannot see the mounted drives.
- **Emby / fnOS reverse proxy**: the built-in proxy feature needs the proxy port entered in the panel plus an extra mapping for it (Emby defaults to 8096, fnOS to 8005).
- **TMDB access**: organise and scraping calls TMDB. If it is unreliable from your network, set a proxy domain under "Organise → TMDB settings" in the panel, or add `extra_hosts` entries to the compose file.
- **License**: this project uses the **PolyForm Noncommercial License 1.0.0**, permitting personal, non-commercial use only. **Commercial use is prohibited.** Confirm your use case before deploying.
