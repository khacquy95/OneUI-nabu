#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
SYS_DIR="${EXT_DIR}/system_a/system"
PROD_PROP="${EXT_DIR}/product_a/etc/build.prop"
SYS_PROP="${SYS_DIR}/build.prop"

# 1. Usuń aplikacje Samsung DRM oraz ich XML-e preinstall/privapp
find "$EXT_DIR" -type d \( \
  -iname "*SamsungDrm*" -o \
  -iname "*DrmEvent*" -o \
  -iname "*drmboost*" -o \
  -iname "*com.samsung.drm*" \
\) -exec rm -rf {} + 2>/dev/null || true

rm -f \
  "${SYS_DIR}/etc/permissions/privapp-permissions-com.samsung.drm.xml" \
  "${SYS_DIR}/etc/sysconfig/preinstalled-packages-com.samsung.drm.xml" \
  "${SYS_DIR}/etc/sysconfig/preinstalled-packages-com.samsung.drmboost.xml"

# 2. Zablokuj bsd.rc i dsms_service (stub zamiast aktywnej usługi)
if [ -f "${SYS_DIR}/etc/init/bsd.rc" ]; then
  printf '# Disabled for Nabu (Samsung DRM / ISehWidevineKeyProv)\n' > "${SYS_DIR}/etc/init/bsd.rc"
  chmod 0644 "${SYS_DIR}/etc/init/bsd.rc"
fi

if [ -f "${SYS_DIR}/etc/init/vendor.samsung.frameworks.security.dsms-service-lazy.rc" ]; then
  printf '# Disabled for Nabu (Samsung DSMS)\n' > "${SYS_DIR}/etc/init/vendor.samsung.frameworks.security.dsms-service-lazy.rc"
  chmod 0644 "${SYS_DIR}/etc/init/vendor.samsung.frameworks.security.dsms-service-lazy.rc"
fi

# 3. Wyłącz powiązane propy w build.prop
if [ -f "$PROD_PROP" ]; then
  sed -i 's/^remote_provisioning\.tee\.rkp_only=.*/remote_provisioning.tee.rkp_only=0/' "$PROD_PROP"
fi

if [ -f "$SYS_PROP" ]; then
  sed -i 's/^ro\.security\.knoxmatrix=.*/ro.security.knoxmatrix=false/' "$SYS_PROP"
  sed -i '/^drm\.service\.enabled=/d' "$SYS_PROP"
  echo "drm.service.enabled=false" >> "$SYS_PROP"
fi

echo "[OK] Disabled Samsung DRM apps, bsd/dsms services and related props"
