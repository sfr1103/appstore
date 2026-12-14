## Introduction

**HubProxy** is a lightweight, multi-purpose acceleration proxy written in Go. A single domain serves Docker image acceleration, GitHub file acceleration, offline image archive downloads and image search at the same time. It mirrors any Registry API v2 registry, including Docker Hub, GHCR, GCR, Quay and registry.k8s.io, streams content without writing it to disk, and uses roughly 18MB of memory.

## Features

- **Docker image acceleration**: one domain accelerates Docker Hub, GHCR, GCR, Quay and registry.k8s.io, with streaming transfer optimised for pull speed.
- **GitHub file acceleration**: releases, raw files, api.github.com calls and git clone, including nested acceleration inside scripts.
- **Offline image archives**: pack images into tar archives online, with single and batch downloads (batch capped at 10 by default).
- **Smart rate limiting**: per-client IP limits, 500 requests per 3 hours by default, with IP allow and deny lists; allow-listed IPs are not throttled.
- **Repository auditing**: repository-level allow and deny lists with wildcard support, covering both GitHub repositories and Docker images.
- **Image search**: built-in Docker Hub search and tag browsing, which can be switched off entirely.
- **Config hot reload**: some settings take effect without a restart.
- **Outbound proxy**: route the proxy itself through an upstream socks5 endpoint, with optional username and password authentication.

## Notes

- **Docker image acceleration**: replace the registry host with the panel address.

  ```
  docker pull <panel-host>/nginx
  docker pull <panel-host>/ghcr.io/sky22333/hubproxy
  ```

  To use it as a global mirror, add the address to `registry-mirrors` in `/etc/docker/daemon.json` on the Docker host. This app does not modify the host's Docker configuration.

- **GitHub file acceleration**: prepend the panel address to the full original URL.

  ```
  https://<panel-host>/https://github.com/user/repo/releases/download/v1.0.0/file.tar.gz
  ```

- **Configuration has two layers**:
  - **Environment variables (form fields, restart to apply)**: `ENABLE_FRONTEND`, `MAX_FILE_SIZE`, `RATE_LIMIT`, `RATE_PERIOD_HOURS`, `IP_WHITELIST`.
  - **Config file (`data/config.toml` in the app directory)**: `[access]` repository lists and outbound proxy, `[registries]` upstream mappings, `[tokenCache]`, `[download] maxImages`. These have no environment variable path; edit the file and restart the container.

- **A reverse proxy must forward the real client IP.** The app derives the client IP from `X-Forwarded-For` / `X-Real-IP`, and rate limiting is per client. If the proxy does not pass those headers, every visitor shares one budget and hits 429 quickly. See the upstream README for a Caddy example.
- **The default allow list contains only 127.0.0.1.** That covers a local reverse proxy; for direct public exposure, add your admin IPs or raise `RATE_LIMIT`.
- **Container port must stay 5000.** The listen port comes from `server.port` or `SERVER_PORT`; this package pins it to 5000 and only exposes the host port as a setting.
