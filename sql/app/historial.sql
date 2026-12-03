-- Últimos 10 movimientos de asistencia de una persona
-- Uso: npm run historial <qr_usuario>
-- $1 = código QR del usuario
SELECT r.tipo_movimiento, r.timestamp, r.observaciones
FROM registros_asistencia r
JOIN usuarios u ON u.id = r.usuario_id
WHERE u.codigo_qr = $1
ORDER BY r.timestamp DESC
LIMIT 10;
