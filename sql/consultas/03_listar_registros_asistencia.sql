-- 3. Metodo: listarRegistrosAsistencia
-- Descripcion: Lista los registros de asistencia con filtros opcionales
--   por usuario, rango de fecha/hora y tipo de movimiento. Atiende la
--   pantalla de bitacora de asistencia. Orden: timestamp descendente.
-- Parametros esperados (cada filtro opcional se pasa DOS VECES):
--   1, 2. usuarioId       (UUID)      - null para no filtrar
--   3, 4. fechaDesde      (Timestamp) - null para no filtrar (inclusive)
--   5, 6. fechaHasta      (Timestamp) - null para no filtrar (inclusive)
--   7, 8. tipoMovimiento  (String)    - null para no filtrar
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT id, usuario_id, tipo_movimiento, "timestamp", observaciones
-- FROM registros_asistencia
-- WHERE (CAST(? AS uuid) IS NULL OR usuario_id = ?)
--   AND (CAST(? AS timestamptz) IS NULL OR "timestamp" >= ?)
--   AND (CAST(? AS timestamptz) IS NULL OR "timestamp" <= ?)
--   AND (CAST(? AS varchar) IS NULL OR tipo_movimiento = ?)
-- ORDER BY "timestamp" DESC;

SELECT id, usuario_id, tipo_movimiento, "timestamp", observaciones
FROM registros_asistencia
WHERE (CAST((SELECT id FROM usuarios WHERE codigo_qr = 'QR-SINT-USR-00187') AS uuid) IS NULL OR usuario_id = (SELECT id FROM usuarios WHERE codigo_qr = 'QR-SINT-USR-00187'))
  AND (CAST('2026-11-01' AS timestamptz) IS NULL OR "timestamp" >= '2026-11-01')
  AND (CAST('2026-11-30 23:59:59' AS timestamptz) IS NULL OR "timestamp" <= '2026-11-30 23:59:59')
  AND (CAST('entrada' AS varchar) IS NULL OR tipo_movimiento = 'entrada')
ORDER BY "timestamp" DESC;
