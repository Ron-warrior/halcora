#!/usr/bin/env bash
# Run a tool from the shared os-kit repository at a pinned commit.
#
#   scripts/os-kit.sh iso-check.py halcora-full.iso --require-boot
#   scripts/os-kit.sh release-sums.sh write out
#   scripts/os-kit.sh release-check.sh out --require-boot
#
# The kit is cached under ~/.cache/os-kit/<commit> (override with OS_KIT_CACHE).
# For local testing set OS_KIT_DIR to a checkout of os-kit, or place one at
# .os-kit/ in the repository root; the pinned commit is not checked there.
set -euo pipefail

OS_KIT_REPO="https://github.com/Ron-warrior/os-kit"
OS_KIT_REV="452a2cd53f703cb81e698cb9960cc47063ae8575"

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

die() {
    printf 'os-kit: %s\n' "$*" >&2
    exit 1
}

[ $# -ge 1 ] || die "usage: scripts/os-kit.sh <tool> [args...]"
tool=$1
shift
case "$tool" in
    release-sums.sh|release-check.sh|iso-check.py|qemu-boot.py|qemu-install.py) ;;
    *) die "unknown os-kit tool: $tool" ;;
esac

kit_dir=""
if [ -n "${OS_KIT_DIR:-}" ]; then
    kit_dir=$OS_KIT_DIR
elif [ -f "$ROOT/.os-kit/bin/$tool" ]; then
    kit_dir=$ROOT/.os-kit
else
    cache=${OS_KIT_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/os-kit}
    kit_dir=$cache/$OS_KIT_REV
    if [ ! -f "$kit_dir/bin/$tool" ]; then
        mkdir -p "$cache"
        tmp=$(mktemp -d "$cache/.fetch.XXXXXX")
        trap 'rm -rf "$tmp"' EXIT
        url="$OS_KIT_REPO/archive/$OS_KIT_REV.tar.gz"
        if command -v curl >/dev/null 2>&1; then
            curl -fsSL "$url" -o "$tmp/kit.tar.gz"
        elif command -v wget >/dev/null 2>&1; then
            wget -qO "$tmp/kit.tar.gz" "$url"
        else
            die "curl or wget is needed to fetch os-kit $OS_KIT_REV"
        fi
        mkdir -p "$tmp/extract"
        tar -xzf "$tmp/kit.tar.gz" -C "$tmp/extract" --strip-components=1
        rm -rf "$kit_dir"
        mkdir -p "$cache"
        mv "$tmp/extract" "$kit_dir"
        rm -rf "$tmp"
        trap - EXIT
    fi
fi

[ -f "$kit_dir/bin/$tool" ] || die "os-kit tool not found: $kit_dir/bin/$tool"

case "$tool" in
    *.sh) exec bash "$kit_dir/bin/$tool" "$@" ;;
    *.py) exec python3 "$kit_dir/bin/$tool" "$@" ;;
esac
