using System.Windows;

namespace SpotifyTFG
{
    public partial class NuevaPlaylistDialog : Window
    {
        public string Nombre      => TxtNombre.Text.Trim();
        public string Descripcion => TxtDescripcion.Text.Trim();
        public bool   Publica     => ChkPublica.IsChecked == true;

        public NuevaPlaylistDialog() => InitializeComponent();

        private void BtnCrear_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrWhiteSpace(Nombre))
            {
                MessageBox.Show("El nombre no puede estar vacío.", "Aviso",
                                MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }
            DialogResult = true;
        }
    }
}
