-- Lista de proveedores y cuántos préstamos tienen registrados
-- Uso: npm run proveedores
SELECT pr.nombre, COUNT(p.id) AS prestamos
FROM proveedor pr
LEFT JOIN prestamos_equipos p ON p.proveedor_id = pr.id
GROUP BY pr.id, pr.nombre
ORDER BY pr.nombre;
