#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
ROOT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
SRC="${ROOT_DIR}/patches/system_ext/lib64/libsf_metadata.so"
DST_DIR="${EXT_DIR}/system_ext_a/lib64"

if [ -f "$SRC" ] && [ -d "$DST_DIR" ]; then
  install -m 0644 -o 0 -g 0 "$SRC" "${DST_DIR}/libsf_metadata.so"
  echo "[OK] Installed patched libsf_metadata.so into ${DST_DIR}"
else
  echo "[WARN] Missing ${SRC} or ${DST_DIR}"
fi
