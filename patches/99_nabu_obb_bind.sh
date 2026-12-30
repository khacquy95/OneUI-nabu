#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
ROOT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
SRC="${ROOT_DIR}/patches/nabu_obb_bind"
SYS_DIR="${EXT_DIR}/system_a/system"

install -D -m 0755 -o 0 -g 0 "${SRC}/bin/nabu_obb_bind.sh" "${SYS_DIR}/bin/nabu_obb_bind.sh"
install -D -m 0644 -o 0 -g 0 "${SRC}/etc/init/init.nabu_obb_bind.rc" "${SYS_DIR}/etc/init/init.nabu_obb_bind.rc"

echo "[OK] Installed nabu_obb_bind patch (global Android/data and Android/obb bind)"
