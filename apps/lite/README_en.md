## Introduction

**Lite** is a lightweight server monitoring panel for tracking the online state, CPU and memory usage, traffic and network quality of many servers in one place. Paired with Lite-agent it supports ping and return-route probes, SSL certificate checks, expiry and traffic alerts, and public status pages.

## Features

- **Multi-node monitoring**: online state, CPU, memory, disk, traffic and load for every node in one panel, with desktop list and mobile card layouts.
- **Network quality probes**: ping tasks and return-route probing, split per task into stable, last-hour and latency rows, with routes coloured by type.
- **Traffic and billing**: per-node traffic details and reset cycles, renewal calendar, expiry reminders and billing.
- **Alerts and notifications**: offline, traffic overrun, expiry, packet loss and latency alerts through Telegram, email, webhooks and more.
- **Themes and public pages**: system UI and public themes are independent, with a theme marketplace supporting one-click updates; public status pages can hide selected nodes.
- **Secure access**: admin login, two-factor auth, SSO, session management, API and WebSocket origin validation, built-in HTTPS, reverse proxy and Cloudflare Tunnel.
- **Remote management**: with Lite-agent, remote terminal, file management and remote execution.

## Notes

- **The first visit enters the install guide.** Lite starts in install mode whenever the database has no users, and the page redirects to that guide, where you create the admin account yourself. **There is no fixed default credential.** Follow the wizard on first open.
- **The server does not collect data on its own; it needs Lite-agent.** Add a node in the panel, then open that node's "Node config → deploy command" and run the full command on the target server. Lite `2.4.0` pairs with Lite-agent `2.4.0.0`. Automatic discovery is retired, so new nodes must use a specific node's deploy command.
- **Two ports**:
  | Port | Purpose |
  |---|---|
  | 27777 | Panel HTTP port |
  | 36888 | Built-in HTTPS listener, disabled by default |
  Port 36888 only actually listens after built-in HTTPS is enabled in the admin panel. If you terminate TLS at a reverse proxy, you can skip mapping it.
- **Remote terminal / file management / remote execution** require both "Settings → General → allow remote management" in the panel and `--enable-remote-control` on the agent. Both are off by default.
- **Back up the `data` directory before upgrading.** Lite runs schema migrations during upgrades; let the migration screen report completion before doing anything else and do not interrupt the container. Upstream explicitly requires backing up the whole `data` directory first.
- **The in-app "update now" button is unavailable under Docker by design.** `LITE_DEPLOYMENT=docker` keeps self-update off. Upgrade by pulling a new image and re-creating the container with the same ports and data mount.
- **`TZ` drives scheduled tasks.** Traffic resets and report delivery are computed in this zone; the default is `Asia/Shanghai`.
