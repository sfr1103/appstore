#!/usr/bin/env bash
# ============================================================================
# 1Panel 本地应用一键安装 / 更新脚本
#
# 用法：
#   sudo bash -c "$(curl -fsSL https://raw.githubusercontent.com/sfr97/appstore/main/install.sh)"
#   Gitee 同样支持：https://gitee.com/fr97/appstore/raw/main/install.sh
#   注意：GitCode 的 raw 地址回 403，拿不到文件内容，所以自举只能用 GitHub / Gitee。
#
# 做什么：
#   1. 克隆本仓库到临时工作目录（按 GitCode -> Gitee -> GitHub 顺序尝试）
#   2. 把 apps/ 下所有应用复制到 /opt/1panel/resource/apps/local/
#   3. 提示你在面板里刷新「本地」应用列表
#
# 安全设计：
#   - 不覆盖官方/其他第三方商店的同名应用（判断依据见 is_ours）
#   - 更新自己装的应用时先备份为 <key>.bak
#   - set -eu，出错即停；bash 下额外开启 pipefail
# ============================================================================

# ---------- 兼容层 ----------
# 脚本主体只用 POSIX 语法，所以在 sh / dash 下也能跑。这一段是额外保险：
# 若被 sh 调用且 $0 是可读文件，就切回 bash 重跑，让 pipefail 这类更严格的
# 行为生效（管道中间命令失败也能被捕获）。
# 通过管道执行（curl ... | sh）时 $0 不是文件，切换不了也没关系 —— 主体不依赖 bash。
if [ -z "${BASH_VERSION:-}" ]; then
    if command -v bash >/dev/null 2>&1 && [ -n "${0:-}" ] && [ -r "$0" ]; then
        exec bash "$0" "$@"
    fi
fi

set -eu
# pipefail 是 bash 专有；dash 下没有它，脚本逻辑也不依赖它。
# 已由上面的自举保证：dash 下能切 bash 就切，切不了（管道执行）也不影响正确性。
case "${BASH_VERSION:-}" in
    "") : ;;
    *) set -o pipefail ;;
esac

# ---------- 配置 ----------
APP_LOCAL_DIR="${APP_LOCAL_DIR:-/opt/1panel/resource/apps/local}"
WORK_DIR="${WORK_DIR:-/opt/1panel/appstore-sync}"

REPO_GITCODE="https://gitcode.com/fr97/appstore.git"
REPO_GITEE="https://gitee.com/fr97/appstore.git"
REPO_GITHUB="https://github.com/sfr97/appstore.git"
# 三个源都是公开的，按 国内镜像 -> GitHub 顺序尝试：国内装机优先走 GitCode / Gitee，
# 都不通时再回落 GitHub。若你要从私有 fork 安装，先导出令牌：export GIT_TOKEN=xxx
GIT_TOKEN="${GIT_TOKEN:-}"

# ---------- 颜色 ----------
C_GREEN=$(printf '\033[32m'); C_YELLOW=$(printf '\033[33m'); C_RED=$(printf '\033[31m')
C_BLUE=$(printf '\033[36m');  C_DIM=$(printf '\033[2m');     C_OFF=$(printf '\033[0m')
info() { printf '%s[信息]%s %s\n' "$C_BLUE"   "$C_OFF" "$*"; }
ok()   { printf '%s[成功]%s %s\n' "$C_GREEN"  "$C_OFF" "$*"; }
warn() { printf '%s[警告]%s %s\n' "$C_YELLOW" "$C_OFF" "$*"; }
err()  { printf '%s[错误]%s %s\n' "$C_RED"    "$C_OFF" "$*"; }
dim()  { printf '%s        %s%s\n' "$C_DIM"   "$*" "$C_OFF"; }

# ---------- 前置检查 ----------
# SKIP_ROOT_CHECK=1 仅用于测试/演练，正式使用请走 sudo
if [ "${SKIP_ROOT_CHECK:-0}" != "1" ]; then
    [ "$(id -u)" -eq 0 ] || { err "需要 root（要写入 $APP_LOCAL_DIR），请用 sudo 执行"; exit 1; }
