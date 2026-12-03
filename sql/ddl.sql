-- ============================================================
-- Script DDL
-- ============================================================

-- Extensión necesaria para usar uuid_generate_v4()
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";


-- ============================================================
-- 1. Tabla roles
-- ============================================================
-- id          (uuid)        : Llave primaria. Se genera sola.
-- nombre      (varchar)     : Nombre del rol (Admin, Alumno…). UNIQUE: no se repite. Obligatorio.
-- descripcion (text)        : Texto libre. Opcional (puede ser NULL).
-- created_at  (timestamptz) : Fecha y hora de creación; por defecto la actual (now()).

CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);


-- ============================================================
-- 2. Tabla usuarios
-- ============================================================
-- id               (uuid)        : Llave primaria.
-- nombre, apellido (varchar)     : Obligatorios.
-- email            (varchar)     : Obligatorio y único.
-- codigo_qr        (varchar)     : Texto que contiene el QR del usuario; único.
-- foto_url         (text)        : Link a la foto. Opcional.
-- activo           (boolean)     : true/false. Por defecto true.
-- created_at       (timestamptz) : Fecha de registro automática.

CREATE TABLE usuarios (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    codigo_qr VARCHAR(100) NOT NULL UNIQUE,
    foto_url TEXT,
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);


-- ============================================================
-- 3. Tabla usuario_roles (tabla intermedia)
-- ============================================================
-- Qué hace: resuelve la relación MUCHOS A MUCHOS entre usuarios y roles
-- (un usuario puede tener varios roles y un rol lo pueden tener varios usuarios).
--
-- bigserial  : número entero que se autoincrementa (1, 2, 3…).
-- usuario_id : FK a usuarios.id
-- rol_id     : FK a roles.id

CREATE TABLE usuario_roles (
    id BIGSERIAL PRIMARY KEY,
    usuario_id UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE, -- la FK apunta a la tabla usuarios, al id de esta
    rol_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT unique_usuario_rol UNIQUE (usuario_id, rol_id) --para que no se pueda repetir el mismo usuario_id y rol_id 
);


CREATE TABLE registros_asistencia (
    id BIGSERIAL PRIMARY KEY,
    usuario_id UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tipo_movimiento VARCHAR(20) NOT NULL CHECK (tipo_movimiento IN ('entrada', 'salida')),
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    observaciones TEXT
);

-- (Inventario)
CREATE TABLE dispositivos (
    id BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    codigo_qr VARCHAR(100) NOT NULL UNIQUE,
    categoria VARCHAR(50) NOT NULL,
    estado VARCHAR(30) DEFAULT 'disponible' CHECK (estado IN ('disponible', 'prestado', 'mantenimiento')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Proveedores del equipo
CREATE TABLE proveedor (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE prestamos_equipos (
    id BIGSERIAL PRIMARY KEY,
    dispositivo_id BIGINT NOT NULL REFERENCES dispositivos(id) ON DELETE CASCADE,
    usuario_id UUID NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    fecha_prestamo TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    fecha_devolucion TIMESTAMP WITH TIME ZONE,
    estado VARCHAR(30) DEFAULT 'activo' CHECK (estado IN ('activo', 'devuelto', 'vencido')),
    proveedor_id UUID,
    CONSTRAINT fk_prestamos_proveedor FOREIGN KEY (proveedor_id) REFERENCES proveedor(id)
);

-- indices de rendimiento (para mejorar la rapidez de las busquedas)
CREATE INDEX idx_usuarios_codigo_qr ON usuarios(codigo_qr);
CREATE INDEX idx_dispositivos_codigo_qr ON dispositivos(codigo_qr);
CREATE INDEX idx_registros_usuario_id ON registros_asistencia(usuario_id);
CREATE INDEX idx_prestamos_usuario_id ON prestamos_equipos(usuario_id);
