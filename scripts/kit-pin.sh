#!/usr/bin/env bash
# Print the os-kit pin from scripts/os-kit.sh.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
rev=$(sed -n 's/^OS_KIT_REV="\([^"]*\)"$/\1/p' "$root/scripts/os-kit.sh" | head -n 1)
if [ -z "$rev" ]; then
    echo "kit-pin: OS_KIT_REV not found in scripts/os-kit.sh" >&2
    exit 1
fi
if [[ ! "$rev" =~ ^v[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z]+)*$ && ! "$rev" =~ ^[0-9a-f]{40}$ ]]; then
    echo "kit-pin: OS_KIT_REV is not a version tag or 40-char commit: $rev" >&2
    exit 1
fi
printf 'os-kit %s\n' "$rev"
