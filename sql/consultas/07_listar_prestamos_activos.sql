-- 7. Metodo: listarPrestamosActivos
-- Descripcion: Lista los prestamos que aun no han sido devueltos
--   (fecha_devolucion IS NULL). Atiende la pantalla de equipos
--   actualmente prestados / pendientes de devolucion.
-- Parametros esperados: ninguno
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT id, dispositivo_id, usuario_id, fecha_prestamo, fecha_devolucion, estado
-- FROM prestamos_equipos
-- WHERE fecha_devolucion IS NULL
-- ORDER BY fecha_prestamo DESC;

SELECT id, dispositivo_id, usuario_id, fecha_prestamo, fecha_devolucion, estado
FROM prestamos_equipos
WHERE fecha_devolucion IS NULL
ORDER BY fecha_prestamo DESC;
