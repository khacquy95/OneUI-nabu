#!/usr/bin/env bash
set -euo pipefail
EXT_DIR="${1:?Usage: $0 <extracted_dir>}"

# Force insecure ADB (no screen authorization prompt) across all partitions
find "$EXT_DIR" -type f -name "*.prop" -exec sed -i 's/^ro\.adb\.secure=.*/ro.adb.secure=0/g' {} +
grep -q '^ro\.adb\.secure=' "${EXT_DIR}/system_a/system/build.prop" || echo 'ro.adb.secure=0' >> "${EXT_DIR}/system_a/system/build.prop"

# [NIESPRAWDZONE] Audio HAL mainline: disable Dolby/Spatializer/vendor extension conflicts
for _prop_file in /system/build.prop /system_root/system/build.prop "$BUILD_PROP" "$SYSTEM_PROP"; do
  [ -n "$_prop_file" ] && [ -f "$_prop_file" ] || continue
  for _kv in \
    "ro.vendor.audio.dolby=false" \
    "ro.audio.spatializer_enabled=false" \
    "ro.audio.ihaladaptervendorextension_enabled=false"; do
    _k="${_kv%%=*}"
    sed -i "/^${_k}=/d" "$_prop_file"
    echo "$_kv" >> "$_prop_file"
  done
done
