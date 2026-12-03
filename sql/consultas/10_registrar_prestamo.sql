-- 10. Metodo: registrarPrestamo
-- Descripcion: Registra un nuevo prestamo de equipo con estado 'activo'
--   y fecha_prestamo = NOW(). Atiende la pantalla de prestamo de equipo.
--   Devuelve el id generado (usar executeQuery / getLong("id")).
-- Parametros esperados (en orden):
--   1. dispositivoId (long)
--   2. usuarioId     (UUID)
-- Sentencia SQL (version JDBC con ?, para Java):
-- INSERT INTO prestamos_equipos (dispositivo_id, usuario_id, estado, fecha_prestamo)
-- VALUES (?, ?, 'activo', NOW())
-- RETURNING id;

INSERT INTO prestamos_equipos (dispositivo_id, usuario_id, estado, fecha_prestamo)
VALUES ((SELECT id FROM dispositivos WHERE estado = 'disponible' ORDER BY id LIMIT 1),
        (SELECT id FROM usuarios WHERE codigo_qr = 'QR-USR-001'),
        'activo', NOW())
RETURNING id;
