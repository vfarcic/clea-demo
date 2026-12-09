#!/bin/sh
# Start D-Bus, RAUC and the device's own Docker daemon, then the Edgehog runtime.
set -e
mkdir -p /var/lib/edgehog /var/tmp/edgehog-updates /var/lib/rauc /var/lib/rauc-slots /run/dbus /mnt/rauc
[ -f /var/lib/rauc-slots/rootfs.0 ] || { truncate -s 64M /var/lib/rauc-slots/rootfs.0; truncate -s 64M /var/lib/rauc-slots/rootfs.1; }
rm -f /run/dbus/pid /var/run/docker.pid
dbus-daemon --system --fork
rauc service --conf=/etc/rauc/system.conf --override-boot-slot=A > /var/log/rauc.log 2>&1 &
dockerd --host=unix:///var/run/docker.sock > /var/log/dockerd.log 2>&1 &
for i in $(seq 1 30); do
  docker info > /dev/null 2>&1 && rauc status > /dev/null 2>&1 && break
  sleep 1
done
exec edgehog-device-runtime --config /etc/edgehog/config.toml
