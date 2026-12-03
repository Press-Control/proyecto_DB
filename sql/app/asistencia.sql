-- Entradas y salidas de un día
-- Uso: npm run asistencia <fecha>
-- $1 = fecha en formato AAAA-MM-DD (por ejemplo 2026-11-05)
SELECT r.timestamp, r.tipo_movimiento,
       u.nombre || ' ' || u.apellido AS usuario,
       u.codigo_qr, r.observaciones
FROM registros_asistencia r
JOIN usuarios u ON u.id = r.usuario_id
WHERE CAST(r.timestamp AS date) = CAST($1 AS date)
ORDER BY r.timestamp;
