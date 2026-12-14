#!/usr/bin/env bash
# repair-installed.sh -- 修复 1Panel 本地应用「已安装实例」缺失的 .env / scripts
#
# 背景（1Panel dev-v2 源码结论）：
#   - install.sh 只刷新应用商店资源目录 /opt/1panel/resource/apps/local，
#     从不改动已安装实例 /opt/1panel/apps/local/<key>/<name>/。
#   - 1Panel 的 runScript() 只从「安装实例目录」读脚本：
#       path.Join(appInstall.GetPath(), "scripts", "uninstall.sh")
#     而这些脚本仅在「安装那一刻」从资源目录复制一次，之后不会同步。
#   - 卸载流程 deleteAppInstall() 的执行顺序：
#       1) compose.Down(...)                 -- .env 缺失只警告，不中止
#       2) runScript(install, "uninstall")   -- 本脚本先前复制进去的 uninstall.sh
#       3) if (DeleteImage) GetContent(GetEnvPath())  -- .env 缺失直接 return err
#     第 3 步没有 ForceDelete 兜底，所以 .env 一丢就永远卸不掉。
#
# 本脚本做的事：
#   1) 扫描已安装实例（以 docker-compose.yml 存在为准）
#   2) .env 缺失或为空 -> 按内置字段表重建（仅占位值，不会覆盖已有 .env）
#   3) 若资源目录存在，把最新版本的 scripts/ 复制进实例，让 uninstall.sh 生效
#
# 用法：
#   sudo bash repair-installed.sh                 # dry run，只打印计划
#   sudo bash repair-installed.sh --apply         # 实际写入
#   sudo bash repair-installed.sh --apply --app cloudreve-new
#
# 单独重建 .env（不依赖资源目录，任何机器可直接跑）：
#   sudo bash repair-installed.sh --apply --env-only
#
# 可选参数：
#   --install-root  已安装实例根目录（默认 /opt/1panel/apps/local）
#   --resource-root 应用商店资源根目录（默认 /opt/1panel/resource/apps/local）

set -uo pipefail

INSTALL_ROOT="${INSTALL_ROOT:-/opt/1panel/apps/local}"
RESOURCE_ROOT="${RESOURCE_ROOT:-/opt/1panel/resource/apps/local}"
APPLY=0
ENV_ONLY=0
ONLY_APP=""

while [ $# -gt 0 ]; do
    case "$1" in
        --apply)         APPLY=1 ;;
        --env-only)      ENV_ONLY=1 ;;
        --app)           ONLY_APP="${2:-}"; shift ;;
        --install-root)  INSTALL_ROOT="${2:-}"; shift ;;
        --resource-root) RESOURCE_ROOT="${2:-}"; shift ;;
        -h|--help)
            sed -n '3,29p' "$0" | sed 's/^# \{0,1\}//'
            exit 0 ;;
        *) echo "unknown argument: $1" >&2; exit 2 ;;
    esac
    shift
done

C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_RED=$'\033[31m'
C_BLUE=$'\033[36m';  C_DIM=$'\033[2m';     C_OFF=$'\033[0m'
info() { printf '%s[info]%s %s\n'  "$C_BLUE"   "$C_OFF" "$*"; }
ok()   { printf '%s[ok]%s %s\n'    "$C_GREEN"  "$C_OFF" "$*"; }
warn() { printf '%s[warn]%s %s\n'  "$C_YELLOW" "$C_OFF" "$*"; }
err()  { printf '%s[err]%s %s\n'   "$C_RED"    "$C_OFF" "$*"; }
dim()  { printf '%s      %s%s\n'   "$C_DIM"    "$*" "$C_OFF"; }

[ "${SKIP_ROOT_CHECK:-0}" -eq 1 ] || [ "$(id -u)" -eq 0 ] \
    || { err "需要 root（要写入 $INSTALL_ROOT），请用 sudo 执行"; exit 1; }
