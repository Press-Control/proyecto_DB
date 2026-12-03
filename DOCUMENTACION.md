# Documentación del modelo

Base de datos para el control de asistencia y el préstamo de equipos con credenciales QR.
Motor: PostgreSQL (Supabase). Script de creación: `sql/ddl.sql`.

## Modelo

```
roles 1 ──< usuario_roles >── 1 usuarios 1 ──< registros_asistencia
                                   1
                                   │
                                   ^
dispositivos 1 ──────────< prestamos_equipos >────────── 1 proveedor
```

| Relación | Tipo | Cómo se implementa |
|---|---|---|
| usuarios ↔ roles | Muchos a muchos | Tabla intermedia `usuario_roles` |
| usuarios → registros_asistencia | Uno a muchos | FK `registros_asistencia.usuario_id` |
| usuarios → prestamos_equipos | Uno a muchos | FK `prestamos_equipos.usuario_id` |
| dispositivos → prestamos_equipos | Uno a muchos | FK `prestamos_equipos.dispositivo_id` |
| proveedor → prestamos_equipos | Uno a muchos (opcional) | FK `prestamos_equipos.proveedor_id`, admite NULL |

---

## 1. Normalización

### Primera forma normal (1FN)

Una tabla está en 1FN si cada columna guarda un solo valor (atómico) y cada fila se identifica con una llave primaria.

- Todas las tablas tienen llave primaria: `UUID` en `usuarios`, `roles` y `proveedor`; `BIGSERIAL` en las demás.
- No hay columnas con listas. Por ejemplo, los roles de un usuario no se guardan como texto `"Profesor, Investigador"` en `usuarios`. Cada rol es una fila en `usuario_roles`.
- No hay grupos repetidos (`rol1`, `rol2`, `rol3`...). Un usuario puede tener los roles que sean.

**Cumple 1FN.**

### Segunda forma normal (2FN)

Está en 2FN si está en 1FN y ninguna columna depende solo de una parte de una llave compuesta.

- Todas las llaves primarias son de una sola columna (`id`), así que no puede haber dependencias parciales.
- `usuario_roles` también tiene una llave candidata compuesta, `(usuario_id, rol_id)`, protegida con `UNIQUE`. Su única columna extra, `created_at`, depende de la asignación completa y no solo del usuario o solo del rol.

**Cumple 2FN.**

### Tercera forma normal (3FN) y Boyce-Codd (FNBC)

Está en 3FN si ninguna columna depende de otra columna que no sea llave (dependencia transitiva).
En FNBC, todo lo que determina a otra columna debe ser una llave candidata.

| Tabla | Llaves candidatas | ¿Dependencias transitivas? |
|---|---|---|
| `roles` | `id`, `nombre` | No. `descripcion` depende del rol |
| `usuarios` | `id`, `email`, `codigo_qr` | No. Nombre, foto y estado dependen de la persona |
| `usuario_roles` | `id`, `(usuario_id, rol_id)` | No |
| `registros_asistencia` | `id` | No. Cada registro es un movimiento |
| `dispositivos` | `id`, `codigo_qr` | No |
| `proveedor` | `id`, `nombre` | No |
| `prestamos_equipos` | `id` | No. Los datos del usuario y del equipo no se copian; se consultan con JOIN usando la FK |

Los únicos determinantes son llaves candidatas (`id`, `email`, `codigo_qr`, `nombre`), protegidas con `PRIMARY KEY` o `UNIQUE`.

**Cumple 3FN y FNBC.**

Ejemplos de lo que evita el diseño:

- **Anomalía de actualización:** el nombre de un usuario se guarda solo en `usuarios`. Si cambia, se actualiza en un solo lugar y todos sus préstamos y asistencias lo muestran bien.
- **Anomalía de inserción:** se puede registrar un equipo nuevo aunque nunca se haya prestado, porque `dispositivos` no depende de `prestamos_equipos`.
- **Anomalía de borrado:** borrar un préstamo no borra el equipo ni al usuario.

