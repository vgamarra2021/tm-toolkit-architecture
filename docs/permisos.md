# Permisos de usuarios

Hay **tres capas**: (1) ¿puede autenticarse? (2) ¿entra al workspace/team? (3) ¿qué puede hacer adentro?

Login GitHub: [auth.md](auth.md). Org de GitHub: **pendiente**.

## Plane

### Quién entra

God Mode → Authentication: **Allow anyone to sign up → OFF**.  
Workspace → **Invite** (email = GitHub). Sin invitación no hay cuenta nueva.

### Roles

| Dónde | Rol | Qué puede |
|---|---|---|
| **Instancia** (`/god-mode`) | Instance admin | OAuth, signup, todos los workspaces. El del setup inicial. Invitar más admins en God Mode → Members. |
| **Workspace** | Owner / Admin | Proyectos, miembros, settings del workspace. |
| **Workspace** | Member | Trabaja en los proyectos a los que lo agreguen. |
| **Workspace** | Guest | Muy limitado (ver/comentar según proyecto). |
| **Project** | Admin | States, members del proyecto, settings. |
| **Project** | Member | Crear/editar work items, board. |
| **Project** | Guest | Sobre todo lectura. |

Flujo: Invite al **workspace** → en el **proyecto** (Settings → Members) asignar Admin/Member/Guest.

No hay permisos por columna del Kanban.

## Outline

### Quién entra

Hoy Dex no filtra (`orgs: []`): cualquier GitHub de la OAuth App puede loguearse.  
Después: Settings → **Members** (admin / member).

Cerrar el login de verdad = GitHub org en Dex (pendiente).

### Roles

| Dónde | Rol | Qué puede |
|---|---|---|
| **Team** | Admin | Members, groups, settings, todas las collections. El primer GitHub. |
| **Team** | Member | Solo lo que le den en cada collection. |
| **Collection** | View | Leer docs. |
| **Collection** | Edit | Crear/editar docs. |
| **Collection** | Admin | Permisos de esa collection. |
| **Doc** | Share link | Extra, no reemplaza el permiso de collection. |

**Groups:** Settings → Groups (ej. “Ingeniería”). Después en la collection: Add group → View o Edit. Así no asignás persona por persona.

Flujo: Member del team → collection “Ops” = Edit, “Finanzas” = nada.

## Resumen

| Querés… | Plane | Outline |
|---|---|---|
| Que no entre cualquiera | Signup OFF + Invite | **Pendiente** org GitHub |
| Que no vea un tablero | No lo agregues al **project** | No le des la **collection** |
| Que solo lea | Project **Guest** | Collection **View** |
| Admin de verdad | God Mode / Workspace Admin | Team Admin |
