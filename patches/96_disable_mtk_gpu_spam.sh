#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
ROOT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
SYS_PROP="${EXT_DIR}/system_a/system/build.prop"
EXT_LIB="${EXT_DIR}/system_ext_a/lib64"
STUB_LIB="${ROOT_DIR}/patches/system_ext/lib64/libged_kpi.so"

if [ -f "$SYS_PROP" ]; then
  sed -i \
    -e '/^vendor\.debug\.sf\.display_dejitter=/d' \
    -e '/^vendor\.debug\.ged_dvfs\.enable=/d' \
    -e '/^persist\.log\.tag\.DispDeJitter=/d' \
    -e '/^persist\.log\.tag\.GED=/d' \
    -e '/^persist\.log\.tag\.MtkMetadataWrapper=/d' \
    -e '/^persist\.log\.tag\.SQLiteConnection=/d' \
    -e '/^log\.tag\.APM_AudioPolicyManager=/d' \
    -e '/^persist\.log\.tag\.APM_AudioPolicyManager=/d' \
    "$SYS_PROP"
  {
    echo "vendor.debug.sf.display_dejitter=0"
    echo "vendor.debug.ged_dvfs.enable=0"
    echo "persist.log.tag.DispDeJitter=S"
    echo "persist.log.tag.GED=S"
    echo "persist.log.tag.MtkMetadataWrapper=S"
    echo "persist.log.tag.SQLiteConnection=W"
    echo "log.tag.APM_AudioPolicyManager=W"
    echo "persist.log.tag.APM_AudioPolicyManager=W"
  } >> "$SYS_PROP"
  echo "[OK] Disabled MTK, SQLiteConnection and APM_AudioPolicyManager props in $SYS_PROP"
fi

for lib in libdisp_dejitter.so libged_sys.so libgralloc_extra_sys.so; do
  if [ -f "${EXT_LIB}/${lib}" ]; then
    rm -f "${EXT_LIB}/${lib}"
    echo "[OK] Removed MTK library ${EXT_LIB}/${lib}"
  fi
done

if [ -f "$STUB_LIB" ] && [ -d "$EXT_LIB" ]; then
  cp -f "$STUB_LIB" "${EXT_LIB}/libged_kpi.so"
  chmod 0644 "${EXT_LIB}/libged_kpi.so"
  echo "[OK] Installed stub ${EXT_LIB}/libged_kpi.so"
fi

