#!/usr/bin/env bash
set -euo pipefail
EXT_DIR="${1:?Usage: $0 <extracted_dir>}"

# Force insecure ADB (no screen authorization prompt) across all partitions
find "$EXT_DIR" -type f -name "*.prop" -exec sed -i 's/^ro\.adb\.secure=.*/ro.adb.secure=0/g' {} +
grep -q '^ro\.adb\.secure=' "${EXT_DIR}/system_a/system/build.prop" || echo 'ro.adb.secure=0' >> "${EXT_DIR}/system_a/system/build.prop"

# [NIESPRAWDZONE] Audio HAL mainline: disable Dolby/Spatializer/vendor extension conflicts
_sys_prop="${EXT_DIR}/system_a/system/build.prop"
if [ -f "$_sys_prop" ]; then
  for _kv in \
    "ro.vendor.audio.dolby=false" \
    "ro.audio.spatializer_enabled=false" \
    "ro.audio.ihaladaptervendorextension_enabled=false"; do
    _k="${_kv%%=*}"
    sed -i "/^${_k}=/d" "$_sys_prop"
    echo "$_kv" >> "$_sys_prop"
  done
fi
