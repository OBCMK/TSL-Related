using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Windows.Forms;
using hsbSoft.Applications.Localisation;
using hsbSoft.Collections;
using hsbNET;
using hsbSoft.Cad.Model;
using hsbSoft.Tsl.Baufritz;

namespace hsbSoft.Tsl.Baufritz
{
    public partial class PropertiesForm : Form
    {
        public Button btnProperty;
        private hsbNET.hsbImageViewer imageViewer;
        private TslCatalogue catalogue;

        public PropertiesForm()
        {
            InitializeComponent();
            this.Translate();

            // Populate the Image Viewer with images and descriptions.
            InitialiseImageViewer();

            // Load the required catalogue.
            LoadCatalogue("BF-Elektroinstallation");
        }

        private void PropertiesForm_Load(object sender, EventArgs e)
        {
            this.button1.Image = btnProperty.Image;
            this.button1.Tag = btnProperty.Tag;

            HsbMap map = this.button1.Tag as HsbMap;
            String entryName = "Vorgabe";// "|_Default|";
            if (map.ContainsKey("defaultEntry"))
            {
                entryName= map.GetString("defaultEntry");
            }

            // If the entry name exists select it
            TslCatalogueEntry entry = this.catalogue.Entries.Find(c => c.Name.Equals(entryName, StringComparison.CurrentCultureIgnoreCase));
            if (entry != null)
            {
                tslCataloguePrompt1.SelectedEntry = entry;
            }
            else
            {
                entry = this.catalogue.Entries.Find(c => c.Name.Equals("Vorgabe", StringComparison.CurrentCultureIgnoreCase));
                if (entry != null)
                {
                    tslCataloguePrompt1.SelectedEntry = entry;
                    if (map.ContainsKey("Name")) groupBox2.Text = map.GetString("Name");
                }
                else
                {

                    if (map.ContainsKey("Name")) groupBox2.Text = map.GetString("Name");
                    if (map.ContainsKey("Depth")) tbDepth.Text = map.GetDouble("Depth").ToString();
                    if (map.ContainsKey("Diameter")) tbDiameter.Text = map.GetDouble("Diameter").ToString();
                    if (map.ContainsKey("Scalefactor")) tbScalefactor.Text = map.GetDouble("Scalefactor").ToString();
                    if (map.ContainsKey("Textheight")) tbTextheight.Text = map.GetDouble("Textheight").ToString();
                    if (map.ContainsKey("Toolindex")) tbToolindex.Text = map.GetInt("Toolindex").ToString();
                    if (map.ContainsKey("Vacuum")) checkBoxVacuum.Checked = Convert.ToBoolean(map.GetInt("Vacuum"));
                }  
            }             
        }

        private void okButton_Click(object sender, EventArgs e)
        {


            // write properties to map
            HsbMap map = this.button1.Tag as HsbMap;
            if (tbDepth.Text != "") map.SetAddDouble("Depth", Convert.ToDouble(tbDepth.Text));
            if (tbDiameter.Text != "") map.SetAddDouble("Diameter", Convert.ToDouble(tbDiameter.Text));
            if (tbScalefactor.Text != "") map.SetAddDouble("Scalefactor", Convert.ToDouble(tbScalefactor.Text));
            if (tbTextheight.Text != "") map.SetAddDouble("Textheight", Convert.ToDouble(tbTextheight.Text));
            if (tbToolindex.Text != "") map.SetAddInt("Toolindex", Convert.ToInt32(tbToolindex.Text));
            map.SetAddInt("Vacuum", Convert.ToInt32(checkBoxVacuum.Checked));
            map.SetAddString("defaultEntry", tslCataloguePrompt1.SelectedEntry.Name.ToString());

            btnProperty.Tag = map;

            this.Close();
        }

        private void cancelButton_Click(object sender, EventArgs e)
        {
            this.Close();
        }

