#!/usr/bin/env bash
# ============================================================================
# 1Panel 本地应用 卸载 / 清理脚本
#
# 只删除「由 install.sh 安装」的应用（带 .repo-source 标记），
# 不会碰官方应用或你自己手动放进去的其他应用。
#
# 用法：
#   sudo bash uninstall.sh            # 卸载本仓库的应用
#   sudo bash uninstall.sh --dry-run  # 只看会删什么，不实际删除
# ============================================================================
set -euo pipefail

APP_LOCAL_DIR="${APP_LOCAL_DIR:-/opt/1panel/resource/apps/local}"
WORK_DIR="${WORK_DIR:-/opt/1panel/appstore-sync}"
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_RED=$'\033[31m'
C_BLUE=$'\033[36m';  C_DIM=$'\033[2m';     C_OFF=$'\033[0m'
info() { printf '%s[信息]%s %s\n' "$C_BLUE"   "$C_OFF" "$*"; }
ok()   { printf '%s[成功]%s %s\n' "$C_GREEN"  "$C_OFF" "$*"; }
warn() { printf '%s[警告]%s %s\n' "$C_YELLOW" "$C_OFF" "$*"; }
err()  { printf '%s[错误]%s %s\n' "$C_RED"    "$C_OFF" "$*"; }
dim()  { printf '%s        %s%s\n' "$C_DIM"   "$*" "$C_OFF"; }

if [ "${SKIP_ROOT_CHECK:-0}" != "1" ]; then
    [ "$(id -u)" -eq 0 ] || { err "需要 root，请用 sudo 执行"; exit 1; }
fi

[ -d "$APP_LOCAL_DIR" ] || { err "目录不存在：$APP_LOCAL_DIR"; exit 1; }

printf '\n%s═══════════════════════════════════════%s\n' "$C_BLUE" "$C_OFF"
printf '%s  1Panel 本地应用 卸载%s\n' "$C_BLUE" "$C_OFF"
printf '%s═══════════════════════════════════════%s\n\n' "$C_BLUE" "$C_OFF"

targets=()
for d in "$APP_LOCAL_DIR"/*/; do
    [ -d "$d" ] || continue
    [ -f "$d/.repo-source" ] && targets+=("${d%/}")
done

if [ "${#targets[@]}" -eq 0 ]; then
    warn "没有找到由 install.sh 安装的应用（无 .repo-source 标记）"
    dim "如果你之前是手动复制的，那些目录不会被动到。"
    exit 0
fi

info "将移除 ${#targets[@]} 个应用："
for t in "${targets[@]}"; do dim "$(basename "$t")"; done
echo

if [ "$DRY_RUN" -eq 1 ]; then
    warn "dry-run 模式，未做任何删除"
    exit 0
fi

printf '%s这会删除上述应用目录（不影响已安装运行中的容器和数据卷）。%s\n' "$C_YELLOW" "$C_OFF"
printf '确认继续？输入 yes 回车：'
read -r ans
[ "$ans" = "yes" ] || { warn "已取消"; exit 0; }

n=0
for t in "${targets[@]}"; do
    rm -rf "$t" && n=$((n+1))
done
ok "已移除 $n 个应用"

# 可选：清理工作副本
if [ -d "$WORK_DIR" ]; then
    printf '\n是否同时删除工作副本 %s ？输入 yes 回车（直接回车保留）：' "$WORK_DIR"
    read -r ans2
    if [ "$ans2" = "yes" ]; then
        rm -rf "$WORK_DIR"
        ok "工作副本已删除"
    else
        dim "已保留工作副本"
    fi
fi

echo
printf '%s面板里的下一步：%s\n' "$C_YELLOW" "$C_OFF"
echo "  应用商店 → 更多 → 本地 → 更新应用列表"
echo
