# Outline — conceptos

URL: https://docs.telemetriamovil.dev  
Login: GitHub (Dex). El primer GitHub que entra es admin.

Plane = **qué hay que hacer**. Outline = **qué sabemos**.

```
Team (esta instalación)
 └── Collection  (un espacio: “Ingeniería”, “Ops”, “Onboarding”)
      └── Document  (una página)
           └── Document hijo  (anidado)
```

## Jerarquía

**Team**  
El workspace de Outline (uno por instancia). Settings de miembros, grupos, SSO (ya es GitHub).

**Collection**  
Carpeta / wiki de un tema. Permisos se definen **acá** (quién ve, quién edita). Ej.: “Producto”, “Runbooks”, “Reuniones”.

**Document**  
Una página. Título + bloques (texto, headings, listas, código, tablas, embeds). Se anidan: un doc padre con hijos en el sidebar.

**Draft**  
Doc que todavía no publicaste a la collection. Solo lo ves vos hasta publicarlo.

## Cómo se usa el editor

- `/` abre comandos (heading, lista, code, tabla, info, etc.).
- Docs se **anidan** arrastrando en el árbol o “New doc inside”.
- Comentarios en el doc (hilo).
- Historial de versiones / restore.
- Templates: un doc marcado como plantilla para clonar.

## Compartir

| Nivel | Efecto |
|---|---|
| Permiso de **collection** | Miembros del team: view / edit / admin |
| **Share link** de un doc | Link público o solo team (según el toggle) |
| **Publish** | Pasa de draft a visible en la collection |

Gente nueva: Settings → **Members** → Invite (email de GitHub) **y**, para cerrar de verdad, GitHub org en Dex (**pendiente**, ver [auth.md](auth.md)).

## Home / Search / Starred

- **Home**: recientes y actividad.
- **Search**: full-text de todas las collections que podés ver.
- **Starred**: atajos a docs que marcaste.

## Relación con Plane

| En Plane | En Outline |
|---|---|
| Work item, Cycle, Board | No. Eso no va acá |
| Pages del proyecto | Notas cortas pegadas al proyecto |
| — | Specs, runbooks, actas, onboarding |

Un work item de Plane puede **linkear** un doc de Outline (pegás la URL). No hay sync automático.

## Flujo típico

1. Crear **collections** (una por área).
2. Primeros docs: “Cómo desplegamos”, “Arquitectura”, “Onboarding”.
3. Anidar (ej. Arquitectura → Auth → GitHub Dex).
4. Invitar miembros; dar edit solo en las collections que les tocan.
5. Draft → publicar cuando esté listo.
