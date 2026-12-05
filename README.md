# TM Toolkit

Plane + Outline detrás de nginx, un directorio Compose por stack. Pensado para un VPS de 8 GB.

```
certs/cloudflare/  Origin PEM (nginx :443)
certs/ssh/         clave PC → VPS
proxy/          nginx :80→:443  plane.telemetriamovil.dev / docs.telemetriamovil.dev
apps/plane/     Plane (proxy interno, sin puertos al host)
apps/outline/   wiki + Google Workspace login
```

Documentación: [docs/README.md](docs/README.md)

```bash
docker network create toolkit
cp apps/plane/.env.example apps/plane/.env
cp apps/outline/.env.example apps/outline/.env
cp proxy/.env.example proxy/.env
./deploy.sh
```
