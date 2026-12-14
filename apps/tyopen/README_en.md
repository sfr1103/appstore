## Introduction

**TyOpen** is a lightweight direct-link sharing tool for China Telecom Cloud (cloud.189.cn). After signing in with a cloud account you can turn a file or folder into a share link that exposes only that one item, never the full file listing. Shares support passwords, expiry and download limits, and the panel adds file management plus WebDAV mounting.

## Features

- **Direct-link sharing**: generate one link and the recipient downloads directly, without exposing the account's full file listing.
- **Access control**: shares can require a password, expire at a set time and cap the number of downloads.
- **File management**: manage cloud files from the panel, including upload, directory creation and browsing, with a REST API.
- **WebDAV mounting**: exposes WebDAV so the cloud drive mounts as a local disk on Windows, macOS and Linux.
- **Two login methods**: sign in with the cloud account password, or paste a web-session cookie. A saved cookie takes priority, and expiry is reported explicitly.

## Notes

- **Three required fields, prepare them before installing**:

  | Field | Rule | Purpose |
  |---|---|---|
  | Admin password | **at least 12 characters** | Panel login, account is always `admin` |
  | JWT secret | **at least 32 random characters** | Session signing; leaking it allows forged logins |
  | Site URL | full URL | Share links and QR codes are generated from it |

  **A wrong Site URL breaks every share link.** With `http://localhost:10000` or a private IP, links you send out will not open for anyone else. For public access use the final domain, for example `https://pan.example.com`.

- **The admin password only applies once.** After a password hash exists in the database the environment variable has no effect; change the password under System Settings → Change password. Doing so invalidates existing sessions, including WebDAV bearer tokens.

- **A reverse proxy requires the Trusted Proxies field.** By default the program **trusts no `X-Forwarded-*` header at all**, so behind a proxy without this setting every visitor is logged as the proxy's single IP, throwing off access logs and download-limit accounting. The field defaults to `127.0.0.1` for a local proxy; when the proxy sits inside the Docker network, use that range instead (for example `172.16.0.0/12`).

- **WebDAV mounting**:
  - URL: `http://<site-url>/dav/`
  - Auth: Basic Auth, account defaults to `admin`, and the password is set separately under System Settings → WebDAV mounting (**not the same as the login password**)
  - Windows: `net use Z: http://IP:port/dav/ /user:admin your-webdav-password`
  - Linux: `sudo mount -t davfs http://IP:port/dav/ /mnt/webdav`

- **Cloud login advice**: start with the account password. If China Telecom captchas appear too often, switch to cookie login under Cloud config → Cookie login (fallback). A saved cookie takes priority and **is never refreshed automatically**; paste a new one when it expires, or clear it to return to password mode.

- **Data directory**: `data` holds the SQLite database (`tyopen.db`) and settings. The program tightens it to `0700` and the database file to `0600`, so make sure the container can write there. Back up the whole directory before upgrading.

- **This service can read and write your cloud drive** - do not leak the password, JWT secret or cookie. Use HTTPS in production and avoid exposing the plain port to the internet.
