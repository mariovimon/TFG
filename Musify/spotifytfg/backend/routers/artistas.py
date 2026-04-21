from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List, Optional
from fastapi import Query
from ..database import get_db
from ..models.models import Artista, Album
from ..schemas.schemas import ArtistaCreate, ArtistaOut, AlbumCreate, AlbumOut
from ..utils.auth import get_current_user, require_artista
from ..models.models import Usuario

router = APIRouter(prefix="/api/artistas", tags=["Artistas"])


@router.get("/", response_model=List[ArtistaOut])
def listar_artistas(
    buscar: Optional[str] = Query(None),
    skip: int = 0,
    limit: int = 20,
    db: Session = Depends(get_db)
):
    q = db.query(Artista)
    if buscar:
        q = q.filter(Artista.nombre_artistico.ilike(f"%{buscar}%"))
    return q.order_by(Artista.seguidores.desc()).offset(skip).limit(limit).all()


@router.get("/{artista_id}", response_model=ArtistaOut)
def obtener_artista(artista_id: int, db: Session = Depends(get_db)):
    a = db.query(Artista).filter(Artista.id == artista_id).first()
    if not a:
        raise HTTPException(status_code=404, detail="Artista no encontrado")
    return a


@router.get("/{artista_id}/albums", response_model=List[AlbumOut])
def albums_del_artista(artista_id: int, db: Session = Depends(get_db)):
    return db.query(Album).filter(Album.artista_id == artista_id).all()


@router.post("/", response_model=ArtistaOut, status_code=201)
def crear_perfil_artista(
    data: ArtistaCreate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    if current_user.artista:
        raise HTTPException(status_code=400, detail="Ya tienes perfil de artista")
    a = Artista(
        usuario_id=current_user.id,
        nombre_artistico=data.nombre_artistico,
        bio=data.bio,
    )
    current_user.rol = "artista"
    db.add(a)
    db.commit()
    db.refresh(a)
    return a


@router.post("/{artista_id}/albums", response_model=AlbumOut, status_code=201)
def crear_album(
    artista_id: int,
    data: AlbumCreate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(require_artista)
):
    if current_user.artista.id != artista_id and current_user.rol != "admin":
        raise HTTPException(status_code=403, detail="Sin permisos")
    album = Album(
        artista_id=artista_id,
        titulo=data.titulo,
        fecha_lanzamiento=data.fecha_lanzamiento,
        tipo=data.tipo,
    )
    db.add(album)
    db.commit()
    db.refresh(album)
    return album
