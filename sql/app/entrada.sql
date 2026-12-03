-- Registrar la entrada de una persona (solo si su usuario está activo)
-- Uso: npm run entrada <qr_usuario> ["observaciones"]
-- $1 = código QR del usuario, $2 = observaciones (opcional)
INSERT INTO registros_asistencia (usuario_id, tipo_movimiento, observaciones)
SELECT id, 'entrada', $2
FROM usuarios
WHERE codigo_qr = $1 AND activo = true
RETURNING id, tipo_movimiento, timestamp, observaciones;
