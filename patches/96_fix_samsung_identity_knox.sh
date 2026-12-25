#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
SYS_PROP="${EXT_DIR}/system_a/system/build.prop"

if [ -f "$SYS_PROP" ]; then
  sed -i '/^ro\.product\.brand=/d; /^ro\.product\.manufacturer=/d; /^ro\.config\.knox=/d' "$SYS_PROP"
  {
    echo ""
    echo "# Samsung identity & Knox (migrated from One UI 8.0)"
    echo "ro.product.brand=samsung"
    echo "ro.product.manufacturer=samsung"
    echo "ro.config.knox=false"
  } >> "$SYS_PROP"
  echo "[OK] Applied Samsung identity and ro.config.knox=false in $SYS_PROP"
fi
