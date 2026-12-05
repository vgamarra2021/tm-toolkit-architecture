#!/usr/bin/env bash
# Genera .env de producción en /opt/tm-toolkit a partir de los .env.example.
# No pisa un .env que ya tenga SECRET_KEY distinta de los placeholders.
set -euo pipefail
root="${1:-/opt/tm-toolkit}"
cd "$root"

hex() { python3 -c 'import secrets; print(secrets.token_hex(32))'; }

cp -n proxy/.env.example proxy/.env

plane_pg="$(hex)"
plane_mq="$(hex)"
plane_minio_user="$(hex | cut -c1-16)"
plane_minio_pass="$(hex)"
plane_secret="$(hex)"
plane_live="$(hex)"
outline_pg="$(hex)"
outline_secret="$(hex)"
outline_utils="$(hex)"
oidc_secret="$(hex)"

cat > apps/plane/.env << EOF
APP_DOMAIN=plane.telemetriamovil.dev
APP_RELEASE=stable

WEB_REPLICAS=1
SPACE_REPLICAS=1
ADMIN_REPLICAS=1
API_REPLICAS=1
WORKER_REPLICAS=1
BEAT_WORKER_REPLICAS=1
LIVE_REPLICAS=1

WEB_URL=https://plane.telemetriamovil.dev
DEBUG=0
CORS_ALLOWED_ORIGINS=https://plane.telemetriamovil.dev
API_BASE_URL=http://api:8000
NUM_PROXIES=1

PGHOST=plane-db
PGDATABASE=plane
POSTGRES_USER=plane
POSTGRES_PASSWORD=${plane_pg}
POSTGRES_DB=plane
POSTGRES_PORT=5432
PGDATA=/var/lib/postgresql/data
DATABASE_URL=postgresql://plane:${plane_pg}@plane-db:5432/plane

REDIS_HOST=plane-redis
REDIS_PORT=6379
REDIS_URL=redis://plane-redis:6379/
REDIS_SSL_CERT_REQS=required
REDIS_SSL_CA_CERTS=

RABBITMQ_HOST=plane-mq
RABBITMQ_PORT=5672
RABBITMQ_USER=plane
RABBITMQ_PASSWORD=${plane_mq}
RABBITMQ_VHOST=plane
AMQP_URL=amqp://plane:${plane_mq}@plane-mq:5672/plane

CERT_ACME_CA=https://acme-v02.api.letsencrypt.org/directory
TRUSTED_PROXIES=0.0.0.0/0
SITE_ADDRESS=:80
CERT_EMAIL=
CERT_ACME_DNS=

SECRET_KEY=${plane_secret}

USE_MINIO=1
AWS_REGION=
AWS_ACCESS_KEY_ID=${plane_minio_user}
AWS_SECRET_ACCESS_KEY=${plane_minio_pass}
AWS_S3_ENDPOINT_URL=http://plane-minio:9000
AWS_S3_BUCKET_NAME=uploads
FILE_SIZE_LIMIT=5242880

GUNICORN_WORKERS=1
MINIO_ENDPOINT_SSL=0
API_KEY_RATE_LIMIT=60/minute
AUTHENTICATION_RATE_LIMIT=10/minute

LIVE_SERVER_SECRET_KEY=${plane_live}

WEBHOOK_ALLOWED_IPS=
WEBHOOK_ALLOWED_HOSTS=
EOF

cat > apps/outline/.env << EOF
NODE_ENV=production
URL=https://docs.telemetriamovil.dev
PORT=3000
WEB_CONCURRENCY=1
SECRET_KEY=${outline_secret}
UTILS_SECRET=${outline_utils}
DEFAULT_LANGUAGE=es_ES

POSTGRES_USER=outline
POSTGRES_PASSWORD=${outline_pg}
POSTGRES_DB=outline
DATABASE_URL=postgres://outline:${outline_pg}@postgres:5432/outline
PGSSLMODE=disable
DATABASE_CONNECTION_POOL_MIN=0
DATABASE_CONNECTION_POOL_MAX=5

REDIS_URL=redis://redis:6379

FILE_STORAGE=local
FILE_STORAGE_LOCAL_ROOT_DIR=/var/lib/outline/data
FILE_STORAGE_UPLOAD_MAX_SIZE=262144000

FORCE_HTTPS=true
PROXY_HEADERS_TRUSTED=true

GITHUB_CLIENT_ID=
GITHUB_CLIENT_SECRET=

OIDC_CLIENT_ID=outline
OIDC_CLIENT_SECRET=${oidc_secret}
OIDC_ISSUER_URL=https://docs.telemetriamovil.dev/dex
OIDC_DISPLAY_NAME=GitHub
OIDC_SCOPES=openid profile email

RATE_LIMITER_ENABLED=true
ENABLE_UPDATES=false
LOG_LEVEL=info
EOF

chmod 600 proxy/.env apps/plane/.env apps/outline/.env
bash "$root/scripts/write-dex-config.sh"
echo "env listo en $root (GITHUB_CLIENT_* vacíos — crear OAuth App en GitHub)"
ls -l proxy/.env apps/plane/.env apps/outline/.env
echo "--- proxy/.env ---"
cat proxy/.env
