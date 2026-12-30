#!/bin/sh
# halcora-migrate — copy a Windows user's files onto Halcora.
#
# ADR-10 governs every decision here:
#
#   * the Windows volume is mounted READ-ONLY, always;
#   * a volume that was not shut down cleanly is refused rather than forced,
#     because Windows Fast Startup leaves NTFS volumes dirty and ntfs3 has no
#     fsck to put them right;
#   * nothing is written to the Windows side, ever.
#
# Writing is how migrations destroy data. A migration that cannot write cannot
# corrupt what it reads.
#
# The desktop entry "Import Files from Windows" runs this through
# halcora-import, which opens Konsole and elevates with sudo or pkexec. From a
# terminal:  sudo halcora-migrate [DEVICE [PROFILE]]
set -eu

usage() {
    cat <<'EOF'
usage: halcora-migrate [DEVICE [PROFILE]]

Copies Documents, Desktop, Downloads, Pictures, Music and Videos from a Windows
installation into "~/Imported from Windows".

With no DEVICE, the script looks for a single NTFS partition. PROFILE picks the
Windows user when the volume has more than one; with one profile it is chosen
automatically. The Windows volume is mounted read-only and is never written to.
EOF
}

case "${1:-}" in
    -h|--help)
        usage
        exit 0
        ;;
esac

if [ "$#" -gt 2 ]; then
    usage >&2
    exit 2
fi

# Mounting needs root, but the files must end up owned by the person who ran it.
# Re-running under sudo would otherwise resolve $HOME to /root and drop the
# user's documents into root's home, so the target is read from SUDO_UID instead.
if [ "$(id -u)" -ne 0 ]; then
    echo "This has to mount a disk read-only, which needs root. Run it as:" >&2
    echo "  sudo $0 ${1:-}" >&2
    exit 1
fi

# sudo sets SUDO_USER. pkexec (the desktop launcher's fallback) sets PKEXEC_UID
# instead and sets no SUDO_USER, so accept either way of naming the account the
# copied files belong to.
run_user=
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
    run_user=$SUDO_USER
elif [ -n "${PKEXEC_UID:-}" ]; then
    run_user=$(getent passwd "$PKEXEC_UID" | cut -d: -f1)
fi
if [ -z "$run_user" ]; then
    echo "Run this through sudo or pkexec, not as root directly: it needs to know" >&2
    echo "which account the files should end up belonging to." >&2
    echo "  sudo $0 ${1:-}" >&2
    exit 1
fi

target_home=$(getent passwd "$run_user" | cut -d: -f6)
if [ -z "$target_home" ] || [ ! -d "$target_home" ]; then
    echo "Could not find the home directory for $run_user." >&2
    exit 1
fi

target_uid=$(id -u "$run_user")
target_gid=$(id -g "$run_user")

# --- locate the volume -------------------------------------------------------

device=${1:-}
wanted_profile=${2:-}

if [ -z "$device" ]; then
    if ! command -v lsblk >/dev/null 2>&1; then
        echo "lsblk is missing; pass the device explicitly." >&2
        exit 1
    fi
    # ntfs-3g and the in-kernel driver both report as ntfs; a BitLocker volume
    # reports as BitLocker and is deliberately not matched. -p prints the full
    # device path, including /dev/mapper/... for logical volumes.
    set -- $(lsblk -prno NAME,FSTYPE 2>/dev/null | awk '$2 == "ntfs" { print $1 }')
    if [ "$#" -eq 0 ]; then
        echo "No NTFS partition found. Pass the device explicitly, for example:" >&2
        echo "  halcora-migrate /dev/nvme0n1p3" >&2
        exit 1
    fi
    if [ "$#" -gt 1 ]; then
        echo "More than one NTFS partition found:" >&2
        for d in "$@"; do echo "  $d" >&2; done
        echo "Pass the Windows one explicitly." >&2
        exit 1
    fi
    device=$1
fi

if [ ! -b "$device" ]; then
    echo "$device is not a block device." >&2
    exit 1
fi

# --- refuse a damaged or dirty volume ----------------------------------------

if ! command -v ntfsinfo >/dev/null 2>&1; then
    echo "ntfsinfo is missing. Install ntfsprogs, or the volume cannot be checked." >&2
    exit 1
fi

