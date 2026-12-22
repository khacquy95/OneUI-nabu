#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
if [ -d "${EXT_DIR}/vendor_a/etc" ]; then
  PERM_DIR="${EXT_DIR}/vendor_a/etc/permissions"
elif [ -d "${EXT_DIR}/vendor/etc" ]; then
  PERM_DIR="${EXT_DIR}/vendor/etc/permissions"
else
  echo "[97] ERROR: neither vendor_a/etc nor vendor/etc found in ${EXT_DIR}" >&2
  exit 1
fi

mkdir -p "$PERM_DIR"
XML_OUT="${PERM_DIR}/handheld_core_hardware.xml"

if [ ! -f "$XML_OUT" ]; then
  cat <<'XML_EOF' > "$XML_OUT"
<?xml version="1.0" encoding="utf-8"?>
<permissions>
    <feature name="android.software.app_widgets" />
</permissions>
XML_EOF
elif ! grep -q 'android.software.app_widgets' "$XML_OUT"; then
  sed -i 's|</permissions>|    <feature name="android.software.app_widgets" />\n</permissions>|' "$XML_OUT"
fi

chmod 644 "$XML_OUT"
echo "[97] OK: app_widgets present in ${XML_OUT}"
