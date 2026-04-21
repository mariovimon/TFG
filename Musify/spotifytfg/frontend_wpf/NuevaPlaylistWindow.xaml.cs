using System.Windows;

namespace SpotifyTFG
{
    public partial class NuevaPlaylistWindow : Window
    {
        public string Nombre      { get; private set; }
        public string Descripcion { get; private set; }
        public bool   Publica     { get; private set; }

        public NuevaPlaylistWindow()
        {
            InitializeComponent();
        }

        private void BtnCrear_Click(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrWhiteSpace(TxtNombre.Text))
            {
                MessageBox.Show("El nombre no puede estar vacío.", "Aviso",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }
            Nombre      = TxtNombre.Text.Trim();
            Descripcion = TxtDescripcion.Text.Trim();
            Publica     = ChkPublica.IsChecked == true;
            DialogResult = true;
            Close();
        }
    }
}
