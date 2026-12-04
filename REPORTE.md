# Reporte del proyecto final: Sistema de control de acceso y préstamo de equipo con QR

**Materia:** Bases de Datos
**Profesor:** David Torres
**Fecha de entrega:** 3 de diciembre de 2026
**Equipo:** Bouquet García Edgar Alejandro · Morales Farfán Alberto · Martínez Uribe Ian
**Motor:** PostgreSQL en Supabase (schema `public`)

## 1. Caso de negocio

En la escuela, las entradas y salidas de las personas y los préstamos de equipo (laptops, proyectores, microscopios, osciloscopios, tablets) se anotan en papel o en hojas de cálculo. Ese proceso es lento y difícil de auditar.

La propuesta: cada persona y cada equipo tiene un **código QR**. Un escaneo registra una entrada, una salida, un préstamo o una devolución. La base de datos responde las preguntas clave del negocio:

- ¿Quién está dentro de la institución?
- ¿Quién tiene qué equipo?
- ¿Qué préstamos están activos o vencidos?
- ¿Qué equipo hay disponible y en qué estado está el inventario?

Las reglas de negocio viven en la propia base de datos, mediante llaves, restricciones `CHECK` y `UNIQUE` y consultas atómicas.

## 2. Qué se hizo (ciclo de vida de la base de datos)

### 2.1 Modelo conceptual (E-R)

Se identificaron 7 entidades y sus relaciones:

```
roles 1 ──< usuario_roles >── 1 usuarios 1 ──< registros_asistencia
                                   1
                                   │
                                   ^
dispositivos 1 ──────────< prestamos_equipos >────────── 1 proveedor
```

| Relación | Tipo | Implementación |
|---|---|---|
| usuarios ↔ roles | Muchos a muchos | Tabla intermedia `usuario_roles` |
| usuarios → registros_asistencia | Uno a muchos | FK `registros_asistencia.usuario_id` |
| usuarios → prestamos_equipos | Uno a muchos | FK `prestamos_equipos.usuario_id` |
| dispositivos → prestamos_equipos | Uno a muchos | FK `prestamos_equipos.dispositivo_id` |
| proveedor → prestamos_equipos | Uno a muchos (opcional) | FK `prestamos_equipos.proveedor_id`, admite NULL |

El diagrama E-R (notación de Chen) y el diagrama del esquema relacional (pata de gallo, con PK y FK declaradas) están en la presentación.

### 2.2 Modelo lógico y normalización

La justificación formal está en `DOCUMENTACION.md`, sección 1:

- **1FN:** todas las tablas tienen PK y valores atómicos. Los roles de un usuario no se guardan como lista: cada rol es una fila en `usuario_roles`.
- **2FN:** todas las PK son de una sola columna, así que no puede haber dependencias parciales. La llave candidata compuesta `(usuario_id, rol_id)` está protegida con `UNIQUE`.
- **3FN / FNBC:** los únicos determinantes son llaves candidatas (`id`, `email`, `codigo_qr`, `nombre`). Los datos del usuario y del equipo no se copian en los préstamos: se consultan con `JOIN`.
- Se explica cómo el diseño evita las **anomalías de inserción, actualización y borrado**.
- Se incluye una sección de **observaciones honestas**: datos que se pueden deducir (`dispositivos.estado`, `prestamos_equipos.estado`) y valores de texto libre (`categoria`, `roles.nombre`) que podrían mejorarse.

### 2.3 Modelo físico (DDL): `sql/ddl.sql`

Siete tablas con sus restricciones de integridad:

| Tabla | PK | Restricciones principales |
|---|---|---|
| `roles` | `UUID` (`uuid_generate_v4()`) | `nombre` NOT NULL UNIQUE |
| `usuarios` | `UUID` | `email` y `codigo_qr` NOT NULL UNIQUE; `activo` DEFAULT true |
| `usuario_roles` | `BIGSERIAL` | FK a usuarios y roles (ON DELETE CASCADE); UNIQUE (usuario_id, rol_id) |
| `registros_asistencia` | `BIGSERIAL` | FK a usuarios; CHECK `tipo_movimiento IN ('entrada','salida')` |
| `dispositivos` | `BIGSERIAL` | `codigo_qr` UNIQUE; CHECK `estado IN ('disponible','prestado','mantenimiento')` |
| `proveedor` | `UUID` | `nombre` NOT NULL UNIQUE |
| `prestamos_equipos` | `BIGSERIAL` | FK a dispositivos, usuarios y proveedor; CHECK `estado IN ('activo','devuelto','vencido')` |

