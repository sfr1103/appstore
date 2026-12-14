#!/bin/bash
# Cloudreve init hook.
#
# Generated from official installation evidence:
#   - https://github.com/1Panel-dev/1Panel/blob/dev-v2/agent/app/service/app_utils.go
#     copyData() writes .env via env.Write(path.Join(appDir, ".env")) from the
#     form-field params, then runs init.sh before `docker compose up`.
#   - https://github.com/1Panel-dev/1Panel/blob/dev-v2/agent/app/service/app_install.go
#     UpdateWithBeforeRestart()/updateInstallInfoInDB() read .env as the source of
#     truth for params and ports; they rewrite it but never rebuild it from the DB.
#     A missing .env therefore breaks both compose startup and parameter editing.
#
# 1Panel writes .env into the install directory from the form fields, then runs
# this script before starting the container. The .env file is what feeds every
# ${VAR} in docker-compose.yml, so a missing .env breaks both `docker compose up`
# and 1Panel's own parameter/port editing (those read .env as the source of truth
# instead of rebuilding it from the database).
#
# This hook therefore only repairs a *missing or empty* .env at install/upgrade
# time. It cannot help a file deleted while the container is already running,
# because init.sh is not re-run by ordinary parameter updates.
set -euo pipefail

# The install directory is the working directory 1Panel invokes us from.
INSTALL_DIR="$(pwd)"

if [ -s .env ]; then
    echo "init: .env present, leaving it untouched"
    exit 0
fi

echo "init: .env missing or empty, regenerating from package defaults"

# Fall back to the values declared in the package data.yml. Anything already
# exported by 1Panel wins, so user-chosen ports are preserved when available.
: "${CONTAINER_NAME:=cloudreve-new}"
: "${PANEL_APP_PORT_HTTP:=5212}"
: "${PANEL_APP_ARIA2_PORT:=6888}"
: "${PANEL_APP_ARIA2_UDP_PORT:=6888}"
: "${TZ:=Asia/Shanghai}"

cat > .env <<EOF
CONTAINER_NAME=${CONTAINER_NAME}
PANEL_APP_PORT_HTTP=${PANEL_APP_PORT_HTTP}
PANEL_APP_ARIA2_PORT=${PANEL_APP_ARIA2_PORT}
PANEL_APP_ARIA2_UDP_PORT=${PANEL_APP_ARIA2_UDP_PORT}
TZ=${TZ}
EOF

echo "init: wrote ${INSTALL_DIR}/.env"
echo "init: WARNING the ports below are package defaults, not your previous values."
echo "init: adjust them in the 1Panel app parameters before exposing the service."

# Data dir is created by 1Panel as an empty placeholder; make sure it exists so
# the SQLite database and config land somewhere writable.
mkdir -p data
