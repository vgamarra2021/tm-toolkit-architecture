# Paso a paso: VPS + GitHub Actions + Google

**No crees un self-hosted runner.** En Settings → Actions → Runners puedes dejarlo vacío.

La Action corre en los runners de GitHub (`ubuntu-latest`) y entra al VPS por SSH. Un runner en el VPS gastaría RAM que no sobra en 8 GB.

El menú correcto: **Settings → Secrets and variables** (abajo a la izquierda, no Runners).

```mermaid
flowchart LR
    GHA[GitHub-hosted runner] -->|SSH| VPS[OVH VPS]
    VPS -->|git pull| Repo[tm-toolkit-architecture]
    VPS -->|deploy.sh| Docker[plane + outline + nginx]
    User[Usuario] -->|HTTPS| Nginx
    Outline --> Google[Google Workspace]
```

---

## A. VPS limpio (antes de GitHub Actions)

VPS OVH: **`57.129.128.171`**. SSH a esa IP, no a `telemetriamovil.dev` (Cloudflare).

Desde tu PC:

```bash
scp scripts/bootstrap-vps.sh ubuntu@57.129.128.171:
ssh -i certs/ssh/vps.key ubuntu@57.129.128.171
sudo bash bootstrap-vps.sh
# cerrá sesión y volvé a entrar
docker compose version
```

Qué hace cada línea (sin ejecutarlo): [bootstrap-vps.md](bootstrap-vps.md). El script instala Docker, swap 2 GB, UFW (22/80/443) y updates. **No** clona el repo ni configura Actions.

Después seguí con las claves SSH (abajo). No instales self-hosted runner.

### 1–3. Docker, swap, firewall

Cubiertos por `scripts/bootstrap-vps.sh`. Si ya lo corriste, saltá a la sección 4.

### 4. Tres claves SSH (son distintas)

**Clave 0 — tu PC → VPS** (para entrar vos)

Pega tu privada en `certs/ssh/vps.key` y la pública en `certs/ssh/vps.pub` (gitignored). En el VPS:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
echo "CONTENIDO_DE_certs/ssh/vps.pub" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

Desde tu PC (no uses `telemetriamovil.dev` naranja; usa la **IP**):

```bash
chmod 600 certs/ssh/vps.key
ssh -i certs/ssh/vps.key ubuntu@57.129.128.171
```

**Clave A — GitHub Actions → VPS** (la Action se conecta al server)

En el VPS:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/gha_deploy -N "" -C "github-actions"
cat ~/.ssh/gha_deploy.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
cat ~/.ssh/gha_deploy
```

Copia **toda** la clave **privada** (`BEGIN` … `END`). Eso es el secret `VPS_SSH_KEY`.

**Clave B — VPS → GitHub** (`git pull` del repo)

```bash
ssh-keygen -t ed25519 -f ~/.ssh/github_repo -N "" -C "vps-git-pull"
cat ~/.ssh/github_repo.pub
```

En GitHub: repo → **Settings → Deploy keys → Add deploy key**.

- Title: `ovh-vps`
- Key: el `.pub` de `github_repo`
- **Allow write access: no** (solo pull)

En el VPS, crear `~/.ssh/config` (un solo bloque, copiar tal cual):

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
cat > ~/.ssh/config << 'EOF'
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/github_repo
  IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config ~/.ssh/github_repo
ssh -T git@github.com
```

Debe decir `successfully authenticated` (el “permission denied to shell” es normal).

### 5. Clone y .env

GitHub tiene que tener el árbol actual (`proxy/`, `apps/plane/`, `apps/outline/`). Si el clone solo trae el `docker-compose.yml` viejo de la raíz (pocos objetos), **todavía no pusheaste `main`**: el `cp` de `.env.example` va a fallar. Primero `git push` del repo local, o copiá el árbol al VPS (`scp`/`rsync`) y después:

```bash
sudo mkdir -p /opt/tm-toolkit
sudo chown "$USER" /opt/tm-toolkit
git clone git@github.com:vgamarra2021/tm-toolkit-architecture.git /opt/tm-toolkit
cd /opt/tm-toolkit
ls proxy/.env.example apps/plane/.env.example apps/outline/.env.example

cp proxy/.env.example proxy/.env
cp apps/plane/.env.example apps/plane/.env
cp apps/outline/.env.example apps/outline/.env
```

Valores de producción (ya los de `.env.example`). Edita secretos (`POSTGRES_PASSWORD`, `SECRET_KEY`, Google):

`proxy/.env`

