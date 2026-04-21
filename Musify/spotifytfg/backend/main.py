from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import os

from .database import engine, Base
from .routers import auth, canciones, playlists, artistas, usuarios
from .config import settings

# Crear tablas si no existen
Base.metadata.create_all(bind=engine)

# Crear directorio de media si no existe
os.makedirs(settings.MEDIA_DIR, exist_ok=True)

app = FastAPI(
    title="SpotifyTFG API",
    description="API REST para el clon de Spotify del TFG",
    version="1.0.0",
)

# CORS - permite conexiones desde el cliente WPF (localhost)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost", "http://localhost:8000", "*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Servir archivos de audio estáticos
app.mount("/media", StaticFiles(directory=settings.MEDIA_DIR), name="media")

# Routers
app.include_router(auth.router)
app.include_router(usuarios.router)
app.include_router(artistas.router)
app.include_router(canciones.router)
app.include_router(playlists.router)


@app.get("/")
def root():
    return {
        "mensaje": "SpotifyTFG API funcionando",
        "docs": "/docs",
        "version": "1.0.0"
    }
