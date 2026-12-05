# `scripts/bootstrap-vps.sh` — qué hace (VPS limpio)

No lo corras a ciegas. Este doc es el contrato del script: **qué toca, por qué, qué no toca**.

VPS: `ubuntu@57.129.128.171` (OVH, 8 GB). Corre **una vez**, **antes** de clonar el repo y de GitHub Actions. **No** instala un self-hosted runner.

Script: [`scripts/bootstrap-vps.sh`](../scripts/bootstrap-vps.sh)

---

## Cómo se invocaría (cuando lo apruebes)

Desde tu PC:

```bash
scp scripts/bootstrap-vps.sh ubuntu@57.129.128.171:
ssh -i certs/ssh/vps.key ubuntu@57.129.128.171
sudo bash bootstrap-vps.sh
```

Pide **sudo**. Si no sos root, sale. Si el OS no es Ubuntu/Debian, sale.

`set -euo pipefail`: cualquier comando que falle aborta el resto.

---

## Qué hace, línea por línea

### 1. `apt-get update` + `upgrade`

Instala parches del sistema. Puede tardar varios minutos. Reinicio de servicios (no del kernel, salvo que `needrestart` lo pida).

**Riesgo:** bajo. Es lo normal en un VPS nuevo.

### 2. Paquetes: `ca-certificates curl git ufw unattended-upgrades`

| Paquete | Para qué |
|---|---|
| `ca-certificates` | HTTPS (Docker, git) |
| `curl` | bajar el installer de Docker |
| `git` | más adelante `git clone` / `git pull` |
| `ufw` | firewall |
| `unattended-upgrades` | parches de seguridad solos |

No instala nginx, node, postgres ni Docker Compose a mano (Compose viene con Docker CE).

### 3. `unattended-upgrades`

Activa actualizaciones de seguridad automáticas. Si ya estaba, el `|| true` no rompe el script.

**Riesgo:** bajo. No hace `upgrade` de paquetes no-security de madrugada de forma agresiva; es el default de Ubuntu.

### 4. Swap 2 GB (`/swapfile`)

Solo si **no hay swap**. Si `swapon --show` ya lista algo, **skip**.

- Crea `/swapfile` de 2 G
- `chmod 600`, `mkswap`, `swapon`
- Lo deja permanente en `/etc/fstab`

**Por qué:** 8 GB RAM + Plane + Outline se quedan cortos sin red de seguridad. Sin swap, el OOM killer mata contenedores.

**Riesgo:** 2 G menos de disco (80 G). No pisa un swap existente.

### 5. `vm.swappiness=10`

Archivo `/etc/sysctl.d/99-tm-swap.conf`. El kernel usa swap tarde (prioriza RAM). Si el archivo ya existe, skip.

### 6. Docker (`https://get.docker.com`)

Solo si `docker` no está en PATH. Es el installer **oficial** de Docker CE (engine + plugin Compose v2).

**Riesgo:** el que hay que mirar. Baja y ejecuta un script remoto (`curl | sh`). Es el método documentado por Docker; si no te gusta, instalá a mano con el [repo apt de Docker](https://docs.docker.com/engine/install/ubuntu/) y no uses este paso.

Agrega al grupo `docker` al usuario que hizo `sudo` (`ubuntu`). Después hay que **cerrar SSH y volver a entrar** para que `docker` sin sudo funcione.

### 7. UFW

```
allow OpenSSH   # 22 — si esto falla antes de enable, no habilites el firewall a mano
allow 80/tcp
allow 443/tcp
ufw --force enable
```

`--force` evita el prompt interactivo “¿cerramos SSH?”.

**Riesgo:** medio si alguien cambia el puerto SSH. Acá el SSH es 22 (`OpenSSH`). No cierra 22. Cierra el resto (no 80/443).

No toca 2375/Docker al host. Docker publica 80/443 después, cuando exista nginx.

---

## Qué **no** hace

- No clona este repo
- No corre `./deploy.sh` ni `docker compose up`
- No instala GitHub Actions runner
- No pisa `.env` ni certificados
- No cambia `sshd_config` (no desactiva passwords, no cambia puerto)
- No crea usuarios
- No configura Cloudflare ni Google
- No formatea disco

---

## Cómo comprobarlo (sin creerse el “Listo”)

Después de correrlo y **re-loguear** SSH:

```bash
hostnamectl                 # Ubuntu/Debian
swapon --show               # /swapfile  2G
sysctl vm.swappiness        # 10
docker compose version      # v2.x
groups                      # debe listar docker
sudo ufw status             # 22, 80, 443 ALLOW
```

Si `groups` no muestra `docker`, no re-logueaste.

---

## Alternativa: a mano, los mismos pasos

Si preferís no usar el `.sh`, es exactamente esto:

```bash
sudo apt-get update && sudo apt-get upgrade -y
sudo apt-get install -y ca-certificates curl git ufw unattended-upgrades
sudo dpkg-reconfigure -f noninteractive unattended-upgrades

# swap solo si no hay
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-tm-swap.conf
sudo sysctl -p /etc/sysctl.d/99-tm-swap.conf

curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker ubuntu

sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
```

Cerrar sesión y volver a entrar.

Cuando esto esté verde, el siguiente doc es [setup.md](setup.md) (claves GitHub, clone, certs Cloudflare, Outline/Google). No Actions todavía.
