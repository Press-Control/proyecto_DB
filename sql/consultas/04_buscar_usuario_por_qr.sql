-- 4. Metodo: buscarUsuarioPorQr
-- Descripcion: Obtiene el usuario asociado a un codigo QR escaneado.
--   Atiende la pantalla de registro de asistencia y de prestamo
--   (identificacion del usuario). codigo_qr es unico: 0 o 1 fila.
-- Parametros esperados:
--   1. codigoQr (String)
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT id, nombre, apellido, email, codigo_qr, foto_url, activo, created_at
-- FROM usuarios
-- WHERE codigo_qr = ?;

SELECT id, nombre, apellido, email, codigo_qr, foto_url, activo, created_at
FROM usuarios
WHERE codigo_qr = 'QR-USR-001';
