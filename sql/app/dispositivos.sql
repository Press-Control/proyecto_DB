-- Lista de todos los equipos (cualquier estado), con filtro opcional por categoría
-- Uso: npm run dispositivos [categoria]
-- $1 = categoría (si no se pone, muestra todas)
SELECT nombre, codigo_qr, categoria, estado
FROM dispositivos
WHERE CAST($1 AS varchar) IS NULL OR categoria = $1
ORDER BY categoria, nombre;
