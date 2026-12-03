-- 12. Metodo: registrarMovimiento
-- Descripcion: Registra un movimiento de asistencia (entrada/salida) con
--   timestamp = NOW(). Atiende la pantalla de registro de asistencia por
--   QR. Devuelve el id generado (usar executeQuery / getLong("id")).
-- Parametros esperados (en orden):
--   1. usuarioId       (UUID)
--   2. tipoMovimiento  (String) - 'entrada' o 'salida'
--   3. observaciones   (String) - puede ser null
-- Sentencia SQL (version JDBC con ?, para Java):
-- INSERT INTO registros_asistencia (usuario_id, tipo_movimiento, observaciones, "timestamp")
-- VALUES (?, ?, ?, NOW())
-- RETURNING id;

INSERT INTO registros_asistencia (usuario_id, tipo_movimiento, observaciones, "timestamp")
VALUES ((SELECT id FROM usuarios WHERE codigo_qr = 'QR-USR-001'), 'entrada', 'prueba desde editor', NOW())
RETURNING id;
