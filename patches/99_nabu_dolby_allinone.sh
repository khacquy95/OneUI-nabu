#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="${SCRIPT_DIR}/dolby_allinone"

SYS_DIR="${EXT_DIR}/system_a/system"
VND_DIR="${EXT_DIR}/vendor_a"

install -d -m 0755 -o 0 -g 0 \
  "${SYS_DIR}/etc" \
  "${SYS_DIR}/bin" \
  "${SYS_DIR}/etc/init" \
  "${VND_DIR}/etc/dolby" \
  "${VND_DIR}/lib64/soundfx"

install -m 0644 -o 0 -g 0 "${SRC}/system/etc/audio_effects.xml" \
  "${SYS_DIR}/etc/audio_effects.xml"
install -m 0644 -o 0 -g 0 "${SRC}/vendor/etc/audio_effects.xml" \
  "${VND_DIR}/etc/audio_effects.xml"
install -m 0644 -o 0 -g 0 "${SRC}/vendor/etc/audio_effects_sec.xml" \
  "${VND_DIR}/etc/audio_effects_sec.xml"
install -m 0644 -o 0 -g 0 "${SRC}/vendor/etc/dolby/dax-default.xml" \
  "${VND_DIR}/etc/dolby/dax-default.xml"

for lib in libprofileparamstorage.so libsecaudiocoreutils.so libspatializerparamstorage.so; do
  install -m 0644 -o 0 -g 0 "${SRC}/vendor/lib64/${lib}" "${VND_DIR}/lib64/${lib}"
done
install -m 0644 -o 0 -g 0 "${SRC}/vendor/lib64/soundfx/libswdap.so" \
  "${VND_DIR}/lib64/soundfx/libswdap.so"

VND_PROP="${VND_DIR}/build.prop"
if [ -f "$VND_PROP" ] && [ -f "${SRC}/system.prop" ]; then
  sed -i -E '/^(ro\.vendor\.dolby\.dax\.version|ro\.vendor\.audio\.dolby\.dax\.support|ro\.vendor\.audio\.dolby\.surround\.enable)=/d' "$VND_PROP"
  sed -i '/# === NABU DOLBY ALL-IN-ONE ===/,$d' "$VND_PROP"
  {
    echo ""
    echo "# === NABU DOLBY ALL-IN-ONE ==="
    cat "${SRC}/system.prop"
  } >> "$VND_PROP"
  chmod 0644 "$VND_PROP"
  chown 0:0 "$VND_PROP"
fi

install -m 0755 -o 0 -g 0 "${SRC}/service.sh" "${SYS_DIR}/bin/nabu_audio_restart.sh"

cat << 'RC_EOF' > "${SYS_DIR}/etc/init/nabu_audio_restart.rc"
service nabu_audio_restart /system/bin/sh /system/bin/nabu_audio_restart.sh
    class main
    user root
    group root
    seclabel u:r:init:s0
    oneshot
    disabled

on property:sys.boot_completed=1
    start nabu_audio_restart
RC_EOF
chmod 0644 "${SYS_DIR}/etc/init/nabu_audio_restart.rc"
chown 0:0 "${SYS_DIR}/etc/init/nabu_audio_restart.rc"

echo "[OK] Installed Nabu Dolby All-in-One v3 + nabu_audio_restart (sleep 30)"
