-- Tablero del administrador: números generales
-- Uso: npm run dashboard
SELECT (SELECT COUNT(*) FROM usuarios WHERE activo = true)                  AS usuarios_activos,
       (SELECT COUNT(*) FROM dispositivos WHERE estado = 'disponible')      AS equipos_disponibles,
       (SELECT COUNT(*) FROM dispositivos WHERE estado = 'prestado')        AS equipos_prestados,
       (SELECT COUNT(*) FROM prestamos_equipos WHERE fecha_devolucion IS NULL) AS prestamos_activos;
