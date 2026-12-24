#!/usr/bin/env bash
set -euo pipefail

EXT_DIR="${1:?Usage: $0 <extracted_dir>}"
VENDOR_ETC="${EXT_DIR}/vendor_a/etc"

PS_XML="${VENDOR_ETC}/audio_policy_engine_product_strategies.xml"
SV_XML="${VENDOR_ETC}/audio_policy_engine_stream_volumes.xml"

if [ -f "$PS_XML" ]; then
  awk '
    /AUDIO_STREAM_CALL_ASSISTANT/ || /STRATEGY_CALL_ASSISTANT/ { skip=1 }
    skip && /<\/ProductStrategy>/ { skip=0; next }
    !skip { print }
  ' "$PS_XML" > "${PS_XML}.tmp" && mv "${PS_XML}.tmp" "$PS_XML"
  echo "[OK] Removed call_assistant strategy from $PS_XML"
fi

if [ -f "$SV_XML" ]; then
  awk '
    /Referenced by STRATEGY_CALL_ASSISTANT/ || /<name>call_assistant<\/name>/ { skip=1 }
    skip && /<\/volumeGroup>/ { skip=0; next }
    !skip { print }
  ' "$SV_XML" > "${SV_XML}.tmp" && mv "${SV_XML}.tmp" "$SV_XML"
  echo "[OK] Removed call_assistant volumeGroup from $SV_XML"
fi
