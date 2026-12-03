-- Historial de préstamos de un equipo: quién lo ha usado y cuándo
-- Uso: npm run historial-equipo <qr_equipo>
-- $1 = código QR del equipo
SELECT p.id AS prestamo,
       u.nombre || ' ' || u.apellido AS usuario,
       u.codigo_qr AS qr_usuario,
       p.fecha_prestamo, p.fecha_devolucion, p.estado
FROM prestamos_equipos p
JOIN dispositivos d ON d.id = p.dispositivo_id
JOIN usuarios u ON u.id = p.usuario_id
WHERE d.codigo_qr = $1
ORDER BY p.fecha_prestamo DESC;
