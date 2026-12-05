# Toolkit stacks (Plane + Outline + nginx) Implementation Plan

> **For agentic workers:** Execute inline in this session (tareas acopladas). No `git commit` / `git push` unless the user asks.

**Goal:** Split the repo into `proxy/`, `plane/`, `outline/` stacks, put nginx in front, add Outline with Google Workspace login, and ship a GitHub Actions deploy to the OVH VPS.

**Architecture:** External Docker network `toolkit`. nginx is the only host publisher (port 80). Plane keeps its internal proxy (alias `plane`). Outline is isolated (own Postgres/Redis, local disk) with `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET`.

**Tech Stack:** Docker Compose v2, nginx:alpine, Makeplane images, Outline (`docker.getoutline.com/outlinewiki/outline`), Postgres 16, Redis 7, GitHub Actions `appleboy/ssh-action`.

## Global Constraints

- VPS 8 GB / 4 CPU / 80 GB — `mem_limit` on every service, replicas = 1
- No Dokploy
- No shared Postgres/Redis
- `.env` never committed
- No `git commit` / `git push`
- Outline auth = Google Workspace only (official limitation)
- Redirect URI: `{URL}/auth/google.callback`

---

### Task 1: Repo hygiene + deploy entrypoint

**Files:**
- Create: `.gitignore`, `deploy.sh`, `README.md`
- Create: `plane/`, `proxy/`, `outline/` trees in later tasks

- [x] `.gitignore` ignores `**/.env` and certs, keeps `**/.env.example`
- [x] `deploy.sh` creates `toolkit` if missing and `compose up -d` each stack
- [x] Root `README.md` points at `docs/`

### Task 2: Move Plane

**Files:**
- Create: `plane/docker-compose.yml`, `plane/.env.example`, `plane/.env` (from root `.env`)
- Delete: root `docker-compose.yml`, root `.env`

- [x] Same Plane services; `proxy` has **no** `ports:`; `toolkit` alias `plane`
- [x] `mem_limit` per architecture.md; postgres `max_connections=100`
- [x] `restart: unless-stopped` (migrator `on-failure`)

### Task 3: Outline + Google

**Files:**
- Create: `outline/docker-compose.yml`, `outline/.env.example`, `outline/.env`

- [x] outline + postgres:16-alpine + redis:7-alpine, `FILE_STORAGE=local`
- [x] `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET` in env
- [x] alias `outline` on `toolkit`; no host ports

### Task 4: nginx

**Files:**
- Create: `proxy/docker-compose.yml`, `proxy/.env.example`, `proxy/templates/00-map.conf.template`, `proxy/templates/default.conf.template`

- [x] Official `nginx:1.27-alpine` templates (`${PLANE_HOST}`, `${OUTLINE_HOST}`)
- [x] WebSocket upgrade; `client_max_body_size 250m`
- [x] Publish `${HTTP_PORT:-80}:80` only

### Task 5: GitHub Actions + docs

**Files:**
- Create: `.github/workflows/deploy.yml`
- Modify: `docs/*.md`

- [x] `on: push.branches: [main]` + `workflow_dispatch`; SSH + `./deploy.sh`
- [x] Secrets: `VPS_HOST`, `VPS_USER`, `VPS_SSH_KEY`, `VPS_PATH`
- [x] Docs: Google Workspace OAuth steps + redirect URI
- [x] `docker compose config` on each stack (network may be missing locally — that's OK)
