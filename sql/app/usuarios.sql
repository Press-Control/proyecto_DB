-- Lista de usuarios con su código QR y sus roles.
-- Se puede buscar por nombre, apellido o email (no importan mayúsculas).
-- Uso: npm run usuarios [busqueda]
-- $1 = texto a buscar (si no se pone, muestra todos)
SELECT u.nombre, u.apellido, u.email, u.codigo_qr, u.activo,
       string_agg(r.nombre, ', ') AS roles
FROM usuarios u
LEFT JOIN usuario_roles ur ON ur.usuario_id = u.id
LEFT JOIN roles r ON r.id = ur.rol_id
WHERE CAST($1 AS varchar) IS NULL
   OR u.nombre || ' ' || u.apellido ILIKE '%' || $1 || '%'
   OR u.email ILIKE '%' || $1 || '%'
GROUP BY u.id
ORDER BY u.apellido, u.nombre;
