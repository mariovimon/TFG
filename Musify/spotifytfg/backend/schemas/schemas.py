from pydantic import BaseModel, EmailStr
from typing import Optional, List
from datetime import datetime, date


# ── AUTH ────────────────────────────────────────────────────
class Token(BaseModel):
    access_token: str
    token_type: str

class LoginRequest(BaseModel):
    email: EmailStr
    password: str


# ── USUARIO ─────────────────────────────────────────────────
class UsuarioCreate(BaseModel):
    nombre: str
    email: EmailStr
    password: str
    rol: Optional[str] = "oyente"

class UsuarioOut(BaseModel):
    id: int
    nombre: str
    email: str
    rol: str
    foto_perfil: Optional[str]
    fecha_registro: datetime

    class Config:
        from_attributes = True

class UsuarioUpdate(BaseModel):
    nombre: Optional[str] = None
    foto_perfil: Optional[str] = None


# ── ARTISTA ─────────────────────────────────────────────────
class ArtistaCreate(BaseModel):
    nombre_artistico: str
    bio: Optional[str] = None

class ArtistaOut(BaseModel):
    id: int
    nombre_artistico: str
    bio: Optional[str]
    imagen: Optional[str]
    seguidores: int

    class Config:
        from_attributes = True


# ── GENERO ──────────────────────────────────────────────────
class GeneroOut(BaseModel):
    id: int
    nombre: str

    class Config:
        from_attributes = True


# ── ALBUM ───────────────────────────────────────────────────
class AlbumCreate(BaseModel):
    titulo: str
    fecha_lanzamiento: Optional[date] = None
    tipo: Optional[str] = "album"

class AlbumOut(BaseModel):
    id: int
    titulo: str
    fecha_lanzamiento: Optional[date]
    tipo: str
    portada: Optional[str]
    artista: ArtistaOut

    class Config:
        from_attributes = True


# ── CANCION ─────────────────────────────────────────────────
class CancionCreate(BaseModel):
    titulo: str
    album_id: int
    duracion_seg: int
    archivo_url: str
    numero_pista: Optional[int] = 1
    generos: Optional[List[int]] = []

class CancionOut(BaseModel):
    id: int
    titulo: str
    duracion_seg: int
    archivo_url: str
    reproducciones: int
    numero_pista: int
    artista: ArtistaOut
    generos: List[GeneroOut]

    class Config:
        from_attributes = True


# ── PLAYLIST ─────────────────────────────────────────────────
class PlaylistCreate(BaseModel):
    nombre: str
    descripcion: Optional[str] = None
    publica: bool = True

class PlaylistOut(BaseModel):
    id: int
    nombre: str
    descripcion: Optional[str]
    publica: bool
    portada: Optional[str]
    fecha_creacion: datetime
    canciones: List[CancionOut] = []

    class Config:
        from_attributes = True

class AddCancionPlaylist(BaseModel):
    cancion_id: int
    posicion: Optional[int] = 0


# ── REPRODUCCION ─────────────────────────────────────────────
class ReproduccionCreate(BaseModel):
    cancion_id: int
    segundos_escuchados: int

class ReproduccionOut(BaseModel):
    id: int
    cancion_id: int
    fecha_hora: datetime
    segundos_escuchados: int

    class Config:
        from_attributes = True
