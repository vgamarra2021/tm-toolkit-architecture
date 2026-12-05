# certs/

```
certs/cloudflare/   Origin Certificate de Cloudflare (nginx :443)
certs/ssh/          clave para entrar al VPS
```

Los PEM/keys van vacíos en git. **No commitear** el contenido.

## `cloudflare/` — TLS

| Archivo | Qué pegar |
|---|---|
| `origin.pem` | Origin Certificate |
| `origin.key` | Private Key |

Cloudflare → **telemetriamovil.dev** → SSL/TLS → Origin Server → Create Certificate.

- Hostnames: `telemetriamovil.dev`, `*.telemetriamovil.dev`
- SSL mode: **Full (strict)**
- DNS naranja: `plane.telemetriamovil.dev`, `docs.telemetriamovil.dev`

nginx monta solo esta carpeta. No arranca el 443 si los PEM están vacíos.

## `ssh/` — tu PC → VPS

| Archivo | Qué pegar |
|---|---|
| `vps.key` | privada |
| `vps.pub` | pública (`authorized_keys` del server) |

SSH a la IP del VPS **`57.129.128.171`** (nube gris / DNS only). No uses `telemetriamovil.dev` naranja.

```bash
chmod 600 certs/ssh/vps.key
ssh -i certs/ssh/vps.key ubuntu@57.129.128.171
```
