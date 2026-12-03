-- Dar de alta un usuario y asignarle un rol
-- Uso: npm run alta-usuario <nombre> <apellido> <email> <qr_usuario> <rol>
-- $1 nombre, $2 apellido, $3 email, $4 código QR, $5 nombre del rol
--
-- WITH: 1) nuevo: crea el usuario  2) rol: le asigna el rol
WITH nuevo AS (
    INSERT INTO usuarios (nombre, apellido, email, codigo_qr)
    VALUES ($1, $2, $3, $4)
    RETURNING id, nombre, apellido, email, codigo_qr
),
rol AS (
    INSERT INTO usuario_roles (usuario_id, rol_id)
    SELECT nuevo.id, roles.id FROM nuevo, roles WHERE roles.nombre = $5
    RETURNING rol_id
)
SELECT nuevo.nombre, nuevo.apellido, nuevo.email, nuevo.codigo_qr,
       (SELECT nombre FROM roles WHERE id = (SELECT rol_id FROM rol)) AS rol
FROM nuevo;
