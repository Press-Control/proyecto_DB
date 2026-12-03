-- Registrar un préstamo: cambia el equipo a 'prestado' y crea el préstamo.
-- Solo funciona si el equipo está 'disponible' y el usuario existe y está activo;
-- si no, no cambia nada y devuelve 0 filas.
-- Uso: npm run prestar <qr_usuario> <qr_equipo>
-- $1 = código QR del usuario, $2 = código QR del equipo
--
-- WITH permite hacer las dos cosas en una sola consulta:
--   1) equipo: marca el equipo como prestado (si estaba disponible)
--   2) el INSERT crea el préstamo con ese equipo
WITH equipo AS (
    UPDATE dispositivos
    SET estado = 'prestado'
    WHERE codigo_qr = $2 AND estado = 'disponible'
      AND EXISTS (SELECT 1 FROM usuarios WHERE codigo_qr = $1 AND activo = true)
    RETURNING id, nombre
)
INSERT INTO prestamos_equipos (dispositivo_id, usuario_id, estado)
SELECT equipo.id, u.id, 'activo'
FROM equipo, usuarios u
WHERE u.codigo_qr = $1 AND u.activo = true
RETURNING id AS prestamo, fecha_prestamo, estado;
