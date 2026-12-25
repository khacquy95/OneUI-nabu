#!/usr/bin/env bash
set -euo pipefail
EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
ROOT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
for s in priv-app app; do
  [ -d "$ROOT_DIR/patches/system/$s" ] || continue
  for d in "$ROOT_DIR/patches/system/$s"/*; do
    [ -d "$d" ] || continue
    a="$(basename "$d")"
    rm -rf "$EXT_DIR/system_a/system/$s/$a"
    cp -a "$d" "$EXT_DIR/system_a/system/$s/"
    chmod 0755 "$EXT_DIR/system_a/system/$s/$a"
    find "$EXT_DIR/system_a/system/$s/$a" -type f -exec chmod 0644 {} +
  done
done
for x in permissions default-permissions sysconfig; do
  [ -d "$ROOT_DIR/patches/system/etc/$x" ] || continue
  for f in "$ROOT_DIR/patches/system/etc/$x"/*.xml; do
    [ -f "$f" ] || continue
    cp -a "$f" "$EXT_DIR/system_a/system/etc/$x/"
    chmod 0644 "$EXT_DIR/system_a/system/etc/$x/$(basename "$f")"
  done
done
echo "[OK] Restored One UI 8.0 apps and XMLs"
