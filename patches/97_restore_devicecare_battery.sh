#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
ROOT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
SRC_APP="${ROOT_DIR}/patches/system/priv-app/SmartManager_v5"
DST_PRIV="${EXT_DIR}/system_a/system/priv-app"

if [ -d "$SRC_APP" ] && [ -d "$DST_PRIV" ]; then
  rm -rf "${DST_PRIV:?}/SmartManager_v5"
  cp -a "$SRC_APP" "${DST_PRIV}/"
  chmod 0755 "${DST_PRIV}/SmartManager_v5"
  find "${DST_PRIV}/SmartManager_v5" -type f -exec chmod 0644 {} +
  echo "[OK] Restored SmartManager_v5 (com.samsung.android.lool) -> ${DST_PRIV}/SmartManager_v5"
fi
