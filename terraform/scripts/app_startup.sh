#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y docker.io docker-compose-plugin
systemctl enable docker
systemctl start docker

DB_HOST=$(echo "${DATABASE_URL}" | sed -E 's#^.*@([^:/]+).*#\1#')

for i in {1..60}; do
  if timeout 1 bash -c "</dev/tcp/${DB_HOST}/5432" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

for i in {1..10}; do
  docker pull ${APP_IMAGE} && break
  sleep 2
done

docker rm -f crud-app || true

docker run -d --name crud-app \
  --restart=always \
  -p ${APP_PORT}:${APP_PORT} \
  -e APP_PORT=${APP_PORT} \
  -e DATABASE_URL=${DATABASE_URL} \
  ${APP_IMAGE}
