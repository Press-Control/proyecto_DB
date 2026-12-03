-- Registrar una devolución: cierra el préstamo activo del equipo
-- y regresa el equipo a 'disponible'. Si no tiene préstamo activo, no cambia nada
-- y devuelve 0 filas.
-- Uso: npm run devolver <qr_equipo>
-- $1 = código QR del equipo
--
-- WITH: 1) equipo: lo regresa a disponible  2) el UPDATE cierra su préstamo
WITH equipo AS (
    UPDATE dispositivos
    SET estado = 'disponible'
    WHERE codigo_qr = $1
      AND id IN (SELECT dispositivo_id FROM prestamos_equipos WHERE fecha_devolucion IS NULL)
    RETURNING id
)
UPDATE prestamos_equipos p
SET fecha_devolucion = NOW(), estado = 'devuelto'
FROM equipo
WHERE p.dispositivo_id = equipo.id AND p.fecha_devolucion IS NULL
RETURNING p.id AS prestamo, p.fecha_prestamo, p.fecha_devolucion, p.estado;
