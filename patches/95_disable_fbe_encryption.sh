#!/usr/bin/env bash
set -euo pipefail
EXT_DIR="${1:?Usage: $0 <extracted_dir>}"

# [NIESPRAWDZONE] Disable FBE + metadata_encryption on /data for One UI + rust_nonsecure keymint
for fstab in "${EXT_DIR}"/vendor_a/etc/fstab.nabu "${EXT_DIR}"/vendor_a/etc/*fstab*; do
  [ -f "$fstab" ] || continue
  sed -i -E \
    -e '/[[:space:]]\/data[[:space:]]/ s/,inlinecrypt//g' \
    -e '/[[:space:]]\/data[[:space:]]/ s/,fileencryption=[^,[:space:]]+//g' \
    -e '/[[:space:]]\/data[[:space:]]/ s/,metadata_encryption=[^,[:space:]]+//g' \
    -e '/[[:space:]]\/data[[:space:]]/ s/,keydirectory=[^,[:space:]]+//g' \
    "$fstab"
done
