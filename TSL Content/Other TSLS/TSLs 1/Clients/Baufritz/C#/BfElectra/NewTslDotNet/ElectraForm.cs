namespace hsbSoft.Tsl.Baufritz
{
    using System;
    using System.Windows.Forms;
    using System.IO;

    using Properties;

    using hsbUtils;
    using hsbNET;
    using hsbSoft.Cad.Model;
    using hsbSoft.Applications.Localisation;
    using hsbSoft.Collections;
    using hsbSoft.Formatters;
    using hsbSoft.Geometry;
    using hsbSoft.Drawing;
    using hsbSoft.Drawing.Gdi;
    using System.Drawing;
    using hsbSoft.Tsl.Baufritz;

    public partial class ElectraForm : Form
    {
        private hsbImageViewer imageViewer;
        private TslCatalogue catalogue;
        public HsbMap symbolRecords;
        private HsbMap LastSymbol;
        public HsbMap SelectedSymbols;
        private Bitmap bmp;
        private Graphics graphBMP;
        private RadioButton[] Radios;
        private Button[] Btns;


        public ElectraForm()
        {
            InitializeComponent();

            tslCataloguePrompt1.SelectedEntryChanged += tslCataloguePrompt2_SelectedEntryChanged;

            // Translate the Form controls.
            // ITranslate implementation is supplied by hsbCAD but translation strings
            // must be in one of the following files:
            // HSB_LANGUAGE_ARX.map (in language dependent folder)
            // HSB_LANGUAGE_MCR.map (in language dependent folder)
            // HSB_LANGUAGE.map (in Bonus folder)
            // HSB_LANGUAGE.map (in Custom folder)
            this.Translate();

            // Populate the Image Viewer with images and descriptions.
            //InitialiseImageViewer();

            // Load the required catalogue.
            LoadCatalogue("BF-Kabelkanal");
        }

        void tslCataloguePrompt2_SelectedEntryChanged(object sender, EventArgs e)
        {
            if (tslCataloguePrompt2.SelectedEntry != null) {
                TslCatalogueEntry entry = tslCataloguePrompt2.SelectedEntry;
                tbHeight.Text = entry.GetDoubleProperty(0).Value.ToString();
                tbOffsetInstallations.Text = entry.GetDoubleProperty(1).Value.ToString();
                tbDepthWirechase.Text= entry.GetDoubleProperty(2).Value.ToString();
                tbWidthWirechase.Text = entry.GetDoubleProperty(3).Value.ToString();
                tbScale.Text = entry.GetDoubleProperty(4).Value.ToString();
                tbTextheight.Text = entry.GetDoubleProperty(5).Value.ToString();

                
                comboZone.Text = entry.GetIntegerProperty(1).Value.ToString();
                comboWirechaseZone.Text=entry.GetIntegerProperty(2).Value.ToString();
                tbToolingindex.Text = entry.GetIntegerProperty(3).Value.ToString();
                tbColor.Text = entry.GetIntegerProperty(4).Value.ToString();

                // alignment
                if (entry.GetStringProperty(0).Value.ToString() == "|Vertical|")
                {
                    radioVertical.Checked = true;
                }
                else
                {
                    radioVertical.Checked = false;
                }
                comboWirechaseMilling.Text = entry.GetStringProperty(1).Value.ToString();
                comboDimstyle.Text = entry.GetStringProperty(2).Value.ToString();
            }
        }

        private void LoadCatalogue(string tslName)
        {
            this.catalogue = TslCatalogue.LoadCatalogue(tslName);
            tslCataloguePrompt2.Catalogue = this.catalogue;
        }

        #region Initialise Image Viewer

        private void InitialiseImageViewer()
        {
            this.imageViewer = new hsbImageViewer();
            this.tableLayoutPanel1.Controls.Add(this.imageViewer, 1, 0);
            this.imageViewer.Dock = DockStyle.Fill;
            this.imageViewer.TranslatorEngineUsed = hsbImageViewer.TranslatorEngine.TranslatorForSupportTool;
            this.imageViewer.ImagesCollection.Add(new HsbImage() { HSBImage = Resources.Automatic_4, ImageDescription = "Text for Automatic_4" });
        }

        #endregion

        private void okButton_Click(object sender, EventArgs e)
        {
            SelectedSymbols = new HsbMap();

        // write the data of each installation coming from the buttons
            foreach(Button btn in Btns)
            {
                if (btn.Image == null) continue;
                HsbMap map = btn.Tag as HsbMap;
                SelectedSymbols.SetAddMap("Installation_" + btn.TabIndex, map);
            }

        // write lastInserted of the wireChase catalog
            TslCatalogueEntry entry = this.catalogue.Entries.Find(c => c.Name.Equals("_Letzte", StringComparison.CurrentCultureIgnoreCase));
            if (entry != null)
            {
            // double
                entry.GetDoubleProperty(0).Value = tbHeight.Text.ToString();
                entry.GetDoubleProperty(1).Value = tbOffsetInstallations.Text.ToString();
                entry.GetDoubleProperty(2).Value = tbDepthWirechase.Text.ToString();
                entry.GetDoubleProperty(3).Value = tbWidthWirechase.Text.ToString();
                entry.GetDoubleProperty(4).Value = tbScale.Text.ToString();
                entry.GetDoubleProperty(5).Value = tbTextheight.Text.ToString();

            // ints
                //reference index
                for (int i = 0; i < 5;i++)
                    if (Radios[i].Checked)
                    {
                        entry.GetIntegerProperty(0).Value = i;
                        break;
                    }
                entry.GetIntegerProperty(1).Value = Convert.ToInt32(comboZone.Text.ToString());
                entry.GetIntegerProperty(2).Value = Convert.ToInt32(comboWirechaseZone.Text.ToString());
                entry.GetIntegerProperty(3).Value = Convert.ToInt32(tbToolingindex.Text.ToString());
                entry.GetIntegerProperty(4).Value = Convert.ToInt32(tbColor.Text.ToString());

            // strings
                // alignment
                if (radioVertical.Checked)
                    entry.GetStringProperty(0).Value = "|Vertical|";
                else
                    entry.GetStringProperty(0).Value = "|Left|";
                entry.GetStringProperty(1).Value = comboWirechaseMilling.Text.ToString();//Wirechase milling
                entry.GetStringProperty(2).Value = comboDimstyle.Text.ToString();//Dimstyle

                this.catalogue.Save();
            }

 
            this.Close();
        }

        private void cancelButton_Click(object sender, EventArgs e)
        {
            this.Close();
        }

        private void radioButton_CheckedChanged(object sender, EventArgs e)
        {
            //RadioButton radio = sender as RadioButton;
            //radio.ImageList = imageList1;
            //radio.ImageIndex = -1;
            //if (radio.Checked)
            //{
            //    if (radioHorizontal.Checked)
            //    {
            //        radio.ImageIndex = 1;
            //        //radio.TextImageRelation = TextImageRelation.ImageAboveText;
            //        //radio.Text = "";
            //        //radio.CheckAlign = ContentAlignment.BottomCenter;
            //    }
            //    else
            //        radio.ImageIndex = 0;
            //}
        }

        private void radioVerticalHorizontal_CheckedChanged(object sender, EventArgs e)
        {
            // align the horizontal/vertical group and show/hide the vertical/horizontal installation
            RadioButton radio = sender as RadioButton;
            if (radio.Name.ToString() == "radioHorizontal" && radio.Checked)
                TransformTLP(tlp3, 1);
            else if (radio.Checked)
                TransformTLP(tlp3, 0); 
        }

        private void TransformTLP(TableLayoutPanel tlp,int VertHor)
        {
            TableLayoutPanelCellPosition PosTo = new TableLayoutPanelCellPosition();

            // shift radios and buttons
            for (int i = 0; i < 5;i++)
            {
                int[] RC = { 5,i};
                // shift radios
                if (VertHor == 1)  RC=SwapInt(RC);
                PosTo.Row = RC[0];
                PosTo.Column = RC[1];
                tlp.SetCellPosition(Radios[i], PosTo);

                // transform buttons
                RC[0] = i;
                RC[1] = 0;
                if (VertHor == 1) RC = SwapInt(RC);
                PosTo.Row = RC[0];
                PosTo.Column = RC[1];
                tlp.SetCellPosition(Btns[i], PosTo);

                // transform radios
                RC[0] = i;
                RC[1] = 1;
                if (VertHor == 1) RC = SwapInt(RC);
                PosTo.Row = RC[0];
                PosTo.Column = RC[1];
                tlp.SetCellPosition(Radios[i], PosTo);

                // allign radios
                if (VertHor == 1)
                {
                    Radios[i].Anchor = (AnchorStyles.Bottom | AnchorStyles.Top);
                    Radios[i].CheckAlign = ContentAlignment.TopCenter;
                    Radios[i].TextImageRelation = TextImageRelation.ImageBeforeText;
                }
                else
                {
                    Radios[i].Anchor = (AnchorStyles.Left | AnchorStyles.Right);
                    Radios[i].CheckAlign = ContentAlignment.MiddleLeft;
                    Radios[i].TextImageRelation = TextImageRelation.ImageAboveText;
                }
                // set image
                if (Radios[i].Checked)
                {
                    Radios[i].ImageList = imageList1;
                    //Radios[i].ImageIndex = VertHor;
                }

            }
            //tlp.GrowStyle = TableLayoutPanelGrowStyle.FixedSize;
        }
        private int[] SwapInt(int[] RowColumn)
        {
            int n = RowColumn[0];
            RowColumn[0] = RowColumn[1];
            RowColumn[1] = n;
            return RowColumn;
        }

        private void LoadSymbols(HsbMap symbols)
        //private void button1_Click_1(object sender, EventArgs e)
        {
            try
            {
                foreach (HsbMap symbol in symbols)
                {
                    String name = symbol.GetString("Name");
                    Vector3d vx = symbol.GetVector3d("vx");
                    Vector3d vy = symbol.GetVector3d("vy");
                    Vector3d vz = symbol.GetVector3d("vz");
                    Point3d ptOrg = symbol.GetPoint3d("ptOrg");
                    //double diameter = 0;
                    //if (symbol.ContainsKey("Diameter"))
                    //    symbol.GetDouble("Diameter");

                    //double depth = 0;
                    //if (symbol.ContainsKey("depth"))
                    //    symbol.GetDouble("Depth");



                    // get the extents of the symbol
                    double dXMin = 0, dYMin = 0, dXMax = 0, dYMax = 0;
                    for (int i = 0; i < symbol.Count; i++)
                        if (symbol.ContainsKey("PLine" + i))
                        {
                            HsbMap pline = symbol.GetMap("PLine" + i);
                            PLine pl = pline.GetPLine("pl" + i);
                            Point3dCollection pts = pl.VertexPoints(true);
                            foreach (Point3d pt in pts)
                            {
                                double dX = 0, dY = 0;
                                dX = vx.DotProduct(pt - ptOrg);
                                dY = vy.DotProduct(pt - ptOrg);
                                if (dX < dXMin) dXMin = dX;
                                if (dX > dXMax) dXMax = dX;
                                if (dY < dYMin) dYMin = dY;
                                if (dY > dYMax) dYMax = dY;
                            }
                        }

                    int bitMapSize = 40;
                    double size = dXMax;
                    if (size < dYMax) size = dYMax;

                    CoordSys align = CoordSys.NewAlignCoordSys(ptOrg, vx * 1.1, vy * 1.1, vz * 1.1,
                           Point3d.WorldOrigin, Vector3d.WorldX, Vector3d.WorldY, Vector3d.WorldZ);


                    // declare the pen and the bmp
                    Pen pen = new Pen(Color.Black, (float)1.6);
                    bmp = new Bitmap(bitMapSize, bitMapSize);
                    graphBMP = Graphics.FromImage(bmp);

                    for (int i = 0; i < symbol.Count; i++)
                        if (symbol.ContainsKey("PLine" + i))
                        {
                            HsbMap pline = symbol.GetMap("PLine" + i);
                            int color = pline.GetInt("Color");
                            PLine pl = pline.GetPLine("pl" + i);
                            pl.TransformBy(align);
                            pl.TransformBy(Vector3d.WorldX * size + Vector3d.WorldY * size);
                            // build straight segments
                            pl.ConvertToLineApprox(1, 20);

                            // loop points and draw
                            Point3dCollection pts = pl.VertexPoints(false);
                            for (int p = 0; p < pts.Count - 1; p++)
                            {
                                float x = (float)pts[p].X;
                                float y = (float)pts[p].Y;
                                float x1 = (float)pts[p + 1].X;
                                float y1 = (float)pts[p + 1].Y;
                                PointF[] ptf = { new PointF(x, y), new PointF(x1, y1) };
                                graphBMP.DrawLines(pen, ptf);
                            }
                        }
                    this.imageListSymbols.Images.Add(name,bmp);
                    this.listView1.Items.Add(name, this.imageListSymbols.Images.Count - 1);
                    ListViewItem lvItem = this.listView1.FindItemWithText(name);
                    lvItem.Tag = symbol;
                }
            }
            catch
            {
                MessageBox.Show("|Invalid Symbol Library|");
            }
            //symbolRecords = new HsbMap("C:\\hsbCompany\\TSL\\hsbSymbolRecords.xml", FormatterEngineType.Xml);
            //string catRef = "BF-ELEKTROINSTALLATION";
            //HsbMap symbols = symbolRecords.GetMap(catRef);


        }
        private void listView1_ItemDrag(object sender, ItemDragEventArgs e)
        {
            ListView listview = (ListView)sender;
            ListViewItem[] items = new ListViewItem[listview.SelectedItems.Count];
            ListViewItem item = new ListViewItem();
            if (listview.SelectedItems.Count > 0)
            {
                item = listview.SelectedItems[0];
                LastSymbol = item.Tag as HsbMap;
            }
            else
                return;
            //for (int i = 0; i < listview.SelectedItems.Count; i++)
            //    items[i] = listview.SelectedItems[i];
            // myTag = items[0].Text;
            listview.DoDragDrop(item.ImageIndex.ToString(), DragDropEffects.Copy);

        }
        private void listView1_DragEnter(object sender, DragEventArgs e)
        {
            if (e.Data.GetDataPresent(DataFormats.Text))
                e.Effect = DragDropEffects.Copy;
            else
                e.Effect = DragDropEffects.None;
        }
        private void button_DragEnter(object sender, DragEventArgs e)
        {
            Button myButton = (Button)sender;
            //if (myButton.Tag != null && myTag == "unknown")
            //    myTag = myButton.Tag.ToString();
            if (e.Data.GetDataPresent(DataFormats.Text))
                e.Effect = DragDropEffects.Copy;
            else if (e.Data.GetDataPresent(DataFormats.Bitmap))
                if ((e.KeyState & 8) == 8)// ctrl pressed
                    e.Effect = DragDropEffects.Copy;
                else // only left mouse button
                {
                    e.Effect = DragDropEffects.Move;
                }
            else
                e.Effect = DragDropEffects.None;
        }
        private void button_DragOver(object sender, DragEventArgs e)
        {
            Button myButton = (Button)sender;
            myButton.BackColor = Color.OrangeRed;
            //myButton.BackColor = Color.OrangeRed;
        }
        private void button_DragLeave(object sender, EventArgs e)
        {
            Button myButton = (Button)sender;
            //if (myButton.Image != null)
                myButton.BackColor = Color.White;
            //else
            //    myButton.BackColor = SystemColors.Control;
        }
        private void button_DragDrop(object sender, DragEventArgs e)
        {
            //// compose a defaultCatalog entry name if not set
            //String catalogDefaultName ="";
            //if (LastSymbol.Contains("defaultEntry")==1)
            //    catalogDefaultName = LastSymbol.GetString("defaultEntry");
            //else
            //{
            //    catalogDefaultName = "|Default|" + "_" + LastSymbol.GetString("Name");
            //    LastSymbol.SetAddString("defaultEntry", catalogDefaultName);
            //}

            //e.Effect.GetType()
            Button myButton = (Button)sender;
            if (e.Data.GetDataPresent(DataFormats.Text))
            {
                myButton.Image = imageListSymbols.Images[Convert.ToInt32(e.Data.GetData(DataFormats.Text))];
                myButton.Text = "";
                myButton.Tag = LastSymbol;
            }
            else if (e.Data.GetDataPresent(DataFormats.Bitmap))
            {
                myButton.Image = (Image)e.Data.GetData(DataFormats.Bitmap);
                myButton.Text = "";
                myButton.Tag = LastSymbol;
            }
            myButton.ImageAlign = System.Drawing.ContentAlignment.MiddleCenter;
            myButton.BackColor = Color.White;
            myButton.FlatStyle = FlatStyle.Standard;
            //myButton.Tag = myTag;
            //reset the global variable ToolBar 'unknown'
            //myTag = "unknown";
        }
        private void button_MouseClick(object sender, MouseEventArgs e)
        {
            Button myButton = (Button)sender;
            if (e.Button == MouseButtons.Left)
            {
                if (myButton.Image != null)
                    myButton.DoDragDrop(myButton.Image, DragDropEffects.Copy |
                        DragDropEffects.Move);
                //myButton.DoDragDrop(myButton.Tag, DragDropEffects.Copy);
            }
            
            else if (e.Button == MouseButtons.Right)
            {
                ;
            }
        }
        private void button_MouseDown(object sender, MouseEventArgs e)
        {
            Button myButton = (Button)sender;
            if (e.Button == MouseButtons.Left)
            {
                if (myButton.Image != null)
                {
                    myButton.DoDragDrop(myButton.Image, DragDropEffects.Copy |
                        DragDropEffects.Move);
                    LastSymbol = myButton.Tag as HsbMap;
                }
                //myButton.DoDragDrop(myButton.Tag, DragDropEffects.Copy);
            }
            else if (e.Button == MouseButtons.Right)
            {
                //contextMenuStripButton.Show(myButton,e.Location);
                //myButton.BackColor = SystemColors.Control;
                //myButton.FlatStyle = FlatStyle.Flat;
                //myButton.Image = null;
                //myButton.Tag = null;
                LastSymbol = myButton.Tag as HsbMap;
            }
        }

        private void contextMenuStrip1_Opening(object sender, System.ComponentModel.CancelEventArgs e)
        {

            if (LastSymbol!=null && LastSymbol.ContainsKey("Diameter"))
                toolStripDiameter.Text = LastSymbol.GetDouble("Diameter").ToString();

        }

        private void contextPropDialog_Click(object sender, EventArgs e)
        {
            //Make sure the sender is a ToolStripMenuItem
            ToolStripMenuItem myItem = sender as ToolStripMenuItem;
            if (myItem != null)
            {
                //Get the ContextMenuString (owner of the ToolsStripMenuItem)
                ContextMenuStrip theStrip = myItem.Owner as ContextMenuStrip;
                if (theStrip != null)
                {
                    //The SourceControl is the control that opened the contextmenustrip.
                    //In my case it could be a button
                    Button linkButton = theStrip.SourceControl as Button;
                    if (linkButton == null)
                        MessageBox.Show("Invalid item selected.", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    else if (linkButton.Tag!=null)
                    {
                        using (PropertiesForm formProps = new PropertiesForm())
                        {
                            formProps.btnProperty=linkButton;
                            
                            //formProps.btnProperty.Image = linkButton.Image;
                            formProps.ShowDialog();
                            linkButton = formProps.btnProperty;
                        }
                    }
                }
            }
        }
        private void contextDelete_Click(object sender, EventArgs e)
        {
            //Make sure the sender is a ToolStripMenuItem
            ToolStripMenuItem myItem = sender as ToolStripMenuItem;
            if (myItem != null)
            {
                //Get the ContextMenuString (owner of the ToolsStripMenuItem)
                ContextMenuStrip theStrip = myItem.Owner as ContextMenuStrip;
                if (theStrip != null)
                {
                    //The SourceControl is the control that opened the contextmenustrip.
                    //In my case it could be a button
                    Button linkButton = theStrip.SourceControl as Button;
                    if (linkButton == null)
                        MessageBox.Show("Invalid item selected.", "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    else
                    {
                        linkButton.BackColor =Color.White;
                        //linkButton.FlatStyle = FlatStyle.Flat;
                        linkButton.Image = null;
                        linkButton.Tag = null;
                        linkButton.Text = "drag symbol in here";
                        linkButton.ForeColor =  SystemColors.ControlLight;
                    }
                }
            }
        }

        private void tslCataloguePrompt1_Load(object sender, EventArgs e)
        {

        }
        private void ElectraForm_Load(object sender, EventArgs e)
        {
            Radios = new RadioButton[] { this.radio1, this.radio2, this.radio3, this.radio4, this.radio5 };
            Btns = new Button[] { this.btn1, this.btn2, this.btn3, this.btn4, this.btn5 };

            // load the symbols from file
            string catRef = "BF-ELEKTROINSTALLATION";
            HsbMap map = symbolRecords.GetMap(catRef);
            LoadSymbols(map);

            catRef = "Properties";
            map = symbolRecords.GetMap(catRef);
            ReadCatalogValues("_Letzte");
            //LoadProperties(map);
        }
        private void ReadCatalogValues(String entryName)
        {
            // write lastInserted of the wireChase catalog
            TslCatalogueEntry entry = this.catalogue.Entries.Find(c => c.Name.Equals(entryName, StringComparison.CurrentCultureIgnoreCase));
            if (entry != null)
            {
                // double
                tbHeight.Text = entry.GetDoubleProperty(0).Value.ToString();
                tbOffsetInstallations.Text = entry.GetDoubleProperty(1).Value.ToString();
                tbDepthWirechase.Text=entry.GetDoubleProperty(2).Value.ToString();
                tbWidthWirechase.Text = entry.GetDoubleProperty(3).Value.ToString();
                tbScale.Text=entry.GetDoubleProperty(4).Value.ToString();
                tbTextheight.Text = entry.GetDoubleProperty(5).Value.ToString();

                // ints
                int refIndex = Convert.ToInt32(entry.GetIntegerProperty(0).Value);
                if (refIndex >= 0 && refIndex<5) Radios[refIndex].Checked=true;
                comboZone.Text = entry.GetIntegerProperty(1).Value.ToString();
                comboWirechaseZone.Text = entry.GetIntegerProperty(2).Value.ToString();
                tbToolingindex.Text=entry.GetIntegerProperty(3).Value.ToString();
                tbColor.Text = entry.GetIntegerProperty(4).Value.ToString();

                // strings
                // alignment
                if (entry.GetStringProperty(0).Value.ToString() == "|Vertical|")
                    radioVertical.Checked=true;
                else
                    radioHorizontal.Checked=true;
                comboWirechaseMilling.Text= entry.GetStringProperty(1).Value.ToString();//Wirechase milling
                comboDimstyle.Text=entry.GetStringProperty(2).Value.ToString();//Dimstyle

                // the single installations which were lately used will setup the initial
                for (int i = 0; i < 5; i++)
                {
                    var prop = entry.GetStringProperty(3+i);
                    if (prop != null)
                    {
                        String catalogEntryName = prop.Value.ToString();
                        InstallationCatalog2Button(catalogEntryName, Btns[i]);
                    }
                }
                //installation 1


            }
        }
        private bool InstallationCatalog2Button(String entryName, Button btn)
        {
            TslCatalogue catalogInstallation = TslCatalogue.LoadCatalogue("BF-ELEKTROINSTALLATION");
            TslCatalogueEntry entry = catalogInstallation.Entries.Find(c => c.Name.Equals(entryName, StringComparison.CurrentCultureIgnoreCase));
            if (entry != null)
            {
                HsbMap map = new HsbMap();
                // scale
                var dProp = entry.GetDoubleProperty(0);
                double d = 1;
                if (dProp != null) d = Convert.ToDouble(dProp.Value);
                map.SetAddDouble("Scalefactor", d);

                // textheight
                dProp = entry.GetDoubleProperty(1);
                d = 20;//tbTextheight.Text
                if (dProp != null) d = Convert.ToDouble(dProp.Value);
                map.SetAddDouble("Textheight", d);

                // diameter
                dProp = entry.GetDoubleProperty(2);
                d = 68;//tbDiameter.Text
                if (dProp != null) d = Convert.ToDouble(dProp.Value);
                map.SetAddDouble("Diameter", d);

                // depth
                dProp = entry.GetDoubleProperty(3);
                d = 50;//tbDepth.Text
                if (dProp != null) d = Convert.ToDouble(dProp.Value);
                map.SetAddDouble("Depth", d);

             // ints
                // color                
                var nProp = entry.GetIntegerProperty(0);
                int n = 3;
                if (nProp != null) n = Convert.ToInt32(nProp.Value);
                map.SetAddInt("Color", n);

                // zone
                nProp = entry.GetIntegerProperty(1);
                n = 1;
                if (nProp != null) n = Convert.ToInt32(nProp.Value);
                map.SetAddInt("Zone", n);

                // toolindex
                nProp = entry.GetIntegerProperty(2);
                n = 0;
                if (nProp != null) n = Convert.ToInt32(nProp.Value);
                map.SetAddInt("Toolindex", n);

             // strings
                // vacuum
                var sProp = entry.GetStringProperty(1);
                String s = "|On|";
                if (sProp != null) s = sProp.Value.ToString();
                map.SetAddString("Vacuum", s);

                // dimstyle
                sProp = entry.GetStringProperty(2);
                s = "BF 2.0";
                if (sProp != null) s = sProp.Value.ToString();
                map.SetAddString("Dimstyle", s);

                // name
                sProp = entry.GetStringProperty(0);
                s = "Err";
                if (sProp != null) s = sProp.Value.ToString();
                map.SetAddString("Name", s);

                // default entry name
                map.SetAddString("defaultEntry", entryName);
            // the image based on the name
                foreach (ListViewItem item in listView1.Items)
                {
                    if(item.Text.ToUpper()==s.ToUpper())
                    {
                        btn.ImageList = imageListSymbols;
                        btn.ImageIndex = item.ImageIndex;
                        btn.Text = "";
                        btn.Tag = map;
                        break;
                    }

                }
                if (btn.ImageIndex>-1)
                    return true;
                else
                    return false;
            }
            else
                return false;

            // write properties to map
            //HsbMap map = this.button1.Tag as HsbMap;

            //if (tbToolindex.Text != "") map.SetAddInt("Toolindex", Convert.ToInt32(tbToolindex.Text));
            //map.SetAddInt("Vacuum", Convert.ToInt32(checkBoxVacuum.Checked));
            //btnProperty.Tag = map;




            //groupBox2.Text = entry.GetStringProperty(0).Value.ToString();
            //// vacuum, default turned on
            //var stringProperty = entry.GetStringProperty(1);
            //checkBoxVacuum.Checked = true;
            //if (stringProperty != null && entry.GetStringProperty(1).Value.ToString() == "|Off|") checkBoxVacuum.Checked = false;// vacuum

            //var intProperty = entry.GetIntegerProperty(0);
            //if (intProperty != null) tbColor.Text = entry.GetIntegerProperty(0).Value.ToString();// color
            //intProperty = entry.GetIntegerProperty(2);
            //if (intProperty != null) tbToolindex.Text = entry.GetIntegerProperty(2).Value.ToString();// toolindex

        }
        private void LoadProperties(HsbMap properties)
        {
            //TextBox[] tbString = { };
            //TextBox[] tbDouble = { };
            //TextBox[] tbInt = { };

            // reference offset
            if (properties.ContainsKey("n0"))
            {
               // RadioButton[] Radios = { this.radio1, this.radio2, this.radio3, this.radio4, this.radio5 };
                Radios[properties.GetInt("n0")].Checked = true;
            }
            // INTEGERS
            // zone of installation
            if (properties.ContainsKey("n1"))
                comboZone.Text = properties.GetInt("n1").ToString();
            // zone of wirechase
            if (properties.ContainsKey("n2"))
                comboWirechaseZone.Text = properties.GetInt("n2").ToString();
            // tooling index of wirechase
            if (properties.ContainsKey("n3"))
                tbToolingindex.Text = properties.GetInt("n3").ToString();
            // color
            if (properties.ContainsKey("n4"))
                tbColor.Text = properties.GetInt("n4").ToString();


            // DOUBLES
            // height of installation
            if (properties.ContainsKey("d0")) tbHeight.Text = properties.GetDouble("d0").ToString();
            if (properties.ContainsKey("d1")) tbOffsetInstallations.Text = properties.GetDouble("d1").ToString();
            if (properties.ContainsKey("d2")) tbDepthWirechase.Text = properties.GetDouble("d2").ToString();
            if (properties.ContainsKey("d3")) tbWidthWirechase.Text = properties.GetDouble("d3").ToString();
            if (properties.ContainsKey("d4")) tbScale.Text = properties.GetDouble("d4").ToString();
            if (properties.ContainsKey("d5")) tbTextheight.Text = properties.GetDouble("d5").ToString();


            // STRINGS
            // alignment
            if (properties.ContainsKey("s0") && properties.ContainsKey("sAr0"))
            {
                HsbMap map = properties.GetMap("sAr0");
            }
            // wirechase milling
            resolvePropertyArray("s", 1, properties, comboWirechaseMilling);
            // dimstyle
            resolvePropertyArray("s", 2, properties, comboDimstyle);

        }


        private void resolvePropertyArray(String typeAbbreviation,int index, HsbMap resProperties, ComboBox combo)
        {
            String singleKey, arrayKey;
            singleKey = typeAbbreviation + index;
            arrayKey = typeAbbreviation + "Ar" + index;
            if (resProperties.ContainsKey(singleKey) && resProperties.ContainsKey(arrayKey))
            {
                HsbMap map = resProperties.GetMap(arrayKey);
                for (int i = 0; i < map.Count; i++)
                {
                    String s = map.GetString(i);
                    combo.Items.Add(s);
                    if (s == resProperties.GetString(singleKey)) combo.SelectedIndex = i;
                }
            }
        }

        private void tbColor_DoubleClick(object sender, EventArgs e)
        {
            colorDialog1.Color = AutoCadColor.FromAci(Convert.ToInt32(tbColor.Text));
            colorDialog1.ShowDialog();
            tbColor.Text=AutoCadColor.ToAci(colorDialog1.Color).ToString();
        }
    }
}
