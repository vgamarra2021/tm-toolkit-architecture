# TM Toolkit — documentación

Stack self-hosted para un VPS OVH (8 GB RAM / 4 CPU / 80 GB SSD): **Plane** + **Outline** (login GitHub personal vía Dex) detrás de **nginx**.

## Decisiones

- Un directorio = un stack Compose.
- Plane y Outline aislados (cada uno con su Postgres y Redis).
- **Dokploy fuera** hasta tener más RAM.
- nginx es el único que publica HTTP. El proxy interno de Plane no sale al host.
- Outline autentica con **GitHub personal** vía Dex (OIDC). No hay login nativo GitHub en Outline.
- Deploy: GitHub Actions en **push a `main`** y **botón manual**.

## Índice

| Doc | Contenido |
|---|---|
| [setup.md](setup.md) | Paso a paso VPS + secrets (**empieza aquí**) |
| [auth.md](auth.md) | Login GitHub Plane/Outline; org **pendiente** |
| [permisos.md](permisos.md) | Roles Plane y Outline |
| [plane.md](plane.md) | Conceptos Plane: States, Views, Pages, Intake |
| [outline.md](outline.md) | Conceptos Outline: collections, docs, share |
| [bootstrap-vps.md](bootstrap-vps.md) | Qué hace `bootstrap-vps.sh` |
| [architecture.md](architecture.md) | Layout, red, RAM, diagramas |
| [getting-started.md](getting-started.md) | Cómo levantar en local |
| [deploy.md](deploy.md) | Actions y volúmenes persistentes |

## Layout

```
certs/cloudflare/ Origin PEM (nginx)
certs/ssh/        clave PC → VPS
proxy/           nginx :80 → :443, hosts plane/docs.telemetriamovil.dev
apps/plane/      Plane + Postgres/Redis/RabbitMQ/MinIO (sin publish)
apps/outline/    Outline + Postgres/Redis, disco local, Google login
deploy.sh        crea red toolkit y hace up de los tres
```
