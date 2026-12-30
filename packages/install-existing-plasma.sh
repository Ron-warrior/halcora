#!/usr/bin/env bash
# install-existing-plasma.sh — put the Halcora desktop packages on an existing
# Arch Linux + KDE Plasma 6 system, without the ISO and without reinstalling.
#
# This is the answer to issue #1: "Is there a way to install this on an existing
# KDE Plasma (6.8+) rather than install the whole ISO?"
#
# What it installs: only the packages that change how the desktop looks.
#
#     halcora-theme-hyperos      colour schemes, window decoration, Kvantum theme
#                                (and kvantum itself, pulled in as a dependency)
#     halcora-icons-fluent       icon theme for the Windows layout
#     halcora-icons-whitesur     icon theme for the macOS layout
#     halcora-cursors-whitesur   cursor theme
#     halcora-lookandfeel-win    Global Theme org.halcora.lookandfeel.win
#     halcora-lookandfeel-macos  Global Theme org.halcora.lookandfeel.macos
#     halcora-layout             the halcora-layout switcher
#
# What it deliberately leaves out, because they belong to a fresh Halcora
# install and would change an existing system's own settings:
#
#     halcora-branding     would overwrite /etc/os-release
#     halcora-defaults     writes /etc/skel, which affects only new accounts
#     halcora-first-run    would add a first-login dialog to /etc/skel
#     halcora-migrate      copies a Windows profile; not a theme
#
# Usage, on Arch with Plasma already running, as a normal user:
#
#     sudo pacman -S --needed base-devel git
#     ./packages/install-existing-plasma.sh            # build and install
#     ./packages/install-existing-plasma.sh win        # ...and apply the Windows layout
#     ./packages/install-existing-plasma.sh macos      # ...and apply the macOS layout
#
# Environment:
#   REPO=/path   where the built packages go  (default: packages/repo)
#   BUILD=/path  makepkg's working dirs       (default: packages/build)
#
# Must NOT run as root: makepkg refuses to, and the layout packages rely on that
# refusal so upstream's installers cannot write to /usr/share.
#
# The packages are built in CI on every ISO build, but this script itself has
# never been run on a Plasma desktop, and none of the packages has been tried
# there yet. See packages/README.md and docs/STATE.md. If it fails, the message
# from makepkg says where; report it on the issue.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
repo=${REPO:-$here/repo}
build=${BUILD:-$here/build}

if (( EUID == 0 )); then
    printf 'Do not run this as root. Run it as the user who will own the repo.\n' >&2
    exit 1
fi

for tool in makepkg git pacman; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf '%s not found. On Arch: sudo pacman -S --needed base-devel git pacman\n' "$tool" >&2
        exit 1
    fi
done

# Refuse early when there is no Plasma to theme, rather than building seven
# packages and then failing to apply anything.
if ! command -v plasma-apply-lookandfeel >/dev/null 2>&1 \
   && ! command -v lookandfeeltool >/dev/null 2>&1; then
    printf 'No plasma-apply-lookandfeel or lookandfeeltool found.\n' >&2
    printf 'This script is for a machine that already runs KDE Plasma 6.\n' >&2
    exit 1
fi

apply=${1:-}
case "$apply" in
    '' | win | windows | macos | mac) ;;
    *)
        printf 'usage: %s [win|macos]\n' "${0##*/}" >&2
        exit 2
        ;;
esac

# Build order matters only for readability: pacman resolves the dependencies
# between these packages when they are installed together.
packages=(
    halcora-theme-hyperos
    halcora-icons-fluent
    halcora-icons-whitesur
    halcora-cursors-whitesur
    halcora-lookandfeel-win
    halcora-lookandfeel-macos
    halcora-layout
)

mkdir -p "$repo" "$build"

built=0
for name in "${packages[@]}"; do
    pkgbuild="$here/$name/PKGBUILD"
    if [ ! -f "$pkgbuild" ]; then
        printf 'missing %s\n' "$pkgbuild" >&2
        exit 1
    fi
    printf '==> building %s\n' "$name"
    (
        cd "$here/$name"
        # --syncdeps pulls missing build tools (rsvg-convert, xcursorgen,
        # gtk-update-icon-cache) from the Arch repositories. It asks for sudo
        # only when something is actually missing.
        PKGDEST="$repo" BUILDDIR="$build/$name" makepkg -f --noconfirm --syncdeps
    )
    built=$((built + 1))
done

printf '==> built %d package(s)\n' "$built"

files=()
for name in "${packages[@]}"; do
    for file in "$repo/$name"-*.pkg.tar.zst; do
        [ -f "$file" ] || continue
        files+=("$file")
    done
done

if (( ${#files[@]} == 0 )); then
    printf 'no built packages found in %s\n' "$repo" >&2
    exit 1
fi

printf '==> installing %d package(s) with pacman -U\n' "${#files[@]}"
sudo pacman -U --needed "${files[@]}"

printf '\n==> done\n'
printf 'Apply a layout with:  halcora-layout win   or   halcora-layout macos\n'
printf 'Pick the HyperOS colours in System Settings > Colours and Themes if the\n'
printf 'layout did not switch them for you.\n'

if [ -n "$apply" ]; then
    halcora-layout "$apply"
fi
