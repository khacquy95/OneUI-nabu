#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"

PROP_FILES=(
  "${EXT_DIR}/system_a/system/build.prop"
  "${EXT_DIR}/product_a/etc/build.prop"
  "${EXT_DIR}/system_ext_a/etc/build.prop"
  "${EXT_DIR}/vendor_a/build.prop"
)

for prop in "${PROP_FILES[@]}"; do
  [ -f "$prop" ] || continue
  if grep -q '^ro\.product\.locale=' "$prop"; then
    sed -i 's/^ro\.product\.locale=.*/ro.product.locale=en-US/' "$prop"
  else
    echo "ro.product.locale=en-US" >> "$prop"
  fi
  sed -i '/^persist\.sys\.locale=/d; /^persist\.sys\.language=/d; /^persist\.sys\.country=/d' "$prop"
  echo "[OK] Locale set to en-US in $prop"
done

SYS_PROP="${EXT_DIR}/system_a/system/build.prop"
if [ -f "$SYS_PROP" ]; then
  {
    echo "persist.sys.locale=en-US"
    echo "persist.sys.language=en"
    echo "persist.sys.country=US"
  } >> "$SYS_PROP"
fi
