## Introduction

**FluxDown** is a Rust-powered multi-protocol download manager server supporting HTTP, HTTPS, FTP, BitTorrent, magnet links and HLS/DASH streaming, with smart multi-threaded acceleration. It runs headless with the web UI compiled into the binary, so a single port serves the browser interface, REST API, aria2-compatible JSON-RPC and an MCP endpoint, making it easy to host on a NAS, home server or VPS.

## Features

- **Multi-protocol downloads**: HTTP, HTTPS, FTP, BitTorrent and magnet links, plus HLS/DASH streaming downloads.
- **Headless web UI**: the web SPA is embedded at build time, so no separate database service, static directory or reverse proxy is required to get started.
- **Multiple interfaces**: one port serves the REST management API (`/api/v1`), aria2-compatible JSON-RPC (`/jsonrpc`), the native UI protocol (`/rpc`) and the MCP endpoint (`/mcp`).
- **Access key authentication**: the same key covers web login, the management API, MCP and `/rpc`; until it is set, compatibility APIs return 403 so nobody can take over anonymously.
- **Flexible storage**: SQLite in the data directory by default, with PostgreSQL available for multi-instance or high-throughput deployments.
- **Client integration**: a browser extension, userscript, iOS client and the `fluxdown` CLI all connect through the management API.

## Notes

- **The first visit is a setup wizard, not a login box.** It asks for a one-time bootstrap code, then for the long-term access key you choose. Read the code with:

  ```
  docker exec <container> cat /data/agent/setup-bootstrap
  docker logs <container>        # the startup log prints it once too
  ```

  You can also read `<app-directory>/data/agent/setup-bootstrap` directly.

- **Access key rules**: 8-128 ASCII visible characters containing both letters and digits. A `FLUXDOWN_TOKEN` that fails these rules is ignored with a warning; it never stops the container from starting.

- **Two ways to initialise, pick one**:
  - **Leave the Access Key field blank** (recommended): use the web wizard and set the key interactively, which is safer.
  - **Fill the Access Key field**: skips the wizard for unattended deployment. It only applies while the instance has never had a key. This path does not generate a bootstrap code, and the key is stored in plain text in the compose file and in the app settings, so avoid it on sensitive hosts.

- **The key is the only barrier.** It logs into the panel and authenticates the management API, MCP and `/rpc`, which is equivalent to root over this service (create or delete downloads, fetch any completed file). Do not share it or commit it; if it leaks, rotate it under Settings → API service.

- **Two persistent directories**:
  | Directory | Purpose |
  |---|---|
  | `data` | SQLite database, logs, access key |
  | `downloads` | Downloaded files (container `HOME=/root`, hence the `/root/Downloads` target) |

  If the download disk should spin down, put `data` on an SSD or cache pool instead, since `/data` keeps writing SQLite, logs and BitTorrent session state.

- **Expose it through a reverse proxy with HTTPS.** The web UI sends the key in a WebSocket subprotocol header and in the query string for file downloads, so plain HTTP leaks it to anyone on the path. The proxy must forward `Upgrade`/`Connection` and keep `Host` as the real browser hostname, otherwise the `/rpc` handshake fails Origin validation and the panel shows "cannot connect to the FluxDown service".

- **The browser extension and iOS client need the management API.** If the extension can add downloads but cannot list tasks, enable "Management API" under Settings → API service in the panel and retest the connection. With a reverse proxy, make sure it forwards requests under `/api/v1/`.

- **MCP endpoint** is on by default in headless mode, authenticated with `Authorization: Bearer <token>` or `X-FluxDown-Token`, at path `/mcp`.
