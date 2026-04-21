using System;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using System.Collections.Generic;

namespace SpotifyTFG.Services
{
    public class ApiService
    {
        private readonly HttpClient _http;
        private const string BASE_URL = "http://localhost:8000";
        private static string _token = "";

        private static readonly JsonSerializerOptions _jsonOptions = new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true
        };

        public ApiService()
        {
            _http = new HttpClient { BaseAddress = new Uri(BASE_URL) };
        }

        public void SetToken(string token)
        {
            _token = token;
            _http.DefaultRequestHeaders.Authorization =
                new AuthenticationHeaderValue("Bearer", token);
        }

        // ── AUTH ────────────────────────────────────────────
        public async Task<TokenResponse> LoginAsync(string email, string password)
        {
            var body = new { email, password };
            var resp = await _http.PostAsJsonAsync("/api/auth/login", body);
            resp.EnsureSuccessStatusCode();
            return await resp.Content.ReadFromJsonAsync<TokenResponse>(_jsonOptions);
        }

        public async Task<UsuarioOut> RegisterAsync(string nombre, string email, string password)
        {
            var body = new { nombre, email, password, rol = "oyente" };
            var resp = await _http.PostAsJsonAsync("/api/auth/register", body);
            resp.EnsureSuccessStatusCode();
            return await resp.Content.ReadFromJsonAsync<UsuarioOut>(_jsonOptions);
        }

        public async Task<UsuarioOut> GetMeAsync()
        {
            return await _http.GetFromJsonAsync<UsuarioOut>("/api/auth/me", _jsonOptions);
        }

        // ── CANCIONES ───────────────────────────────────────
        public async Task<List<CancionOut>> GetCancionesAsync(string buscar = "", int limit = 20)
        {
            string url = $"/api/canciones?limit={limit}";
            if (!string.IsNullOrWhiteSpace(buscar))
                url += $"&buscar={Uri.EscapeDataString(buscar)}";
            return await _http.GetFromJsonAsync<List<CancionOut>>(url, _jsonOptions);
        }

        public async Task<List<CancionOut>> GetTopCancionesAsync(int limit = 10)
        {
            return await _http.GetFromJsonAsync<List<CancionOut>>($"/api/canciones/top?limit={limit}", _jsonOptions);
        }

        public async Task RegistrarReproduccionAsync(int cancionId, int segundos)
        {
            await _http.PostAsync($"/api/canciones/{cancionId}/reproducir?segundos={segundos}", null);
        }

        // ── ARTISTAS ────────────────────────────────────────
        public async Task<List<ArtistaOut>> GetArtistasAsync(string buscar = "")
        {
            string url = "/api/artistas?limit=50";
            if (!string.IsNullOrWhiteSpace(buscar))
                url += $"&buscar={Uri.EscapeDataString(buscar)}";
            return await _http.GetFromJsonAsync<List<ArtistaOut>>(url, _jsonOptions);
        }

        public async Task<List<AlbumOut>> GetAlbumsArtista(int artistaId)
        {
            return await _http.GetFromJsonAsync<List<AlbumOut>>($"/api/artistas/{artistaId}/albums", _jsonOptions);
        }

        // ── PLAYLISTS ───────────────────────────────────────
        public async Task<List<PlaylistOut>> GetMisPlaylistsAsync()
        {
            return await _http.GetFromJsonAsync<List<PlaylistOut>>("/api/playlists", _jsonOptions);
        }

        public async Task<PlaylistOut> CrearPlaylistAsync(string nombre, string descripcion = "", bool publica = true)
        {
            var body = new { nombre, descripcion, publica };
            var resp = await _http.PostAsJsonAsync("/api/playlists", body);
            resp.EnsureSuccessStatusCode();
            return await resp.Content.ReadFromJsonAsync<PlaylistOut>(_jsonOptions);
        }

        public async Task AgregarCancionPlaylistAsync(int playlistId, int cancionId)
        {
            var body = new { cancion_id = cancionId, posicion = 0 };
            await _http.PostAsJsonAsync($"/api/playlists/{playlistId}/canciones", body);
        }

        public async Task QuitarCancionPlaylistAsync(int playlistId, int cancionId)
        {
            await _http.DeleteAsync($"/api/playlists/{playlistId}/canciones/{cancionId}");
        }

        public async Task EliminarPlaylistAsync(int playlistId)
        {
            await _http.DeleteAsync($"/api/playlists/{playlistId}");
        }
    }

    // ── DTOs ────────────────────────────────────────────────
    public class TokenResponse
    {
        public string AccessToken { get; set; }
        public string TokenType { get; set; }
    }

    public class UsuarioOut
    {
        public int Id { get; set; }
        public string Nombre { get; set; }
        public string Email { get; set; }
        public string Rol { get; set; }
        public string FotoPerfil { get; set; }
        public DateTime FechaRegistro { get; set; }
    }

    public class ArtistaOut
    {
        public int Id { get; set; }
        public string NombreArtistico { get; set; }
        public string Bio { get; set; }
        public string Imagen { get; set; }
        public int Seguidores { get; set; }
    }

    public class GeneroOut
    {
        public int Id { get; set; }
        public string Nombre { get; set; }
    }

    public class AlbumOut
    {
        public int Id { get; set; }
        public string Titulo { get; set; }
        public string FechaLanzamiento { get; set; }
        public string Tipo { get; set; }
        public string Portada { get; set; }
        public ArtistaOut Artista { get; set; }
    }

    public class CancionOut
    {
        public int Id { get; set; }
        public string Titulo { get; set; }
        public int DuracionSeg { get; set; }
        public string ArchivoUrl { get; set; }
        public int Reproducciones { get; set; }
        public int NumeroPista { get; set; }
        public ArtistaOut Artista { get; set; }
        public List<GeneroOut> Generos { get; set; }

        public string DuracionFormateada =>
            TimeSpan.FromSeconds(DuracionSeg).ToString(@"m\:ss");
    }

    public class PlaylistOut
    {
        public int Id { get; set; }
        public string Nombre { get; set; }
        public string Descripcion { get; set; }
        public bool Publica { get; set; }
        public string Portada { get; set; }
        public DateTime FechaCreacion { get; set; }
        public List<CancionOut> Canciones { get; set; } = new();
    }
}
