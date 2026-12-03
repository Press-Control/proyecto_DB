-- 11. Metodo: registrarDevolucion
-- Descripcion: Registra la devolucion de un equipo: fecha_devolucion =
--   NOW() y estado 'devuelto', solo si el prestamo no habia sido
--   devuelto antes. Atiende la pantalla de devolucion de equipo.
--   executeUpdate() devuelve 0 si ya estaba devuelto o no existe.
-- Parametros esperados (en orden):
--   1. prestamoId (long)
-- Sentencia SQL (version JDBC con ?, para Java):
-- UPDATE prestamos_equipos
-- SET fecha_devolucion = NOW(),
--     estado = 'devuelto'
-- WHERE id = ?
--   AND fecha_devolucion IS NULL;

UPDATE prestamos_equipos
SET fecha_devolucion = NOW(),
    estado = 'devuelto'
WHERE id = (SELECT id FROM prestamos_equipos ORDER BY id DESC LIMIT 1)
  AND fecha_devolucion IS NULL;
