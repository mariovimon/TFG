# SpotifyTFG

Clon de Spotify desarrollado para el TFG.
Stack: **Python/FastAPI** (backend) · **MySQL** (base de datos) · **WPF .NET 8** (frontend escritorio)

---

## Estructura del proyecto

```
spotifytfg/
├── database/
│   └── schema.sql              ← Esquema + datos de prueba
├── backend/
│   ├── main.py                 ← Punto de entrada FastAPI
│   ├── config.py               ← Variables de entorno
│   ├── database.py             ← Conexión SQLAlchemy
│   ├── .env                    ← Credenciales (editar)
│   ├── requirements.txt
│   ├── models/models.py        ← Modelos ORM
│   ├── schemas/schemas.py      ← Schemas Pydantic
│   ├── routers/
│   │   ├── auth.py
│   │   ├── usuarios.py
│   │   ├── artistas.py
│   │   ├── canciones.py
│   │   └── playlists.py
│   └── utils/auth.py           ← JWT + bcrypt
└── frontend_wpf/
    ├── SpotifyTFG.csproj
    ├── MainWindow.xaml / .cs
    ├── LoginWindow.xaml / .cs
    ├── RegisterWindow.xaml / .cs
    ├── NuevaPlaylistWindow.xaml / .cs
    └── Services/ApiService.cs
```

---

## 1 · Base de datos MySQL

```bash
# En MySQL Workbench o terminal:
mysql -u root -p < database/schema.sql
```

---

## 2 · Backend Python

```bash
cd backend

# Crear entorno virtual
python -m venv venv
venv\Scripts\activate          # Windows
# source venv/bin/activate     # Mac/Linux

# Instalar dependencias
pip install -r requirements.txt

# Editar credenciales
# Abre .env y pon tu usuario/contraseña de MySQL y una SECRET_KEY segura

# Arrancar servidor
uvicorn main:app --reload --port 8000
```

La API quedará disponible en:
- http://localhost:8000
- Documentación interactiva: http://localhost:8000/docs

---

## 3 · Frontend WPF

Requisitos: Visual Studio 2022 o VS Code con .NET 8 SDK

```bash
cd frontend_wpf
dotnet restore
dotnet run
```

O abre `SpotifyTFG.csproj` en Visual Studio y pulsa F5.

> El frontend espera la API en `http://localhost:8000`.
> Cambia `BASE_URL` en `Services/ApiService.cs` si usas otro puerto.

---

## Endpoints principales de la API

| Método | Ruta | Descripción |
|--------|------|-------------|
| POST | /api/auth/register | Registro de usuario |
| POST | /api/auth/login | Login → devuelve JWT |
| GET | /api/auth/me | Perfil del usuario actual |
| GET | /api/canciones | Listar/buscar canciones |
| GET | /api/canciones/top | Top por reproducciones |
| POST | /api/canciones/{id}/reproducir | Registrar reproducción |
| GET | /api/artistas | Listar artistas |
| GET | /api/artistas/{id}/albums | Álbumes de un artista |
| GET | /api/playlists | Playlists del usuario |
| POST | /api/playlists | Crear playlist |
| POST | /api/playlists/{id}/canciones | Añadir canción |
| DELETE | /api/playlists/{id}/canciones/{cid} | Quitar canción |

---

## Archivos de audio

Coloca los `.mp3` en la carpeta `backend/media/`.
Los nombres deben coincidir con el campo `archivo_url` en la BD.
Ejemplo: `/media/amanecer.mp3` → `backend/media/amanecer.mp3`

---

## Usuarios de prueba (datos de muestra)

| Email | Contraseña | Rol |
|-------|-----------|-----|
| admin@tfg.com | (cambiar hash en BD) | admin |
| carlos@tfg.com | (cambiar hash en BD) | artista |
| juan@tfg.com | (cambiar hash en BD) | oyente |

Para generar hashes reales ejecuta en Python:
```python
from passlib.context import CryptContext
ctx = CryptContext(schemes=["bcrypt"])
print(ctx.hash("tu_password"))
```
Y actualiza los `password_hash` en la tabla `usuario`.
