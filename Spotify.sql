create database if not exists musify;
use musify;

DROP TABLE IF EXISTS reproduccion;
DROP TABLE IF EXISTS cancion_playlist;
DROP TABLE IF EXISTS playlist;
DROP TABLE IF EXISTS cancion;
DROP TABLE IF EXISTS album;
DROP TABLE IF EXISTS producto;
DROP TABLE IF EXISTS Artista;
DROP TABLE IF EXISTS users;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255),
    email VARCHAR(255),
    contrasena VARCHAR(255),
    fecha_nacimiento DATE,
    tipo_cuenta ENUM('gratuita', 'premium'),
    fecha_registro DATE
);
CREATE TABLE IF NOT EXISTS Artista (
    id_artista INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255),
    pais_origen VARCHAR(100),
    biografia TEXT
);
CREATE TABLE IF NOT EXISTS producto (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255),
    descripcion TEXT,
    precio DECIMAL(10,2),
    stock INT,
    fecha_agregado DATE,
    fk_artista INT,
    FOREIGN KEY (fk_artista) REFERENCES Artista(id_artista)
);
CREATE TABLE IF NOT EXISTS album (
    id_album INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(255),
    fecha_lanzamiento DATE,
    fk_artista INT,
    FOREIGN KEY (fk_artista) REFERENCES Artista(id_artista)
);
CREATE TABLE IF NOT EXISTS cancion (
    id_cancion INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(255),
    duracion FLOAT,
    genero ENUM('Pop', 'Hip-Hop/Rap', 'Reguetón', 'Música Latina', 'Música Electrónica'),
    fk_album INT,
    fk_artista INT,
    FOREIGN KEY (fk_album) REFERENCES album(id_album),
    FOREIGN KEY (fk_artista) REFERENCES Artista(id_artista)
);
CREATE TABLE IF NOT EXISTS playlist (
    id_lista INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255),
    fecha_creacion DATE,
    privada BOOLEAN,
    fk_usuario INT,
    FOREIGN KEY (fk_usuario) REFERENCES users(id)
);
CREATE TABLE IF NOT EXISTS cancion_playlist (
    id_cancionplaylist INT AUTO_INCREMENT PRIMARY KEY,
    fk_lista INT,
    fk_cancion INT,
    orden INT,
    FOREIGN KEY (fk_lista) REFERENCES playlist(id_lista),
    FOREIGN KEY (fk_cancion) REFERENCES cancion(id_cancion)
);
CREATE TABLE IF NOT EXISTS reproduccion (
    fk_usuario INT,
    fk_cancion INT,
    fecha_hora DATETIME,
    PRIMARY KEY (fk_usuario, fk_cancion, fecha_hora),
    FOREIGN KEY (fk_usuario) REFERENCES users(id),
    FOREIGN KEY (fk_cancion) REFERENCES cancion(id_cancion)
);

-- 

INSERT INTO users (nombre, email, fecha_nacimiento, tipo_cuenta, fecha_registro) VALUES
('Ana López', 'ana@example.com', '1990-04-15', 'premium', '2023-01-01'),
('Carlos Pérez', 'carlos@example.com', '1985-09-20', 'gratuita', '2023-02-10'),
('Lucía Gómez', 'lucia@example.com', '1995-07-08', 'premium', '2023-03-22'),
('Miguel Torres', 'miguel@example.com', '1992-12-03', 'gratuita', '2023-04-18'),
('Laura Méndez', 'laura@example.com', '1988-06-14', 'premium', '2023-05-30');

INSERT INTO Artista (nombre, pais_origen, biografia) VALUES
('Hades66', 'Puerto Rico', 'Ángel Yamil Santiago Vázquez, conocido en el medio musical como Hades 66, es un rapero puertorriqueño. Nació en Guaynabo, Puerto Rico. Ha alcanzado popularidad en la redes sociales como Instagram y Tik Tok.'),
('Travis Scott', 'EEUU', 'Jacques Webster, Jr., mejor conocido por su nombre artístico Travis Scott (antes estilizado como Travi Scott), es un rapero, cantante y productor de hip hop. Nació el 30 de abril de 1992 en Houston, Texas, Estados Unidos.'),
('Anuel AA', 'Puerto Rico', 'Emmanuel Gazmey Santiago más conocido por su nombre artístico Anuel AA, es un cantante y compositor puertorriqueño de reguetón y trap latino. <br> Nacimiento: 26 de noviembre de 1992 (edad 32 años), Carolina, Puerto Rico.'),
('Roa', 'Puerto Rico', 'Cantautora y productora musical.'),
('Anubis', 'Puerto Rico', 'El joven ponceño Joseph Yadiel Jiménez Cartagena, conocido artísticamente como Anubis, se encuentra desarrollándose como cantante de música urbana de la mano de la disquera Mass Music y Tranquilidad Entertainment.'),
('Jon Z', 'Puerto Rico', 'Jonathan Resto Quiñones, mejor conocido como Jon Z, es un cantante, compositor y rapero puertorriqueño. Nació el 20 de mayo de 1991, en San Juan, Puerto Rico. Conocido por sus numerosas colaboraciones y exitosos hits.'),
('Luar La L', 'Puerto Rico', 'Raúl Armando del Valle Robles, conocido artísticamente como Luar La L, es un cantante y compositor puertorriqueño. Nació en Carolina, Puerto Rico. Considerado por la crítica especializada como una de las mejores promesas del trap de los últimos tiempos.');

