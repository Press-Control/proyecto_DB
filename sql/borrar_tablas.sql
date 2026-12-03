-- ============================================================
-- Borra todas las tablas del proyecto (y sus datos)
-- Lo usa "npm run reset" antes de volver a correr ddl.sql y dml.sql
-- ============================================================

DROP TABLE IF EXISTS prestamos_equipos, registros_asistencia, usuario_roles,
                     dispositivos, proveedor, usuarios, roles CASCADE;
