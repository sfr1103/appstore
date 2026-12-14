## Introduction

**Cloudreve-New** is an unofficial GPL-3.0 fork of the [Cloudreve v4 community source](https://github.com/cloudreve/Cloudreve), maintained at [sfr97/Cloudreve-New](https://github.com/sfr97/Cloudreve-New).

Its difference from official v4 is that features upstream reserves for Pro ship directly here. Everything else is identical.

### Pro features included over official v4

| Feature | Description |
| --- | --- |
| **Abuse reports** | Users can report offending files; admins handle them in the dashboard |
| **Audit logs** | Records sensitive actions by users and admins, traceable |
| **SSO / OIDC** | Integrates with a central identity provider for single sign-on |
| **VAS payments** | Virtual value-added service payments (storage, membership, etc.) |
| **Share link ACLs** | Fine-grained access control on share links |
| **Per-group storage policies** | Different groups can bind different storage policies and quotas |

### Official vs this package

| Item | Official Cloudreve | This package |
| --- | --- | --- |
| Version | 4.19.1 | **4.30.0** |
| License | GPL-3.0 | GPL-3.0 (same) |
| Base features | Same | Same |
| Pro features | Paid | **Included** |
| Official support | Yes | No (community maintained) |

> This package is community maintained with no official support. Use the official build where an officially supported release is required.

## Features

- **Multi-backend storage**: local, S3-compatible, OneDrive, Google Drive, WebDAV, 115 and more, mixable
- **Sharing and permissions**: share links (password/expiry), multi-user, groups, per-folder permissions
- **Offline download**: built-in aria2 to pull magnet/HTTP links into the drive
- **WebDAV**: provides a WebDAV endpoint to mount on your OS or other clients
- **Online preview**: image/video/document thumbnails and metadata via bundled ffmpeg, vips and libreoffice
- **Web management**: a modern file manager with drag-drop upload, batch ops and search
- **Pro features**: abuse reports, audit logs, SSO/OIDC, VAS payments, share ACLs, per-group storage policies

## Usage

Once installed, open:

```
http://<server-ip>:<web-port>/
```

**The first launch shows an install wizard** to create the admin account and choose the database/storage.

### ⚠️ Ports (important)

Cloudreve's **web UI port is 5212, not 6888.** This package maps them correctly:

| Port | Purpose | This package |
|---|---|---|
| 5212 (container) | **Web UI / API** | Mapped (required, else the UI is unreachable) |
| 6888/tcp | Bundled aria2 RPC | Mapped (offline/BT download) |
| 6888/udp | aria2 DHT | Mapped (BT download) |

> If you only map 6888 (as the original compose did), the web UI is **completely unreachable** — 6888 is the aria2 download port. This package fixes that.

### Persistence

Everything lives under `/cloudreve/data` (mounted at `./data`):
- database (default SQLite, `cloudreve.db`)
- config
- upload temp
- aria2 session

**Back up `./data`** — it is the identity and index of the whole drive.

### Database

This single-container build uses **SQLite by default** (inside `/cloudreve/data`), so it works out of the box with no external DB.

For production / higher concurrency, the official recommendation is **PostgreSQL + Redis**: add the two sidecars and set `CR_CONF_Database.*` / `CR_CONF_Redis.*` env vars (commented examples in the compose).

## About this image

This package uses the self-built image **`ghcr.io/sfr97/cloudreve-new`**
(source: [sfr97/Cloudreve-New](https://github.com/sfr97/Cloudreve-New)).
It is **not** the official `cloudreve/cloudreve` image.

Current state:

- The image publishes **only `latest`** (plus `sha-<commit>` tags); no version tags yet
- So this app has a **single `latest` version dir**. Once upstream publishes
  versioned tags, it will be split into one version dir per tag for easy rollback
- The image exposes `5212/tcp` (web/API) and `6888/tcp` + `6888/udp`
  (aria2 RPC + DHT), matching this package's port mapping
- `CR_ENABLE_ARIA2=1` and other defaults are baked into the image; no extra config needed

> `latest` floats: installing at different times may pull different builds.
> To pin a build, use the digest form:
> `ghcr.io/sfr97/cloudreve-new@sha256:<digest>`.


## Security notes

- **Set a strong password** right after the install wizard.
- For public access, use an HTTPS reverse proxy.
- Offline download/aria2 can be abused; enforce access control.
- Comply with local law; do not store/share infringing content.

## License

Cloudreve is open source (GPL); see the upstream repository for details.
