using System.Windows;

namespace SpotifyTFG
{
    public partial class RegisterDialog : Window
    {
        public string Nombre   => TxtNombre.Text.Trim();
        public string Email    => TxtEmail.Text.Trim();
        public string Password => TxtPassword.Password;

        public RegisterDialog() => InitializeComponent();

        private void BtnRegister_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrWhiteSpace(Nombre) ||
                string.IsNullOrWhiteSpace(Email)  ||
                string.IsNullOrWhiteSpace(Password))
            {
                TxtError.Text       = "Rellena todos los campos.";
                TxtError.Visibility = Visibility.Visible;
                return;
            }
            if (Password.Length < 6)
            {
                TxtError.Text       = "La contraseña debe tener al menos 6 caracteres.";
                TxtError.Visibility = Visibility.Visible;
                return;
            }
            DialogResult = true;
        }
    }
}
