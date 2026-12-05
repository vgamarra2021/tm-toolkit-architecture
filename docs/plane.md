# Plane — conceptos

Instancia: https://plane.telemetriamovil.dev  
Admin de la instancia: `/god-mode` (el usuario del setup inicial).

```
Instancia (este VPS)
 └── Workspace  (tu “empresa / equipo”)
      └── Project  (un producto o área)
           └── Work items  (tareas)
```

## Jerarquía

**Instancia**  
Toda la instalación. God Mode: quién puede registrarse, GitHub OAuth, mail, etc.

**Workspace**  
Un equipo. Ahí viven proyectos, miembros e invitaciones. En Community normalmente usás **uno**.

**Project**  
Un tablero. Ej.: “Telemetría”, “Web”, “Ops”. Cada proyecto tiene sus **States**, labels y miembros.

**Work item** (antes “issue”)  
Una tarjeta: título, descripción, asignado, prioridad, labels, estado. Es lo que movés en el Kanban.

## Cómo planificar (capas opcionales)

No son obligatorias. Sirven para no tener un backlog infinito.

| Concepto | Analogía | Para qué |
|---|---|---|
| **Cycle** | Sprint (1–2 semanas) | “Qué entra en esta iteración.” Fechas de inicio/fin. |
| **Module** | Epic / feature | Agrupar items de una funcionalidad (“Auth GitHub”). |
| **Label** | Tag | Filtrar (bug, frontend, urgente). |
| **View** | Vista guardada | List / Board / Calendar filtrada. |
| **Pages** | Notas / mini-wiki del proyecto | Specs, actas, README. No reemplaza Outline. |
| **Intake (Recepción)** | Buzón | Pedidos que todavía no son trabajo del proyecto. |

Un work item puede estar en un Cycle **y** en un Module a la vez.

## Tablero Kanban (States)

Las columnas **no** se llaman columnas: son **States**.

1. Proyecto → engranaje → **States**.
2. Grupos fijos: **Backlog**, **Unstarted**, **Started**, **Completed**, **Cancelled**.
3. **Add state** dentro del grupo (ej. “Review” en Started).
4. Vista **Board**: un estado = una columna. Arrastrar cambia el estado.

## Views (Vistas)

Un filtro **guardado** sobre los work items. El Kanban es una view; también hay List, Calendar, Spreadsheet.

Ej.: “Mis bugs”, “Alta prioridad”, “Este cycle”.

1. Proyecto → **Views**.
2. Elegí layout + filtros (asignado, label, state, cycle).
3. **Save view**. No crea columnas: solo cambia *qué* ves.

## Pages (Páginas)

Notas **dentro del proyecto**: spec, acta, checklist. Editor tipo Notion.

Proyecto → **Pages** → New page. Se pueden linkear work items.

No es el wiki del equipo: eso es Outline (`docs.telemetriamovil.dev`).

## Intake / Recepción

Buzón **antes** del tablero. El pedido entra acá; alguien lo acepta y recién ahí es work item.

1. Proyecto → **Intake** / **Recepción**.
2. **Accept** → nace el work item (elegís state).
3. **Reject** / **Snooze** → no ensucia el Kanban.

En Community es in-app. Formularios públicos / mail suelen ser pago.

## Flujo típico

1. Crear **Workspace** (si el setup no lo hizo).
2. Invitar gente (email de GitHub) si el signup público está OFF.
3. Crear un **Project**.
4. Ajustar **States**.
5. Cargar **work items** (o Inbox → promover a item).
6. (Opcional) **Cycle** de esta semana; meter items al cycle.
7. Trabajar en **Board**; al terminar, estado Completed.

## Qué no buscar en Community

Initiatives, Teamspaces, wiki de Plane, dashboards avanzados, tipos de item custom, OIDC/SAML, time tracking: son plan pago. Para docs usamos **Outline** (`docs.telemetriamovil.dev`).
