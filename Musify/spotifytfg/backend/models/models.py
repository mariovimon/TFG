from sqlalchemy import (
    Column, Integer, String, Text, Boolean, DateTime,
    Enum, Date, ForeignKey, func
)
from sqlalchemy.orm import relationship
from ..database import Base


class Usuario(Base):
    __tablename__ = "usuario"

    id             = Column(Integer, primary_key=True, index=True)
    nombre         = Column(String(100), nullable=False)
    email          = Column(String(150), nullable=False, unique=True, index=True)
    password_hash  = Column(String(255), nullable=False)
    rol            = Column(Enum("oyente", "artista", "admin"), default="oyente")
    foto_perfil    = Column(String(255), nullable=True)
    fecha_registro = Column(DateTime, default=func.now())
    activo         = Column(Boolean, default=True)

    artista        = relationship("Artista", back_populates="usuario", uselist=False)
    playlists      = relationship("Playlist", back_populates="usuario")
    reproducciones = relationship("Reproduccion", back_populates="usuario")


class Artista(Base):
    __tablename__ = "artista"

    id               = Column(Integer, primary_key=True, index=True)
    usuario_id       = Column(Integer, ForeignKey("usuario.id"), nullable=False, unique=True)
    nombre_artistico = Column(String(150), nullable=False)
    bio              = Column(Text, nullable=True)
    imagen           = Column(String(255), nullable=True)
    seguidores       = Column(Integer, default=0)

    usuario  = relationship("Usuario", back_populates="artista")
    albums   = relationship("Album", back_populates="artista")
    canciones = relationship("Cancion", back_populates="artista")


class Genero(Base):
    __tablename__ = "genero"

    id     = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(80), nullable=False, unique=True)


class Album(Base):
    __tablename__ = "album"

    id                = Column(Integer, primary_key=True, index=True)
    artista_id        = Column(Integer, ForeignKey("artista.id"), nullable=False)
    titulo            = Column(String(200), nullable=False)
    fecha_lanzamiento = Column(Date, nullable=True)
    tipo              = Column(Enum("album", "ep", "single"), default="album")
    portada           = Column(String(255), nullable=True)

    artista  = relationship("Artista", back_populates="albums")
    canciones = relationship("Cancion", back_populates="album")


# Tabla pivot cancion-genero
from sqlalchemy import Table
cancion_genero = Table(
    "cancion_genero",
    Base.metadata,
    Column("cancion_id", Integer, ForeignKey("cancion.id"), primary_key=True),
    Column("genero_id",  Integer, ForeignKey("genero.id"),  primary_key=True),
)


class Cancion(Base):
    __tablename__ = "cancion"

    id             = Column(Integer, primary_key=True, index=True)
    album_id       = Column(Integer, ForeignKey("album.id"),   nullable=False)
    artista_id     = Column(Integer, ForeignKey("artista.id"), nullable=False)
    titulo         = Column(String(200), nullable=False)
    duracion_seg   = Column(Integer, default=0)
    archivo_url    = Column(String(255), nullable=False)
    reproducciones = Column(Integer, default=0)
    numero_pista   = Column(Integer, default=1)
    fecha_subida   = Column(DateTime, default=func.now())

    album   = relationship("Album",   back_populates="canciones")
    artista = relationship("Artista", back_populates="canciones")
    generos = relationship("Genero",  secondary=cancion_genero)
    reproducciones_rel = relationship("Reproduccion", back_populates="cancion")


# Tabla pivot playlist-cancion
from sqlalchemy import Table
playlist_cancion = Table(
    "playlist_cancion",
    Base.metadata,
    Column("playlist_id", Integer, ForeignKey("playlist.id"), primary_key=True),
    Column("cancion_id",  Integer, ForeignKey("cancion.id"),  primary_key=True),
    Column("posicion",    Integer, default=0),
    Column("fecha_añadida", DateTime, default=func.now()),
)


class Playlist(Base):
    __tablename__ = "playlist"

    id             = Column(Integer, primary_key=True, index=True)
    usuario_id     = Column(Integer, ForeignKey("usuario.id"), nullable=False)
    nombre         = Column(String(200), nullable=False)
    descripcion    = Column(Text, nullable=True)
    publica        = Column(Boolean, default=True)
    portada        = Column(String(255), nullable=True)
    fecha_creacion = Column(DateTime, default=func.now())

    usuario   = relationship("Usuario",  back_populates="playlists")
    canciones = relationship("Cancion",  secondary=playlist_cancion)


class Reproduccion(Base):
    __tablename__ = "reproduccion"

    id                  = Column(Integer, primary_key=True, index=True)
    usuario_id          = Column(Integer, ForeignKey("usuario.id"), nullable=False)
    cancion_id          = Column(Integer, ForeignKey("cancion.id"), nullable=False)
    fecha_hora          = Column(DateTime, default=func.now())
    segundos_escuchados = Column(Integer, default=0)

    usuario = relationship("Usuario", back_populates="reproducciones")
    cancion = relationship("Cancion", back_populates="reproducciones_rel")


# Tabla seguidor (auto-relación)
seguidor_table = Table(
    "seguidor",
    Base.metadata,
    Column("seguidor_id", Integer, ForeignKey("usuario.id"), primary_key=True),
    Column("seguido_id",  Integer, ForeignKey("usuario.id"), primary_key=True),
    Column("fecha", DateTime, default=func.now()),
)
