#!/usr/bin/env bash
# Print the os-kit commit pinned by scripts/os-kit.sh.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
rev=$(sed -n 's/^OS_KIT_REV="\([0-9a-f]\{40\}\)"$/\1/p' "$root/scripts/os-kit.sh" | head -n 1)
if [ -z "$rev" ]; then
    echo "kit-pin: OS_KIT_REV not found in scripts/os-kit.sh" >&2
    exit 1
fi
printf 'os-kit %s\n' "$rev"