INSERT INTO album (titulo, fecha_lanzamiento, fk_artista) VALUES
('EL 6EI66EI6', '2023-04-13', 1),
('Astroworld', '2018-08-03', 2),
('RHLM', '2018-07-17', 3),
('Private Suite(Vol.2)', '2024-03-13', 4),
('T.A.Y', '2022-03-18', 5),
('JonTrapVolta', '2017-11-23', 6),
('L3tra 2', '2022-12-18', 7);


INSERT INTO cancion (titulo, duracion, genero, fk_album, fk_artista) VALUES
('Emociones', 3.48, 'Pop', 1, 1),
('Betty La Fea', 3.44, 'Música Latina', 2, 6),
('Rito', 4.56, 'Hip-Hop/Rap', 3, 5),
('PPC', 2.20, 'Música Electrónica', 4, 4),
('Designer', 2.30, 'Reguetón', 5, 7),
('Brindemos', 2.20, 'Música Electrónica', 4, 3),
('Vas A Querer Volver', 2.20, 'Música Electrónica', 4, 6),
('Bipolar', 2.20, 'Música Electrónica', 4, 5),
('Me Gustas CC', 2.20, 'Música Electrónica', 4, 4),
('Traptelly', 2.20, 'Música Electrónica', 4, 1),
('Sicko Mode', 2.20, 'Música Electrónica', 4, 2),
('La Pieza', 2.20, 'Música Electrónica', 4, 7),
('Yeezy', 2.20, 'Música Electrónica', 4, 3),
('Viajo Sin Ver', 2.20, 'Música Electrónica', 4, 6),
('ETA', 2.20, 'Música Electrónica', 4, 4),
('Intro 2', 2.20, 'Música Electrónica', 4, 1),
('HoustonFornication', 2.20, 'Música Electrónica', 4, 2);

INSERT INTO playlist (nombre, fecha_creacion, privada, fk_usuario) VALUES
('Favoritas de Ana', '2024-01-01', FALSE, 1),
('Top Hits de Carlos', '2024-01-15', TRUE, 2),
('Workout Vibes', '2024-02-05', FALSE, 3),
('Relax y Chill', '2024-03-20', TRUE, 4),
('Party Night', '2024-04-10', FALSE, 5);

INSERT INTO cancion_playlist (fk_lista, fk_cancion, orden) VALUES
(1, 1, 1),
(2, 2, 1),
(3, 3, 1),
(4, 4, 1),
(5, 5, 1);

INSERT INTO reproduccion (fk_usuario, fk_cancion, fecha_hora) VALUES
(1, 1, '2024-05-01 10:30:00'),
(2, 2, '2024-05-02 14:45:00'),
(3, 3, '2024-05-03 09:20:00'),
(4, 4, '2024-05-04 18:00:00'),
(5, 5, '2024-05-05 21:15:00');

INSERT INTO producto (nombre, descripcion, precio, stock, fecha_agregado, fk_artista) VALUES
('Camiseta Tour 2024', 'Camiseta oficial del tour de Travis Scott', 25.00, 100, '2024-04-01', 1),
('Vinilo Hades66', 'Vinilo edición especial del álbum de Hades66', 40.00, 50, '2024-04-10', 2),
('Gorra Travis Scoot ', 'Gorra edición limitada del álbum Astroworld', 20.00, 80, '2024-04-15', 3),
('Posters Anuel AA', 'Set de posters oficiales de Anuel AA', 15.00, 200, '2024-04-20', 4),
('Sudadera Cactus Jack', 'Sudadera oficial de Travis Scott - Cactus Jack', 35.00, 60, '2024-04-25', 5);

