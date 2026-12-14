#!/bin/bash
# myip init hook.
#
# Generated from official installation evidence:
#   - https://github.com/jason5ng32/MyIP/blob/main/server/datasets/as-org-db.js
#     and the sibling modules define the dataset locations as
#       path.join(__dirname, '../../common/<name>-db')
#     i.e. /app/common/{maxmind-db,as-org-db,as-rel-db,oui-db,peeringdb-db}.
#   - https://github.com/jason5ng32/MyIP/blob/main/server/datasets/dataset-updater.js
#     does `await fsp.mkdir(row.dir, { recursive: true })`, so the directories
#     are created at runtime, NOT shipped in the image.
#   - Verified against jason5ng32/myip:v8.2.0: none of the five directories
#     exist inside the image.
#
# These directories are bind-mounted from ./datasets so the multi-hundred-MB
# GeoIP/ASN downloads survive a container rebuild. Creating them up front keeps
# Docker from auto-creating them as root-owned afterwards, and gives the mount
# a stable target.
set -euo pipefail

mkdir -p \
    datasets/maxmind-db \
    datasets/as-org-db \
    datasets/as-rel-db \
    datasets/oui-db \
    datasets/peeringdb-db

chmod 755 datasets datasets/*-db 2>/dev/null || true

echo "init: dataset directories ready"