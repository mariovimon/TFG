using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Threading;
using SpotifyTFG.Services;

namespace SpotifyTFG
{
    public partial class MainWindow : Window
    {
        private readonly ApiService _api = new ApiService();
        private UsuarioOut _usuario;

        // Reproductor
        private readonly System.Windows.Media.MediaPlayer _player = new();
        private readonly DispatcherTimer _timer = new();
        private List<CancionOut> _colaReproduccion = new();
        private int _indiceActual = -1;
        private bool _arrastrando = false;
        private bool _reproduciendo = false;

        public MainWindow()
        {
            InitializeComponent();
            _timer.Interval = TimeSpan.FromSeconds(1);
            _timer.Tick += Timer_Tick;
            _player.MediaEnded += Player_MediaEnded;
            _player.Volume = 0.5;
            Loaded += async (_, _) => await CargarInicio();
        }

        // ══ CARGA INICIAL ═══════════════════════════════════
        private async Task CargarInicio()
        {
            try
            {
                var top = await _api.GetTopCancionesAsync(20);
                LstTopCanciones.ItemsSource = top;
            }
            catch { /* API no disponible todavía */ }
        }

        private async Task CargarPlaylists()
        {
            if (_usuario == null) return;
            try
            {
                var playlists = await _api.GetMisPlaylistsAsync();
                LstSidebarPlaylists.ItemsSource = playlists;
            }
            catch (Exception ex) { MostrarError("No se pudieron cargar las playlists: " + ex.Message); }
        }

        // ══ NAVEGACIÓN ══════════════════════════════════════
        private void MostrarVista(string vista)
        {
            ViewInicio.Visibility     = vista == "inicio"     ? Visibility.Visible : Visibility.Collapsed;
            ViewBuscar.Visibility     = vista == "buscar"     ? Visibility.Visible : Visibility.Collapsed;
            ViewBiblioteca.Visibility = vista == "biblioteca" ? Visibility.Visible : Visibility.Collapsed;
        }

        private async void BtnInicio_Click(object sender, RoutedEventArgs e)
        {
            MostrarVista("inicio");
            await CargarInicio();
        }

        private void BtnBuscar_Click(object sender, RoutedEventArgs e) => MostrarVista("buscar");

        private void BtnBiblioteca_Click(object sender, RoutedEventArgs e)
        {
            if (_usuario == null) { MostrarLogin(); return; }
            MostrarVista("biblioteca");
            TxtPlaylistTitulo.Text = "Mi biblioteca";
            TxtPlaylistDesc.Text   = "Selecciona una playlist del menú lateral";
            LstPlaylistCanciones.ItemsSource = null;
        }

        private void LstSidebarPlaylists_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (LstSidebarPlaylists.SelectedItem is not PlaylistOut p) return;
            MostrarVista("biblioteca");
            TxtPlaylistTitulo.Text = p.Nombre;
            TxtPlaylistDesc.Text   = p.Descripcion ?? "";
            LstPlaylistCanciones.ItemsSource = p.Canciones;
            _colaReproduccion = p.Canciones?.ToList() ?? new();
        }

        // ══ AUTH ════════════════════════════════════════════
        private void MostrarLogin()
        {
            var dlg = new LoginWindow(_api);
            if (dlg.ShowDialog() == true)
            {
                _usuario = dlg.UsuarioLogueado;
                ActualizarUIUsuario();
                _ = CargarPlaylists();
            }
        }

        private void BtnLogin_Click(object sender, RoutedEventArgs e) => MostrarLogin();

        private void BtnRegister_Click(object sender, RoutedEventArgs e)
        {
            var dlg = new RegisterWindow(_api);
            dlg.ShowDialog();
        }

        private void BtnLogout_Click(object sender, RoutedEventArgs e)
        {
            _usuario = null;
            _api.SetToken("");
            ActualizarUIUsuario();
            LstSidebarPlaylists.ItemsSource = null;
        }

        private void ActualizarUIUsuario()
        {
            bool logueado = _usuario != null;
            PanelLoggedOut.Visibility = logueado ? Visibility.Collapsed : Visibility.Visible;
            PanelLoggedIn.Visibility  = logueado ? Visibility.Visible   : Visibility.Collapsed;
            if (logueado) TxtUsuarioNombre.Text = _usuario.Nombre;
        }

        // ══ BÚSQUEDA ════════════════════════════════════════
        private async void BtnBuscarEjecutar_Click(object sender, RoutedEventArgs e)
            => await EjecutarBusqueda();

