#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Missing extracted dir}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${SCRIPT_DIR}/nabu_wifi_only"
DST="${EXT_DIR}/system_a/system"

mkdir -p "${DST}/etc/init"
cp -a "${SRC}/etc/init/init.wifi_only.rc" "${DST}/etc/init/init.wifi_only.rc"
chmod 0644 "${DST}/etc/init/init.wifi_only.rc"

echo "[OK] Applied nabu wifi-only patch"
