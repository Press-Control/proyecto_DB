-- Panel del administrador: los 10 préstamos más recientes sin devolver
-- Uso: npm run prestamos-activos
SELECT p.id AS prestamo,
       u.nombre || ' ' || u.apellido AS usuario,
       d.nombre AS equipo,
       d.codigo_qr AS qr_equipo,
       p.fecha_prestamo
FROM prestamos_equipos p
JOIN usuarios u ON u.id = p.usuario_id
JOIN dispositivos d ON d.id = p.dispositivo_id
WHERE p.fecha_devolucion IS NULL
ORDER BY p.fecha_prestamo DESC
LIMIT 10;