**Índices de rendimiento:** `usuarios(codigo_qr)`, `dispositivos(codigo_qr)` (búsqueda al escanear), `registros_asistencia(usuario_id)` y `prestamos_equipos(usuario_id)` (historial de una persona).

### 2.4 Datos de prueba (DML): `sql/dml.sql`

Datos sintéticos que coinciden con los cargados en Supabase. Se insertan con sus ids para que las FK coincidan y al final se ajustan las secuencias con `setval`.

| Tabla | Filas |
|---|---:|
| roles | 8 |
| usuarios | 205 |
| usuario_roles | 227 |
| proveedor | 20 |
| dispositivos | 155 |
| registros_asistencia | 1,000 |
| prestamos_equipos | 500 |
| **Total** | **2,115** |

### 2.5 Batería de consultas: `sql/consultas/`

Trece consultas numeradas y comentadas. Cada archivo indica el método de la aplicación al que corresponde, la pantalla que atiende, los parámetros, la versión JDBC con `?` y un ejemplo ejecutable con valores reales.

| # | Consulta | Tipo / técnica |
|---|---|---|
| 01 | Listar préstamos (filtros opcionales por estado y rango de fechas) | SELECT con filtros opcionales |
| 02 | Listar usuarios (activos/inactivos) | SELECT |
| 03 | Bitácora de asistencia (usuario, fechas, tipo) | SELECT con subconsulta |
| 04 | Buscar usuario por QR | Búsqueda por índice |
| 05 | Buscar dispositivo por QR | Búsqueda por índice |
| 06 | Dispositivos disponibles por categoría | SELECT con filtro |
| 07 | Préstamos activos | SELECT (`fecha_devolucion IS NULL`) |
| 08 | Total de dispositivos por categoría y estado | `GROUP BY` + `COUNT` |
| 09 | Asistencia por día y tipo de movimiento | `GROUP BY` sobre fecha |
| 10 | Registrar préstamo | `INSERT … RETURNING` con subconsultas |
| 11 | Registrar devolución | `UPDATE` condicionado |
| 12 | Registrar movimiento de asistencia | `INSERT … RETURNING` |
| 13 | Actualizar estado de un préstamo | `UPDATE` con subconsulta |

### 2.6 Acciones de la aplicación: `sql/app/`

Además de la batería, se modelaron **19 acciones** que simulan la aplicación real, en consultas parametrizadas (`$1`, `$2`…, sin riesgo de inyección SQL):

- **Consultar:** `usuario`, `usuarios`, `equipo`, `equipos`, `dispositivos`, `categorias`, `roles`, `proveedores`.
- **Asistencia:** `entrada`, `salida` (solo usuarios activos), `historial`, `asistencia` (por día).
- **Préstamo de equipo:** `prestar`, `devolver`, `mis_prestamos`, `historial_equipo`.
- **Administración:** `prestamos_activos`, `dashboard`, `alta_usuario`.

Las operaciones críticas son **atómicas**. `prestar` y `devolver` usan CTE con `UPDATE … RETURNING` para cambiar el estado del equipo y crear o cerrar el préstamo en una sola sentencia. Así validan que el equipo esté disponible y el usuario activo, y no actualizan nada si no se cumple. `alta_usuario` crea al usuario y le asigna su rol en la misma consulta.

Otras técnicas usadas: `JOIN` de 3 tablas, `LEFT JOIN` con `string_agg` (roles de un usuario), `COUNT(*) FILTER (WHERE …)` (tablero por categoría) y subconsultas escalares (dashboard).

### 2.7 Herramienta de ejecución: `run.js`

Script en Node.js (paquete `pg`) que se conecta a Supabase por SSL con la URL de `.env`:

- `npm run <accion> [datos…]`: ejecuta una acción de `sql/app/` y valida los datos obligatorios con la línea `-- Uso:` de cada archivo.
- `npm run q1` … `npm run q13`: ejecuta la batería de consultas.
- `npm run sql -- "SELECT …"`: ejecuta cualquier consulta, útil para la **consulta imprevista en vivo**.
- `npm run reset`: borra y recrea toda la base (`borrar_tablas.sql` → `ddl.sql` → `dml.sql`) dentro de una transacción y pide confirmación.

Cada comando imprime el SQL ejecutado y el resultado en forma de tabla. La zona horaria se fija en `America/Mexico_City`.

## 3. Qué se entregó

| Entregable | Archivo |
|---|---|
| Presentación (portada, caso de negocio, E-R, esquema relacional, diccionario de datos, acciones de la app) | `presentacion_db.pdf` (14 diapositivas) |
| Documento técnico: modelo, normalización, diccionario de datos, acciones | `DOCUMENTACION.md` |
| Script DDL (CREATE TABLE con restricciones e índices) | `sql/ddl.sql` |
| Script DML (INSERT INTO con datos de prueba) | `sql/dml.sql` |
| Script para borrar el esquema | `sql/borrar_tablas.sql` |
| Batería de 13 consultas etiquetadas y comentadas | `sql/consultas/01…13_*.sql` |
| 19 acciones de la aplicación | `sql/app/*.sql` |
| Guía de comandos de la aplicación | `COMANDOS_APP.md` |
| Guía para ejecutar y escribir consultas | `GUIA_CONSULTAS.md` |
| Herramienta de ejecución | `run.js`, `package.json` |
| Plantilla de conexión | `.env.example` |

## 4. Cumplimiento con la rúbrica

| Criterio | Puntos | Evidencia |
|---|---:|---|
| **Modelo E-R y normalización:** E-R fiel al negocio, esquema en 3NF/BCNF, PK y FK correctas | 30 | Diagrama E-R y esquema relacional en la presentación; demostración de 1FN→FNBC en `DOCUMENTACION.md`; 7 tablas con PK y 5 FK declaradas |
| **Implementación SQL:** tipos óptimos, integridad activa, datos de prueba | 30 | `ddl.sql` con NOT NULL, UNIQUE, CHECK, DEFAULT y FK con ON DELETE CASCADE; `dml.sql` con 2,115 filas |
| **Consultas:** 8+ consultas con JOINs, GROUP BY, subconsultas e índices | 20 | 13 consultas en `sql/consultas/` más 19 acciones en `sql/app/`; 4 índices en `ddl.sql` |
| **Documento técnico y defensa en vivo** | 20 | `DOCUMENTACION.md` y la presentación; `npm run sql -- "…"` permite resolver en vivo la consulta del profesor |

### Observaciones para la revisión

Estos puntos de la rúbrica no se cubren por completo en lo entregado:

- **35 filas por tabla:** `roles` (8) y `proveedor` (20) tienen menos de 35 filas. Las otras cinco tablas superan el mínimo.
- **`HAVING`:** ninguna consulta de la batería usa `HAVING`. Sí hay `JOIN`, `GROUP BY`, subconsultas e índices.
- **Normalización en la presentación:** la demostración de 1FN–FNBC está en `DOCUMENTACION.md`, pero no tiene una diapositiva propia en el PDF.
- **Datos repetidos:** hay roles que solo difieren en mayúsculas (`Profesor`/`profesor`) y categorías duplicadas (`tablet`/`Tablet`). Esto ya se reconoce en la sección de observaciones de `DOCUMENTACION.md`.

## 5. Conclusión

Se cubrió el ciclo de vida completo de una base de datos relacional:

1. Análisis del caso de negocio.
2. Modelo E-R.
3. Esquema relacional normalizado hasta FNBC.
4. Implementación en PostgreSQL con integridad declarativa.
5. Carga de más de 2,000 filas de prueba.
6. Batería de consultas, de búsqueda y de reporte.
7. Una capa de aplicación ejecutable que simula el flujo real de escaneo con QR.

Las reglas de negocio más importantes (equipo disponible, usuario activo, estados válidos, credenciales únicas) se aplican en la base de datos y no dependen de la aplicación.
