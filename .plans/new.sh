#!/usr/bin/env bash
# usage: .plans/new.sh feat/linux-reboot-to-windows  -> .plans/feat-linux-reboot-to-windows/{plan,blast-radius}.md
set -euo pipefail
b=${1:?usage: new.sh <branch>}
here=$(dirname "$0"); d="$here/${b//\//-}"
[ -e "$d" ] && { echo "exists: $d" >&2; exit 1; }
mkdir -p "$d"
for f in plan blast-radius; do sed "s|{{BRANCH}}|$b|g" "$here/_template/$f.md" > "$d/$f.md"; done
echo "$d"
