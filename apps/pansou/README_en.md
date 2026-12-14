## Introduction

**PanSou** is a high-performance netdisk resource search service that queries Telegram channels and search plugins concurrently, deduplicates and ranks the results, and groups them by drive type. The frontend and backend ship in one image, so a single port serves the search UI, with optional account authentication.

## Features

- **Concurrent multi-source search**: queries many Telegram channels and search plugins at once for lower latency and better coverage.
- **Intelligent result ordering**: deduplicates and ranks results across sources, grouped by drive type such as Baidu, Quark, Aliyun, 115 and Xunlei.
- **Plugin system**: over a hundred search plugins built in, each toggled through an environment variable.
- **Account authentication**: optional JWT authentication with multiple users (comma separated `user:pass`) and a configurable token lifetime.
- **Caching and concurrency**: result caching with a configurable TTL, plus concurrency and pagination caps.
- **Optional HTTPS**: drop a certificate into the `ssl` subdirectory of the data directory to enable HTTPS and redirection automatically.

## Notes

- **Authentication is enabled by default.** The "users" field is required and uses `username:password`, with several users separated by commas, for example:
  ```
  admin:yourStrongPass,user2:anotherPass
  ```
  Do not use a comma inside a password; it is treated as a separator.

- **A blank JWT secret still starts** because the backend generates one when unset. **Setting it explicitly is recommended**: otherwise every container re-creation changes the secret and invalidates all logged-in sessions. Generate one with:
  ```
  openssl rand -hex 32
  ```

- **The plugin list must be explicit** and may only contain names that exist in the upstream `plugin/` directory. Verify names at:
  ```
  https://github.com/fish2018/pansou/tree/main/plugin
  ```
  An invalid name is not reported as an error, that plugin simply never loads.

- **Ports**:
  | Port | Purpose |
  |---|---|
  | 80 (container) | nginx frontend serving the UI and API |
  | 443 (container) | Built-in HTTPS, **only listens when a certificate is present** |
  The backend actually listens on `127.0.0.1:8888` inside the container and is proxied by nginx, never exposed directly.

- **Enabling built-in HTTPS**: put the certificate in `data/ssl/` under the app directory with exactly these names:
  ```
  data/ssl/fullchain.pem
  data/ssl/privkey.pem
  ```
  After a restart, port 80 redirects to 443. The Domain field must match the certificate's domain or nginx's `server_name` will not match.

- **The Domain field** sets nginx's `server_name`. The default `localhost` does not affect plain IP access; it must be changed to the certificate domain when HTTPS is enabled.

- **Data directory**: `data` holds the cache, logs and optional certificates. It is the only persistent directory, so backing it up covers upgrades.

- **Compliance**: this tool aggregates public share results from third-party channels whose content the program does not control. Upstream states it is for learning and research only and must not be used for commercial purposes. Verify your use case against local law.