### Puntos a mejorar (observaciones honestas)

Las formas normales se cumplen, pero hay datos que se repiten o se pueden deducir, y eso puede provocar inconsistencias:

1. **`dispositivos.estado = 'prestado'` se puede deducir de `prestamos_equipos`.** Un equipo está prestado si tiene un préstamo con `fecha_devolucion IS NULL`. Al guardarlo dos veces, los dos lugares pueden no coincidir: en los datos de prueba hay 56 equipos marcados como `disponible` que tienen un préstamo activo. Los comandos `prestar` y `devolver` actualizan los dos lugares en la misma consulta para que no se desincronicen.
2. **`prestamos_equipos.estado = 'devuelto'` repite lo que ya dice `fecha_devolucion`.** Hoy coinciden en todas las filas, pero nada en la base lo obliga. Se podría agregar un `CHECK`.
3. **`dispositivos.categoria` es texto libre.** Por eso existen `Tablet` y `tablet` como dos categorías distintas. Lo normal sería una tabla `categorias` con su FK.
4. **`roles.nombre` distingue mayúsculas.** Existen `Profesor` y `profesor` como roles diferentes, porque `UNIQUE` los considera distintos.

---

## 2. Diccionario de datos

Abreviaturas: **PK** llave primaria, **FK** llave foránea, **UQ** único, **NN** obligatorio (NOT NULL).

### roles

Catálogo de los roles que puede tener una persona.

| Columna | Tipo | Restricciones | Default | Descripción |
|---|---|---|---|---|
| `id` | UUID | PK | `uuid_generate_v4()` | Identificador del rol |
| `nombre` | VARCHAR(50) | NN, UQ | | Nombre del rol (Profesor, Administrador...) |
| `descripcion` | TEXT | | | Qué puede hacer ese rol |
| `created_at` | TIMESTAMPTZ | | `now()` | Fecha de creación |

### usuarios

Personas con credencial QR: alumnos, profesores, personal.

| Columna | Tipo | Restricciones | Default | Descripción |
|---|---|---|---|---|
| `id` | UUID | PK | `uuid_generate_v4()` | Identificador del usuario |
| `nombre` | VARCHAR(100) | NN | | Nombre(s) |
| `apellido` | VARCHAR(100) | NN | | Apellido(s) |
| `email` | VARCHAR(150) | NN, UQ | | Correo, no se puede repetir |
| `codigo_qr` | VARCHAR(100) | NN, UQ | | Texto de su credencial QR |
| `foto_url` | TEXT | | | Enlace a su foto (opcional) |
| `activo` | BOOLEAN | | `true` | Si puede entrar y pedir equipo |
| `created_at` | TIMESTAMPTZ | | `now()` | Fecha de registro |

Índice: `idx_usuarios_codigo_qr` sobre `codigo_qr` (búsqueda al escanear la credencial).

### usuario_roles

Tabla intermedia de la relación muchos a muchos entre usuarios y roles.

| Columna | Tipo | Restricciones | Default | Descripción |
|---|---|---|---|---|
| `id` | BIGSERIAL | PK | autoincremento | Identificador de la asignación |
| `usuario_id` | UUID | NN, FK → `usuarios.id` (ON DELETE CASCADE) | | Usuario |
| `rol_id` | UUID | NN, FK → `roles.id` (ON DELETE CASCADE) | | Rol asignado |
| `created_at` | TIMESTAMPTZ | | `now()` | Fecha de la asignación |

Restricción `unique_usuario_rol`: UQ (`usuario_id`, `rol_id`). Un usuario no puede tener el mismo rol dos veces.

### registros_asistencia

Bitácora de entradas y salidas.