[ -d "$INSTALL_ROOT" ] \
    || { err "找不到已安装实例目录：$INSTALL_ROOT"; \
         dim "先执行：find / -type d -path '*/apps/local' 2>/dev/null | head -5"; \
         dim "再用 --install-root 指定实际路径"; exit 1; }

# ---------------------------------------------------------------------------
# 内置字段表，每行 "appkey KEY=DEFAULT"，取自各应用最新版本 data.yml 的
# formFields（envKey + default）。因此本脚本不依赖资源目录也能重建 .env。
# CONTAINER_NAME 由本脚本补上（它不在 formFields 里，由 1Panel 注入）。
# ---------------------------------------------------------------------------
builtin_pairs() {
    local appkey="$1"
    awk -v k="$appkey" '
        { sub(/\r$/, "") }
        $1 == k {
            # $2.. holds "KEY=VALUE"; split on the FIRST "=" only so values
            # may themselves contain "=" (URLs with query strings, etc).
            line = $0
            sub(/^[[:space:]]+/, "", line)          # strip leading indentation
            sub(/^[^[:space:]]+[[:space:]]+/, "", line)  # drop the appkey field
            eq = index(line, "=")
            if (eq == 0) next
            print substr(line, 1, eq - 1) "=" substr(line, eq + 1)
        }
    ' <<'ENV_TABLE_EOF'
    3x-ui PANEL_APP_PORT_HTTP=2053
    3x-ui XUI_INIT_WEB_BASE_PATH=/
    cloudreve-new PANEL_APP_PORT_HTTP=5212
    cloudreve-new PANEL_APP_ARIA2_PORT=6888
    cloudreve-new PANEL_APP_ARIA2_UDP_PORT=6888
    cloudreve-new TZ=Asia/Shanghai
    danmu-api PANEL_APP_PORT_HTTP=9321
    danmu-api TOKEN=
    danmu-api ADMIN_TOKEN=
    danmu-api SOURCE_ORDER=douban,360,renren,hanjutv
    danmu-api OTHER_SERVER=https://api.danmu.icu
    danmu-api RATE_LIMIT_MAX_REQUESTS=3
    danmu-api DANMU_API_PUBLIC_PROTO=http
    danmu-api UI_THEME=shinyo
    danmu-api LOG_LEVEL=info
    danmu-api TZ=Asia/Shanghai
    decotv PANEL_APP_PORT_HTTP=3000
    decotv USERNAME=admin
    decotv PASSWORD=
    decotv TZ=Asia/Shanghai
    dozzle PANEL_APP_PORT_HTTP=8080
    dozzle TZ=Asia/Shanghai
    fastnet PANEL_APP_PORT_HTTP=3200
    fastnet FASTNET_TOKEN=
    fastnet TZ=Asia/Shanghai
    fluxdown PANEL_APP_PORT_HTTP=17800
    fluxdown FLUXDOWN_LANG=zh
    fluxdown FLUXDOWN_TOKEN=
    ghproxy PANEL_APP_PORT_HTTP=7210
    hubproxy PANEL_APP_PORT_HTTP=5000
    hubproxy ENABLE_FRONTEND=true
    hubproxy MAX_FILE_SIZE=2147483648
    hubproxy RATE_LIMIT=500
    hubproxy RATE_PERIOD_HOURS=3
    hubproxy IP_WHITELIST=127.0.0.1
    lite PANEL_APP_PORT_HTTP=27777
    lite PANEL_APP_PORT_HTTPS=36888
    lite TZ=Asia/Shanghai
    litepan PANEL_APP_PORT_HTTP=5211
    litepan PANEL_APP_PORT_MAGNET_TCP=42069
    litepan PANEL_APP_PORT_MAGNET_UDP=42069
    litepan TZ=Asia/Shanghai
    moontv PANEL_APP_PORT_HTTP=3000
    moontv USERNAME=admin
    moontv PASSWORD=
    moontv TZ=Asia/Shanghai
    moontv-orig PANEL_APP_PORT_HTTP=3000
    moontv-orig USERNAME=admin
    moontv-orig PASSWORD=
    moontv-orig TZ=Asia/Shanghai
    moontvplus PANEL_APP_PORT_HTTP=3000
    moontvplus USERNAME=admin
    moontvplus PASSWORD=
    moontvplus TZ=Asia/Shanghai
    oneimg PANEL_APP_PORT_HTTP=8080
    oneimg APP_URL=http://127.0.0.1:8080
    oneimg TRUSTED_PROXIES=127.0.0.1,172.16.0.0/12
    oneimg MAX_FILE_SIZE=10485760
    pansou PANEL_APP_PORT_HTTP=80
    pansou PANEL_APP_PORT_HTTPS=443
    pansou DOMAIN=localhost
    pansou AUTH_USERS=
    pansou AUTH_JWT_SECRET=
    pansou AUTH_TOKEN_EXPIRY=24
    pansou ENABLED_PLUGINS=
    pansou TZ=Asia/Shanghai
    pixhelf PANEL_APP_PORT_HTTP=3002
    pixhelf TZ=Asia/Shanghai
    rutorrent PANEL_APP_PORT_HTTP=80
    rutorrent PANEL_TORRENTING_PORT=51413
    rutorrent PANEL_DHT_PORT=6881
    rutorrent TZ=Asia/Shanghai
    taosync PANEL_APP_PORT_HTTP=8023
    taosync PANEL_APP_PORT_HTTPS=8025
    taosync TAO_PASSWORD=
    taosync TZ=Asia/Shanghai
    tyopen PANEL_APP_PORT_HTTP=10000
    tyopen TYOPEN_ADMIN_PASSWORD=
    tyopen TYOPEN_JWT_SECRET=
    tyopen TYOPEN_SITE_URL=
    tyopen TYOPEN_TRUSTED_PROXIES=127.0.0.1
    tyopen TZ=Asia/Shanghai
    videox PANEL_APP_PORT_HTTP=3100
    videox MEDIA_FOLDER_PATH=/opt/videox/media
    videox TZ=Asia/Shanghai
ENV_TABLE_EOF
}