```
HTTP_PORT=80
HTTPS_PORT=443
PLANE_HOST=plane.telemetriamovil.dev
OUTLINE_HOST=docs.telemetriamovil.dev
```

`apps/plane/.env` — `WEB_URL` y `CORS_ALLOWED_ORIGINS` = `https://plane.telemetriamovil.dev`. Cambia passwords y `SECRET_KEY`.

`apps/outline/.env`

```
URL=https://docs.telemetriamovil.dev
FORCE_HTTPS=true
SECRET_KEY=   # openssl rand -hex 32  (en otra máquina si no hay openssl)
UTILS_SECRET= # otro hex 32
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
```

### 5b. Certificado Origin de Cloudflare

Los archivos `certs/cloudflare/origin.pem` y `certs/cloudflare/origin.key` vienen vacíos (no se suben a git).

1. Cloudflare → dominio **telemetriamovil.dev** → **SSL/TLS → Origin Server → Create Certificate**.
2. Hostnames: `telemetriamovil.dev`, `*.telemetriamovil.dev`.
3. Pega el certificado en `certs/cloudflare/origin.pem` y la private key en `certs/cloudflare/origin.key`.
4. **SSL/TLS → Overview**: modo **Full (strict)**.
5. DNS proxied (nube naranja):
   - `plane.telemetriamovil.dev` → A → IP del VPS
   - `docs.telemetriamovil.dev` → A → IP del VPS

nginx no arranca el 443 si esos PEM están vacíos.

### 6. Primer arranque (después de Google, sección B)

```bash
cd /opt/tm-toolkit
./deploy.sh
docker compose --project-directory apps/outline -f apps/outline/docker-compose.yml logs -f outline
```

---

## B. GitHub — secrets (no runners)

**Settings → Secrets and variables → Actions → Secrets → New repository secret**

| Secret | Valor |
|---|---|
| `VPS_HOST` | IP pública del VPS |
| `VPS_USER` | el mismo usuario del SSH (el que está en `docker` group) |
| `VPS_SSH_KEY` | contenido de `~/.ssh/gha_deploy` (privada, clave A) |
| `VPS_PATH` | `/opt/tm-toolkit` |

Prueba: **Actions → Deploy → Run workflow**.

Cada push a `main` hace `git pull` + `./deploy.sh`. Los volúmenes (`plane_pgdata`, `outline_pgdata`, …) se reutilizan.

---

## C. Google Workspace (Outline)

Outline **no acepta Gmail personal**. Hace falta Google Workspace y consent screen **Internal**.

1. [Google Cloud Console](https://console.cloud.google.com/) → proyecto nuevo o existente.
2. **APIs & Services → Library** → habilitar **Google+ API** (lo pide Outline).
3. **OAuth consent screen**
   - User type: **Internal**
   - App name: `Outline`
   - Authorized domains: `telemetriamovil.dev`
4. **Credentials → Create credentials → OAuth client ID**
   - Application type: **Web application**
   - Name: `outline-vps`
   - Authorized JavaScript origins:
     - `https://docs.telemetriamovil.dev`
   - Authorized redirect URIs:
     - `https://docs.telemetriamovil.dev/auth/google.callback`
5. Copia Client ID y Client secret → `apps/outline/.env`:

```
GOOGLE_CLIENT_ID=xxxxx.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=xxxxx
URL=https://docs.telemetriamovil.dev
FORCE_HTTPS=true
```

`URL` y el origin de Google tienen que ser **idénticos** (esquema + host, sin slash final).

6. En el VPS:

```bash
cd /opt/tm-toolkit
docker compose --project-directory apps/outline -f apps/outline/docker-compose.yml up -d
```

7. Abre `https://docs.telemetriamovil.dev` → **Continue with Google**.

---

## Checklist rápido

- [ ] Docker + swap + puertos 80/443
- [ ] Clave A en GitHub secret `VPS_SSH_KEY`
- [ ] Deploy key (clave B) en el repo
- [ ] Clone en `/opt/tm-toolkit` y tres `.env`
- [ ] `certs/cloudflare/origin.pem` + `origin.key` (Cloudflare Origin, Full strict)
- [ ] DNS naranja `plane.telemetriamovil.dev` y `docs.telemetriamovil.dev`
- [ ] Secrets `VPS_HOST`, `VPS_USER`, `VPS_SSH_KEY`, `VPS_PATH`
- [ ] OAuth Google Internal + redirect `/auth/google.callback`
- [ ] `./deploy.sh` o Run workflow
- [ ] **No** self-hosted runner
