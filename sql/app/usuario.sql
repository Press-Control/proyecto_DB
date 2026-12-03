-- Escanear credencial: datos del usuario y sus roles
-- Uso: npm run usuario <qr_usuario>
-- $1 = código QR del usuario
SELECT u.nombre, u.apellido, u.email, u.activo,
       string_agg(r.nombre, ', ') AS roles
FROM usuarios u
LEFT JOIN usuario_roles ur ON ur.usuario_id = u.id
LEFT JOIN roles r ON r.id = ur.rol_id
WHERE u.codigo_qr = $1
GROUP BY u.id;