| Columna | Tipo | Restricciones | Default | Descripción |
|---|---|---|---|---|
| `id` | BIGSERIAL | PK | autoincremento | Identificador del registro |
| `usuario_id` | UUID | NN, FK → `usuarios.id` (ON DELETE CASCADE) | | Quién entró o salió |
| `tipo_movimiento` | VARCHAR(20) | NN, CHECK (`'entrada'`, `'salida'`) | | Tipo de movimiento |
| `timestamp` | TIMESTAMPTZ | | `now()` | Fecha y hora del movimiento |
| `observaciones` | TEXT | | | Nota opcional (puerta, retardo...) |

Índice: `idx_registros_usuario_id` sobre `usuario_id` (historial de una persona).

### dispositivos

Inventario de equipo que se puede prestar.

| Columna | Tipo | Restricciones | Default | Descripción |
|---|---|---|---|---|
| `id` | BIGSERIAL | PK | autoincremento | Identificador del equipo |
| `nombre` | VARCHAR(100) | NN | | Nombre del equipo |
| `codigo_qr` | VARCHAR(100) | NN, UQ | | Texto del QR pegado al equipo |
| `categoria` | VARCHAR(50) | NN | | Tipo de equipo (laptop, tablet...) |
| `estado` | VARCHAR(30) | CHECK (`'disponible'`, `'prestado'`, `'mantenimiento'`) | `'disponible'` | Estado actual del equipo |
| `created_at` | TIMESTAMPTZ | | `now()` | Fecha de alta |

Índice: `idx_dispositivos_codigo_qr` sobre `codigo_qr` (búsqueda al escanear el equipo).

### proveedor

Proveedores del equipo.

| Columna | Tipo | Restricciones | Default | Descripción |
|---|---|---|---|---|
| `id` | UUID | PK | `uuid_generate_v4()` | Identificador del proveedor |
| `nombre` | VARCHAR(50) | NN, UQ | | Nombre del proveedor |

### prestamos_equipos

Historial de préstamos y devoluciones.

| Columna | Tipo | Restricciones | Default | Descripción |
|---|---|---|---|---|
| `id` | BIGSERIAL | PK | autoincremento | Identificador del préstamo |
| `dispositivo_id` | BIGINT | NN, FK → `dispositivos.id` (ON DELETE CASCADE) | | Equipo prestado |
| `usuario_id` | UUID | NN, FK → `usuarios.id` (ON DELETE CASCADE) | | Quién lo pidió |
| `fecha_prestamo` | TIMESTAMPTZ | | `now()` | Cuándo se prestó |
| `fecha_devolucion` | TIMESTAMPTZ | | | Cuándo se devolvió. NULL = no se ha devuelto |
| `estado` | VARCHAR(30) | CHECK (`'activo'`, `'devuelto'`, `'vencido'`) | `'activo'` | Estado del préstamo |
| `proveedor_id` | UUID | FK → `proveedor.id` (`fk_prestamos_proveedor`) | | Proveedor del equipo (opcional) |

Índice: `idx_prestamos_usuario_id` sobre `usuario_id` (préstamos de una persona).

### Qué pasa al borrar

| Si se borra... | Efecto |
|---|---|
| Un usuario | Se borran sus roles asignados, sus asistencias y sus préstamos (CASCADE) |
| Un rol | Se borran sus asignaciones en `usuario_roles` (CASCADE) |
| Un dispositivo | Se borran sus préstamos (CASCADE) |
| Un proveedor con préstamos | No se permite: la FK no tiene CASCADE |

---

## 3. Acciones de la aplicación

Cómo funciona la aplicación, acción por acción. Cada acción tiene su comando para probarla
(detalle y demo en [COMANDOS_APP.md](COMANDOS_APP.md)).

### Consultar y buscar

**1. Listar o buscar usuarios**
- **Quién:** el administrador o el encargado, para encontrar a una persona y ver su código QR.
- **Qué hace:** lista a los usuarios con email, código QR, si están activos y sus roles. Con un texto, busca por nombre, apellido o email.
- **Tablas:** `usuarios`, `usuario_roles`, `roles` (consulta).
- **Comando:** `npm run usuarios` o `npm run usuarios lucia`
- **API:** `GET /api/usuarios?buscar=lucia`

