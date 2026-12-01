#!/usr/bin/env bash
# Reboot once into Windows via UEFI BootNext (efibootmgr -n). BootOrder is never touched.
# Usage: reboot-to-windows.sh [--dry-run] [--yes] [--label <text>] [--id <Boot####>]
set -euo pipefail

LABEL="Windows Boot Manager"
ID_OVERRIDE=""
DRY_RUN=0
ASSUME_YES=0

usage() {
  sed -n '2,3p' "$0" | sed 's/^# \{0,1\}//'
}

die() { echo "error: $*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --yes) ASSUME_YES=1 ;;
    --label) [ $# -ge 2 ] || die "--label needs a value"; LABEL="$2"; shift ;;
    --id) [ $# -ge 2 ] || die "--id needs a value"; ID_OVERRIDE="$2"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument: $1 (see --help)" ;;
  esac
  shift
done

[ -d /sys/firmware/efi ] || die "not booted in UEFI mode (/sys/firmware/efi missing); this script only works on UEFI systems"
command -v efibootmgr >/dev/null 2>&1 || die "efibootmgr not installed"

# Reading efibootmgr needs no root. Output: "<4 hex digits> <description>" per entry.
entries="$(efibootmgr 2>/dev/null | sed -nE 's/^Boot([0-9A-Fa-f]{4})\*? +([^\t]*)\t.*/\1 \2/p' | sed -E 's/[[:space:]]+$//')" \
  || die "efibootmgr failed to list boot entries"

if [ -n "$ID_OVERRIDE" ]; then
  hex="${ID_OVERRIDE#Boot}"
  [[ "$hex" =~ ^[0-9A-Fa-f]{4}$ ]] || die "--id must look like Boot0004 or 0004 (got: $ID_OVERRIDE)"
  hex="${hex^^}"
  desc="$(awk -v h="$hex" '$1 == h { $1 = ""; sub(/^ /, ""); print; exit }' <<<"$entries")"
  [ -n "$desc" ] || die "no boot entry Boot$hex in efibootmgr output"
  matches="$hex"
  echo "target (--id): Boot$hex  $desc"
else
  matches=""
  count=0
  while read -r hex desc; do
    [ "$desc" = "$LABEL" ] || continue
    matches="$hex"
    count=$((count + 1))
  done <<<"$entries"
  if [ "$count" -eq 0 ]; then
    die "no boot entry labelled \"$LABEL\". Check 'efibootmgr' and pass --label <text> or --id <Boot####>"
  fi
  if [ "$count" -gt 1 ]; then
    echo "error: $count boot entries labelled \"$LABEL\":" >&2
    awk -v l="$LABEL" 'BEGIN{FS=" "} { d=$0; sub(/^[0-9A-Fa-f]{4} /, "", d); if (d == l) print "  Boot" $1 "  " d }' <<<"$entries" >&2
    die "ambiguous target. Pass --id <Boot####> to choose one"
  fi
  echo "target: Boot$matches  $LABEL"
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then SUDO="sudo "; fi

echo "will run: ${SUDO}efibootmgr -n $matches"
echo "then:     ${SUDO}reboot"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "[dry-run] nothing changed, nothing run"
  exit 0
fi

if [ "$ASSUME_YES" -ne 1 ]; then
  [ -t 0 ] || die "no terminal for confirmation; pass --yes to proceed non-interactively"
  read -r -p "Reboot into Boot$matches now? [y/N] " reply
  case "$reply" in
    y|Y|yes|YES) ;;
    *) echo "aborted"; exit 1 ;;
  esac
fi

${SUDO}efibootmgr -n "$matches"
${SUDO}reboot
