#!/system/bin/sh

for i in $(seq 1 30); do
  [ -d /data/media/0/Android/data ] && [ -d /mnt/user/0/emulated/0/Android/data ] && break
  sleep 2
done

mkdir -p /data/media/0/Android/data /data/media/0/Android/obb
mkdir -p /mnt/user/0/emulated/0/Android/data /mnt/user/0/emulated/0/Android/obb

nsenter -t 1 -m -- mount -o bind /data/media/0/Android/data /mnt/user/0/emulated/0/Android/data 2>/dev/null || true
nsenter -t 1 -m -- mount -o bind /data/media/0/Android/obb /mnt/user/0/emulated/0/Android/obb 2>/dev/null || true