fi
command -v git >/dev/null 2>&1 || { err "缺少 git，请先安装"; exit 1; }

if [ ! -d "$APP_LOCAL_DIR" ]; then
    err "找不到 1Panel 本地应用目录：$APP_LOCAL_DIR"
    dim "如果 1Panel 装在别处，用下面的命令找到后带路径重跑："
    dim "  find / -type d -path '*/resource/apps/local' 2>/dev/null | head -5"
    dim "  APP_LOCAL_DIR=/实际路径 bash install.sh"
    exit 1
fi

# ---------- 仓库拉取 ----------
build_url() {
    if [ -n "$GIT_TOKEN" ]; then
        printf '%s' "$1" | sed -E "s#https://#https://oauth2:${GIT_TOKEN}@#"
    else
        printf '%s' "$1"
    fi
}

pull_repo() {
    local target="$WORK_DIR/repo"
    mkdir -p "$WORK_DIR"

    if [ -d "$target/.git" ]; then
        info "已有工作副本，尝试更新…"
        if GIT_TERMINAL_PROMPT=0 git -C "$target" -c credential.helper= pull --ff-only --quiet 2>/dev/null; then
            ok "工作副本已更新"
            return 0
        fi
        warn "更新失败，重新克隆"
        rm -rf "$target"
    fi

    local url
    # 顺序有讲究：
    #   1) GitCode —— 国内访问快，匿名可克隆
    #   2) Gitee   —— 国内访问快，匿名可克隆
    #   3) GitHub  —— 境外/其他网络兜底
    # 国内镜像放前面，国内装机第一次就能命中，不用等失败重试。
    for url in "$REPO_GITCODE" "$REPO_GITEE" "$REPO_GITHUB"; do
        info "克隆 $url"
        # GIT_TERMINAL_PROMPT=0 + 清空 credential helper：避免 git 停下来问
        # "Username for 'https://...'" 把脚本卡死
        if GIT_TERMINAL_PROMPT=0 git -c credential.helper= clone --depth 1 --quiet \
                "$(build_url "$url")" "$target" 2>/dev/null; then
            ok "克隆成功"
            return 0
        fi
        warn "该源不可用，换下一个"
        rm -rf "$target"
    done

    err "所有源都克隆失败"
    dim "请检查网络连通性（GitCode / Gitee / GitHub 三个源都试过了）。"
    dim "如果你是从私有 fork 安装，请先导出令牌："
    dim "  export GIT_TOKEN=<你的访问令牌>"
    exit 1
}

# ---------- 归属判断 ----------
# 判断 local/ 下这个同名目录是不是「本仓库装过的」。
#
# 依据：本仓库的每个应用目录里都有 .repo-source 标记（安装时写入）。
# 手工复制过来的没有该标记，但它的 compose 与我们完全一致时也视为我们的
# （避免用户手动装过一版后被误判成冲突、永远得不到更新）。
is_ours() {
    local dest="$1" src="$2"
    [ -f "$dest/.repo-source" ] && return 0
    # 没有标记：比对 compose 是否与我们的一致 → 是我们装的
    local dc_dest="$dest" dc_src="$src"
    local v_dest v_src
    v_dest=$(find "$dest" -mindepth 1 -maxdepth 1 -type d ! -name 'scripts' ! -name 'data' ! -name 'config' ! -name 'downloads' | head -1)
    v_src=$(find "$src"  -mindepth 1 -maxdepth 1 -type d ! -name 'scripts' ! -name 'data' ! -name 'config' ! -name 'downloads' | head -1)
    [ -n "$v_dest" ] && [ -n "$v_src" ] || return 1
    dc_dest="$v_dest/docker-compose.yml"; dc_src="$v_src/docker-compose.yml"
    [ -f "$dc_dest" ] && [ -f "$dc_src" ] || return 1
    # 我们的 compose 带 createdBy: Apps 且 image 行一致。
    # 用临时文件代替 <(...) 进程替换：dash 不支持进程替换。
    local tmp_a tmp_b
    tmp_a=$(mktemp 2>/dev/null) || return 1
    tmp_b=$(mktemp 2>/dev/null) || { rm -f "$tmp_a"; return 1; }
    grep -E '^[[:space:]]*image:' "$dc_dest" 2>/dev/null >"$tmp_a"
    grep -E '^[[:space:]]*image:' "$dc_src"  2>/dev/null >"$tmp_b"
    cmp -s "$tmp_a" "$tmp_b"
    local same=$?
    rm -f "$tmp_a" "$tmp_b"
    return $same
}

