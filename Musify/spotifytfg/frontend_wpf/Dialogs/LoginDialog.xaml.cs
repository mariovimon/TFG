using System.Windows;
using System.Windows.Input;

namespace SpotifyTFG
{
    public partial class LoginDialog : Window
    {
        public string Email    => TxtEmail.Text.Trim();
        public string Password => TxtPassword.Password;

        public LoginDialog() => InitializeComponent();

        private void BtnLogin_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrWhiteSpace(Email) || string.IsNullOrWhiteSpace(Password))
            {
                TxtError.Text       = "Rellena todos los campos.";
                TxtError.Visibility = Visibility.Visible;
                return;
            }
            DialogResult = true;
        }

        private void TxtPassword_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter) BtnLogin_Click(sender, null);
        }
    }
}
