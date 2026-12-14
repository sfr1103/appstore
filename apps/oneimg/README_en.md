## Introduction

**OneImg** is a self-hosted image hosting and gallery system that combines upload, management, delivery, synchronization and storage switching into a single workflow. It supports six storage backends: local disk, Cloudflare R2, S3-compatible storage, FTP, WebDAV and Telegram. Image URLs stay stable while the underlying storage can be switched transparently.

## Features

- **Multiple upload methods**: Ctrl+V clipboard paste, drag and drop, multi-file selection and remote URL upload, all with live progress and byte-level format validation instead of trusting the browser-declared MIME type.
- **Unified storage management**: Local disk, Cloudflare R2, S3-compatible storage (Alibaba OSS and others), FTP, WebDAV and Telegram can be combined and managed from one interface.
- **Stable, migratable links**: Every image keeps a fixed URL across storage switches, and disabled remote sources fall back to local reads without interrupting service.
- **Security**: Proof-of-work login, AES-256-GCM image encryption, bcrypt password storage, session expiry, SSRF protection and transcoding rate limits.
- **Admin console**: Image listing with tags, multi-user roles and permissions, per-user upload quotas, storage status and capacity metrics, and global settings.
- **Interface**: Dark and light themes, fully responsive layout, mobile friendly.

## Notes

- **The Site URL field is mandatory in practice.** Every image URL the app returns is built from it and the request Host is never reflected. Leave it at `http://127.0.0.1:8080` and all links the panel hands out break in a browser. Behind a reverse proxy, enter the final public address such as `https://img.example.com`.
- **First login**: the account name comes from `DEFAULT_USER` (default `admin`). From v3.5.6 the password is randomly generated on first start (43 characters) and written to `.initial_admin_password` in the data directory; it is never printed to the log. Read it with:

  ```
  docker exec <container-name> cat /app/data/.initial_admin_password
  ```

  Versions up to v3.5.5 used the fixed password `123456`. Change it right after logging in and delete the file.
- **Reverse proxy**: `127.0.0.1,172.16.0.0/12` is pre-filled, covering a local 1Panel reverse proxy and proxies inside the Docker network. Leaving it empty turns the per-IP login limit (30 per minute) into a site-wide budget, so one visitor can lock everyone out.
- **Persistence**: `data` (SQLite database, `SESSION_SECRET`, `CONFIG_SECRET`, the initial password file) and `uploads` (locally stored images). Both must be kept when upgrading.
- **Secrets**: `SESSION_SECRET` and `CONFIG_SECRET` are generated on first start and persisted under `data`, so no manual configuration is needed. Once encrypted storage is enabled, `CONFIG_SECRET` cannot be changed or previously encrypted content becomes unreadable. Include the `data` directory in your backups.
- **Upload limit**: 10 MB (10485760 bytes) by default, with an additional 32 MB hard cap inside the binary. Restart the container after changing it.
- **Database**: SQLite by default, suitable for individuals and small teams. To use MySQL or PostgreSQL, edit `DB_TYPE` and the `DB_*` environment variables in the compose file.
