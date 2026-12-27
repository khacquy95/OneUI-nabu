#!/system/bin/sh
sleep 30

# Odtwórz ustawienia bufora mainline_audio (znika po format data)
mkdir -p /data/vendor/mainline_audio
printf 'latency_ms\t160\nwait_for_cards_ms\t10000\n' > /data/vendor/mainline_audio/settings
chown audioserver:audio /data/vendor/mainline_audio/settings
chmod 600 /data/vendor/mainline_audio/settings
restorecon /data/vendor/mainline_audio/settings 2>/dev/null || true

setprop persist.bluetooth.a2dp_offload.disabled true

stop audioserver
stop vendor.audio-hal-aidl
sleep 1
start vendor.audio-hal-aidl
sleep 2
start audioserver
