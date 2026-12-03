-- 1. Metodo: listarPrestamos
-- Descripcion: Lista los prestamos de equipos con filtros opcionales por
--   estado y por rango de fecha_prestamo. Atiende la pantalla de
--   historial/consulta de prestamos. Orden: fecha_prestamo descendente.
-- Parametros esperados (cada filtro opcional se pasa DOS VECES):
--   1, 2. estado       (String)    - null para no filtrar
--   3, 4. fechaDesde   (Timestamp) - null para no filtrar (inclusive)
--   5, 6. fechaHasta   (Timestamp) - null para no filtrar (inclusive)
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT id, dispositivo_id, usuario_id, fecha_prestamo, fecha_devolucion, estado
-- FROM prestamos_equipos
-- WHERE (CAST(? AS varchar) IS NULL OR estado = ?)
--   AND (CAST(? AS timestamptz) IS NULL OR fecha_prestamo >= ?)
--   AND (CAST(? AS timestamptz) IS NULL OR fecha_prestamo <= ?)
-- ORDER BY fecha_prestamo DESC;
SELECT id, dispositivo_id, usuario_id, fecha_prestamo, fecha_devolucion, estado
FROM prestamos_equipos
WHERE (CAST('activo' AS varchar) IS NULL OR estado = 'activo')
  AND (CAST('2026-11-01' AS timestamptz) IS NULL OR fecha_prestamo >= '2026-11-01')
  AND (CAST('2026-11-30 23:59:59' AS timestamptz) IS NULL OR fecha_prestamo <= '2026-11-30 23:59:59')
ORDER BY fecha_prestamo DESC;
