# Getting started

## Requisitos

- Docker Engine + Compose v2
- DNS (o `*.localhost` en local): `plane.DOMINIO` y `docs.DOMINIO`
- **Google Workspace** para Outline (no vale Gmail personal; Outline solo soporta Workspace)

## Primera vez

```bash
docker network create toolkit
cp apps/plane/.env.example apps/plane/.env
cp apps/outline/.env.example apps/outline/.env
cp proxy/.env.example proxy/.env
# editar secretos, dominios, GOOGLE_CLIENT_*
./deploy.sh
```

Local (Windows): `proxy/.env` ya usa `HTTP_PORT=8080`, `PLANE_HOST=plane.localhost`, `OUTLINE_HOST=docs.localhost`. Abrir:

- http://plane.localhost:8080
- http://docs.localhost:8080

## Google Workspace (Outline)

Sin `GOOGLE_CLIENT_ID` y `GOOGLE_CLIENT_SECRET` Outline arranca pero no hay botón de login.

1. [Google Cloud Console](https://console.cloud.google.com/) → proyecto.
2. APIs: habilitar **Google+ API** (lo pide Outline) / Google Identity.
3. OAuth consent screen → tipo **Internal** (Workspace).
4. Credentials → OAuth client ID → **Web application**.
5. Origins: `https://docs.DOMINIO` (local: `http://docs.localhost:8080`).
6. Redirect URI: `https://docs.DOMINIO/auth/google.callback`  
   Local: `http://docs.localhost:8080/auth/google.callback`
7. Pegar Client ID y Secret en `apps/outline/.env`.
8. `URL` en `apps/outline/.env` debe ser exactamente ese origen (mismo esquema/host/puerto).
9. `docker compose --project-directory apps/outline -f apps/outline/docker-compose.yml up -d`

En VPS: `FORCE_HTTPS=true` y `URL=https://docs.DOMINIO`. nginx hoy solo escucha HTTP; termina TLS en Cloudflare o añade 443 después.

## Levantar / bajar

```bash
./deploy.sh
docker compose --project-directory apps/outline -f apps/outline/docker-compose.yml down
```

Logs:

```bash
docker compose --project-directory apps/plane -f apps/plane/docker-compose.yml logs -f api
docker compose --project-directory apps/outline -f apps/outline/docker-compose.yml logs -f outline
```

## Variables

| Stack | Variable | Uso |
|---|---|---|
| proxy | `HTTP_PORT`, `PLANE_HOST`, `OUTLINE_HOST` | puerto publicado y `server_name` |
| plane | `WEB_URL`, `SECRET_KEY`, DB, MinIO | `WEB_URL` = URL pública de Plane |
| outline | `URL`, `SECRET_KEY`, `UTILS_SECRET` | `openssl rand -hex 32` |
| outline | `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | OAuth Workspace |
| outline | `FILE_STORAGE=local` | sin S3 |
