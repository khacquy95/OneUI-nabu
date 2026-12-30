#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Missing extracted dir}"
SYS_PROP="${EXT_DIR}/system_a/system/build.prop"
PROD_PROP="${EXT_DIR}/product_a/etc/build.prop"

if [ ! -f "$SYS_PROP" ]; then
  echo "[WARN] Missing ${SYS_PROP}, skipping props v2 patch"
  exit 0
fi

# Funkcja ustawiająca lub podmieniająca klucz=wartość bez duplikatów
set_prop() {
  local file="$1"
  local key="$2"
  local val="$3"
  [ -f "$file" ] || return 0
  if grep -qE "^${key}=" "$file"; then
    sed -i "s|^${key}=.*|${key}=${val}|" "$file"
  else
    echo "${key}=${val}" >> "$file"
  fi
}

# 1. Wi-Fi only / tablet (nabu)
set_prop "$SYS_PROP" "ro.carrier" "wifi-only"
set_prop "$SYS_PROP" "ro.radio.noril" "yes"
set_prop "$SYS_PROP" "persist.radio.noril" "yes"
set_prop "$SYS_PROP" "ro.telephony.default_network" "0"

# 2. USB (adb + mtp)
set_prop "$SYS_PROP" "persist.sys.usb.config" "adb,mtp"
set_prop "$SYS_PROP" "persist.vendor.usb.config" "adb,mtp"

# 3. Audio / Dolby (dopasowane do DAX3 w vendor/build.prop)
set_prop "$SYS_PROP" "ro.dolby.enabled" "true"
set_prop "$SYS_PROP" "persist.audio.dolby.enabled" "true"
set_prop "$SYS_PROP" "persist.vendor.dolby.enabled" "true"
set_prop "$SYS_PROP" "media.extractor.sec.dolby-lib-version" "3.13"
set_prop "$SYS_PROP" "ro.audio.ignore_effects" "false"

# 4. Wyświetlacz Samsung / WFD
set_prop "$SYS_PROP" "sys.adaptivedisplaysolution.adson" "true"
set_prop "$SYS_PROP" "sys.eyecomfortsolution.ecson" "true"
set_prop "$SYS_PROP" "sys.mdniecontrolservice.mscon" "true"
set_prop "$SYS_PROP" "persist.sys.wfd.virtual" "1"
set_prop "$SYS_PROP" "wlan.wfd.hdcp" "disable"

# 5. Usunięcie zbędnych właściwości MTK GPU driver z product/etc/build.prop (nabu używa mesa/freedreno)
if [ -f "$PROD_PROP" ]; then
  sed -i '/^ro\.gfx\.driver\.0=com\.samsung\.gamedriver\.mt6993/d' "$PROD_PROP"
  sed -i '/^ro\.gfx\.driver\.1=com\.samsung\.pregpudriver\.mt6993/d' "$PROD_PROP"
fi

echo "[OK] Applied nabu props v2 patch"
