#!/usr/bin/env bash
set -euo pipefail

DISK_DEV="/dev/vdb"
MOUNT_POINT="/data"

apt-get update
apt-get install -y docker.io docker-compose-plugin
systemctl enable docker
systemctl start docker

mkdir -p ${MOUNT_POINT}

for i in {1..60}; do
  if [ -b ${DISK_DEV} ]; then
    break
  fi
  sleep 1
done

if ! blkid ${DISK_DEV} >/dev/null 2>&1; then
  mkfs.ext4 ${DISK_DEV}
fi

UUID=$(blkid -s UUID -o value ${DISK_DEV})

mount ${DISK_DEV} ${MOUNT_POINT} || true

grep -q "UUID=${UUID}" /etc/fstab || echo "UUID=${UUID} ${MOUNT_POINT} ext4 defaults,nofail 0 2" >> /etc/fstab

mkdir -p ${MOUNT_POINT}/pgdata

cat > /root/docker-compose.yml <<YML
services:
  postgres:
    image: postgres:16
    restart: always
    ports:
      - "5432:5432"
    environment:
      POSTGRES_DB: "${DB_NAME}"
      POSTGRES_USER: "${DB_USER}"
      POSTGRES_PASSWORD: "${DB_PASSWORD}"
    volumes:
      - /data/pgdata:/var/lib/postgresql/data
YML

docker compose -f /root/docker-compose.yml up -d
