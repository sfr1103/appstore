## Introduction

**Docker Proxy** Routes Docker Hub, GHCR, Quay, Kubernetes, MCR, Elastic and NVCR through a single local acceleration endpoint, with the HubCMD-UI dashboard for online registry management, image search and traffic monitoring.

## Features

- **Unified registry acceleration**: Routes requests by Host, handles upstream authentication server-side and streams responses; disk cache is optional.
- **HubCMD-UI dashboard**: Manage registries, access control and service settings with hot reload; includes image search, container tools and monitoring.
- **Access control**: IP allow/deny lists and upstream registry credentials help avoid Docker Hub rate limits and protect the endpoint.
- **Persistent configuration**: Config lives in ./config/go-proxy, cache and UI data in ./data, so upgrades keep your settings.

## Installation notes

- **Web UI port** (`PANEL_APP_PORT_HTTP`, default `30080`): open `http://<server-ip>:<Web UI port>/admin` after install. Default login is `root` / `admin@123` — change it immediately.
- **Registry port** (`REGISTRY_PORT`, default `50000`): configure `http://<server-ip>:50000` as a registry mirror in your Docker client.
- **Admin API token / session secret**: random defaults are prefilled and ready to use. If you change them, both services must use the same token. The token must be at least 16 characters and must not be a placeholder such as `change-me` or `admin`, otherwise go-proxy refuses to start.
- **Outbound proxy**: disabled by default. To route egress through an HTTP proxy, edit the compose file after install and add `HTTP_PROXY`, `HTTPS_PROXY` and `NO_PROXY` to both services.

## Security

- The UI service mounts `/var/run/docker.sock`, which is equivalent to host root access. Do not expose the UI port directly to the public internet; place it behind a reverse proxy with authentication.
- The admin API port (container port `5001`) is not published; it is reachable only from HubCMD-UI inside the container network.
