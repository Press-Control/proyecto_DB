# Comandos de la aplicación

Cada acción de la aplicación web (escanear credencial, prestar un equipo, registrar una entrada...)
tiene su propio comando. Solo se escriben los datos y el comando ejecuta la consulta.

```bash
npm run entrada QR-USR-003 "Puerta principal"
```

## Cómo se escribe un comando

```
npm run <acción> <dato1> <dato2> ...
```

- Los datos van separados por espacios, en el orden que indica la tabla.
- Si un dato tiene espacios, va entre comillas: `"Puerta principal"`.
- Los datos entre `[corchetes]` son opcionales.
- Si falta un dato obligatorio, el comando muestra cómo se usa:
  `Faltan datos. Uso: npm run prestar <qr_usuario> <qr_equipo>`

Cada comando imprime la consulta SQL que ejecuta, los datos que recibió (`$1`, `$2`, ...)
y el resultado en forma de tabla.

## Comandos disponibles

### Consultar y buscar

| Comando | Qué hace | Equivale en la API a |
|---|---|---|
| `npm run usuarios [busqueda]` | Lista de usuarios con su código QR, email y roles. Busca por nombre, apellido o email | `GET /api/usuarios?buscar=...` |
| `npm run dispositivos [categoria]` | Todos los equipos con su código QR y estado (cualquier estado) | `GET /api/dispositivos` |
| `npm run categorias` | Categorías y cuántos equipos hay disponibles, prestados y en mantenimiento | `GET /api/categorias` |
| `npm run proveedores` | Proveedores y cuántos préstamos tienen | `GET /api/proveedores` |
| `npm run roles` | Roles que existen | `GET /api/roles` |

### Asistencia

| Comando | Qué hace | Equivale en la API a |
|---|---|---|
| `npm run usuario <qr_usuario>` | Escanear credencial: datos y roles de la persona | `GET /api/usuarios/qr/:qr` |
| `npm run entrada <qr_usuario> ["observaciones"]` | Registrar una entrada | `POST /api/asistencia` |
| `npm run salida <qr_usuario> ["observaciones"]` | Registrar una salida | `POST /api/asistencia` |
| `npm run historial <qr_usuario>` | Últimos 10 movimientos de la persona | `GET /api/usuarios/:qr/asistencia` |
| `npm run asistencia <fecha>` | Entradas y salidas de un día (`AAAA-MM-DD`) | `GET /api/asistencia?fecha=...` |

### Préstamo de equipo

| Comando | Qué hace | Equivale en la API a |
|---|---|---|
| `npm run equipos [categoria]` | Equipos disponibles (todos o de una categoría) | `GET /api/dispositivos?estado=disponible` |
| `npm run equipo <qr_equipo>` | Escanear equipo: datos y estado | `GET /api/dispositivos/qr/:qr` |
| `npm run prestar <qr_usuario> <qr_equipo>` | Registrar un préstamo | `POST /api/prestamos` |
| `npm run devolver <qr_equipo>` | Registrar una devolución | `POST /api/prestamos/devolucion` |
| `npm run mis-prestamos <qr_usuario>` | Préstamos de una persona | `GET /api/usuarios/:qr/prestamos` |
| `npm run historial-equipo <qr_equipo>` | Quién ha usado un equipo y cuándo | `GET /api/dispositivos/:qr/prestamos` |

### Administración

| Comando | Qué hace | Equivale en la API a |
|---|---|---|
| `npm run prestamos-activos` | Los 10 préstamos más recientes sin devolver | `GET /api/prestamos?activos=true` |
| `npm run dashboard` | Números generales | `GET /api/dashboard` |
| `npm run alta-usuario <nombre> <apellido> <email> <qr_usuario> <rol>` | Dar de alta a una persona con su rol | `POST /api/usuarios` |

### Otros

