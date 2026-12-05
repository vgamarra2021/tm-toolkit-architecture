# Autenticación (GitHub)

Dominio: `telemetriamovil.dev`. VPS: `57.129.128.171`.

No hay usuario/contraseña master de fábrica.

| App | URL | Cómo entra la gente |
|---|---|---|
| Plane | https://plane.telemetriamovil.dev | GitHub OAuth **nativo** (God Mode). El primer usuario del setup (email+password) es admin de `/god-mode`. |
| Outline | https://docs.telemetriamovil.dev | GitHub **vía Dex** (OIDC). Outline no tiene login GitHub nativo. El primer GitHub que entra es admin. |

Dex **no** se usa en Plane. OIDC/SSO de Plane es de pago (Community no).

## OAuth App (una sola)

GitHub → Settings → Developer settings → **OAuth Apps** → Telemetria Movil Dev.

Redirect URIs:

```
https://docs.telemetriamovil.dev/dex/callback
https://plane.telemetriamovil.dev/auth/github/callback/
https://plane.telemetriamovil.dev/auth/mobile/github/callback/
```

Client ID / Secret viven en `apps/outline/.env` (Dex) y en Plane God Mode → Authentication → GitHub. **No** se commitean.

## Plane — quién entra

1. https://plane.telemetriamovil.dev/god-mode → Authentication.
2. GitHub: pegar Client ID + Secret → Save → **activar el switch**.
3. **Organization ID: vacío** (cuentas personales).
4. **Allow anyone to sign up even without an invite → OFF** para que solo entren invitados.
5. En el workspace: Invite con el **email de GitHub** de cada persona.

## Outline — quién entra

Hoy Dex tiene `orgs: []`: cualquier GitHub que autorice la app puede autenticarse.

Control fino:

- Outline → Settings → Members → Invite (no corta Dex).
- **Pendiente:** GitHub Organization + filtro en Dex (ver abajo).

## Pendiente: GitHub Organization

No está hecho. Cuando exista una org (slug p.ej. `telemetria-movil`):

1. Meter en la org solo a quien deba entrar.
2. En Plane God Mode, **Organization ID** = el `id` numérico de  
   `https://api.github.com/orgs/<slug>`.
3. En `apps/outline/dex/config.yaml`:

```yaml
orgs:
  - name: <slug>
```

4. `bash scripts/write-dex-config.sh` y recrear Dex.

Hasta entonces: Plane = invitaciones; Outline = abierto a cualquier GitHub de la OAuth App.

Roles una vez adentro: [permisos.md](permisos.md).
