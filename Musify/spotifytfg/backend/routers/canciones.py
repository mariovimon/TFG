from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional
from ..database import get_db
from ..models.models import Cancion, Genero, Artista, Album, cancion_genero
from ..schemas.schemas import CancionCreate, CancionOut
from ..utils.auth import get_current_user, require_artista
from ..models.models import Usuario

router = APIRouter(prefix="/api/canciones", tags=["Canciones"])


@router.get("/", response_model=List[CancionOut])
def listar_canciones(
    skip: int = 0,
    limit: int = 20,
    buscar: Optional[str] = Query(None),
    genero_id: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    q = db.query(Cancion)
    if buscar:
        q = q.filter(Cancion.titulo.ilike(f"%{buscar}%"))
    if genero_id:
        q = q.join(cancion_genero).filter(cancion_genero.c.genero_id == genero_id)
    return q.order_by(Cancion.reproducciones.desc()).offset(skip).limit(limit).all()


@router.get("/top", response_model=List[CancionOut])
def top_canciones(limit: int = 10, db: Session = Depends(get_db)):
    return db.query(Cancion).order_by(Cancion.reproducciones.desc()).limit(limit).all()


@router.get("/{cancion_id}", response_model=CancionOut)
def obtener_cancion(cancion_id: int, db: Session = Depends(get_db)):
    c = db.query(Cancion).filter(Cancion.id == cancion_id).first()
    if not c:
        raise HTTPException(status_code=404, detail="Canción no encontrada")
    return c


@router.post("/", response_model=CancionOut, status_code=201)
def crear_cancion(
    data: CancionCreate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(require_artista)
):
    album = db.query(Album).filter(Album.id == data.album_id).first()
    if not album:
        raise HTTPException(status_code=404, detail="Álbum no encontrado")

    cancion = Cancion(
        album_id=data.album_id,
        artista_id=current_user.artista.id,
        titulo=data.titulo,
        duracion_seg=data.duracion_seg,
        archivo_url=data.archivo_url,
        numero_pista=data.numero_pista,
    )
    db.add(cancion)
    db.flush()

    if data.generos:
        generos = db.query(Genero).filter(Genero.id.in_(data.generos)).all()
        cancion.generos = generos

    db.commit()
    db.refresh(cancion)
    return cancion


@router.delete("/{cancion_id}", status_code=204)
def eliminar_cancion(
    cancion_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(require_artista)
):
    c = db.query(Cancion).filter(Cancion.id == cancion_id).first()
    if not c:
        raise HTTPException(status_code=404, detail="Canción no encontrada")
    if c.artista_id != current_user.artista.id and current_user.rol != "admin":
        raise HTTPException(status_code=403, detail="Sin permisos")
    db.delete(c)
    db.commit()


@router.post("/{cancion_id}/reproducir", status_code=200)
def registrar_reproduccion(
    cancion_id: int,
    segundos: int = 0,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    from ..models.models import Reproduccion
    c = db.query(Cancion).filter(Cancion.id == cancion_id).first()
    if not c:
        raise HTTPException(status_code=404, detail="Canción no encontrada")

    c.reproducciones += 1
    rep = Reproduccion(
        usuario_id=current_user.id,
        cancion_id=cancion_id,
        segundos_escuchados=segundos
    )
    db.add(rep)
    db.commit()
    return {"mensaje": "Reproducción registrada", "total": c.reproducciones}
