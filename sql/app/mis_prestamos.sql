-- Préstamos de una persona (los más recientes primero)
-- Uso: npm run mis-prestamos <qr_usuario>
-- $1 = código QR del usuario
SELECT p.id AS prestamo, d.nombre AS equipo, p.fecha_prestamo, p.fecha_devolucion, p.estado
FROM prestamos_equipos p
JOIN dispositivos d ON d.id = p.dispositivo_id
JOIN usuarios u ON u.id = p.usuario_id
WHERE u.codigo_qr = $1
ORDER BY p.fecha_prestamo DESC;
