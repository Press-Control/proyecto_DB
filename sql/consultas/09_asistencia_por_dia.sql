-- 9. Metodo: asistenciaPorDia
-- Descripcion: Reporte de asistencia: numero de registros por dia y por
--   tipo de movimiento dentro de un rango de fechas. Atiende el reporte
--   de asistencia diaria.
-- Parametros esperados (en orden):
--   1. fechaInicio (java.sql.Date / Timestamp) - inclusive
--   2. fechaFin    (java.sql.Date / Timestamp) - inclusive (dia completo)
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT CAST("timestamp" AS date) AS dia,
--        tipo_movimiento,
--        COUNT(*) AS total
-- FROM registros_asistencia
-- WHERE CAST("timestamp" AS date) BETWEEN CAST(? AS date) AND CAST(? AS date)
-- GROUP BY CAST("timestamp" AS date), tipo_movimiento
-- ORDER BY dia, tipo_movimiento;

SELECT CAST("timestamp" AS date) AS dia,
       tipo_movimiento,
       COUNT(*) AS total
FROM registros_asistencia
WHERE CAST("timestamp" AS date) BETWEEN CAST('2026-11-01' AS date) AND CAST('2026-11-30' AS date)
GROUP BY CAST("timestamp" AS date), tipo_movimiento
ORDER BY dia, tipo_movimiento;
