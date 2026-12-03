-- 5. Metodo: buscarDispositivoPorQr
-- Descripcion: Obtiene el dispositivo asociado a un codigo QR escaneado.
--   Atiende la pantalla de prestamo/devolucion de equipos.
--   codigo_qr es unico: 0 o 1 fila.
-- Parametros esperados:
--   1. codigoQr (String)
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT id, nombre, codigo_qr, categoria, estado, created_at
-- FROM dispositivos
-- WHERE codigo_qr = ?;

SELECT id, nombre, codigo_qr, categoria, estado, created_at
FROM dispositivos
WHERE codigo_qr = 'QR-DEV-001';
