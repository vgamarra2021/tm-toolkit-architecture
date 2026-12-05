# Paso a paso: VPS + GitHub Actions + Outline (login GitHub)

**No crees un self-hosted runner.** En Settings → Actions → Runners puedes dejarlo vacío.

La Action corre en los runners de GitHub (`ubuntu-latest`) y entra al VPS por SSH.

VPS OVH: **`57.129.128.171`**. SSH a esa IP, no a `telemetriamovil.dev` (Cloudflare).

---

## Login Outline = GitHub personal (vía Dex)

Outline **no** tiene “Sign in with GitHub” nativo (`GITHUB_*` del .env de Outline es solo previews de issues). El puente es **Dex** (OIDC, 64 MB): GitHub OAuth App → Dex → Outline.

Cuentas **@gmail / personales de GitHub**: sí.

---

## A. VPS limpio (antes de GitHub Actions)

Qué hace cada línea: [bootstrap-vps.md](bootstrap-vps.md).

```bash
scp scripts/bootstrap-vps.sh ubuntu@57.129.128.171:
ssh -i certs/ssh/vps.key ubuntu@57.129.128.171
sudo bash bootstrap-vps.sh
```

### 4. Tres claves SSH

**Clave 0 — tu PC → VPS:** `certs/ssh/vps.key`

```bash
ssh -i certs/ssh/vps.key ubuntu@57.129.128.171
```

**Clave A — GitHub Actions → VPS**

```bash
ssh-keygen -t ed25519 -f ~/.ssh/gha_deploy -N "" -C "github-actions"
cat ~/.ssh/gha_deploy.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
cat ~/.ssh/gha_deploy
```

Esa privada es el secret `VPS_SSH_KEY`.

**Clave B — VPS → GitHub** (`git pull`)

```bash
ssh-keygen -t ed25519 -f ~/.ssh/github_repo -N "" -C "vps-git-pull"
cat ~/.ssh/github_repo.pub
```

GitHub → Settings → Deploy keys → Add (`ovh-vps`, sin write).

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

### 5. Código en `/opt/tm-toolkit`

Hasta que `main` en GitHub tenga `proxy/` y `apps/`, un `git clone` solo trae el first commit y fallan los `cp` de `.env.example`. Push primero, o copiá el árbol (ya está en el VPS).

```bash
cd /opt/tm-toolkit
cp proxy/.env.example proxy/.env
cp apps/plane/.env.example apps/plane/.env
cp apps/outline/.env.example apps/outline/.env
# o: sudo bash scripts/init-server-env.sh
```

Hosts:

```
PLANE_HOST=plane.telemetriamovil.dev
OUTLINE_HOST=docs.telemetriamovil.dev
WEB_URL=https://plane.telemetriamovil.dev
URL=https://docs.telemetriamovil.dev
```

### 5b. Certs Cloudflare Origin

Pegá PEM en `certs/cloudflare/origin.pem` y `origin.key`. SSL mode **Full (strict)**. DNS naranja: `plane.` y `docs.telemetriamovil.dev`.

---

## B. GitHub Actions secrets

Settings → **Secrets and variables** → Secrets (no Runners):

| Secret | Valor |
|---|---|
| `VPS_HOST` | `57.129.128.171` |
| `VPS_USER` | `ubuntu` |
| `VPS_SSH_KEY` | privada de `gha_deploy` |
| `VPS_PATH` | `/opt/tm-toolkit` |

---

## C. OAuth App de GitHub (cuentas personales)

1. GitHub (tu usuario) → **Settings → Developer settings → OAuth Apps → New OAuth App**
2. Application name: `Outline TM`
3. Homepage URL: `https://docs.telemetriamovil.dev`
4. Authorization callback URL: **`https://docs.telemetriamovil.dev/dex/callback`**
5. Register → copiá **Client ID** y generá **Client secret**
6. En el VPS, `apps/outline/.env`:

```
GITHUB_CLIENT_ID=Iv1...
GITHUB_CLIENT_SECRET=...
OIDC_CLIENT_ID=outline
OIDC_ISSUER_URL=https://docs.telemetriamovil.dev/dex
OIDC_DISPLAY_NAME=GitHub
```

7. Regenerar Dex y recrear el contenedor:

```bash
cd /opt/tm-toolkit
bash scripts/write-dex-config.sh
docker compose --project-directory apps/outline -f apps/outline/docker-compose.yml up -d
```

8. Abrí `https://docs.telemetriamovil.dev` → **Continue with GitHub**. El primer usuario queda admin.

No pongas `orgs` en Dex: así entra cualquier GitHub personal. Si más adelante querés limitar a una org, se agrega en `dex/config.yaml`.

---

## Checklist

- [ ] Bootstrap VPS
- [ ] Secrets Actions
- [ ] Push de este repo a `main` (si no, `git pull` pisa el árbol)
- [ ] OAuth App GitHub + callback `/dex/callback`
- [ ] `write-dex-config.sh` + compose up
- [ ] **No** self-hosted runner
