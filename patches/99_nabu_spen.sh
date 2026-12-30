#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Missing extracted dir}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${SCRIPT_DIR}/nabu_spen"
DST="${EXT_DIR}/system_a/system"

mkdir -p "${DST}/etc/permissions"
for f in \
  etc/permissions/com.sec.feature.spen_usp_level72.xml \
  etc/public.libraries-spenocr.samsung.txt \
  etc/public.libraries-spensdk.samsung.txt; do
  if [ -f "${SRC}/${f}" ]; then
    cp -a "${SRC}/${f}" "${DST}/${f}"
    chmod 0644 "${DST}/${f}"
  fi
done

echo "[OK] Applied nabu S-Pen patch"
