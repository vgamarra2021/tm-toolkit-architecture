#!/usr/bin/env bash
# Bootstrap de un VPS Ubuntu/Debian limpio (8 GB).
# Corre ESTO antes de GitHub Actions, clone o ./deploy.sh
#
# Desde tu PC:
#   scp scripts/bootstrap-vps.sh ubuntu@57.129.128.171:
#   ssh ubuntu@57.129.128.171
#   sudo bash bootstrap-vps.sh
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Corré con sudo: sudo bash bootstrap-vps.sh"
  exit 1
fi

if [[ ! -f /etc/os-release ]] || ! grep -qiE 'ubuntu|debian' /etc/os-release; then
  echo "Solo Ubuntu/Debian."
  exit 1
fi

DEPLOY_USER="${SUDO_USER:-}"
export DEBIAN_FRONTEND=noninteractive

echo "==> apt update / upgrade"
apt-get update -y
apt-get upgrade -y

echo "==> paquetes base"
apt-get install -y ca-certificates curl git ufw unattended-upgrades

echo "==> unattended-upgrades"
dpkg-reconfigure -f noninteractive unattended-upgrades >/dev/null 2>&1 || true

if ! swapon --show | grep -q .; then
  echo "==> swap 2G"
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  grep -q '/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
else
  echo "==> swap ya existe, skip"
fi

if [[ ! -f /etc/sysctl.d/99-tm-swap.conf ]]; then
  echo 'vm.swappiness=10' > /etc/sysctl.d/99-tm-swap.conf
  sysctl -p /etc/sysctl.d/99-tm-swap.conf >/dev/null
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "==> Docker"
  curl -fsSL https://get.docker.com | sh
else
  echo "==> Docker ya instalado, skip"
fi

if [[ -n "${DEPLOY_USER}" && "${DEPLOY_USER}" != root ]]; then
  usermod -aG docker "${DEPLOY_USER}"
  echo "==> ${DEPLOY_USER} agregado al grupo docker"
fi

echo "==> UFW (OpenSSH, 80, 443)"
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo
echo "Listo. Próximos pasos:"
echo "  1. cerrá SSH y volvé a entrar (para el grupo docker)"
echo "  2. docker compose version"
echo "  3. seguí docs/setup.md desde las claves SSH / clone (todavía NO GitHub Actions)"
echo "No instales self-hosted runner."
