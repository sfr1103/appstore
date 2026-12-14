## Introduction

**GHProxy** is a high-performance GitHub proxy written in Go that speeds up fetching repository resources. It proxies raw files, releases and archive downloads, git clone, nested acceleration inside shell scripts, and Docker Hub / GHCR registries, with blacklist, whitelist, IP filtering, rate limiting and bandwidth limiting built in.

## Features

- **Multiple resource types**: raw files, releases downloads, archives, blob pages and git clone, the last one with a Smart-Git cache mode.
- **Registry mirroring**: acts as a mirror for Docker Hub and GHCR, with optional authentication and credential passthrough.
- **Nested script acceleration**: handles install scripts that already contain another proxy address.
- **Access control**: blacklist, whitelist, IP filtering, per-minute request limits, total and per-connection bandwidth limits, plus optional token auth.
- **Multiple frontend themes**: eight built-in page themes (bootstrap, nebula, hub, design, metro, classic, mino, free), or an external static directory.
- **Outbound proxy**: route the proxy itself through an upstream socks5 or http endpoint.
- **Structured logging**: logs are written under the data directory with size-based rotation and a configurable level (debug / info / warn / error / none).

## Notes

- **Configuration lives in config.toml; there is no environment variable path.** After install, edit `data/config.toml` in the app directory and restart the container. Common sections:
  - `[server]`: listen port (keep 8080 so it matches the container side of the port mapping), per-file limit `sizeLimit` (MB), memory cap `memLimit`, CORS.
  - `[pages]`: `mode = "internal"` uses the embedded pages; `theme` accepts `bootstrap`, `nebula`, `hub`, `design`, `metro`, `classic`, `mino` or `free`.
  - `[auth]`: when enabled, validates `token` using `method = "parameters"` or `"header"`.
  - `[blacklist]` / `[whitelist]` / `[ipFilter]`: set `enabled = true`; the matching json files live in `/data/ghproxy/config/` inside the container and are not shadowed by the data mount, so they remain editable.
  - `[rateLimit]`: request and bandwidth limits, disabled by default.
  - `[docker]`: registry mirroring switch and target (`dockerhub`, `ghcr` or custom); enable it when needed.
- **Usage**: prepend the panel address to the original GitHub URL, for example
  `https://<your-domain>/https://raw.githubusercontent.com/<user>/<repo>/main/<file>`,
  or omit the scheme: `https://<your-domain>/raw.githubusercontent.com/...`.
- **Expose it through a domain or reverse proxy.** Publish the panel port only to the proxy and serve it over HTTPS, especially when using registry mirroring and git clone.
- **Data directories**: `data/config.toml` (configuration) and `data/log` (logs). Keep both when upgrading.
