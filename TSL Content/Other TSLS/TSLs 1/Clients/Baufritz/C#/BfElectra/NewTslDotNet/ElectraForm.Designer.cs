using hsbSoft.Tsl.Baufritz;
namespace hsbSoft.Tsl.Baufritz
{
    partial class ElectraForm
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null)) {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.components = new System.ComponentModel.Container();
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(ElectraForm));
            this.okButton = new System.Windows.Forms.Button();
            this.cancelButton = new System.Windows.Forms.Button();
            this.imageList1 = new System.Windows.Forms.ImageList(this.components);
            this.openFileDialog1 = new System.Windows.Forms.OpenFileDialog();
            this.contextMenuStrip1 = new System.Windows.Forms.ContextMenuStrip(this.components);
            this.contextPropDialog = new System.Windows.Forms.ToolStripMenuItem();
            this.contextDelete = new System.Windows.Forms.ToolStripMenuItem();
            this.toolStripDiameter = new System.Windows.Forms.ToolStripTextBox();
            this.tbOffsetInstallations = new System.Windows.Forms.TextBox();
            this.label4 = new System.Windows.Forms.Label();
            this.tbHeight = new System.Windows.Forms.TextBox();
            this.label5 = new System.Windows.Forms.Label();
            this.radioVertical = new System.Windows.Forms.RadioButton();
            this.radioHorizontal = new System.Windows.Forms.RadioButton();
            this.groupBox1 = new System.Windows.Forms.GroupBox();
            this.label14 = new System.Windows.Forms.Label();
            this.comboZone = new System.Windows.Forms.ComboBox();
            this.label11 = new System.Windows.Forms.Label();
            this.groupBox2 = new System.Windows.Forms.GroupBox();
            this.comboWirechaseMilling = new System.Windows.Forms.ComboBox();
            this.label10 = new System.Windows.Forms.Label();
            this.tbToolingindex = new System.Windows.Forms.TextBox();
            this.label9 = new System.Windows.Forms.Label();
            this.comboWirechaseZone = new System.Windows.Forms.ComboBox();
            this.label8 = new System.Windows.Forms.Label();
            this.tbWidthWirechase = new System.Windows.Forms.TextBox();
            this.label6 = new System.Windows.Forms.Label();
            this.label7 = new System.Windows.Forms.Label();
            this.tbDepthWirechase = new System.Windows.Forms.TextBox();
            this.groupBox3 = new System.Windows.Forms.GroupBox();
            this.tbScale = new System.Windows.Forms.TextBox();
            this.label2 = new System.Windows.Forms.Label();
            this.comboDimstyle = new System.Windows.Forms.ComboBox();
            this.label3 = new System.Windows.Forms.Label();
            this.tbTextheight = new System.Windows.Forms.TextBox();
            this.label12 = new System.Windows.Forms.Label();
            this.label13 = new System.Windows.Forms.Label();
            this.tbColor = new System.Windows.Forms.TextBox();
            this.label1 = new System.Windows.Forms.Label();
            this.tlp3 = new System.Windows.Forms.TableLayoutPanel();
            this.radio5 = new System.Windows.Forms.RadioButton();
            this.radio4 = new System.Windows.Forms.RadioButton();
            this.radio3 = new System.Windows.Forms.RadioButton();
            this.radio2 = new System.Windows.Forms.RadioButton();
            this.btn4 = new System.Windows.Forms.Button();
            this.btn1 = new System.Windows.Forms.Button();
            this.radio1 = new System.Windows.Forms.RadioButton();
            this.btn2 = new System.Windows.Forms.Button();
            this.btn3 = new System.Windows.Forms.Button();
            this.btn5 = new System.Windows.Forms.Button();
            this.tableLayoutPanel1 = new System.Windows.Forms.TableLayoutPanel();
            this.listView1 = new System.Windows.Forms.ListView();
            this.imageListSymbols = new System.Windows.Forms.ImageList(this.components);
            this.toolTip1 = new System.Windows.Forms.ToolTip(this.components);
            this.colorDialog1 = new System.Windows.Forms.ColorDialog();
            this.tslCataloguePrompt2 = new hsbSoft.Tsl.Baufritz.TslCataloguePrompt();
            this.tslCataloguePrompt1 = new hsbSoft.Tsl.Baufritz.TslCataloguePrompt();
            this.contextMenuStrip1.SuspendLayout();
            this.groupBox1.SuspendLayout();
            this.groupBox2.SuspendLayout();
            this.groupBox3.SuspendLayout();
            this.tlp3.SuspendLayout();
            this.tableLayoutPanel1.SuspendLayout();
            this.SuspendLayout();
            // 
            // okButton
            // 
            this.okButton.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.okButton.Location = new System.Drawing.Point(502, 511);
            this.okButton.Name = "okButton";
            this.okButton.Size = new System.Drawing.Size(75, 23);
            this.okButton.TabIndex = 1;
            this.okButton.Text = "|OK|";
            this.okButton.UseVisualStyleBackColor = true;
            this.okButton.Click += new System.EventHandler(this.okButton_Click);
            // 
            // cancelButton
            // 
            this.cancelButton.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.cancelButton.Location = new System.Drawing.Point(594, 511);
            this.cancelButton.Name = "cancelButton";
            this.cancelButton.Size = new System.Drawing.Size(75, 23);
            this.cancelButton.TabIndex = 2;
            this.cancelButton.Text = "|Cancel|";
            this.cancelButton.UseVisualStyleBackColor = true;
            this.cancelButton.Click += new System.EventHandler(this.cancelButton_Click);
            // 
            // imageList1
            // 
            this.imageList1.ImageStream = ((System.Windows.Forms.ImageListStreamer)(resources.GetObject("imageList1.ImageStream")));
            this.imageList1.TransparentColor = System.Drawing.Color.Transparent;
            this.imageList1.Images.SetKeyName(0, "DimVer.gif");
            this.imageList1.Images.SetKeyName(1, "DimHor.gif");
            // 
            // openFileDialog1
            // 
            this.openFileDialog1.FileName = "openFileDialog1";
            // 
            // contextMenuStrip1
            // 
            this.contextMenuStrip1.Items.AddRange(new System.Windows.Forms.ToolStripItem[] {
            this.contextPropDialog,
            this.contextDelete,
            this.toolStripDiameter});
            this.contextMenuStrip1.Name = "contextMenuStrip1";
            this.contextMenuStrip1.Size = new System.Drawing.Size(161, 75);
            this.contextMenuStrip1.Opening += new System.ComponentModel.CancelEventHandler(this.contextMenuStrip1_Opening);
            // 
            // contextPropDialog
            // 
            this.contextPropDialog.Name = "contextPropDialog";
            this.contextPropDialog.Size = new System.Drawing.Size(160, 22);
            this.contextPropDialog.Text = "|Properties|";
            this.contextPropDialog.Click += new System.EventHandler(this.contextPropDialog_Click);
            // 
            // contextDelete
            // 
            this.contextDelete.Name = "contextDelete";
            this.contextDelete.Size = new System.Drawing.Size(160, 22);
            this.contextDelete.Text = "|Delete|";
            this.contextDelete.Click += new System.EventHandler(this.contextDelete_Click);
            // 
            // toolStripDiameter
            // 
            this.toolStripDiameter.Name = "toolStripDiameter";
            this.toolStripDiameter.Size = new System.Drawing.Size(100, 25);
            // 
            // tbOffsetInstallations
            // 
            this.tbOffsetInstallations.Location = new System.Drawing.Point(109, 95);
            this.tbOffsetInstallations.Name = "tbOffsetInstallations";
            this.tbOffsetInstallations.Size = new System.Drawing.Size(97, 20);
            this.tbOffsetInstallations.TabIndex = 15;
            this.toolTip1.SetToolTip(this.tbOffsetInstallations, "|Distance between the Installations|");
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Location = new System.Drawing.Point(6, 102);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(97, 13);
            this.label4.TabIndex = 14;
            this.label4.Text = "|Distance between|";
            // 
            // tbHeight
            // 
            this.tbHeight.Location = new System.Drawing.Point(109, 69);
            this.tbHeight.Name = "tbHeight";
            this.tbHeight.Size = new System.Drawing.Size(97, 20);
            this.tbHeight.TabIndex = 13;
            this.toolTip1.SetToolTip(this.tbHeight, "|Elevation of the installation, relative to the vertical center of selected insta" +
                    "llation option|");
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.Location = new System.Drawing.Point(6, 76);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(55, 13);
            this.label5.TabIndex = 12;
            this.label5.Text = "|Elevation|";
            // 
            // radioVertical
            // 
            this.radioVertical.AutoSize = true;
            this.radioVertical.Location = new System.Drawing.Point(109, 40);
            this.radioVertical.Name = "radioVertical";
            this.radioVertical.Size = new System.Drawing.Size(60, 17);
            this.radioVertical.TabIndex = 16;
            this.radioVertical.Text = "Vertikal";
            this.radioVertical.UseVisualStyleBackColor = true;
            this.radioVertical.CheckedChanged += new System.EventHandler(this.radioVerticalHorizontal_CheckedChanged);
            // 
            // radioHorizontal
            // 
            this.radioHorizontal.AutoSize = true;
            this.radioHorizontal.Checked = true;
            this.radioHorizontal.Location = new System.Drawing.Point(109, 17);
            this.radioHorizontal.Name = "radioHorizontal";
            this.radioHorizontal.Size = new System.Drawing.Size(72, 17);
            this.radioHorizontal.TabIndex = 17;
            this.radioHorizontal.TabStop = true;
            this.radioHorizontal.Text = "Horizontal";
            this.radioHorizontal.UseVisualStyleBackColor = true;
            this.radioHorizontal.CheckedChanged += new System.EventHandler(this.radioVerticalHorizontal_CheckedChanged);
            // 
            // groupBox1
            // 
            this.groupBox1.Controls.Add(this.label14);
            this.groupBox1.Controls.Add(this.comboZone);
            this.groupBox1.Controls.Add(this.radioVertical);
            this.groupBox1.Controls.Add(this.label11);
            this.groupBox1.Controls.Add(this.radioHorizontal);
            this.groupBox1.Controls.Add(this.tbOffsetInstallations);
            this.groupBox1.Controls.Add(this.label4);
            this.groupBox1.Controls.Add(this.label5);
            this.groupBox1.Controls.Add(this.tbHeight);
            this.groupBox1.Location = new System.Drawing.Point(9, 9);
            this.groupBox1.Margin = new System.Windows.Forms.Padding(0);
            this.groupBox1.Name = "groupBox1";
            this.groupBox1.Size = new System.Drawing.Size(228, 167);
            this.groupBox1.TabIndex = 18;
            this.groupBox1.TabStop = false;
            // 
            // label14
            // 
            this.label14.AutoSize = true;
            this.label14.Location = new System.Drawing.Point(6, 21);
            this.label14.Name = "label14";
            this.label14.Size = new System.Drawing.Size(57, 13);
            this.label14.TabIndex = 20;
            this.label14.Text = "|Alignment|";
            // 
            // comboZone
            // 
            this.comboZone.FormattingEnabled = true;
            this.comboZone.Items.AddRange(new object[] {
            "-5",
            "-4",
            "-3",
            "-2",
            "-1",
            "0",
            "1",
            "2",
            "3",
            "4",
            "5"});
            this.comboZone.Location = new System.Drawing.Point(109, 121);
            this.comboZone.Name = "comboZone";
            this.comboZone.Size = new System.Drawing.Size(97, 21);
            this.comboZone.TabIndex = 19;
            // 
            // label11
            // 
            this.label11.AutoSize = true;
            this.label11.Location = new System.Drawing.Point(6, 129);
            this.label11.Name = "label11";
            this.label11.Size = new System.Drawing.Size(36, 13);
            this.label11.TabIndex = 18;
            this.label11.Text = "|Zone|";
            // 
            // groupBox2
            // 
            this.groupBox2.Controls.Add(this.comboWirechaseMilling);
            this.groupBox2.Controls.Add(this.label10);
            this.groupBox2.Controls.Add(this.tbToolingindex);
            this.groupBox2.Controls.Add(this.label9);
            this.groupBox2.Controls.Add(this.comboWirechaseZone);
            this.groupBox2.Controls.Add(this.label8);
            this.groupBox2.Controls.Add(this.tbWidthWirechase);
            this.groupBox2.Controls.Add(this.label6);
            this.groupBox2.Controls.Add(this.label7);
            this.groupBox2.Controls.Add(this.tbDepthWirechase);
            this.groupBox2.Location = new System.Drawing.Point(9, 179);
            this.groupBox2.Name = "groupBox2";
            this.groupBox2.Size = new System.Drawing.Size(228, 168);
            this.groupBox2.TabIndex = 19;
            this.groupBox2.TabStop = false;
            this.groupBox2.Text = "|Wirechase|";
            // 
            // comboWirechaseMilling
            // 
            this.comboWirechaseMilling.FormattingEnabled = true;
            this.comboWirechaseMilling.Location = new System.Drawing.Point(106, 19);
            this.comboWirechaseMilling.Name = "comboWirechaseMilling";
            this.comboWirechaseMilling.Size = new System.Drawing.Size(106, 21);
            this.comboWirechaseMilling.TabIndex = 21;
            // 
            // label10
            // 
            this.label10.AutoSize = true;
            this.label10.Location = new System.Drawing.Point(6, 22);
            this.label10.Name = "label10";
            this.label10.Size = new System.Drawing.Size(40, 13);
            this.label10.TabIndex = 20;
            this.label10.Text = "|Milling|";
            // 
            // tbToolingindex
            // 
            this.tbToolingindex.Location = new System.Drawing.Point(106, 125);
            this.tbToolingindex.Name = "tbToolingindex";
            this.tbToolingindex.Size = new System.Drawing.Size(106, 20);
            this.tbToolingindex.TabIndex = 19;
            // 
            // label9
            // 
            this.label9.AutoSize = true;
            this.label9.Location = new System.Drawing.Point(6, 128);
            this.label9.Name = "label9";
            this.label9.Size = new System.Drawing.Size(75, 13);
            this.label9.TabIndex = 18;
            this.label9.Text = "|Tooling Index|";
            // 
            // comboWirechaseZone
            // 
            this.comboWirechaseZone.FormattingEnabled = true;
            this.comboWirechaseZone.Items.AddRange(new object[] {
            "1",
            "2",
            "3",
            "4",
            "5"});
            this.comboWirechaseZone.Location = new System.Drawing.Point(106, 46);
            this.comboWirechaseZone.Name = "comboWirechaseZone";
            this.comboWirechaseZone.Size = new System.Drawing.Size(106, 21);
            this.comboWirechaseZone.TabIndex = 17;
            this.toolTip1.SetToolTip(this.comboWirechaseZone, "|Determining the zone|");
            // 
            // label8
            // 
            this.label8.AutoSize = true;
            this.label8.Location = new System.Drawing.Point(6, 49);
            this.label8.Name = "label8";
            this.label8.Size = new System.Drawing.Size(36, 13);
            this.label8.TabIndex = 16;
            this.label8.Text = "|Zone|";
            // 
            // tbWidthWirechase
            // 
            this.tbWidthWirechase.Location = new System.Drawing.Point(106, 99);
            this.tbWidthWirechase.Name = "tbWidthWirechase";
            this.tbWidthWirechase.Size = new System.Drawing.Size(106, 20);
            this.tbWidthWirechase.TabIndex = 15;
            // 
            // label6
            // 
            this.label6.AutoSize = true;
            this.label6.Location = new System.Drawing.Point(6, 102);
            this.label6.Name = "label6";
            this.label6.Size = new System.Drawing.Size(39, 13);
            this.label6.TabIndex = 14;
            this.label6.Text = "|Width|";
            // 
            // label7
            // 
            this.label7.AutoSize = true;
            this.label7.Location = new System.Drawing.Point(6, 76);
            this.label7.Name = "label7";
            this.label7.Size = new System.Drawing.Size(40, 13);
            this.label7.TabIndex = 12;
            this.label7.Text = "|Depth|";
            // 
            // tbDepthWirechase
            // 
            this.tbDepthWirechase.Location = new System.Drawing.Point(106, 73);
            this.tbDepthWirechase.Name = "tbDepthWirechase";
            this.tbDepthWirechase.Size = new System.Drawing.Size(106, 20);
            this.tbDepthWirechase.TabIndex = 13;
            // 
            // groupBox3
            // 
            this.groupBox3.Controls.Add(this.tbScale);
            this.groupBox3.Controls.Add(this.label2);
            this.groupBox3.Controls.Add(this.comboDimstyle);
            this.groupBox3.Controls.Add(this.label3);
            this.groupBox3.Controls.Add(this.tbTextheight);
            this.groupBox3.Controls.Add(this.label12);
            this.groupBox3.Controls.Add(this.label13);
            this.groupBox3.Controls.Add(this.tbColor);
            this.groupBox3.Location = new System.Drawing.Point(12, 353);
            this.groupBox3.Name = "groupBox3";
            this.groupBox3.Size = new System.Drawing.Size(228, 134);
            this.groupBox3.TabIndex = 20;
            this.groupBox3.TabStop = false;
            this.groupBox3.Text = "|Display|";
            // 
            // tbScale
            // 
            this.tbScale.Location = new System.Drawing.Point(106, 74);
            this.tbScale.Name = "tbScale";
            this.tbScale.Size = new System.Drawing.Size(106, 20);
            this.tbScale.TabIndex = 19;
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Location = new System.Drawing.Point(6, 24);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(50, 13);
            this.label2.TabIndex = 18;
            this.label2.Text = "|Dimstyle|";
            // 
            // comboDimstyle
            // 
            this.comboDimstyle.FormattingEnabled = true;
            this.comboDimstyle.Location = new System.Drawing.Point(106, 21);
            this.comboDimstyle.Name = "comboDimstyle";
            this.comboDimstyle.Size = new System.Drawing.Size(106, 21);
            this.comboDimstyle.TabIndex = 17;
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Location = new System.Drawing.Point(6, 77);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(68, 13);
            this.label3.TabIndex = 16;
            this.label3.Text = "|Scale factor|";
            // 
            // tbTextheight
            // 
            this.tbTextheight.Location = new System.Drawing.Point(106, 48);
            this.tbTextheight.Name = "tbTextheight";
            this.tbTextheight.Size = new System.Drawing.Size(106, 20);
            this.tbTextheight.TabIndex = 15;
            // 
            // label12
            // 
            this.label12.AutoSize = true;
            this.label12.Location = new System.Drawing.Point(6, 51);
            this.label12.Name = "label12";
            this.label12.Size = new System.Drawing.Size(66, 13);
            this.label12.TabIndex = 14;
            this.label12.Text = "|Text Height|";
            // 
            // label13
            // 
            this.label13.AutoSize = true;
            this.label13.Location = new System.Drawing.Point(6, 103);
            this.label13.Name = "label13";
            this.label13.Size = new System.Drawing.Size(35, 13);
            this.label13.TabIndex = 12;
            this.label13.Text = "|Color|";
            // 
            // tbColor
            // 
            this.tbColor.Location = new System.Drawing.Point(106, 100);
            this.tbColor.Name = "tbColor";
            this.tbColor.Size = new System.Drawing.Size(106, 20);
            this.tbColor.TabIndex = 13;
            this.tbColor.DoubleClick += new System.EventHandler(this.tbColor_DoubleClick);
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Location = new System.Drawing.Point(243, 450);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(35, 13);
            this.label1.TabIndex = 21;
            this.label1.Text = "label1";
            // 
            // tlp3
            // 
            this.tlp3.AutoSizeMode = System.Windows.Forms.AutoSizeMode.GrowAndShrink;
            this.tlp3.ColumnCount = 6;
            this.tlp3.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 44F));
            this.tlp3.Controls.Add(this.radio5, 4, 1);
            this.tlp3.Controls.Add(this.radio4, 3, 1);
            this.tlp3.Controls.Add(this.radio3, 2, 1);
            this.tlp3.Controls.Add(this.radio2, 1, 1);
            this.tlp3.Controls.Add(this.btn4, 3, 0);
            this.tlp3.Controls.Add(this.btn1, 0, 0);
            this.tlp3.Controls.Add(this.radio1, 0, 1);
            this.tlp3.Controls.Add(this.btn2, 1, 0);
            this.tlp3.Controls.Add(this.btn3, 2, 0);
            this.tlp3.Controls.Add(this.btn5, 4, 0);
            this.tlp3.GrowStyle = System.Windows.Forms.TableLayoutPanelGrowStyle.AddColumns;
            this.tlp3.Location = new System.Drawing.Point(243, 12);
            this.tlp3.Name = "tlp3";
            this.tlp3.RowCount = 6;
            this.tlp3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 50F));
            this.tlp3.Size = new System.Drawing.Size(271, 268);
            this.tlp3.TabIndex = 10;
            // 
            // radio5
            // 
            this.radio5.AutoSize = true;
            this.radio5.CheckAlign = System.Drawing.ContentAlignment.TopCenter;
            this.radio5.Dock = System.Windows.Forms.DockStyle.Fill;
            this.radio5.Location = new System.Drawing.Point(203, 53);
            this.radio5.Name = "radio5";
            this.radio5.Size = new System.Drawing.Size(44, 44);
            this.radio5.TabIndex = 9;
            this.radio5.TabStop = true;
            this.radio5.TextAlign = System.Drawing.ContentAlignment.MiddleCenter;
            this.radio5.TextImageRelation = System.Windows.Forms.TextImageRelation.ImageBeforeText;
            this.radio5.UseVisualStyleBackColor = true;
            this.radio5.CheckedChanged += new System.EventHandler(this.radioButton_CheckedChanged);
            // 
            // radio4
            // 
            this.radio4.AutoSize = true;
            this.radio4.CheckAlign = System.Drawing.ContentAlignment.TopCenter;
            this.radio4.Dock = System.Windows.Forms.DockStyle.Fill;
            this.radio4.Location = new System.Drawing.Point(153, 53);
            this.radio4.Name = "radio4";
            this.radio4.Size = new System.Drawing.Size(44, 44);
            this.radio4.TabIndex = 8;
            this.radio4.TabStop = true;
            this.radio4.TextAlign = System.Drawing.ContentAlignment.MiddleCenter;
            this.radio4.TextImageRelation = System.Windows.Forms.TextImageRelation.ImageBeforeText;
            this.radio4.UseVisualStyleBackColor = true;
            this.radio4.CheckedChanged += new System.EventHandler(this.radioButton_CheckedChanged);
            // 
            // radio3
            // 
            this.radio3.AutoSize = true;
            this.radio3.CheckAlign = System.Drawing.ContentAlignment.TopCenter;
            this.radio3.Checked = true;
            this.radio3.Dock = System.Windows.Forms.DockStyle.Fill;
            this.radio3.Location = new System.Drawing.Point(103, 53);
            this.radio3.Name = "radio3";
            this.radio3.Size = new System.Drawing.Size(44, 44);
            this.radio3.TabIndex = 7;
            this.radio3.TabStop = true;
            this.radio3.TextAlign = System.Drawing.ContentAlignment.BottomCenter;
            this.radio3.TextImageRelation = System.Windows.Forms.TextImageRelation.ImageBeforeText;
            this.radio3.UseVisualStyleBackColor = true;
            this.radio3.CheckedChanged += new System.EventHandler(this.radioButton_CheckedChanged);
            // 
            // radio2
            // 
            this.radio2.AutoSize = true;
            this.radio2.CheckAlign = System.Drawing.ContentAlignment.TopCenter;
            this.radio2.Dock = System.Windows.Forms.DockStyle.Fill;
            this.radio2.Location = new System.Drawing.Point(53, 53);
            this.radio2.Name = "radio2";
            this.radio2.Size = new System.Drawing.Size(44, 44);
            this.radio2.TabIndex = 6;
            this.radio2.TabStop = true;
            this.radio2.TextAlign = System.Drawing.ContentAlignment.MiddleCenter;
            this.radio2.TextImageRelation = System.Windows.Forms.TextImageRelation.ImageBeforeText;
            this.radio2.UseVisualStyleBackColor = true;
            this.radio2.CheckedChanged += new System.EventHandler(this.radioButton_CheckedChanged);
            // 
            // btn4
            // 
            this.btn4.AllowDrop = true;
            this.btn4.BackColor = System.Drawing.Color.White;
            this.btn4.ContextMenuStrip = this.contextMenuStrip1;
            this.btn4.Font = new System.Drawing.Font("Microsoft Sans Serif", 6.056075F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btn4.ForeColor = System.Drawing.SystemColors.ControlLight;
            this.btn4.Location = new System.Drawing.Point(153, 3);
            this.btn4.Name = "btn4";
            this.btn4.Size = new System.Drawing.Size(44, 44);
            this.btn4.TabIndex = 3;
            this.btn4.TabStop = false;
            this.btn4.Text = "drag symbol in here";
            this.btn4.UseVisualStyleBackColor = false;
            this.btn4.DragOver += new System.Windows.Forms.DragEventHandler(this.button_DragOver);
            this.btn4.DragDrop += new System.Windows.Forms.DragEventHandler(this.button_DragDrop);
            this.btn4.MouseClick += new System.Windows.Forms.MouseEventHandler(this.button_MouseClick);
            this.btn4.MouseDown += new System.Windows.Forms.MouseEventHandler(this.button_MouseDown);
            this.btn4.DragLeave += new System.EventHandler(this.button_DragLeave);
            this.btn4.DragEnter += new System.Windows.Forms.DragEventHandler(this.button_DragEnter);
            // 
            // btn1
            // 
            this.btn1.AllowDrop = true;
            this.btn1.BackColor = System.Drawing.Color.White;
            this.btn1.ContextMenuStrip = this.contextMenuStrip1;
            this.btn1.Dock = System.Windows.Forms.DockStyle.Fill;
            this.btn1.Font = new System.Drawing.Font("Microsoft Sans Serif", 6.056075F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btn1.ForeColor = System.Drawing.SystemColors.ControlLight;
            this.btn1.Location = new System.Drawing.Point(3, 3);
            this.btn1.Name = "btn1";
            this.btn1.Size = new System.Drawing.Size(44, 44);
            this.btn1.TabIndex = 0;
            this.btn1.TabStop = false;
            this.btn1.Text = "drag symbol in here";
            this.btn1.UseVisualStyleBackColor = false;
            this.btn1.DragOver += new System.Windows.Forms.DragEventHandler(this.button_DragOver);
            this.btn1.DragDrop += new System.Windows.Forms.DragEventHandler(this.button_DragDrop);
            this.btn1.MouseClick += new System.Windows.Forms.MouseEventHandler(this.button_MouseClick);
            this.btn1.MouseDown += new System.Windows.Forms.MouseEventHandler(this.button_MouseDown);
            this.btn1.DragLeave += new System.EventHandler(this.button_DragLeave);
            this.btn1.DragEnter += new System.Windows.Forms.DragEventHandler(this.button_DragEnter);
            // 
            // radio1
            // 
            this.radio1.AutoSize = true;
            this.radio1.CheckAlign = System.Drawing.ContentAlignment.TopCenter;
            this.radio1.Dock = System.Windows.Forms.DockStyle.Fill;
            this.radio1.Location = new System.Drawing.Point(3, 53);
            this.radio1.Name = "radio1";
            this.radio1.Size = new System.Drawing.Size(44, 44);
            this.radio1.TabIndex = 5;
            this.radio1.TabStop = true;
            this.radio1.TextAlign = System.Drawing.ContentAlignment.MiddleCenter;
            this.radio1.TextImageRelation = System.Windows.Forms.TextImageRelation.ImageBeforeText;
            this.radio1.UseVisualStyleBackColor = true;
            this.radio1.CheckedChanged += new System.EventHandler(this.radioButton_CheckedChanged);
            // 
            // btn2
            // 
            this.btn2.AllowDrop = true;
            this.btn2.BackColor = System.Drawing.Color.White;
            this.btn2.ContextMenuStrip = this.contextMenuStrip1;
            this.btn2.Font = new System.Drawing.Font("Microsoft Sans Serif", 6.056075F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btn2.ForeColor = System.Drawing.SystemColors.ControlLight;
            this.btn2.Location = new System.Drawing.Point(53, 3);
            this.btn2.Name = "btn2";
            this.btn2.Size = new System.Drawing.Size(44, 44);
            this.btn2.TabIndex = 1;
            this.btn2.TabStop = false;
            this.btn2.Text = "drag symbol in here";
            this.btn2.UseVisualStyleBackColor = false;
            this.btn2.DragOver += new System.Windows.Forms.DragEventHandler(this.button_DragOver);
            this.btn2.DragDrop += new System.Windows.Forms.DragEventHandler(this.button_DragDrop);
            this.btn2.MouseClick += new System.Windows.Forms.MouseEventHandler(this.button_MouseClick);
            this.btn2.MouseDown += new System.Windows.Forms.MouseEventHandler(this.button_MouseDown);
            this.btn2.DragLeave += new System.EventHandler(this.button_DragLeave);
            this.btn2.DragEnter += new System.Windows.Forms.DragEventHandler(this.button_DragEnter);
            // 
            // btn3
            // 
            this.btn3.AllowDrop = true;
            this.btn3.BackColor = System.Drawing.Color.White;
            this.btn3.ContextMenuStrip = this.contextMenuStrip1;
            this.btn3.Font = new System.Drawing.Font("Microsoft Sans Serif", 6.056075F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btn3.ForeColor = System.Drawing.SystemColors.ControlLight;
            this.btn3.Location = new System.Drawing.Point(103, 3);
            this.btn3.Name = "btn3";
            this.btn3.Size = new System.Drawing.Size(44, 44);
            this.btn3.TabIndex = 2;
            this.btn3.TabStop = false;
            this.btn3.Text = "drag symbol in here";
            this.btn3.UseVisualStyleBackColor = false;
            this.btn3.DragOver += new System.Windows.Forms.DragEventHandler(this.button_DragOver);
            this.btn3.DragDrop += new System.Windows.Forms.DragEventHandler(this.button_DragDrop);
            this.btn3.MouseClick += new System.Windows.Forms.MouseEventHandler(this.button_MouseClick);
            this.btn3.MouseDown += new System.Windows.Forms.MouseEventHandler(this.button_MouseDown);
            this.btn3.DragLeave += new System.EventHandler(this.button_DragLeave);
            this.btn3.DragEnter += new System.Windows.Forms.DragEventHandler(this.button_DragEnter);
            // 
            // btn5
            // 
            this.btn5.AllowDrop = true;
            this.btn5.BackColor = System.Drawing.Color.White;
            this.btn5.ContextMenuStrip = this.contextMenuStrip1;
            this.btn5.Font = new System.Drawing.Font("Microsoft Sans Serif", 6.056075F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btn5.ForeColor = System.Drawing.SystemColors.ControlLight;
            this.btn5.Location = new System.Drawing.Point(203, 3);
            this.btn5.Name = "btn5";
            this.btn5.Size = new System.Drawing.Size(44, 44);
            this.btn5.TabIndex = 4;
            this.btn5.TabStop = false;
            this.btn5.Text = "drag symbol in here";
            this.btn5.UseVisualStyleBackColor = false;
            this.btn5.DragOver += new System.Windows.Forms.DragEventHandler(this.button_DragOver);
            this.btn5.DragDrop += new System.Windows.Forms.DragEventHandler(this.button_DragDrop);
            this.btn5.MouseClick += new System.Windows.Forms.MouseEventHandler(this.button_MouseClick);
            this.btn5.MouseDown += new System.Windows.Forms.MouseEventHandler(this.button_MouseDown);
            this.btn5.DragLeave += new System.EventHandler(this.button_DragLeave);
            this.btn5.DragEnter += new System.Windows.Forms.DragEventHandler(this.button_DragEnter);
            // 
            // tableLayoutPanel1
            // 
            this.tableLayoutPanel1.ColumnCount = 1;
            this.tableLayoutPanel1.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel1.Controls.Add(this.tslCataloguePrompt2, 0, 1);
            this.tableLayoutPanel1.Controls.Add(this.listView1, 0, 0);
            this.tableLayoutPanel1.Location = new System.Drawing.Point(329, 94);
            this.tableLayoutPanel1.Name = "tableLayoutPanel1";
            this.tableLayoutPanel1.RowCount = 2;
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 70F));
            this.tableLayoutPanel1.Size = new System.Drawing.Size(334, 387);
            this.tableLayoutPanel1.TabIndex = 23;
            // 
            // listView1
            // 
            this.listView1.Anchor = ((System.Windows.Forms.AnchorStyles)((((System.Windows.Forms.AnchorStyles.Top | System.Windows.Forms.AnchorStyles.Bottom)
                        | System.Windows.Forms.AnchorStyles.Left)
                        | System.Windows.Forms.AnchorStyles.Right)));
            this.listView1.LargeImageList = this.imageListSymbols;
            this.listView1.Location = new System.Drawing.Point(3, 3);
            this.listView1.Name = "listView1";
            this.listView1.Size = new System.Drawing.Size(328, 311);
            this.listView1.SmallImageList = this.imageListSymbols;
            this.listView1.TabIndex = 1;
            this.toolTip1.SetToolTip(this.listView1, "|Drag a symbol on one of the installationplace holders |");
            this.listView1.UseCompatibleStateImageBehavior = false;
            this.listView1.View = System.Windows.Forms.View.List;
            this.listView1.DragEnter += new System.Windows.Forms.DragEventHandler(this.listView1_DragEnter);
            this.listView1.ItemDrag += new System.Windows.Forms.ItemDragEventHandler(this.listView1_ItemDrag);
            // 
            // imageListSymbols
            // 
            this.imageListSymbols.ColorDepth = System.Windows.Forms.ColorDepth.Depth4Bit;
            this.imageListSymbols.ImageSize = new System.Drawing.Size(40, 40);
            this.imageListSymbols.TransparentColor = System.Drawing.Color.Transparent;
            // 
            // toolTip1
            // 
            this.toolTip1.IsBalloon = true;
            // 
            // colorDialog1
            // 
            this.colorDialog1.AllowFullOpen = false;
            this.colorDialog1.AnyColor = true;
            this.colorDialog1.SolidColorOnly = true;
            // 
            // tslCataloguePrompt2
            // 
            this.tslCataloguePrompt2.Catalogue = null;
            this.tslCataloguePrompt2.Location = new System.Drawing.Point(2, 319);
            this.tslCataloguePrompt2.Margin = new System.Windows.Forms.Padding(2);
            this.tslCataloguePrompt2.Name = "tslCataloguePrompt2";
            this.tslCataloguePrompt2.SelectedEntry = null;
            this.tslCataloguePrompt2.Size = new System.Drawing.Size(325, 62);
            this.tslCataloguePrompt2.TabIndex = 2;
            // 
            // tslCataloguePrompt1
            // 
            this.tslCataloguePrompt1.Catalogue = null;
            this.tslCataloguePrompt1.Location = new System.Drawing.Point(2, 319);
            this.tslCataloguePrompt1.Margin = new System.Windows.Forms.Padding(2);
            this.tslCataloguePrompt1.Name = "tslCataloguePrompt1";
            this.tslCataloguePrompt1.SelectedEntry = null;
            this.tslCataloguePrompt1.Size = new System.Drawing.Size(366, 64);
            this.tslCataloguePrompt1.TabIndex = 0;
            this.tslCataloguePrompt1.Load += new System.EventHandler(this.tslCataloguePrompt1_Load);
            // 
            // ElectraForm
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(679, 546);
            this.Controls.Add(this.groupBox1);
            this.Controls.Add(this.tableLayoutPanel1);
            this.Controls.Add(this.cancelButton);
            this.Controls.Add(this.okButton);
            this.Controls.Add(this.label1);
            this.Controls.Add(this.groupBox2);
            this.Controls.Add(this.tlp3);
            this.Controls.Add(this.groupBox3);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Margin = new System.Windows.Forms.Padding(2);
            this.Name = "ElectraForm";
            this.Text = "Baufritz Elektro";
            this.Load += new System.EventHandler(this.ElectraForm_Load);
            this.contextMenuStrip1.ResumeLayout(false);
            this.contextMenuStrip1.PerformLayout();
            this.groupBox1.ResumeLayout(false);
            this.groupBox1.PerformLayout();
            this.groupBox2.ResumeLayout(false);
            this.groupBox2.PerformLayout();
            this.groupBox3.ResumeLayout(false);
            this.groupBox3.PerformLayout();
            this.tlp3.ResumeLayout(false);
            this.tlp3.PerformLayout();
            this.tableLayoutPanel1.ResumeLayout(false);
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private TslCataloguePrompt tslCataloguePrompt1;
        private System.Windows.Forms.Button okButton;
        private System.Windows.Forms.Button cancelButton;
        private System.Windows.Forms.ImageList imageList1;
        private System.Windows.Forms.OpenFileDialog openFileDialog1;
        private System.Windows.Forms.TextBox tbOffsetInstallations;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.TextBox tbHeight;
        private System.Windows.Forms.Label label5;
        private System.Windows.Forms.RadioButton radioVertical;
        private System.Windows.Forms.RadioButton radioHorizontal;
        private System.Windows.Forms.GroupBox groupBox1;
        private System.Windows.Forms.GroupBox groupBox2;
        private System.Windows.Forms.ComboBox comboWirechaseMilling;
        private System.Windows.Forms.Label label10;
        private System.Windows.Forms.TextBox tbToolingindex;
        private System.Windows.Forms.Label label9;
        private System.Windows.Forms.ComboBox comboWirechaseZone;
        private System.Windows.Forms.Label label8;
        private System.Windows.Forms.TextBox tbWidthWirechase;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.Label label7;
        private System.Windows.Forms.TextBox tbDepthWirechase;
        private System.Windows.Forms.ComboBox comboZone;
        private System.Windows.Forms.Label label11;
        private System.Windows.Forms.GroupBox groupBox3;
        private System.Windows.Forms.TextBox tbScale;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.ComboBox comboDimstyle;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.TextBox tbTextheight;
        private System.Windows.Forms.Label label12;
        private System.Windows.Forms.Label label13;
        private System.Windows.Forms.TextBox tbColor;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.TableLayoutPanel tableLayoutPanel1;
        private System.Windows.Forms.ListView listView1;
        private System.Windows.Forms.ImageList imageListSymbols;
        private System.Windows.Forms.ContextMenuStrip contextMenuStrip1;
        private System.Windows.Forms.ToolStripMenuItem contextDelete;
        private System.Windows.Forms.ToolStripMenuItem contextPropDialog;
        private System.Windows.Forms.ToolStripTextBox toolStripDiameter;
        private System.Windows.Forms.TableLayoutPanel tlp3;
        private System.Windows.Forms.RadioButton radio5;
        private System.Windows.Forms.RadioButton radio4;
        private System.Windows.Forms.RadioButton radio3;
        private System.Windows.Forms.RadioButton radio2;
        private System.Windows.Forms.Button btn4;
        private System.Windows.Forms.Button btn3;
        private System.Windows.Forms.Button btn1;
        private System.Windows.Forms.RadioButton radio1;
        private System.Windows.Forms.Button btn2;
        private System.Windows.Forms.Button btn5;
        private System.Windows.Forms.ToolTip toolTip1;
        private System.Windows.Forms.ColorDialog colorDialog1;
        private TslCataloguePrompt tslCataloguePrompt2;
        private System.Windows.Forms.Label label14;
    }
}