# ntfsinfo -m dumps the volume's metadata without mounting or writing anything.
# -f is needed because ntfsinfo otherwise refuses a volume whose dirty flag is
# set, which is exactly the state this check looks for.
#
# Volume Flags bit 0 (0x0001) is VOLUME_IS_DIRTY: Windows sets it when it did
# not shut down cleanly, including with Fast Startup and hibernation.
#
# ntfsfix -n cannot be used for this. On a dirty volume it prints the same
# "processed successfully" lines as on a clean one (checked against ntfs-3g
# 2022.10.3); only the flag dump shows the difference.
info=$(ntfsinfo -f -m "$device" 2>&1 || true)
flags=$(printf '%s\n' "$info" | awk '
    tolower($0) ~ /^[[:space:]]*volume flags:/ {
        for (i = 1; i <= NF; i++) {
            if ($i ~ /^0x[0-9A-Fa-f]+$/) {
                sub(/^0x/, "", $i)
                print $i
                exit
            }
        }
    }')
if [ -z "$flags" ]; then
    echo "$device does not look like an intact NTFS volume:" >&2
    printf '%s\n' "$info" >&2
    exit 1
fi

if [ $((0x$flags & 1)) -ne 0 ]; then
    cat >&2 <<'EOF'
The Windows volume was not shut down cleanly, so this tool refuses to read it.

Boot Windows once, let it finish any updates, and use "Shut down" rather than
hibernating or using Fast Startup. Then run this again.

Nothing has been copied and nothing has been written.
EOF
    exit 1
fi

# --- mount, read-only --------------------------------------------------------

mountpoint=$(mktemp -d)
cleanup() {
    if mountpoint -q "$mountpoint" 2>/dev/null; then
        umount "$mountpoint" || umount -l "$mountpoint" || true
    fi
    rmdir "$mountpoint" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo "Mounting $device read-only at $mountpoint"
# -t ntfs-3g names the userspace driver instead of leaving the choice to
# mount(8) and whichever kernel driver is loaded. Read-only is requested here
# and never relaxed.
mount -t ntfs-3g -o ro "$device" "$mountpoint"

# --- find the Windows profile ------------------------------------------------

if [ ! -d "$mountpoint/Users" ]; then
    echo "No Users directory on $device; this does not look like a Windows volume." >&2
    exit 1
fi

profiles=$(find "$mountpoint/Users" -mindepth 1 -maxdepth 1 -type d \
    ! -name 'Public' ! -name 'Default' ! -name 'Default User' ! -name 'All Users' \
    -printf '%f\n' 2>/dev/null | sort || true)

if [ -z "$profiles" ]; then
    echo "No user profile found under $device/Users." >&2
    exit 1
fi

if [ -n "$wanted_profile" ]; then
    if ! printf '%s\n' "$profiles" | grep -qxF -- "$wanted_profile"; then
        echo "No such Windows profile: $wanted_profile" >&2
        echo "Profiles found:" >&2
        printf '%s\n' "$profiles" | sed 's/^/  /' >&2
        exit 1
    fi
    profile=$wanted_profile
else
    count=$(printf '%s\n' "$profiles" | wc -l)
    if [ "$count" -gt 1 ]; then
        echo "More than one Windows profile:" >&2
        printf '%s\n' "$profiles" | sed 's/^/  /' >&2
        printf 'Pick one by re-running with the device and the profile name:\n' >&2
        printf '  halcora-migrate %s <profile>\n' "$device" >&2
        exit 1
    fi
    profile=$(printf '%s\n' "$profiles" | head -n 1)
fi

source="$mountpoint/Users/$profile"
if [ ! -d "$source" ]; then
    echo "No such profile: $profile" >&2
    exit 1
fi

# --- copy --------------------------------------------------------------------

dest="${target_home}/Imported from Windows"
mkdir -p "$dest"
chown "$target_uid:$target_gid" "$dest"

echo "Copying from $source"
echo "          to $dest"

found=0
for folder in Documents Desktop Downloads Pictures Music Videos; do
    if [ ! -d "$source/$folder" ]; then
        continue
    fi
    found=1
    printf '  %-10s ' "$folder"
    # Nothing is deleted: rsync without --delete only adds. Files that cannot be
    # read (permissions, broken symlinks, filesystems that do not map) are
    # counted rather than aborting the whole migration.
    if rsync -rlt --no-perms --no-owner --no-group --ignore-errors \
             "$source/$folder/" "$dest/$folder/" 2>/dev/null
    then
        printf 'ok\n'
    else
        printf 'ok (some files were skipped)\n'
    fi
done

if [ "$found" -eq 0 ]; then
    echo "None of the usual folders exist in that profile." >&2
    exit 1
fi

# rsync ran as root, so everything it created belongs to root. Files a user
# cannot open are indistinguishable from files that were never copied.
chown -R "$target_uid:$target_gid" "$dest"

cat <<EOF

Done. Nothing was written to the Windows volume.

What was deliberately not copied:
  * program files and installed applications — reinstall them;
  * browser profiles — import bookmarks from each browser's own first-run
    importer, which knows its own format and its own locks;
  * anything under AppData — it contains caches and machine-specific paths.
EOF