# Emit KEY=VALUE lines for one app from the builtin table.
# Always prepends CONTAINER_NAME, which 1Panel injects separately from formFields.
emit_builtin_env() {
    local appkey="$1" pairs
    pairs="$(builtin_pairs "$appkey")" || return 1
    [ -n "$pairs" ] || return 1
    printf 'CONTAINER_NAME=%s\n' "$appkey"
    printf '%s\n' "$pairs"
}

# 资源目录里最新版本目录（按语义排序）
newest_resource_version() {
    local appkey="$1" dir="$RESOURCE_ROOT/$appkey"
    [ -d "$dir" ] || return 1
    ls -1 "$dir" 2>/dev/null | grep -E '^v?[0-9]' | sort -V | tail -1
}

# 兜底：资源目录里有 data.yml 时解析它（覆盖内置表未收录的应用）
pairs_from_datayml() {
    local appkey="$1" datafile="$2"
    command -v python3 >/dev/null 2>&1 || return 1
    python3 - "$appkey" "$datafile" <<'PY'
import sys
try:
    import yaml
except ImportError:
    sys.exit(1)
appkey, path = sys.argv[1], sys.argv[2]
d = yaml.safe_load(open(path, encoding="utf-8")) or {}
fields = (d.get("additionalProperties") or {}).get("formFields") or []
print(f"CONTAINER_NAME={appkey}")
for f in fields:
    k = f.get("envKey")
    if not k:
        continue
    v = f.get("default")
    print(f"{k}={'' if v is None else v}")
PY
}

n_env=0; n_scripts=0; n_skip=0

if [ "$APPLY" -eq 0 ]; then
    warn "DRY RUN - 不会写入任何文件。确认无误后加 --apply"
else
    info "APPLY 模式 - 缺失的文件会被创建"
fi
echo

