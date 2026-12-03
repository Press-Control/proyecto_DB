-- Equipos disponibles para préstamo, con filtro opcional por categoría
-- Uso: npm run equipos [categoria]
-- $1 = categoría (si no se pone, muestra todas)
SELECT nombre, codigo_qr, categoria
FROM dispositivos
WHERE estado = 'disponible'
  AND (CAST($1 AS varchar) IS NULL OR categoria = $1)
ORDER BY categoria, nombre;