drop procedure if exists BorrarCancionDePlaylist;
delimiter //
create procedure BorrarCancionDePlaylist(
in _id_lista int,
in _id_cancion int
)
begin
    declare _orden int;

    -- Obtenemos la posicion (orden) de la canción a eliminar
    select orden into _orden
    from cancion_playlist
    where fk_lista = _id_lista and fk_cancion = _id_cancion;

    -- eliminar la canción de la playlist
    delete from cancion_playlist
    where fk_lista = _id_lista and fk_cancion = _id_cancion;

    --  actualizar los órdenes de las canciones posteriores
    update cancion_playlist
    set orden = orden - 1
    where fk_lista = _id_lista and orden > _orden;
end//

delimiter ;

select * 
from cancion_playlist
order by fk_lista;
call BorrarCancionDePlaylist(5,22);




drop procedure if exists ObtenerTopCanciones;
delimiter //
create procedure ObtenerTopCanciones(
    in _limite int
)
begin
    select c.titulo as Nombre_Cancion, count(c.titulo) as Nº_Reproducciones
    from reproduccion r join cancion c 
    on (r.fk_cancion = c.id_cancion)
	group by c.titulo
    order by Nº_Reproducciones desc
    limit _limite;
end//

delimiter ;

call ObtenerTopCanciones(20);


drop procedure if exists ObtenerTopCancionesPorUsuario;
delimiter //
create procedure ObtenerTopCancionesPorUsuario (
    in _usuario_id int,
    in _limite int
)
begin
    select c.titulo, count(c.titulo) as reproducciones
    from reproduccion r join cancion c 
    on (r.fk_cancion = c.id_cancion)
	where (_usuario_id = fk_usuario)
	group by c.titulo
    order by reproducciones desc
    limit _limite;
end//

delimiter ;

call ObtenerTopCancionesPorUsuario(4,20);

drop procedure if exists AltaProducto;
delimiter //
create procedure AltaProducto(
	in _nombre varchar(45),
    in _descripcion text,
    in _precio decimal(10,2),
    in _stock int ,
    in _fecha_agregado date,
    in _fk_artista int,
    
    
    out _res int
    )
	begin 
		-- INSTRUCCIONES
		-- INSTRUCCION NUCLEAR
		insert into producto(nombre,descripcion,precio,stock,fecha_agregado, fk_artista)
			values(_nombre,_descripcion,_precio,_stock,now(), _fk_artista);
		set _res = 0;
	end//
delimiter ;

   
drop procedure if exists register;
delimiter //
create procedure register(
    in _nombre varchar(45),
    in _mail varchar(50),
    in _contrasena varchar(1024),
    in _fecha_nacimiento date,
    in _tipo_cuenta ENUM('premium','gratuita'),
    
    out _resul int
)

begin
	declare existeuser int;
    set existeuser = NULL;
   
   select users.id from users where nombre like _nombre
   into existeuser;
   
   
   if(existeuser is not null)
   then set _resul = -1;
   elseif(_nombre like "" or _contrasena like "")
   then set _resul = -2;
   elseif(_mail not like "%@%.%")
   then set _resul = -3;
   else
	insert into users(nombre,email,contrasena,fecha_nacimiento, tipo_cuenta,fecha_registro)
					values(_nombre, _mail, _contrasena, _fecha_nacimiento, _tipo_cuenta, now());
		set _resul = 0;
	end if;
end//
delimiter ;


drop procedure if exists login;
delimiter //
create procedure login(
    in _nombre varchar(50),
    in _contrasena varchar(1024),
    out _resultado int
)
begin
	declare loginCorrecto int;
    set loginCorrecto = NULL;
    
	select id from users where nombre like _nombre and contrasena like _contrasena
		into loginCorrecto;
        
        if(loginCorrecto is NULL) then 
			set _resultado = -1; -- Usuario y/o contraseña incorrecto
		else
			set _resultado = 0;
        end if;
end//
delimiter ;

DROP VIEW if exists huevo;
create view huevo as 
	select p.id_lista as IDLista, cap.orden , p.nombre as Playlist, c.titulo as Cancion, ab.titulo as Album
    from playlist p join cancion_playlist cap
    on (p.id_lista = cap.fk_lista)
    join cancion c 
    on (c.id_cancion = cap.fk_cancion)
    join album ab
    on(ab.id_album = c.fk_album);
select * from huevo;

DELIMITER //

CREATE TRIGGER eliminar_cancion_repetida
AFTER INSERT ON cancion_playlist
FOR EACH ROW
BEGIN
    DELETE FROM id_cancionplaylist
    WHERE fk_cancion = NEW.fk_cancion;
END;
//

DELIMITER ;