        void tslCataloguePrompt1_SelectedEntryChanged(object sender, EventArgs e)
        {
            if (tslCataloguePrompt1.SelectedEntry != null)
            {
                labelCatalogue.Text = tslCataloguePrompt1.SelectedEntry.Name;
                TslCatalogueEntry entry = tslCataloguePrompt1.SelectedEntry;
                var thisProperty = entry.GetDoubleProperty(0);
                if (thisProperty != null) tbScalefactor.Text = entry.GetDoubleProperty(0).Value.ToString();// scale 
                thisProperty = entry.GetDoubleProperty(1);
                if (thisProperty != null) tbTextheight.Text = entry.GetDoubleProperty(1).Value.ToString();// textheight
                thisProperty = entry.GetDoubleProperty(2);
                if (thisProperty != null) tbDiameter.Text = entry.GetDoubleProperty(2).Value.ToString();// diameter                                  
                thisProperty = entry.GetDoubleProperty(3);
                if (thisProperty != null) tbDepth.Text = entry.GetDoubleProperty(3).Value.ToString();// depth  

                groupBox2.Text = entry.GetStringProperty(0).Value.ToString();
                // vacuum, default turned on
                var stringProperty = entry.GetStringProperty(1);
                checkBoxVacuum.Checked = true;
                if (stringProperty != null && entry.GetStringProperty(1).Value.ToString() == "|Off|") checkBoxVacuum.Checked = false;// vacuum

                var intProperty = entry.GetIntegerProperty(0);
                if (intProperty != null) tbColor.Text = entry.GetIntegerProperty(0).Value.ToString();// color
                intProperty = entry.GetIntegerProperty(2);
                if (intProperty != null) tbToolindex.Text = entry.GetIntegerProperty(2).Value.ToString();// toolindex
 
            }
        }
        private void LoadCatalogue(string tslName)
        {
            this.catalogue = hsbSoft.Cad.Model.TslCatalogue.LoadCatalogue(tslName);
            tslCataloguePrompt1.Catalogue = this.catalogue;


        }
        #region Initialise Image Viewer
        private void InitialiseImageViewer()
        {
            this.imageViewer = new hsbImageViewer();
            this.tableLayoutPanel1.Controls.Add(this.imageViewer,1, 0);
            this.imageViewer.Dock = DockStyle.Fill;
            this.imageViewer.TranslatorEngineUsed = hsbImageViewer.TranslatorEngine.TranslatorForSupportTool;

            this.imageViewer.ImagesCollection.Add(new HsbImage() { HSBImage = hsbSoft.Tsl.Baufritz.Properties.Resources.BF_Elektroinstallation, ImageDescription = "|Electra Installation|" });
        }

        #endregion

        private void tbColor_DoubleClick(object sender, EventArgs e)
        {
            colorDialog1.Color = AutoCadColor.FromAci(Convert.ToInt32(tbColor.Text));
            colorDialog1.ShowDialog();
            tbColor.Text=AutoCadColor.ToAci(colorDialog1.Color).ToString();
        }
        private void tbScalefactor_Leave(object sender, EventArgs e)
        {
            tslCataloguePrompt1.SelectedEntry.GetDoubleProperty(0).Value = Convert.ToDouble(tbScalefactor.Text);
        }
        private void tbTextheight_Leave(object sender, EventArgs e)
        {
            tslCataloguePrompt1.SelectedEntry.GetDoubleProperty(1).Value = Convert.ToDouble(tbTextheight.Text);
        }
        private void tbDiameter_Leave(object sender, EventArgs e)
        {
            var doubleProperty = tslCataloguePrompt1.SelectedEntry.GetDoubleProperty(2);
            if (doubleProperty != null)
                doubleProperty.Value = Convert.ToDouble(tbDiameter.Text);
        }
        private void tbDepth_Leave(object sender, EventArgs e)
        {
            var doubleProperty = tslCataloguePrompt1.SelectedEntry.GetDoubleProperty(3);
            if (doubleProperty!=null)
                doubleProperty.Value = Convert.ToDouble(tbDepth.Text);
        }

        private void tbColor_Leave(object sender, EventArgs e)
        {
            tslCataloguePrompt1.SelectedEntry.GetIntegerProperty(0).Value = Convert.ToDouble(tbColor.Text);
        }
        private void tbToolindex_Leave(object sender, EventArgs e)
        {
            var intProperty = tslCataloguePrompt1.SelectedEntry.GetIntegerProperty(2);
            if (intProperty != null)
                intProperty.Value = Convert.ToInt32(tbToolindex.Text);
        }

        private void checkBoxVacuum_CheckedChanged(object sender, EventArgs e)
        {
            if (checkBoxVacuum.Checked)
                tslCataloguePrompt1.SelectedEntry.GetStringProperty(1).Value = "|On|";
            else
                tslCataloguePrompt1.SelectedEntry.GetStringProperty(1).Value = "|Off|";   
        }
    }
}
