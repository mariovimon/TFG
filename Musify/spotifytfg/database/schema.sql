-- ============================================================
--  SpotifyTFG - Esquema de base de datos MySQL
-- ============================================================

CREATE DATABASE IF NOT EXISTS spotifytfg
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE spotifytfg;

-- ------------------------------------------------------------
-- USUARIO
-- ------------------------------------------------------------
CREATE TABLE usuario (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100)  NOT NULL,
    email           VARCHAR(150)  NOT NULL UNIQUE,
    password_hash   VARCHAR(255)  NOT NULL,
    rol             ENUM('oyente','artista','admin') DEFAULT 'oyente',
    foto_perfil     VARCHAR(255)  DEFAULT NULL,
    fecha_registro  DATETIME      DEFAULT CURRENT_TIMESTAMP,
    activo          BOOLEAN       DEFAULT TRUE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- ARTISTA
-- ------------------------------------------------------------
CREATE TABLE artista (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id       INT          NOT NULL UNIQUE,
    nombre_artistico VARCHAR(150) NOT NULL,
    bio              TEXT         DEFAULT NULL,
    imagen           VARCHAR(255) DEFAULT NULL,
    seguidores       INT          DEFAULT 0,
    FOREIGN KEY (usuario_id) REFERENCES usuario(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- GENERO
-- ------------------------------------------------------------
CREATE TABLE genero (
    id     INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- ALBUM
-- ------------------------------------------------------------
CREATE TABLE album (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    artista_id        INT          NOT NULL,
    titulo            VARCHAR(200) NOT NULL,
    fecha_lanzamiento DATE         DEFAULT NULL,
    tipo              ENUM('album','ep','single') DEFAULT 'album',
    portada           VARCHAR(255) DEFAULT NULL,
    FOREIGN KEY (artista_id) REFERENCES artista(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- CANCION
-- ------------------------------------------------------------
CREATE TABLE cancion (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    album_id        INT          NOT NULL,
    artista_id      INT          NOT NULL,
    titulo          VARCHAR(200) NOT NULL,
    duracion_seg    INT          NOT NULL DEFAULT 0,
    archivo_url     VARCHAR(255) NOT NULL,
    reproducciones  INT          DEFAULT 0,
    numero_pista    INT          DEFAULT 1,
    fecha_subida    DATETIME     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (album_id)   REFERENCES album(id)   ON DELETE CASCADE,
    FOREIGN KEY (artista_id) REFERENCES artista(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- CANCION_GENERO  (pivot)
-- ------------------------------------------------------------
CREATE TABLE cancion_genero (
    cancion_id INT NOT NULL,
    genero_id  INT NOT NULL,
    PRIMARY KEY (cancion_id, genero_id),
    FOREIGN KEY (cancion_id) REFERENCES cancion(id) ON DELETE CASCADE,
    FOREIGN KEY (genero_id)  REFERENCES genero(id)  ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- PLAYLIST
-- ------------------------------------------------------------
CREATE TABLE playlist (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id     INT          NOT NULL,
    nombre         VARCHAR(200) NOT NULL,
    descripcion    TEXT         DEFAULT NULL,
    publica        BOOLEAN      DEFAULT TRUE,
    portada        VARCHAR(255) DEFAULT NULL,
    fecha_creacion DATETIME     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuario(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- PLAYLIST_CANCION  (pivot)
-- ------------------------------------------------------------
CREATE TABLE playlist_cancion (
    playlist_id  INT      NOT NULL,
    cancion_id   INT      NOT NULL,
    posicion     INT      NOT NULL DEFAULT 0,
    fecha_añadida DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (playlist_id, cancion_id),
    FOREIGN KEY (playlist_id) REFERENCES playlist(id) ON DELETE CASCADE,
    FOREIGN KEY (cancion_id)  REFERENCES cancion(id)  ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- REPRODUCCION  (historial)
-- ------------------------------------------------------------
CREATE TABLE reproduccion (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id          INT      NOT NULL,
    cancion_id          INT      NOT NULL,
    fecha_hora          DATETIME DEFAULT CURRENT_TIMESTAMP,
    segundos_escuchados INT      DEFAULT 0,
    FOREIGN KEY (usuario_id) REFERENCES usuario(id) ON DELETE CASCADE,
    FOREIGN KEY (cancion_id) REFERENCES cancion(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- SEGUIDOR  (auto-relación sobre usuario)
-- ------------------------------------------------------------
CREATE TABLE seguidor (
    seguidor_id INT      NOT NULL,
    seguido_id  INT      NOT NULL,
    fecha       DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (seguidor_id, seguido_id),
    FOREIGN KEY (seguidor_id) REFERENCES usuario(id) ON DELETE CASCADE,
    FOREIGN KEY (seguido_id)  REFERENCES usuario(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- DATOS DE PRUEBA
-- ============================================================

INSERT INTO genero (nombre) VALUES
  ('Pop'),('Rock'),('Hip-Hop'),('Electrónica'),('Reggaeton'),
  ('Jazz'),('Clásica'),('R&B'),('Indie'),('Metal');

INSERT INTO usuario (nombre, email, password_hash, rol) VALUES
  ('Admin',         'admin@tfg.com',   '$2b$12$dummyhash1', 'admin'),
  ('Carlos Ruiz',   'carlos@tfg.com',  '$2b$12$dummyhash2', 'artista'),
  ('María López',   'maria@tfg.com',   '$2b$12$dummyhash3', 'artista'),
  ('Juan García',   'juan@tfg.com',    '$2b$12$dummyhash4', 'oyente'),
  ('Ana Martínez',  'ana@tfg.com',     '$2b$12$dummyhash5', 'oyente');

INSERT INTO artista (usuario_id, nombre_artistico, bio, seguidores) VALUES
  (2, 'CarlosR',    'Artista indie desde Salamanca.',  1200),
  (3, 'María L',    'Cantante de pop y R&B.',           850);

INSERT INTO album (artista_id, titulo, fecha_lanzamiento, tipo) VALUES
  (1, 'Primavera',     '2023-03-20', 'album'),
  (1, 'Verano EP',     '2023-07-01', 'ep'),
  (2, 'Noche Azul',    '2024-01-15', 'album');

INSERT INTO cancion (album_id, artista_id, titulo, duracion_seg, archivo_url, numero_pista) VALUES
  (1, 1, 'Amanecer',        213, '/media/amanecer.mp3',       1),
  (1, 1, 'Lluvia de abril', 187, '/media/lluvia_abril.mp3',   2),
  (1, 1, 'Caminos',         245, '/media/caminos.mp3',        3),
  (2, 1, 'Calor',           198, '/media/calor.mp3',          1),
  (3, 2, 'Medianoche',      221, '/media/medianoche.mp3',     1),
  (3, 2, 'Estrellas',       234, '/media/estrellas.mp3',      2);

INSERT INTO cancion_genero (cancion_id, genero_id) VALUES
  (1,9),(2,9),(3,9),(4,9),(5,1),(5,8),(6,1);

INSERT INTO playlist (usuario_id, nombre, descripcion, publica) VALUES
  (4, 'Mis favoritas',     'Lo que más escucho.',      TRUE),
  (4, 'Para estudiar',     'Música de fondo tranquila.',TRUE),
  (5, 'Noche de viernes',  'Energía total.',           FALSE);

INSERT INTO playlist_cancion (playlist_id, cancion_id, posicion) VALUES
  (1,1,1),(1,2,2),(1,5,3),
  (2,2,1),(2,3,2),
  (3,4,1),(3,5,2),(3,6,3);
