-- 8. Metodo: totalDispositivosPorEstado
-- Descripcion: Reporte de inventario: total de dispositivos agrupado
--   por categoria y estado. Atiende el tablero/reporte de inventario.
-- Parametros esperados: ninguno
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT categoria, estado, COUNT(*) AS total
-- FROM dispositivos
-- GROUP BY categoria, estado
-- ORDER BY categoria, estado;

SELECT categoria, estado, COUNT(*) AS total
FROM dispositivos
GROUP BY categoria, estado
ORDER BY categoria, estado;
