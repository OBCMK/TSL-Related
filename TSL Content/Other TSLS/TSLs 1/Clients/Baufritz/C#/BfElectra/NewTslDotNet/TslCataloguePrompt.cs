namespace hsbSoft.Tsl.Baufritz
{
    using System.Windows.Forms;
    using System;

    using hsbSoft.Cad.Model;

    public partial class TslCataloguePrompt : UserControl
    {
        private TslCatalogue catalogue;
        private TslCatalogueEntry selectedEntry;

        public event EventHandler SelectedEntryChanged;

        public TslCataloguePrompt()
        {
            InitializeComponent();
        }

        public TslCatalogue Catalogue
        {
            get { return this.catalogue; }
            set
            {
                this.catalogue = value;
                LoadCatalogue();
            }
        }

        public TslCatalogueEntry SelectedEntry
        {
            get { return this.selectedEntry; }
            set
            {
                this.selectedEntry = value;
                SetSelectedEntry();
            }
        }

        private void SetSelectedEntry()
        {
            if (this.catalogue == null) {
                return;
            }
            entryComboBox.SelectedIndex = this.catalogue.Entries.IndexOf(this.selectedEntry);
            OnSelectedEntryChanged();
        }

        private void LoadCatalogue()
        {
            if (this.catalogue == null) {
                return;
            }

            entryComboBox.Items.Clear();
            foreach (var entry in this.catalogue.Entries) {
                entryComboBox.Items.Add(entry.Name);
            }
            if (entryComboBox.Items.Count > 0) {
                this.selectedEntry = this.catalogue.Entries[0];
                SetSelectedEntry();
            }
        }

        private void entryComboBox_SelectedIndexChanged(object sender, System.EventArgs e)
        {
            if (entryComboBox.SelectedIndex >= 0) {
                // We give the client a copy to detach this entry from the actual catalogue.
                // The add button will need to be pressed before we add or update the catalogue.
                this.selectedEntry = this.catalogue.Entries[entryComboBox.SelectedIndex].Clone() as TslCatalogueEntry;
                OnSelectedEntryChanged();
            }
            deleteButton.Enabled = entryComboBox.SelectedIndex >= 0;
        }

        protected void OnSelectedEntryChanged()
        {
            if (SelectedEntryChanged != null) {
                SelectedEntryChanged(this, new EventArgs());
            }
        }

        private void addButton_Click(object sender, EventArgs e)
        {
            // We need to clone the selected entry regardless. If it's a new one we need to create the copy
            // and if an existing one we need to detach it so we are not directly updating the catalogue.
            TslCatalogueEntry newEntry = this.selectedEntry.Clone() as TslCatalogueEntry;

            // If the entry name exists then replace existing entry otherwise add as new entry.
            TslCatalogueEntry entry = this.catalogue.Entries.Find(c => c.Name.Equals(entryComboBox.Text, StringComparison.CurrentCultureIgnoreCase));
            if (entry == null) {
                newEntry.Name = entryComboBox.Text;
                this.catalogue.Entries.Add(newEntry);
            }
            else {
                int index = this.catalogue.Entries.IndexOf(entry);
                this.catalogue.Entries[index] = newEntry;
            }

            this.catalogue.Save();

            entryComboBox.Items.Add(newEntry.Name);
        }

        private void entryComboBox_TextChanged(object sender, EventArgs e)
        {
            addButton.Enabled = entryComboBox.Text.Trim() != string.Empty && this.selectedEntry != null;
        }

        private void deleteButton_Click(object sender, EventArgs e)
        {
            if (MessageBox.Show("|Are you sure you want to delete the catalogue entry?|", "hsbCAD", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes) {
                this.catalogue.Entries.RemoveAt(entryComboBox.SelectedIndex);
                this.catalogue.Save();
            }
        }
    }
}