# 判断目录内容是否与仓库源完全一致（一致则无需替换，避免打断已安装应用的目录句柄）
is_same_content() {
    local dest="$1" src="$2"
    diff -r -q \
        --exclude='.repo-source' --exclude='.git' \
        --exclude='data' --exclude='config' --exclude='downloads' \
        "$dest" "$src" >/dev/null 2>&1
}

# ---------- 安装 ----------
install_apps() {
    local src="$WORK_DIR/repo/apps"
    [ -d "$src" ] || { err "仓库缺少 apps 目录"; exit 1; }

    local installed=0 updated=0 unchanged=0 kept=0 conflicts=""
    local key dest app_path

    for app_path in "$src"/*/; do
        app_path="${app_path%/}"
        [ -d "$app_path" ] || continue
        key="$(basename "$app_path")"
        dest="$APP_LOCAL_DIR/$key"

        if [ -e "$dest" ]; then
            if is_ours "$dest" "$app_path"; then
                if is_same_content "$dest" "$app_path"; then
                    touch "$dest/.repo-source"
                    unchanged=$((unchanged+1))
                    continue
                fi
                # 备份放到 local 目录之外，避免被 1Panel 当成一个应用
                local bakdir="$WORK_DIR/backup"
                mkdir -p "$bakdir"
                rm -rf "$bakdir/$key"
                mv "$dest" "$bakdir/$key"
                cp -a "$app_path" "$dest"
                touch "$dest/.repo-source"
                updated=$((updated+1))
            else
                kept=$((kept+1)); conflicts="${conflicts}${conflicts:+ }${key}"
            fi
            continue
        fi

        cp -a "$app_path" "$dest"
        touch "$dest/.repo-source"
        installed=$((installed+1))
    done

    ok "新安装 $installed 个，更新 $updated 个，无变化 $unchanged 个"
    if [ "$kept" -ne 0 ]; then
        warn "跳过 $kept 个同名应用（非本仓库所有，不覆盖）："
        dim "$conflicts"
        dim "如需用本仓库版本，先手动移除对应目录再重跑脚本。"
    fi
}

# ---------- 主流程 ----------
main() {
    printf '\n%s═══════════════════════════════════════%s\n' "$C_BLUE" "$C_OFF"
    printf '%s  1Panel 本地应用一键安装%s\n' "$C_BLUE" "$C_OFF"
    printf '%s═══════════════════════════════════════%s\n\n' "$C_BLUE" "$C_OFF"
    info "本地应用目录：$APP_LOCAL_DIR"
    info "工作目录：    $WORK_DIR"
    echo

    pull_repo; echo
    install_apps; echo

    local total
    total=$(find "$APP_LOCAL_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')
    ok "本地应用目录目前共 $total 个应用"
    echo
    printf '%s面板里的下一步（必须手动，脚本无法操作面板 UI）：%s\n' "$C_YELLOW" "$C_OFF"
    echo "  1. 应用商店 → 右上角「更多」→ 选「本地」"
    echo "  2. 点「更新应用列表」"
    echo "  3. 看到应用后按需安装"
    echo
    dim "工作副本在 $WORK_DIR/repo，下次执行自动 git pull 增量更新。"
    echo
}

main "$@"