**2. Listar dispositivos**
- **Quién:** el encargado del inventario.
- **Qué hace:** lista todos los equipos con su código QR y estado (disponible, prestado o mantenimiento), todos o de una categoría.
- **Tablas:** `dispositivos` (consulta).
- **Comando:** `npm run dispositivos` o `npm run dispositivos laptop`
- **API:** `GET /api/dispositivos?categoria=laptop`

**3. Resumen por categoría**
- **Quién:** el encargado del inventario.
- **Qué hace:** por cada categoría, cuántos equipos hay en total, disponibles, prestados y en mantenimiento.
- **Tablas:** `dispositivos` (consulta con `GROUP BY`).
- **Comando:** `npm run categorias`
- **API:** `GET /api/categorias`

**4. Listar proveedores**
- **Quién:** el administrador.
- **Qué hace:** lista los proveedores y cuántos préstamos tiene cada uno.
- **Tablas:** `proveedor`, `prestamos_equipos` (consulta con `LEFT JOIN`).
- **Comando:** `npm run proveedores`
- **API:** `GET /api/proveedores`

### Asistencia

**5. Escanear credencial**
- **Quién:** cualquier persona, en el lector QR.
- **Qué hace:** busca al usuario por su `codigo_qr` y muestra su nombre, si está activo y sus roles.
- **Tablas:** `usuarios`, `usuario_roles`, `roles` (consulta).
- **Comando:** `npm run usuario QR-USR-003`
- **API:** `GET /api/usuarios/qr/:qr`

**6. Registrar entrada**
- **Quién:** el lector de la puerta, al escanear la credencial.
- **Qué hace:** agrega un registro `entrada` con la hora actual y una observación opcional.
- **Regla:** solo si el usuario existe y está activo; si no, no registra nada.
- **Tablas:** `registros_asistencia` (inserta).
- **Comando:** `npm run entrada QR-USR-003 "Puerta principal"`
- **API:** `POST /api/asistencia`

**7. Registrar salida**
- Igual que la entrada, con `tipo_movimiento = 'salida'`.
- **Comando:** `npm run salida QR-USR-003`

**8. Ver historial de asistencia**
- **Quién:** la persona o un administrador.
- **Qué hace:** muestra los últimos 10 movimientos de una persona.
- **Tablas:** `registros_asistencia`, `usuarios` (consulta).
- **Comando:** `npm run historial QR-USR-003`
- **API:** `GET /api/usuarios/:qr/asistencia`

**9. Asistencia de un día**
- **Quién:** el administrador o vigilancia.
- **Qué hace:** lista todas las entradas y salidas de una fecha, con la persona y su código QR.
- **Tablas:** `registros_asistencia`, `usuarios` (consulta).
- **Comando:** `npm run asistencia 2026-11-05`
- **API:** `GET /api/asistencia?fecha=2026-11-05`

### Préstamo de equipo

**10. Ver equipos disponibles**
- **Quién:** la persona que quiere pedir equipo.
- **Qué hace:** lista los equipos con estado `disponible`, todos o de una categoría.
- **Tablas:** `dispositivos` (consulta).
- **Comando:** `npm run equipos laptop`
- **API:** `GET /api/dispositivos?estado=disponible&categoria=laptop`

**11. Escanear equipo**
- **Quién:** el encargado del préstamo.
- **Qué hace:** busca el equipo por su `codigo_qr` y muestra su estado.
- **Tablas:** `dispositivos` (consulta).
- **Comando:** `npm run equipo QR-SINT-DEV-00100`
- **API:** `GET /api/dispositivos/qr/:qr`

