-- Escanear un equipo: sus datos y su estado
-- Uso: npm run equipo <qr_equipo>
-- $1 = código QR del equipo
SELECT nombre, codigo_qr, categoria, estado
FROM dispositivos
WHERE codigo_qr = $1;
