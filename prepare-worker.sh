#!/bin/sh
# 编钟计算节点本地准备。默认只读。此脚本从不授予接单权限。
set -eu
umask 077
mode=${1:---check}
if [ "$#" -gt 1 ]; then exit 64; fi
case "$mode" in
  --check|--prepare) ;;
  *) printf '%s\n' '用法  sh prepare-worker.sh [--check|--prepare]' >&2; exit 64 ;;
esac

finish() {
    printf '%s\n' "$3"
    printf 'CYC_WORKER %s\n' "$2"
    exit "$1"
}
[ "$(uname -s)" = Linux ] || finish 4 unsupported '请在 Ubuntu 或 Windows 的 Ubuntu WSL 2 环境运行。'
[ -r /etc/os-release ] || finish 4 unsupported '需要 Ubuntu。'
. /etc/os-release
[ "${ID:-}" = ubuntu ] || finish 4 unsupported '目前只为 Ubuntu 提供自动准备。'
if [ ! -d /run/systemd/system ] || [ ! -f /sys/fs/cgroup/cgroup.controllers ]; then
    finish 4 systemd '请先启用 systemd 和 cgroup v2。在 WSL 上请保留现有作业，维护窗口重启后再运行。'
fi

active() { systemctl is-active --quiet "$1" 2>/dev/null; }
if active slurmctld; then
    finish 4 controller '这是 Slurm 控制器，跳过计算节点安装。'
fi
daemon_path=$(command -v slurmd || :)
if [ -z "$daemon_path" ] && [ -x /usr/local/sbin/slurmd ]; then daemon_path=/usr/local/sbin/slurmd; fi
if [ -z "$daemon_path" ] && [ -x /usr/sbin/slurmd ]; then daemon_path=/usr/sbin/slurmd; fi
if [ -n "$daemon_path" ]; then
    version=$("$daemon_path" -V 2>/dev/null || :)
    case "$version" in
        'slurm 23.11.'*|'slurm-wlm 23.11.'*) ;;
        *) finish 4 version '本机已有其他版本的 Slurm。为避免破坏现有集群，请管理员核对版本。' ;;
    esac
fi
missing=''
need() { missing="$missing $1"; }
for pkg in python3 rsync tar bubblewrap libseccomp2; do
    if [ "$pkg" = bubblewrap ] && [ -x "$HOME/.cyclusters/member-v2/bin/bwrap" ]; then continue; fi
    if [ "$(dpkg-query -W -f='${db:Status-Status}' "$pkg" 2>/dev/null || :)" != installed ]; then need "$pkg"; fi
done
if ! command -v munge >/dev/null 2>&1; then need munge; fi
if [ -z "$daemon_path" ]; then need slurmd; fi
if active slurmd; then
    if [ -z "$missing" ] && active munge; then
        finish 0 existing '现有计算服务正在运行，已跳过安装。是否有接单权限由管理员核验决定。'
    fi
    if [ -n "$missing" ]; then printf '已有 Slurm 服务。接收隔离任务前需管理员核对%s。\n' "$missing"; fi
    if ! active munge; then printf '%s\n' 'munge 服务未运行，请管理员核对。'; fi
    finish 0 existing '未修改角色、软件或运行中的任务。'
fi
if [ -n "$missing" ]; then
    printf '缺少本地组件%s\n' "$missing"
    [ "$mode" = --prepare ] || finish 2 missing '执行 --prepare 可补齐本地组件。'
    [ "${VERSION_ID:-}" = 24.04 ] || finish 4 version '自动准备面向 Ubuntu 24.04。其他版本请核对站点要求的 Slurm 23.11。'
    if [ -e /etc/slurm/slurm.conf ] || [ -e /usr/local/etc/slurm.conf ]; then
        finish 4 configured '本机已有 Slurm 站点配置，跳过变更，请管理员检查服务。'
    fi
    run_admin() {
        if [ "$(id -u)" = 0 ]; then "$@"; else sudo -- "$@"; fi
    }
    if [ "$(id -u)" != 0 ] && ! command -v sudo >/dev/null 2>&1; then
        finish 4 privilege '需要具有本机软件安装权限的操作员。'
    fi
    # Use the host's signed package indexes. Only refresh stale or absent package metadata.
    if [ -z "$(find /var/lib/apt/lists -name '*InRelease' -mtime -1 -print -quit 2>/dev/null || :)" ]; then
        run_admin apt-get -o Acquire::Retries=1 -o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 update
    fi
    if [ -z "$daemon_path" ]; then
        candidate=$(LC_ALL=C apt-cache policy slurmd | awk '/Candidate:/ {print $2;exit}')
        case "$candidate" in
            23.11.*|*:23.11.*) ;;
            *) finish 4 source '当前软件源没有匹配的 Slurm 23.11，请管理员核对发行版和站点版本。' ;;
        esac
    fi
    # Packages are fixed literals above. No address, password or shell code comes from the member.
    set -f
    run_admin apt-get -o Acquire::Retries=1 -o Acquire::http::Timeout=20 -o Acquire::https::Timeout=20 \
        -o DPkg::Lock::Timeout=45 install -y --no-install-recommends --no-remove --no-upgrade $missing
    checked=0
    /bin/sh "$0" --check || checked=$?
    if [ "$checked" = 3 ]; then exit 0; fi
    exit "$checked"
fi
ready=3
if [ "$mode" = --prepare ]; then ready=0; fi
finish "$ready" prepared '本机已准备好，等待管理员接入受管内网并核验 Slurm、设备身份和隔离执行环境。'