| Comando | Qué hace |
|---|---|
| `npm run q1` ... `npm run q13` | Consultas del proyecto (`sql/consultas/`) |
| `npm run sql -- "SELECT ..."` | Cualquier consulta escrita a mano (ver [GUIA_CONSULTAS.md](GUIA_CONSULTAS.md)) |
| `npm run reset` | Regresa la base a los datos originales (pide escribir `si`) |

## Ejemplos de consulta

**Buscar a una persona para ver su código QR**

```bash
npm run usuarios lucia
```
```
nombre | apellido  | email                | codigo_qr  | activo | roles
-------+-----------+----------------------+------------+--------+-----------------------
Lucía  | Hernández | lucia.hdz@correo.com | QR-USR-003 | true   | Profesor, Investigador
(1 fila)
```
Sin búsqueda (`npm run usuarios`) muestra los 205 usuarios. La búsqueda no distingue mayúsculas,
pero sí acentos: `lucia` la encuentra por su email; por nombre hay que escribir `lucía`.

**Ver los equipos de una categoría, en cualquier estado**

```bash
npm run dispositivos laptop
```
```
nombre      | codigo_qr         | categoria | estado
------------+-------------------+-----------+--------------
laptop #100 | QR-SINT-DEV-00100 | laptop    | disponible
laptop #111 | QR-SINT-DEV-00111 | laptop    | disponible
...
```

**Resumen por categoría**

```bash
npm run categorias
```
```
categoria    | total | disponibles | prestados | mantenimiento
-------------+-------+-------------+-----------+--------------
laptop       | 22    | 12          | 3         | 7
proyector    | 31    | 21          | 7         | 3
...
```

**Quién entró y salió un día**

```bash
npm run asistencia 2026-11-05
```
```
timestamp        | tipo_movimiento | usuario         | codigo_qr         | observaciones
-----------------+-----------------+-----------------+-------------------+------------------------------
2026-11-05 00:10 | salida          | Jorge Gómez     | QR-SINT-USR-00115 | Prueba de carga automatizada
...
```

**Quién ha usado un equipo**

```bash
npm run historial-equipo QR-SINT-DEV-00111
```
```
prestamo | usuario          | qr_usuario        | fecha_prestamo   | fecha_devolucion | estado
---------+------------------+-------------------+------------------+------------------+---------
2300     | Luis Gómez       | QR-SINT-USR-00174 | 2026-10-17 23:10 |                  | activo
2352     | Héctor Torres    | QR-SINT-USR-00061 | 2026-10-13 15:10 |                  | activo
2422     | Ricardo González | QR-SINT-USR-00128 | 2026-10-07 19:10 | 2026-10-07 20:10 | devuelto
(3 filas)
```

## Demo: el día de Lucía

Lucía Hernández (credencial `QR-USR-003`) entra a la escuela, pide una laptop, la devuelve y sale.
Los comandos se ejecutan en este orden. Las fechas e ids cambian en cada ejecución.

**1. Escanea su credencial en la puerta**

```bash
npm run usuario QR-USR-003
```
```
nombre | apellido  | email                | activo | roles
-------+-----------+----------------------+--------+-----------------------
Lucía  | Hernández | lucia.hdz@correo.com | true   | Profesor, Investigador
(1 fila)
```

**2. Se registra su entrada**

```bash
npm run entrada QR-USR-003 "Puerta principal"
```
```
id   | tipo_movimiento | timestamp        | observaciones
-----+-----------------+------------------+-----------------
4009 | entrada         | 2026-12-03 14:56 | Puerta principal
(1 fila)
```

**3. Busca una laptop disponible**

```bash
npm run equipos laptop
```
```
nombre      | codigo_qr         | categoria
------------+-------------------+----------
laptop #100 | QR-SINT-DEV-00100 | laptop
laptop #111 | QR-SINT-DEV-00111 | laptop
...
```

**4. Se escanea la laptop y se registra el préstamo**

```bash
npm run equipo QR-SINT-DEV-00100
npm run prestar QR-USR-003 QR-SINT-DEV-00100
```
```
prestamo | fecha_prestamo   | estado
---------+------------------+-------
2506     | 2026-12-03 14:56 | activo
(1 fila)
```
La laptop pasa a estado `prestado`.

