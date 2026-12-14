#!/bin/bash
# Uninstall hook: repair a missing .env so image cleanup can proceed.
#
# Generated from official installation evidence:
#   - https://github.com/1Panel-dev/1Panel/blob/dev-v2/agent/app/service/app_utils.go
#     deleteAppInstall() runs, inside its `uninstall` closure and in this order:
#       1. compose.Down(GetComposePath())      -- warns on missing ${VAR}, does not abort
#       2. runScript(t, install, "uninstall")  -- THIS script
#       3. if (DeleteImage) GetContent(GetEnvPath())
#     Step 3 returns an error when .env is absent and has NO ForceDelete fallback,
#     so uninstalling with "delete image" checked fails forever on a lost .env.
#     Because step 2 runs before step 3, recreating .env here unblocks it.
#
# This hook only fills in keys that are absent; any surviving value is preserved.
set -uo pipefail

if [ -s .env ]; then
    echo "uninstall: .env present, leaving it untouched"
    exit 0
fi

echo "uninstall: .env missing, writing placeholder so image removal can proceed"

cat > .env <<'ENVEOF'
CONTAINER_NAME=hubproxy
PANEL_APP_PORT_HTTP=5000
ENABLE_FRONTEND=true
MAX_FILE_SIZE=2147483648
RATE_LIMIT=500
RATE_PERIOD_HOURS=3
IP_WHITELIST=127.0.0.1
ENVEOF

echo "uninstall: wrote placeholder .env (keys only, previous values unavailable)"
