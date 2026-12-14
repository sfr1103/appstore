## Introduction

**3x-ui** is an advanced open-source web control panel for managing Xray-core servers. It provides a clean, multi-language interface to deploy, configure and monitor a wide range of proxy and VPN protocols, from a single server to multi-node deployments.

## Features

- **Multi-protocol inbounds**: VLESS, VMess, Trojan, Shadowsocks, WireGuard, AmneziaWG, TUIC v5, Hysteria2, MTProto, HTTP, SOCKS (Mixed), Tunnel and TUN.
- **Modern transports and security**: TCP (Raw), mKCP, WebSocket, gRPC, HTTPUpgrade and XHTTP, secured with TLS, XTLS and REALITY.
- **Per-client management**: Traffic quotas, expiry dates, IP limits, HWID device limits, scheduled renewal, live online status, plus one-click share links, QR codes and subscriptions.
- **Traffic statistics**: Per inbound, per client and per outbound, with reset controls.
- **Built-in subscription server**: Raw, JSON and Clash output, selected automatically from the client User-Agent.
- **Multi-node support**: Manage and scale across multiple servers from a single panel, including cloning inbounds to other nodes.
- **Outbound and routing**: WARP, NordVPN, PIA, custom routing rules, load balancers and outbound proxy chaining.
- **Flexible storage**: SQLite by default, PostgreSQL supported.
- **14 UI languages** with dark and light themes.

## Notes

- This package runs with host networking and the `NET_ADMIN` / `NET_RAW` capabilities required by the bundled Fail2ban. The panel port and inbound ports listen directly on the host, so the port entered at install time is the panel port.
- The panel is served at `http://<server-ip>:<port>/`. The default credentials are `admin` / `admin`. When an existing database is reused, the stored configuration applies; run `x-ui setting -show true` inside the container to read the current values.
- Change the username, password, port and web base path right after the first login, and enable two-factor authentication.
- Persistent directories: `db` (SQLite database and panel configuration), `cert` (TLS certificates) and `acme` (acme.sh renewal state). They survive container recreation.
- New inbound ports do not require editing the compose file; create them inside the panel. Open the same ports in your cloud security group when applicable.
