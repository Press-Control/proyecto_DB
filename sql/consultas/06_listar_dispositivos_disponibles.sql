-- 6. Metodo: listarDispositivosDisponibles
-- Descripcion: Lista los dispositivos con estado 'disponible', con
--   filtro opcional por categoria. Atiende la pantalla de seleccion de
--   equipo para un nuevo prestamo.
-- Parametros esperados (el filtro opcional se pasa DOS VECES):
--   1, 2. categoria (String) - null para todas las categorias
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT id, nombre, codigo_qr, categoria, estado, created_at
-- FROM dispositivos
-- WHERE estado = 'disponible'
--   AND (CAST(? AS varchar) IS NULL OR categoria = ?)
-- ORDER BY categoria, nombre;

SELECT id, nombre, codigo_qr, categoria, estado, created_at
FROM dispositivos
WHERE estado = 'disponible'
  AND (CAST('laptop' AS varchar) IS NULL OR categoria = 'laptop')
ORDER BY categoria, nombre;
