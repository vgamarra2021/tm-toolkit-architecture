#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
cd "$root"

docker network inspect toolkit >/dev/null 2>&1 || docker network create toolkit

if [[ -f "$root/apps/outline/.env" ]]; then
  bash "$root/scripts/write-dex-config.sh"
  chmod 644 "$root/apps/outline/dex/config.yaml" 2>/dev/null || true
fi

up() {
  docker compose --project-directory "$1" -f "$1/docker-compose.yml" \
    up -d --remove-orphans --pull missing
}

# Recreates containers if the compose file or image changed.
# Named volumes (plane_*, outline_*) are reused — never down -v, never volume prune.
up "$root/proxy"
up "$root/apps/plane"
up "$root/apps/outline"

echo
echo "======== docker ps -a ========"
docker ps -a
echo
echo "======== docker stats (snapshot) ========"
sleep 3
docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.NetIO}}"

