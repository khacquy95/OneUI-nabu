#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
SYS_DIR="${EXT_DIR}/system_a/system"
PROD_PROP="${EXT_DIR}/product_a/etc/build.prop"
SYS_PROP="${SYS_DIR}/build.prop"
VND_INIT_RC="${EXT_DIR}/system_ext_a/etc/init/hw/vendor_init_as_system.rc"

# 1. Włącz memfd (zamiast ashmem) w vendor_init_as_system.rc i build.prop
if [ -f "$VND_INIT_RC" ]; then
  sed -i 's/setprop sys\.use_memfd false/setprop sys.use_memfd true/g' "$VND_INIT_RC"
fi

if [ -f "$SYS_PROP" ]; then
  sed -i '/^sys\.use_memfd=/d' "$SYS_PROP"
  echo "sys.use_memfd=true" >> "$SYS_PROP"
fi

# 2. Usuń aplikacje Samsung DRM (w tym DrmBigdata i DsmsAPK) oraz ich XML-e preinstall/privapp
find "$EXT_DIR" -type d \( \
  -iname "*SamsungDrm*" -o \
  -iname "*DrmEvent*" -o \
  -iname "*drmboost*" -o \
  -iname "*DrmBigdata*" -o \
  -iname "*DsmsAPK*" -o \
  -iname "*com.samsung.drm*" \
\) -exec rm -rf {} + 2>/dev/null || true

rm -f \
  "${SYS_DIR}/etc/permissions/privapp-permissions-com.samsung.drm.xml" \
  "${SYS_DIR}/etc/sysconfig/preinstalled-packages-com.samsung.drm.xml" \
  "${SYS_DIR}/etc/sysconfig/preinstalled-packages-com.samsung.drmboost.xml" \
  "${SYS_DIR}/etc/sysconfig/preinstalled-packages-com.samsung.android.dsms.xml"

# 3. Zablokuj bsd.rc i dsms_service (stub zamiast aktywnej usługi)
if [ -f "${SYS_DIR}/etc/init/bsd.rc" ]; then
  printf '# Disabled for Nabu (Samsung DRM / ISehWidevineKeyProv)\n' > "${SYS_DIR}/etc/init/bsd.rc"
  chmod 0644 "${SYS_DIR}/etc/init/bsd.rc"
fi

if [ -f "${SYS_DIR}/etc/init/vendor.samsung.frameworks.security.dsms-service-lazy.rc" ]; then
  printf '# Disabled for Nabu (Samsung DSMS)\n' > "${SYS_DIR}/etc/init/vendor.samsung.frameworks.security.dsms-service-lazy.rc"
  chmod 0644 "${SYS_DIR}/etc/init/vendor.samsung.frameworks.security.dsms-service-lazy.rc"
fi

# 4. Wyłącz propy DRM we wszystkich build.prop (bez ruszania knoxa)
if [ -f "$PROD_PROP" ]; then
  sed -i 's/^remote_provisioning\.tee\.rkp_only=.*/remote_provisioning.tee.rkp_only=0/' "$PROD_PROP"
fi

for prop_file in \
  "$SYS_PROP" \
  "$PROD_PROP" \
  "${EXT_DIR}/system_ext_a/etc/build.prop" \
  "${EXT_DIR}/vendor_a/build.prop" \
  "${EXT_DIR}/odm_a/etc/build.prop"; do
  if [ -f "$prop_file" ]; then
    sed -i '/^drm\.service\.enabled=/d' "$prop_file"
    echo "drm.service.enabled=false" >> "$prop_file"
  fi
done

echo "[OK] Enabled sys.use_memfd=true and disabled Samsung DRM (DrmBigdata/DsmsAPK) / bsd / dsms"
