# Deploy — OVH VPS + GitHub Actions

Cada push a `main` despliega. También: Actions → **Deploy** → Run workflow.

## Qué agregar en GitHub

**No hace falta self-hosted runner** (Settings → Actions → Runners se deja vacío). El job usa `ubuntu-latest` y entra al VPS por SSH.

Repo → **Settings** → **Secrets and variables** → **Actions** → pestaña **Secrets** → **New repository secret**.

No uses la pestaña Variables. El workflow lee `secrets.*`. La clave SSH no puede ser variable.

Paso a paso completo: [setup.md](setup.md).

| Secret | Ejemplo | Notas |
|---|---|---|
| `VPS_HOST` | `57.129.128.171` | IP pública del VPS OVH |
| `VPS_USER` | `ubuntu` | usuario SSH que pueda correr Docker **sin** sudo |
| `VPS_SSH_KEY` | `-----BEGIN OPENSSH PRIVATE KEY-----` … | clave **privada** completa, con BEGIN/END y saltos de línea. La pública va en `~/.ssh/authorized_keys` del VPS |
| `VPS_PATH` | `/opt/tm-toolkit` | ruta absoluta del `git clone` en el servidor |

Nada de `.env` de Plane/Outline/Google va a GitHub. Esos archivos viven solo en el VPS (`apps/plane/.env`, `apps/outline/.env`, `proxy/.env`).

## Persistencia

`deploy.sh` hace `compose up -d`. Eso actualiza contenedores/imágenes y **reutiliza** los volúmenes con nombre fijo:

| Volumen Docker | Qué guarda |
|---|---|
| `plane_pgdata` | Postgres Plane |
| `plane_redis` | Redis/Valkey Plane |
| `plane_rabbitmq` | colas Plane |
| `plane_uploads` | MinIO |
| `plane_proxy_*` / `plane_logs_*` | proxy interno y logs |
| `outline_pgdata` | Postgres Outline |
| `outline_redis` | Redis Outline |
| `outline_storage` | archivos locales Outline |

No hay `down -v`, ni `volume prune`, ni `--renew-anon-volumes`. Un deploy no reconstruye la data.

## Primera vez en el VPS

```bash
sudo mkdir -p /opt/tm-toolkit
sudo chown "$USER" /opt/tm-toolkit
git clone git@github.com:ORG/tm-toolkit-architecture.git /opt/tm-toolkit
cd /opt/tm-toolkit
cp apps/plane/.env.example apps/plane/.env
cp apps/outline/.env.example apps/outline/.env
cp proxy/.env.example proxy/.env
# rellenar secretos + GOOGLE_CLIENT_* + dominios
# HTTP_PORT=80  PLANE_HOST=plane.DOMINIO  OUTLINE_HOST=docs.DOMINIO
./deploy.sh
```

Swap 2 GB:

```bash
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

## Workflow

`.github/workflows/deploy.yml`:

- `on: push` a `main` + `workflow_dispatch`
- SSH → `git pull --ff-only` → `./deploy.sh`
- si un `up` falla, el job falla; los stacks que ya subieron siguen

## Qué no hace

- No pisa `.env`
- No borra volúmenes
- No instala Dokploy
- No emite certificados TLS (se pegan a mano en `certs/cloudflare/`)
