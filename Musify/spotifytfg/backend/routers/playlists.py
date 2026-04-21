from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from ..database import get_db
from ..models.models import Playlist, Cancion, playlist_cancion
from ..schemas.schemas import PlaylistCreate, PlaylistOut, AddCancionPlaylist
from ..utils.auth import get_current_user
from ..models.models import Usuario

router = APIRouter(prefix="/api/playlists", tags=["Playlists"])


@router.get("/", response_model=List[PlaylistOut])
def mis_playlists(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    return db.query(Playlist).filter(Playlist.usuario_id == current_user.id).all()


@router.get("/publicas", response_model=List[PlaylistOut])
def playlists_publicas(skip: int = 0, limit: int = 20, db: Session = Depends(get_db)):
    return db.query(Playlist).filter(Playlist.publica == True).offset(skip).limit(limit).all()


@router.get("/{playlist_id}", response_model=PlaylistOut)
def obtener_playlist(
    playlist_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    p = db.query(Playlist).filter(Playlist.id == playlist_id).first()
    if not p:
        raise HTTPException(status_code=404, detail="Playlist no encontrada")
    if not p.publica and p.usuario_id != current_user.id:
        raise HTTPException(status_code=403, detail="Playlist privada")
    return p


@router.post("/", response_model=PlaylistOut, status_code=201)
def crear_playlist(
    data: PlaylistCreate,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    p = Playlist(
        usuario_id=current_user.id,
        nombre=data.nombre,
        descripcion=data.descripcion,
        publica=data.publica,
    )
    db.add(p)
    db.commit()
    db.refresh(p)
    return p


@router.post("/{playlist_id}/canciones", status_code=201)
def agregar_cancion(
    playlist_id: int,
    data: AddCancionPlaylist,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    p = db.query(Playlist).filter(Playlist.id == playlist_id).first()
    if not p or p.usuario_id != current_user.id:
        raise HTTPException(status_code=404, detail="Playlist no encontrada o sin permisos")

    cancion = db.query(Cancion).filter(Cancion.id == data.cancion_id).first()
    if not cancion:
        raise HTTPException(status_code=404, detail="Canción no encontrada")

    if cancion in p.canciones:
        raise HTTPException(status_code=400, detail="La canción ya está en la playlist")

    p.canciones.append(cancion)
    db.commit()
    return {"mensaje": "Canción añadida"}


@router.delete("/{playlist_id}/canciones/{cancion_id}", status_code=204)
def quitar_cancion(
    playlist_id: int,
    cancion_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    p = db.query(Playlist).filter(Playlist.id == playlist_id).first()
    if not p or p.usuario_id != current_user.id:
        raise HTTPException(status_code=404, detail="Sin permisos")

    cancion = db.query(Cancion).filter(Cancion.id == cancion_id).first()
    if cancion and cancion in p.canciones:
        p.canciones.remove(cancion)
        db.commit()


@router.delete("/{playlist_id}", status_code=204)
def eliminar_playlist(
    playlist_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    p = db.query(Playlist).filter(Playlist.id == playlist_id).first()
    if not p or p.usuario_id != current_user.id:
        raise HTTPException(status_code=404, detail="Sin permisos")
    db.delete(p)
    db.commit()
