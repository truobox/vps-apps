#!/bin/bash
# Image only: leaves the template clean and small. Adapted from digitalocean/droplet-1-clicks (MIT).
set -euo pipefail
mkdir -p /tmp && chmod 1777 /tmp
export DEBIAN_FRONTEND=noninteractive
apt-get -y -qq update
apt-get -y -qq -o Dpkg::Options::='--force-confdef' -o Dpkg::Options::='--force-confold' upgrade
apt-get -y -qq autoremove
apt-get -y -qq autoclean
rm -rf /tmp/* /var/tmp/*
history -c || true
cat /dev/null > /root/.bash_history
find /var/log -mtime -1 -type f -exec truncate -s 0 {} \;
rm -rf /var/log/*.gz /var/log/*.[0-9] /var/log/*-????????
cat /dev/null > /var/log/lastlog 2>/dev/null || true
cat /dev/null > /var/log/wtmp 2>/dev/null || true
# Every server gets its own SSH host keys, machine-id and cloud-init run.
rm -f /root/.ssh/authorized_keys /etc/ssh/ssh_host_*
truncate -s 0 /etc/machine-id
rm -f /var/lib/docker/engine-id
rm -f /var/lib/dbus/machine-id
cloud-init clean --logs --seed 2>/dev/null || rm -rf /var/lib/cloud/instances/*
# Return free blocks to the storage (thin disks) instead of writing zeros.
fstrim -av 2>/dev/null || true
sync
