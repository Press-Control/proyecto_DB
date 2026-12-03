-- 13. Metodo: actualizarEstadoPrestamo
-- Descripcion: Actualiza el estado de un prestamo existente. Atiende la
--   pantalla de administracion de prestamos (correccion manual de
--   estado). executeUpdate() devuelve 0 si el id no existe.
-- Parametros esperados (en orden):
--   1. nuevoEstado (String)
--   2. prestamoId  (long)
-- Sentencia SQL (version JDBC con ?, para Java):
-- UPDATE prestamos_equipos
-- SET estado = ?
-- WHERE id = ?;
-- Ejemplo: marcar como 'vencido' el último préstamo que sigue sin devolverse.
UPDATE prestamos_equipos
SET estado = 'vencido'
WHERE id = (SELECT id FROM prestamos_equipos WHERE fecha_devolucion IS NULL ORDER BY id DESC LIMIT 1);