**5. Otra persona intenta pedir la misma laptop**

```bash
npm run prestar QR-USR-001 QR-SINT-DEV-00100
```
```
prestamo | fecha_prestamo | estado
---------+----------------+-------
(0 filas)
```
0 filas: no se presta porque la laptop ya no está disponible. En la API sería un `409 Conflict`.

**6. Lucía revisa sus préstamos**

```bash
npm run mis-prestamos QR-USR-003
```
```
prestamo | equipo      | fecha_prestamo   | fecha_devolucion | estado
---------+-------------+------------------+------------------+-------
2506     | laptop #100 | 2026-12-03 14:56 |                  | activo
(1 fila)
```

**7. Devuelve la laptop**

```bash
npm run devolver QR-SINT-DEV-00100
```
```
prestamo | fecha_prestamo   | fecha_devolucion | estado
---------+------------------+------------------+---------
2506     | 2026-12-03 14:56 | 2026-12-03 14:56 | devuelto
(1 fila)
```
La laptop vuelve a estar `disponible`. Si se ejecuta otra vez, devuelve 0 filas: ya no hay préstamo activo.

**8. Sale de la escuela y se revisa su historial**

```bash
npm run salida QR-USR-003
npm run historial QR-USR-003
```
```
tipo_movimiento | timestamp        | observaciones
----------------+------------------+-----------------
salida          | 2026-12-03 14:56 |
entrada         | 2026-12-03 14:56 | Puerta principal
(2 filas)
```

**9. El administrador da de alta a un profesor nuevo**

```bash
npm run roles
npm run alta-usuario Diego Salas diego.salas@correo.com QR-USR-900 Profesor
```
```
nombre | apellido | email                  | codigo_qr  | rol
-------+----------+------------------------+------------+---------
Diego  | Salas    | diego.salas@correo.com | QR-USR-900 | Profesor
(1 fila)
```
Si se repite con el mismo email, la base de datos lo rechaza:
```
ERROR: duplicate key value violates unique constraint "usuarios_email_key"
```

**10. Revisa el tablero**

```bash
npm run dashboard
```
```
usuarios_activos | equipos_disponibles | equipos_prestados | prestamos_activos
-----------------+---------------------+-------------------+------------------
183              | 101                 | 24                | 123
(1 fila)
```

Al terminar, `npm run reset` regresa todo a los datos originales.

## Cómo agregar un comando nuevo

1. Crear `sql/app/<nombre>.sql` con la consulta. Los datos se escriben como `$1`, `$2`, ...
   y la primera parte del archivo lleva una línea `-- Uso:`, por ejemplo:

   ```sql
   -- Equipos de una categoría
   -- Uso: npm run por-categoria <categoria>
   SELECT nombre, estado FROM dispositivos WHERE categoria = $1;
   ```

   En la línea `-- Uso:`, cada `<dato>` cuenta como obligatorio y cada `[dato]` como opcional.

2. Agregarlo en `package.json`, dentro de `"scripts"`:

   ```json
   "por-categoria": "node run.js por_categoria"
   ```

3. Ejecutarlo: `npm run por-categoria laptop`

## Datos para probar

Para encontrar más: `npm run usuarios` y `npm run dispositivos` muestran todos los códigos QR.

| Dato | Valores de ejemplo |
|---|---|
| Usuarios | `QR-USR-001` (Ana), `QR-USR-002` (Carlos), `QR-USR-003` (Lucía) |
| Equipos disponibles | `QR-SINT-DEV-00100`, `QR-DEV-001` |
| Categorías | `laptop`, `tablet`, `proyector`, `cámara`, `microscopio`, `multímetro`, `osciloscopio` (lista completa: `npm run categorias`) |
| Fechas con asistencia | Del `2026-10-01` al `2026-11-11` |
| Roles | `Profesor`, `Investigador`, `Administrador`, `Personal_Vigilancia` |