for appdir in "$INSTALL_ROOT"/*/; do
    [ -d "$appdir" ] || continue
    appkey="$(basename "$appdir")"
    [ -n "$ONLY_APP" ] && [ "$appkey" != "$ONLY_APP" ] && continue

    for instdir in "$appdir"*/; do
        [ -d "$instdir" ] || continue
        instname="$(basename "$instdir")"
        [ -f "$instdir/docker-compose.yml" ] || continue   # 真实实例才有 compose

        echo "--- $appkey/$instname"

        # ---- 1) .env -------------------------------------------------------
        if [ -s "$instdir/.env" ]; then
            dim ".env 已存在（$(wc -l < "$instdir/.env" | tr -d ' ') 行），保持不动"
        else
            pairs=""
            if pairs="$(emit_builtin_env "$appkey")" && [ -n "$pairs" ]; then
                src_desc="内置字段表"
            else
                ver="$(newest_resource_version "$appkey" || true)"
                datafile=""
                [ -n "$ver" ] && [ -f "$RESOURCE_ROOT/$appkey/$ver/data.yml" ] \
                    && datafile="$RESOURCE_ROOT/$appkey/$ver/data.yml"
                if [ -z "$datafile" ]; then
                    for cand in "$RESOURCE_ROOT/$appkey"/*/data.yml; do
                        [ -f "$cand" ] && { datafile="$cand"; break; }
                    done
                fi
                if [ -z "$datafile" ] || ! pairs="$(pairs_from_datayml "$appkey" "$datafile")"; then
                    warn "$appkey 未收录且资源目录无 data.yml，跳过"
                    n_skip=$((n_skip+1))
                    continue
                fi
                src_desc="$appkey/$(basename "$(dirname "$datafile")")/data.yml"
            fi
            if [ "$APPLY" -eq 1 ]; then
                printf '%s\n' "$pairs" | sed '/^$/d' > "$instdir/.env"
                chmod 644 "$instdir/.env"
                ok ".env 已重建（来源：$src_desc）"
            else
                dim "将重建 .env（来源：$src_desc）"
            fi
            n_env=$((n_env+1))
        fi

        # ---- 2) scripts/ ---------------------------------------------------
        if [ "$ENV_ONLY" -eq 1 ]; then
            continue
        fi
        srcscripts=""
        ver="$(newest_resource_version "$appkey" || true)"
        [ -n "$ver" ] && [ -d "$RESOURCE_ROOT/$appkey/$ver/scripts" ] \
            && srcscripts="$RESOURCE_ROOT/$appkey/$ver/scripts"
        if [ -z "$srcscripts" ]; then
            for cand in "$RESOURCE_ROOT/$appkey"/*/scripts; do
                [ -d "$cand" ] && { srcscripts="$cand"; break; }
            done
        fi
        if [ -z "$srcscripts" ]; then
            dim "资源目录无 scripts/，跳过（不影响 .env 修复）"
        else
            if [ "$APPLY" -eq 1 ]; then
                mkdir -p "$instdir/scripts"
                cp -f "$srcscripts"/*.sh "$instdir/scripts/" 2>/dev/null || true
                chmod 755 "$instdir/scripts"/*.sh 2>/dev/null || true
                ok "scripts/ 已同步（来源：$(basename "$(dirname "$srcscripts")")）"
            else
                dim "将同步 scripts/（来源：$(basename "$(dirname "$srcscripts")")）"
            fi
            n_scripts=$((n_scripts+1))
        fi
    done
done

echo
info "汇总"
dim ".env 重建：      $n_env"
dim "scripts 同步：   $n_scripts"
dim "跳过：           $n_skip"
echo
if [ "$APPLY" -eq 0 ]; then
    warn "dry run 结束，未改动任何文件。加 --apply 才写入。"
else
    ok "完成。回 1Panel 面板重试卸载。"
    dim "如果只是想卸载、不想删镜像：取消勾选「删除镜像」也能过，"
    dim "因为读 .env 的那段代码只在该勾选为 true 时执行。"
fi
