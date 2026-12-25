#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
ROOT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
SRC_PRIV="${ROOT_DIR}/patches/system/priv-app"
DST_PRIV="${EXT_DIR}/system_a/system/priv-app"

for app in MCFDeviceSync SamsungMultiConnectivity SCPMAgent; do
  if [ -d "${SRC_PRIV}/${app}" ] && [ -d "${DST_PRIV}" ]; then
    rm -rf "${DST_PRIV:?}/${app}"
    cp -a "${SRC_PRIV}/${app}" "${DST_PRIV}/"
    chmod 0755 "${DST_PRIV}/${app}"
    find "${DST_PRIV}/${app}" -type f -exec chmod 0644 {} +
    echo "[OK] Restored ${app} -> ${DST_PRIV}/${app}"
  fi
done
