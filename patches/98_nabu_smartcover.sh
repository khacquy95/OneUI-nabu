#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Missing extracted dir}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${SCRIPT_DIR}/nabu_smartcover"
DST="${EXT_DIR}/system_a/system"

mkdir -p "${DST}/etc/init" "${DST}/bin"
cp -a "${SRC}/etc/init/smartcover_fix.rc" "${DST}/etc/init/smartcover_fix.rc"
chmod 0644 "${DST}/etc/init/smartcover_fix.rc"

cp -a "${SRC}/bin/smartcover_fix.sh" "${DST}/bin/smartcover_fix.sh"
chmod 0755 "${DST}/bin/smartcover_fix.sh"

echo "[OK] Applied nabu smartcover patch"
