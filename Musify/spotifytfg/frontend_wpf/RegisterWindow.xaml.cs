using System.Windows;
using SpotifyTFG.Services;

namespace SpotifyTFG
{
    public partial class RegisterWindow : Window
    {
        private readonly ApiService _api;

        public RegisterWindow(ApiService api)
        {
            InitializeComponent();
            _api = api;
        }

        private async void BtnRegister_Click(object sender, RoutedEventArgs e)
        {
            TxtError.Visibility = Visibility.Collapsed;
            TxtOk.Visibility    = Visibility.Collapsed;
            BtnRegister.IsEnabled = false;

            if (string.IsNullOrWhiteSpace(TxtNombre.Text) ||
                string.IsNullOrWhiteSpace(TxtEmail.Text)  ||
                TxtPassword.Password.Length < 6)
            {
                TxtError.Text = "Rellena todos los campos. La contraseña debe tener al menos 6 caracteres.";
                TxtError.Visibility = Visibility.Visible;
                BtnRegister.IsEnabled = true;
                return;
            }

            try
            {
                await _api.RegisterAsync(TxtNombre.Text.Trim(), TxtEmail.Text.Trim(), TxtPassword.Password);
                TxtOk.Visibility = Visibility.Visible;
            }
            catch (System.Exception)
            {
                TxtError.Text = "No se pudo crear la cuenta. El email podría estar en uso.";
                TxtError.Visibility = Visibility.Visible;
            }
            finally
            {
                BtnRegister.IsEnabled = true;
            }
        }
    }
}
