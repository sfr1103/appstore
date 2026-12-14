## Introduction

**TaoSync** is an automated file synchronization tool that works with a built-in storage engine or OpenList / AList v3+. It syncs drives and local disks by rule, with scheduled jobs, directory mapping and filters, full and incremental-only modes, failure retries, encrypted directory backups, linked jobs and multi-channel notifications, all managed from a compact web UI.

## Features

- **Two engines**: use the built-in storage engine (local disk, SMB, FTP, SFTP, WebDAV) or connect to OpenList / AList v3+.
- **Two sync modes**: full mode keeps the destination identical to the source; incremental mode only fills in files missing at the destination.
- **Rule-based sync**: directory mapping, include and exclude rules, renaming, plus time and size filters.
- **Encrypted directory backup**: use any existing storage directory as an encrypted backup target, encrypting both contents and filenames while showing original names on browse.
- **Retries and linked jobs**: retry failed files individually or in bulk, and trigger follow-up jobs immediately or with a delay.
- **Multi-channel notifications**: DingTalk, ServerChan, WeCom app messages, Lark, Bark, pushPlus, PushDeer and custom webhooks, each with a failure-only option.
- **Bounded storage use**: configurable retention for task records and logs.

## Notes

- **The login account is always `admin`, and the password works in two ways**:
  - **Leave the initial admin password field blank** (recommended): the program generates a random password, which you read from the log.
    ```
    docker logs <container> | head -40
    # or read the log file in the data directory
    cat <app-directory>/data/log/sys_*.log | head -3
    ```
  - **Fill the initial admin password field**: log in with that value directly.

  Both paths **only apply when the database is first created.** Changing the field later does not reset an existing password; use System Settings in the panel to change it.

- **Change the password right after logging in.** The upstream README warns against exposing this service to the public internet: it has basic protection but cannot guarantee safety. If public access is required, use a strong password and enable SSL.

- **Two ports**:
  | Port | Purpose |
  |---|---|
  | 8023 | Web panel over HTTP |
  | 8025 | Built-in HTTPS, disabled by default |

  HTTPS is enabled in System Settings. It defaults to 8025 and **refuses to use 8024 or the current HTTP port**. HTTP and HTTPS need separate logins. If TLS is terminated at a reverse proxy, mapping 8025 is unnecessary.

- **Configuration precedence: `data/config.ini` > environment variables > defaults.** This matters: the four settings editable online in System Settings (task record retention, task timeout, source full-scan period, Aliyun Drive auth server) are written to `data/config.ini` when saved, and **those values then override any environment variable in the compose file** until you edit or remove those lines.

- **Syncing local files needs an extra mount.** The built-in engine only sees container paths. To sync host directories, add a mapping:

  ```yaml
  volumes:
    - ./data:/app/data
    - ./storage/photos:/storage/photos
  ```

  Then select `/storage/photos` inside the panel.

- **When deployed alongside OpenList**, use `http://openlist:5244` as the engine address (service names work inside the compose network). This package does not bundle OpenList.

- **Back up the encryption key separately.** Upstream states that if both the key and the TaoSync database are lost, the encrypted files cannot be recovered. When moving an encrypted backup, copy the name records along with the ciphertext.

- **Data directory**: `data` holds the SQLite database, logs, `config.ini` and encryption keys. Back up the whole directory before upgrading.
