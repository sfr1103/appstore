# 1Panel 本地应用包集合

Self-built local apps for the [1Panel](https://1panel.cn/) app store. Each folder
follows the 1Panel local-app layout and can be copied straight into
`/opt/1panel/resource/apps/local/`.

## One-command install (recommended)

The primary repo lives on **cnb**, mirrored to **Gitee / GitCode**; content is identical:

| Platform | Repository | Supports `curl \| bash` | Notes |
|---|---|---|---|
| cnb (primary) | https://cnb.cool/u/sfr97/appstore | ❌ clone first | Auto-update and builds run here |

> The cnb web URL now carries a `/u/` prefix (`https://cnb.cool/u/sfr97/appstore`).
> **Git still clones without it**: `https://cnb.cool/sfr97/appstore.git`
> — the `/u/` form answers git with 400 and cannot be cloned.
| Gitee | https://gitee.com/fr97/appstore | ✅ yes | Faster in mainland China, raw files work |
| GitCode | https://gitcode.com/fr97/appstore | ❌ clone first | Faster in mainland China, anonymous clone works |

### Install

**cnb (primary, clone first)**

```bash
rm -rf /tmp/1p-apps && git clone --depth 1 https://cnb.cool/sfr97/appstore.git /tmp/1p-apps
sudo bash /tmp/1p-apps/install.sh
```

**Gitee (one line)**

```bash
sudo bash -c "$(curl -fsSL https://gitee.com/fr97/appstore/raw/main/install.sh)"
```

**GitCode (clone first)**

```bash
rm -rf /tmp/1p-apps && git clone --depth 1 https://gitcode.com/fr97/appstore.git /tmp/1p-apps
sudo bash /tmp/1p-apps/install.sh
```

> **Why only Gitee supports `curl | bash`**
> GitCode's raw host (`raw.gitcode.com`) returns 403 "preview not supported", not the
> file content, and cnb provides no raw text feedable to `bash`. Feeding HTML to
> `bash` fails with `Argument list too long` or `invalid option name pipefail`, so
> cnb / GitCode require cloning first.
>
> **Which source does the one-liner actually use?** The installer tries
> **GitCode → Gitee** in order and falls through on failure, so the Gitee `curl | bash`
> pulls repo content from a mainland mirror first.

### Uninstall

**Gitee (one line)**

```bash
sudo bash -c "$(curl -fsSL https://gitee.com/fr97/appstore/raw/main/uninstall.sh)"
```

**GitCode (clone first)**

```bash
rm -rf /tmp/1p-apps && git clone --depth 1 https://gitcode.com/fr97/appstore.git /tmp/1p-apps
sudo bash /tmp/1p-apps/uninstall.sh
```

Dry run (list only, delete nothing):

```bash
sudo bash /tmp/1p-apps/uninstall.sh --dry-run
```

Uninstall only removes directories carrying the `.repo-source` marker (i.e. installed
by this script). It **never touches** official apps, other third-party stores, or
directories you copied in by hand. It prints the list and asks for `yes` before
deleting. Removing app directories does **not** affect running containers or their
volumes.

### What the installer does

1. Clones the repo to `/opt/1panel/appstore-sync/repo`
2. Copies every app under `apps/` into `/opt/1panel/resource/apps/local/`
3. Tells you to refresh the local list in the panel

### Safety behaviour

| Case | Handling |
|---|---|
| First install | Copy directly, write `.repo-source` marker |
| Newer version of our app | Back up the old dir to the work dir, then replace |
| Content identical | **Skip**, no needless replacement |
| Same-name dir not ours (official/other store) | **Never overwrite**, skip and report |
| 1Panel not under `/opt` | Set `APP_LOCAL_DIR=/your/path` |

Re-running is idempotent: from the second run it reports "unchanged N" when there is
no update.

### After install, in the panel (the script cannot drive the UI)

1. App Store → top-right "More" → "Local"
2. Click "Update app list"
3. Install what you need

## Manual install (without the script)

Clone from any of the platforms:

```bash
git clone https://cnb.cool/sfr97/appstore.git    # cnb (primary; public, no token needed)
git clone https://gitee.com/fr97/appstore.git     # Gitee
git clone https://gitcode.com/fr97/appstore.git  # GitCode

cd appstore
```

Layout per app:

```
apps/<key>/
  logo.png                  300x300 icon
  README.md / README_en.md  docs (zh / en)
  data.yml                  app metadata (10 languages)
  <version>/                version dir (matches the image tag)
    data.yml                install form fields
    docker-compose.yml      compose
    data/ or config/        data dir placeholders
    scripts/init.sh         init script when required
```

## App list

| App | key | Version | Notes |
|---|---|---|---|
| FastNet diagnostics | `fastnet` | latest | In-browser network check, NAT/IPv6, speed test |
| Pixhelf gallery | `pixhelf` | 0.3.6 | Rust photo gallery, Chinese + image search |
| VideoX | `videox` | 2.1.1 | Multi-source video aggregation + netdisk library |
| MoonTVPlus | `moontvplus` | 227.1.0 | Search, super-res, danmaku, watch party (2 services) |
| DecoTV | `decotv` | 1.5.0 | Multi-audio, cast, private library (2 services) |
| MoonTV (LunaTV) | `moontv` | 100.1.3 | Enhanced player (2 services, kvrocks) |
| MoonTV lite | `moontv-orig` | 4.8.0 | Original lightweight branch (2 services, redis) |
| ruTorrent | `rutorrent` | 3.10-ls122 | BitTorrent client |
| Dozzle | `dozzle` | 11.5.0 | Real-time Docker log viewer |
| Cloudreve | `cloudreve-new` | 4.19.5 | Self-hosted cloud drive |
| Docker Proxy | `docker-proxy` | 5.1.9 | Multi-registry acceleration + HubCMD UI (2 services) |
| magpie | `magpie` | 0.1.7195 | Pools every AI plan into one gateway for Claude Code / Codex (2 ports) |
| Others | `3x-ui` `danmu-api` `fluxdown` `ghproxy` `hubproxy` `lite` `litepan` `oneimg` `pansou` `taosync` `tyopen` | see each dir | — |

## Important notes

### About "historical versions"

This repo records version history from its first commit onward. **Each app currently
has exactly one version directory** (matching the image tag used when it was built);
there are no older version packages to backfill — previous iterations were not kept.

From the first commit of this repo, every future app-package update becomes its own
commit in git history:

```bash
git log --oneline -- apps/dozzle
```

### Fixes applied

These packages correct issues in the original docker-compose files, notably:

- **Wrong port**: Cloudreve's web UI is 5212 (6888 is aria2); ruTorrent's 5000 is the
  internal scgi port and is no longer published
- **Wrong data dir**: Pixhelf moved from `.pixhelf-cache` to `.pixhelf-data` (the old
  name aborts startup); Cloudreve data lives at `/cloudreve/data`
- **Read-only mount**: Pixhelf's gallery must be read-write to support uploads
- **Image tags**: several floating `latest` tags pinned (some projects' `latest` does
  not equal the release digest)
- **Storage volumes**: kvrocks-based apps require a named volume (the config file
  lives inside the data dir and a bind mount would hide it)

Per-app details are in each `README.md`.

## Security

- Contains film/TV aggregation apps; **for personal study only — do not share instances publicly**.
- Some apps mount `docker.sock` (e.g. Dozzle), which is root-equivalent on the host —
  **never expose them to the public internet**.
- Replace all default passwords; follow local law and each project's license.

## License

Package metadata and compose files are organized here; the apps themselves belong to
their upstream projects. Follow each license (LunaTV is CC BY-NC-SA, Cloudreve is GPL,
most others MIT).