**12. Registrar préstamo**
- **Quién:** el encargado, después de escanear la credencial y el equipo.
- **Qué hace:** cambia el equipo a `prestado` y crea el préstamo con estado `activo` y la fecha actual, en la misma consulta.
- **Reglas:** el equipo debe estar `disponible` y el usuario activo. Si no se cumple, no cambia nada (0 filas; en la API, `409 Conflict`).
- **Tablas:** `dispositivos` (actualiza), `prestamos_equipos` (inserta).
- **Comando:** `npm run prestar QR-USR-003 QR-SINT-DEV-00100`
- **API:** `POST /api/prestamos`

**13. Registrar devolución**
- **Quién:** el encargado, al escanear el equipo que regresa.
- **Qué hace:** cierra el préstamo activo del equipo (`fecha_devolucion` = ahora, estado `devuelto`) y regresa el equipo a `disponible`.
- **Regla:** solo si el equipo tiene un préstamo activo. Si no lo tiene, no cambia nada.
- **Tablas:** `prestamos_equipos` y `dispositivos` (actualiza).
- **Comando:** `npm run devolver QR-SINT-DEV-00100`
- **API:** `POST /api/prestamos/devolucion`

**14. Ver mis préstamos**
- **Quién:** la persona.
- **Qué hace:** lista sus préstamos (activos y devueltos), del más reciente al más antiguo.
- **Tablas:** `prestamos_equipos`, `dispositivos`, `usuarios` (consulta).
- **Comando:** `npm run mis-prestamos QR-USR-003`
- **API:** `GET /api/usuarios/:qr/prestamos`

**15. Historial de un equipo**
- **Quién:** el encargado, para saber quién ha usado un equipo (por ejemplo, si regresó dañado).
- **Qué hace:** lista los préstamos de un equipo con la persona, su código QR, las fechas y el estado.
- **Tablas:** `prestamos_equipos`, `dispositivos`, `usuarios` (consulta).
- **Comando:** `npm run historial-equipo QR-SINT-DEV-00111`
- **API:** `GET /api/dispositivos/:qr/prestamos`

### Administración

**16. Panel de préstamos activos**
- **Quién:** el administrador.
- **Qué hace:** muestra los 10 préstamos más recientes sin devolver, con persona y equipo.
- **Tablas:** `prestamos_equipos`, `usuarios`, `dispositivos` (consulta).
- **Comando:** `npm run prestamos-activos`
- **API:** `GET /api/prestamos?activos=true`

**17. Tablero (dashboard)**
- **Quién:** el administrador, al entrar al sistema.
- **Qué hace:** muestra usuarios activos, equipos disponibles, equipos prestados y préstamos activos.
- **Tablas:** `usuarios`, `dispositivos`, `prestamos_equipos` (consulta).
- **Comando:** `npm run dashboard`
- **API:** `GET /api/dashboard`

**18. Ver roles**
- **Quién:** el administrador, antes de dar de alta a alguien.
- **Comando:** `npm run roles`
- **API:** `GET /api/roles`

**19. Dar de alta un usuario**
- **Quién:** el administrador.
- **Qué hace:** crea al usuario (activo por defecto) y le asigna un rol, en la misma consulta.
- **Reglas:** el email y el código QR no se pueden repetir (`UNIQUE`); si se repiten, la base de datos rechaza el registro.
- **Tablas:** `usuarios`, `usuario_roles` (inserta), `roles` (consulta).
- **Comando:** `npm run alta-usuario Diego Salas diego.salas@correo.com QR-USR-900 Profesor`
- **API:** `POST /api/usuarios`

### Flujo típico de un día

```
Escanear credencial → Registrar entrada → Ver equipos → Escanear equipo → Registrar préstamo
      → (uso del equipo) → Registrar devolución → Registrar salida
```

```bash
npm run usuario QR-USR-003
npm run entrada QR-USR-003 "Puerta principal"
npm run equipos laptop
npm run equipo QR-SINT-DEV-00100
npm run prestar QR-USR-003 QR-SINT-DEV-00100
npm run devolver QR-SINT-DEV-00100
npm run salida QR-USR-003
```
