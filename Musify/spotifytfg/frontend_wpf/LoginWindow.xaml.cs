using System.Windows;
using SpotifyTFG.Services;

namespace SpotifyTFG
{
    public partial class LoginWindow : Window
    {
        private readonly ApiService _api;
        public UsuarioOut UsuarioLogueado { get; private set; }

        public LoginWindow(ApiService api)
        {
            InitializeComponent();
            _api = api;
        }

        private async void BtnLogin_Click(object sender, RoutedEventArgs e)
        {
            TxtError.Visibility = System.Windows.Visibility.Collapsed;
            BtnLogin.IsEnabled = false;

            try
            {
                var token = await _api.LoginAsync(TxtEmail.Text.Trim(), TxtPassword.Password);
                _api.SetToken(token.AccessToken);
                UsuarioLogueado = await _api.GetMeAsync();
                DialogResult = true;
                Close();
            }
            catch (System.Exception ex)
            {
                TxtError.Text = "Email o contraseña incorrectos.";
                TxtError.Visibility = System.Windows.Visibility.Visible;
            }
            finally
            {
                BtnLogin.IsEnabled = true;
            }
        }
    }
}