        private async void TxtBusqueda_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter) await EjecutarBusqueda();
        }

        private async Task EjecutarBusqueda()
        {
            string q = TxtBusqueda.Text.Trim();
            if (string.IsNullOrEmpty(q)) return;
            try
            {
                var resultados = await _api.GetCancionesAsync(q, 50);
                LstResultados.ItemsSource = resultados;
                _colaReproduccion = resultados;
            }
            catch (Exception ex) { MostrarError(ex.Message); }
        }

        // ══ PLAYLISTS ═══════════════════════════════════════
        private async void BtnNuevaPlaylist_Click(object sender, RoutedEventArgs e)
        {
            if (_usuario == null) { MostrarLogin(); return; }
            var dlg = new NuevaPlaylistWindow();
            if (dlg.ShowDialog() == true)
            {
                try
                {
                    await _api.CrearPlaylistAsync(dlg.Nombre, dlg.Descripcion, dlg.Publica);
                    await CargarPlaylists();
                }
                catch (Exception ex) { MostrarError(ex.Message); }
            }
        }

        // ══ REPRODUCCIÓN ════════════════════════════════════
        private void LstCanciones_DoubleClick(object sender, MouseButtonEventArgs e)
        {
            var lb = sender as ListBox;
            if (lb?.SelectedItem is not CancionOut cancion) return;
            var lista = lb.ItemsSource as IEnumerable<CancionOut>;
            if (lista != null)
            {
                _colaReproduccion = lista.ToList();
                _indiceActual = _colaReproduccion.IndexOf(cancion);
            }
            ReproducirCancion(cancion);
        }

        private void ReproducirCancion(CancionOut cancion)
        {
            try
            {
                string url = cancion.ArchivoUrl.StartsWith("http")
                    ? cancion.ArchivoUrl
                    : $"http://localhost:8000{cancion.ArchivoUrl}";

                _player.Open(new Uri(url));
                _player.Play();
                _reproduciendo = true;
                _timer.Start();

                TxtCancionActual.Text  = cancion.Titulo;
                TxtArtistaActual.Text  = cancion.Artista?.NombreArtistico ?? "";
                BtnPlayPause.Content   = "⏸";
                TxtDuracionTotal.Text  = cancion.DuracionFormateada;
                SliderProgreso.Maximum = cancion.DuracionSeg;
                SliderProgreso.Value   = 0;

                if (_usuario != null)
                    _ = _api.RegistrarReproduccionAsync(cancion.Id, cancion.DuracionSeg);
            }
            catch (Exception ex) { MostrarError("No se pudo reproducir: " + ex.Message); }
        }

        private void BtnPlayPause_Click(object sender, RoutedEventArgs e)
        {
            if (_reproduciendo) { _player.Pause(); _timer.Stop(); BtnPlayPause.Content = "▶"; }
            else                { _player.Play();  _timer.Start(); BtnPlayPause.Content = "⏸"; }
            _reproduciendo = !_reproduciendo;
        }

        private void BtnAnterior_Click(object sender, RoutedEventArgs e)
        {
            if (!_colaReproduccion.Any()) return;
            _indiceActual = (_indiceActual - 1 + _colaReproduccion.Count) % _colaReproduccion.Count;
            ReproducirCancion(_colaReproduccion[_indiceActual]);
        }

        private void BtnSiguiente_Click(object sender, RoutedEventArgs e)
        {
            if (!_colaReproduccion.Any()) return;
            _indiceActual = (_indiceActual + 1) % _colaReproduccion.Count;
            ReproducirCancion(_colaReproduccion[_indiceActual]);
        }

        private void Player_MediaEnded(object? sender, EventArgs e)
            => Dispatcher.Invoke(() => BtnSiguiente_Click(null, null));

        private void Timer_Tick(object? sender, EventArgs e)
        {
            if (_arrastrando || _player.NaturalDuration.TimeSpan == TimeSpan.Zero) return;
            SliderProgreso.Value = _player.Position.TotalSeconds;
            TxtTiempoActual.Text = _player.Position.ToString(@"m\:ss");
        }

        private void SliderProgreso_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
        {
            if (_arrastrando) _player.Position = TimeSpan.FromSeconds(e.NewValue);
        }

        private void SliderVolumen_ValueChanged(object sender, RoutedPropertyChangedEventArgs<double> e)
            => _player.Volume = e.NewValue;

        private void MostrarError(string msg)
            => MessageBox.Show(msg, "Error", MessageBoxButton.OK, MessageBoxImage.Warning);
    }
}
