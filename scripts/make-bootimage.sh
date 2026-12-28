#!/usr/bin/env bash
set -euo pipefail

WORK_DIR="${1:-}"
KERNEL_OUT="${2:-}"
BASE_BOOT="${3:-}"
OUT_IMG="${4:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/common_functions.sh"
load_deviceinfo

ROOT_DIR="$(repo_root)"
OUT_IMG="${OUT_IMG:-${ROOT_DIR}/out/boot.img}"
OUT_DIR="$(dirname "$OUT_IMG")"
BASE_DIR="$(dirname "$BASE_BOOT")"

mkdir -p "$OUT_DIR"
[ -f "$BASE_BOOT" ] || { print_error "Missing base boot image: $BASE_BOOT"; exit 1; }

print_header "Copying original $(basename "$BASE_BOOT") -> $(basename "$OUT_IMG") (skipping mkbootimg)"
cp -f "$BASE_BOOT" "$OUT_IMG"

if [ -f "${ROOT_DIR}/prebuilt/vendor_boot.img" ]; then
  print_info "Using prebuilt vendor_boot.img"
  cp -f "${ROOT_DIR}/prebuilt/vendor_boot.img" "${OUT_DIR}/vendor_boot.img"
fi

for opt in dtbo.img vbmeta_system.img vendor_boot.img; do
  [ -f "${BASE_DIR}/${opt}" ] && [ ! -f "${OUT_DIR}/${opt}" ] && cp -f "${BASE_DIR}/${opt}" "${OUT_DIR}/${opt}"
done

print_info "Copied ${OUT_IMG} ($(stat -c %s "$OUT_IMG") B)"
