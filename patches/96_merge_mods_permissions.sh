#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Missing extracted dir}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODS_DIR="${SCRIPT_DIR}/permissions_mods"
TARGET_PERM="${EXT_DIR}/system_a/system/etc/permissions"

mkdir -p "$TARGET_PERM"

# 1. Skopiuj brakujące pliki XML (jeśli nie istnieją w system_a)
if [ -d "${MODS_DIR}/new_xml" ]; then
  for xml in "${MODS_DIR}/new_xml"/*.xml; do
    [ -f "$xml" ] || continue
    name="$(basename "$xml")"
    if [ ! -f "${TARGET_PERM}/${name}" ]; then
      cp -a "$xml" "${TARGET_PERM}/${name}"
      chmod 0644 "${TARGET_PERM}/${name}"
    fi
  done
fi

# 2. Dopisz brakujące linie <permission .../> przed zamykającym tagiem w istniejących plikach
if [ -f "${MODS_DIR}/missing_permissions.txt" ]; then
  while IFS='|' read -r file perm_tag; do
    [ -n "$file" ] || continue
    target="${TARGET_PERM}/${file}"
    [ -f "$target" ] || continue

    # Pomiń, jeśli to uprawnienie już jest w pliku
    perm_name="$(echo "$perm_tag" | sed -n 's/.*name="\([^"]*\)".*/\1/p')"
    if grep -q "name=\"${perm_name}\"" "$target"; then
      continue
    fi

    # Wstaw przed zamykającym tagiem </privapp-permissions>, </signature-permissions> lub </permissions>
    python3 - "$target" "${perm_tag}/>" <<'PY'
import sys, re
path, line = sys.argv[1], "        " + sys.argv[2] + "\n"
with open(path, "r", encoding="utf-8") as f:
    text = f.read()
for tag in ("</privapp-permissions>", "</signature-permissions>", "</permissions>"):
    if tag in text:
        text = text.replace(tag, line + tag, 1)
        break
with open(path, "w", encoding="utf-8") as f:
    f.write(text)
PY
  done < "${MODS_DIR}/missing_permissions.txt"
fi

echo "[OK] Applied MODS permissions patch to ${TARGET_PERM}"
