#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_KEYSTORE2="${SCRIPT_DIR}/../prebuilt/keystore2"
DST_KEYSTORE2="${EXT_DIR}/system_a/system/bin/keystore2"

if [ ! -f "$SRC_KEYSTORE2" ]; then
  echo "[WARN] Brak ${SRC_KEYSTORE2} — pomijam podmianę keystore2"
  exit 0
fi

if [ -f "$DST_KEYSTORE2" ]; then
  cp -f "$SRC_KEYSTORE2" "$DST_KEYSTORE2"
  chmod 0755 "$DST_KEYSTORE2"
  echo "[OK] Podmieniono system/bin/keystore2 na czysty AOSP/LineageOS (bez SehKeyMintExtension)"
fi
