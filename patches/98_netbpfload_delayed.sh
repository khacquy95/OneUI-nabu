#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
ROOT_DIR="$(cd "$(dirname "$(realpath "$0")")/.." && pwd)"
BIN_DIR="${EXT_DIR}/system_a/system/bin"
RC_DIR="${EXT_DIR}/system_a/system/etc/init"
mkdir -p "$BIN_DIR" "$RC_DIR"

cat <<'SH_EOF' > "${BIN_DIR}/nabu_netbpf_delayed"
#!/system/bin/sh
sleep 30
setprop bpf.progs_loaded 0
/apex/com.android.tethering/bin/netbpfload >/dev/null 2>&1 || true
setprop bpf.progs_loaded 1
stop netd
start netd
sleep 2
exit 0
SH_EOF
chmod 0755 "${BIN_DIR}/nabu_netbpf_delayed"

cat <<'RC_EOF' > "${RC_DIR}/nabu_netbpf_delayed.rc"
service nabu_netbpf_delayed /system/bin/nabu_netbpf_delayed
    class core
    user root
    group root system net_admin net_bw_acct net_bw_stats net_raw
    oneshot
    disabled
    seclabel u:r:su:s0

on post-fs-data
    start nabu_netbpf_delayed
RC_EOF
chmod 0644 "${RC_DIR}/nabu_netbpf_delayed.rc"

FC_FILE="${ROOT_DIR}/fc/system.fc"
if [ -f "$FC_FILE" ]; then
  grep -q 'nabu_netbpf_delayed' "$FC_FILE" || cat <<'FC_ADD' >> "$FC_FILE"
/system/bin/nabu_netbpf_delayed u:object_r:system_file:s0
/system/etc/init/nabu_netbpf_delayed\.rc u:object_r:system_file:s0
FC_ADD
fi

echo "[98] OK: added nabu_netbpf_delayed (sleep 30, on post-fs-data)"
