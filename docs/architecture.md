# Arquitectura

Tres proyectos Compose independientes, unidos por la red externa `toolkit`. nginx es el único punto de entrada al host. Plane conserva su proxy interno; nginx solo hace `Host`.

## Componentes

- **proxy** — `nginx:1.27-alpine`. Publica 80 (redirect) y 443. Certs Cloudflare Origin en `certs/cloudflare/`. Hosts: `plane.telemetriamovil.dev` → `plane:80`, `docs.telemetriamovil.dev` → `outline:3000`.
- **plane** — Makeplane. Servicio `proxy` **sin ports** al host; alias `plane` en `toolkit`.
- **outline** — app + Postgres 16 + Redis 7. `FILE_STORAGE=local`. Alias `outline`. Login: **Google Workspace** (`GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET`).

Dokploy no forma parte de este diseño.

## Diagrama de sistema

```mermaid
flowchart TD
    User([Usuario]) --> Nginx[nginx HTTP]
    Nginx -->|"Host plane.*"| PlaneProxy[plane-proxy interno]
    Nginx -->|"Host docs.*"| Outline[outline :3000]
    Outline --> Google{{Google Workspace OAuth}}

    subgraph planeStack [stack plane]
        PlaneProxy --> Web[web]
        PlaneProxy --> Api[api]
        PlaneProxy --> Space[space]
        PlaneProxy --> Admin[admin]
        PlaneProxy --> Live[live]
        Api --> PlanePg[(postgres plane)]
        Api --> PlaneRedis[(valkey)]
        Api --> Mq[rabbitmq]
        Api --> Minio[(minio)]
        Worker[worker / beat] --> PlanePg
        Worker --> Mq
    end

    subgraph outlineStack [stack outline]
        Outline --> OutlinePg[(postgres outline)]
        Outline --> OutlineRedis[(redis)]
        Outline --> Disk[(disco local)]
    end
```

## Red

```bash
docker network create toolkit
```

Solo se unen a `toolkit` nginx, el proxy de Plane y Outline. Postgres/Redis/RabbitMQ/MinIO quedan en la red interna de su proyecto.

## Presupuesto RAM — VPS 8 GB / 4 CPU

OS + Docker ~0.7 GB. Swap de 2 GB como red de seguridad.

| Stack | Servicio | mem_limit |
|---|---|---|
| proxy | nginx | 64m |
| plane | plane-db | 512m |
| plane | plane-redis | 128m |
| plane | plane-mq | 256m |
| plane | plane-minio | 256m |
| plane | api | 768m |
| plane | worker | 384m |
| plane | beat-worker | 128m |
| plane | web / space / admin / live | 192m c/u |
| plane | proxy interno | 64m |
| outline | outline | 512m |
| outline | postgres | 256m |
| outline | redis | 64m |
| **total techo** | | **~4.9 GB** |

Réplicas = 1. Postgres de Plane: `max_connections=100`, `shared_buffers=128MB`.

## Flujo HTTP + Google

```mermaid
sequenceDiagram
    participant U as Usuario
    participant N as nginx
    participant O as outline
    participant G as Google

    U->>N: Host docs.ejemplo
    N->>O: proxy_pass :3000
    U->>O: Sign in with Google
    O->>G: OAuth
    G-->>O: callback /auth/google.callback
    O-->>U: sesión
```

Redirect URI que hay que registrar: `{URL}/auth/google.callback`.

## Deploy

```mermaid
flowchart LR
    Dev[git push main] --> GHA[GitHub Actions]
    Manual[workflow_dispatch] --> GHA
    GHA -->|SSH| VPS[OVH VPS]
    VPS --> Pull[git pull]
    Pull --> Script[deploy.sh]
```

`deploy.sh` no hace `down -v`. Los `.env` viven solo en el servidor.

## Decisiones

1. nginx no reescribe rutas de Plane.
2. Stacks aislados.
3. Outline sin MinIO.
4. Dokploy aplazado.
5. Auth Outline = Google Workspace (limitación oficial; Gmail consumer no sirve).
6. `.env` no se commitea.

## Fuera de alcance

- Dokploy
- Postgres/Redis compartidos
- HA / backups automatizados
