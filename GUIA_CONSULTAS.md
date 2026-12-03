# Guía de consultas

Todos los comandos se escriben en la terminal, dentro de la carpeta del proyecto.

## Comandos del proyecto

| Comando | Qué hace |
|---|---|
| `npm run q1` ... `npm run q13` | Ejecuta una de las consultas de `sql/consultas/` |
| `npm run sql -- "..."` | Ejecuta cualquier consulta que escribas |
| `npm run reset` | Borra todo y vuelve a cargar los datos de prueba (pide escribir `si`) |

Cada comando imprime primero el SQL y después el resultado en forma de tabla.
Si algo sale mal, aparece `ERROR:` con el mensaje de PostgreSQL.

## Cómo escribir consultas

```bash
npm run sql -- "SELECT * FROM usuarios LIMIT 5"
```

Como escribir los comandos

- La consulta va entre **comillas dobles** `"..."`.
- Los textos dentro de la consulta van entre **comillas simples**: `WHERE estado = 'activo'`.
- El `;` al final es opcional.
- Para cambiar datos sin que se guarden: `BEGIN; ...cambio...; SELECT ...; ROLLBACK;`

Tablas: `usuarios`, `roles`, `usuario_roles`, `registros_asistencia`, `dispositivos`, `proveedor`, `prestamos_equipos`.

## Ejemplos

### Ver qué hay

```bash
# Las tablas del proyecto
npm run sql -- "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public'"

# Columnas de una tabla
npm run sql -- "SELECT column_name, data_type, is_nullable FROM information_schema.columns WHERE table_name = 'prestamos_equipos'"

# Primeras filas de una tabla
npm run sql -- "SELECT * FROM usuarios LIMIT 5"
```

### Filtrar y ordenar (WHERE, ORDER BY)

```bash
# Dispositivos en mantenimiento
npm run sql -- "SELECT nombre, categoria FROM dispositivos WHERE estado = 'mantenimiento'"

# Los 5 usuarios registrados más recientemente
npm run sql -- "SELECT nombre, apellido, created_at FROM usuarios ORDER BY created_at DESC LIMIT 5"
```

### Contar y agrupar (COUNT, GROUP BY, HAVING)

```bash
# Préstamos por estado
npm run sql -- "SELECT estado, COUNT(*) AS total FROM prestamos_equipos GROUP BY estado"

# Usuarios con 5 o más préstamos
npm run sql -- "SELECT u.nombre, u.apellido, COUNT(*) AS prestamos FROM prestamos_equipos p JOIN usuarios u ON u.id = p.usuario_id GROUP BY u.id, u.nombre, u.apellido HAVING COUNT(*) >= 5 ORDER BY prestamos DESC"

# Qué categoría de equipo se presta más
npm run sql -- "SELECT d.categoria, COUNT(*) AS veces_prestado FROM prestamos_equipos p JOIN dispositivos d ON d.id = p.dispositivo_id GROUP BY d.categoria ORDER BY veces_prestado DESC"
```

### Unir tablas (JOIN)

```bash
# Préstamos activos con el nombre del usuario y del equipo
npm run sql -- "SELECT u.nombre, u.apellido, d.nombre AS equipo, p.fecha_prestamo FROM prestamos_equipos p JOIN usuarios u ON u.id = p.usuario_id JOIN dispositivos d ON d.id = p.dispositivo_id WHERE p.fecha_devolucion IS NULL ORDER BY p.fecha_prestamo LIMIT 10"

# Roles de un usuario (relación muchos a muchos)
npm run sql -- "SELECT u.nombre, u.apellido, r.nombre AS rol FROM usuarios u JOIN usuario_roles ur ON ur.usuario_id = u.id JOIN roles r ON r.id = ur.rol_id WHERE u.codigo_qr = 'QR-USR-003'"

# Proveedores con más préstamos
npm run sql -- "SELECT pr.nombre AS proveedor, COUNT(*) AS prestamos FROM prestamos_equipos p JOIN proveedor pr ON pr.id = p.proveedor_id GROUP BY pr.nombre ORDER BY prestamos DESC LIMIT 5"
```

### Lo que no tiene pareja (LEFT JOIN, NOT IN)

```bash
# Usuarios que nunca han pedido un préstamo
npm run sql -- "SELECT u.nombre, u.apellido FROM usuarios u LEFT JOIN prestamos_equipos p ON p.usuario_id = u.id WHERE p.id IS NULL"

# Dispositivos que nunca se han prestado
npm run sql -- "SELECT nombre, categoria FROM dispositivos WHERE id NOT IN (SELECT dispositivo_id FROM prestamos_equipos)"
```

### Fechas

```bash
# Entradas y salidas de un día
npm run sql -- "SELECT tipo_movimiento, COUNT(*) FROM registros_asistencia WHERE timestamp::date = '2026-11-05' GROUP BY tipo_movimiento"
```

### Cambiar datos sin guardarlos (BEGIN ... ROLLBACK)

```bash
# INSERT: dar de alta un usuario
npm run sql -- "BEGIN; INSERT INTO usuarios (nombre, apellido, email, codigo_qr) VALUES ('Prueba', 'Demo', 'prueba.demo@correo.com', 'QR-USR-999'); SELECT nombre, apellido, activo FROM usuarios WHERE codigo_qr = 'QR-USR-999'; ROLLBACK;"

# UPDATE: mandar un equipo a mantenimiento
npm run sql -- "BEGIN; UPDATE dispositivos SET estado = 'mantenimiento' WHERE codigo_qr = 'QR-DEV-001'; SELECT nombre, estado FROM dispositivos WHERE codigo_qr = 'QR-DEV-001'; ROLLBACK;"

# DELETE: borrar la asistencia anterior al 5 de octubre
npm run sql -- "BEGIN; DELETE FROM registros_asistencia WHERE timestamp < '2026-10-05'; SELECT COUNT(*) FROM registros_asistencia; ROLLBACK;"
```

Para que el cambio sí se guarde, se quita el `BEGIN;` y el `ROLLBACK;`.
Si los datos quedan mal, `npm run reset` los regresa al estado original.

### Restricciones en acción (debe dar ERROR)

```bash
# tipo_movimiento solo acepta 'entrada' o 'salida'
npm run sql -- "INSERT INTO registros_asistencia (usuario_id, tipo_movimiento) VALUES ((SELECT id FROM usuarios WHERE codigo_qr = 'QR-USR-001'), 'pasando')"
```

## Errores comunes

| Mensaje | Causa |
|---|---|
| `column "..." does not exist` | Nombre de columna mal escrito, o texto con comillas dobles en vez de simples |
| `syntax error at or near ...` | Falta una coma, un paréntesis o una comilla |
| `relation "..." does not exist` | Nombre de tabla mal escrito |
| `duplicate key value violates unique constraint` | Ese email o código QR ya existe |
| `violates foreign key constraint` | El id al que apunta no existe |
| `violates check constraint` | Valor no permitido (estado o tipo de movimiento) |
