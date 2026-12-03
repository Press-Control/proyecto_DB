-- 2. Metodo: listarUsuarios
-- Descripcion: Lista los usuarios registrados con filtro opcional por
--   estado activo/inactivo. Atiende la pantalla de administracion de
--   usuarios. Orden: apellido, nombre.
-- Parametros esperados (el filtro opcional se pasa DOS VECES):
--   1, 2. activo (Boolean) - null para listar todos
-- Sentencia SQL (version JDBC con ?, para Java):
-- SELECT id, nombre, apellido, email, codigo_qr, foto_url, activo, created_at
-- FROM usuarios
-- WHERE (CAST(? AS boolean) IS NULL OR activo = ?)
-- ORDER BY apellido, nombre;

SELECT id, nombre, apellido, email, codigo_qr, foto_url, activo, created_at
FROM usuarios
WHERE (CAST(true AS boolean) IS NULL OR activo = true)
ORDER BY apellido, nombre;
