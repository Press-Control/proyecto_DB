-- Categorías de equipo y cuántos hay en cada estado
-- Uso: npm run categorias
SELECT categoria,
       COUNT(*) AS total,
       COUNT(*) FILTER (WHERE estado = 'disponible')    AS disponibles,
       COUNT(*) FILTER (WHERE estado = 'prestado')      AS prestados,
       COUNT(*) FILTER (WHERE estado = 'mantenimiento') AS mantenimiento
FROM dispositivos
GROUP BY categoria
ORDER BY categoria;
