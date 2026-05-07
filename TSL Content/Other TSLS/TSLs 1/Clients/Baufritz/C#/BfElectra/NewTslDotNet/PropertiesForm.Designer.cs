using hsbSoft.Tsl.Baufritz;
namespace hsbSoft.Tsl.Baufritz
{
    partial class PropertiesForm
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
            if (disposing && (components != null))
            {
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
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(PropertiesForm));
            this.groupBox2 = new System.Windows.Forms.GroupBox();
            this.checkBoxVacuum = new System.Windows.Forms.CheckBox();
            this.button1 = new System.Windows.Forms.Button();
            this.tbTextheight = new System.Windows.Forms.TextBox();
            this.label3 = new System.Windows.Forms.Label();
            this.label1 = new System.Windows.Forms.Label();
            this.label2 = new System.Windows.Forms.Label();
            this.label4 = new System.Windows.Forms.Label();
            this.tbToolindex = new System.Windows.Forms.TextBox();
            this.tbDiameter = new System.Windows.Forms.TextBox();
            this.tbScalefactor = new System.Windows.Forms.TextBox();
            this.label6 = new System.Windows.Forms.Label();
            this.label7 = new System.Windows.Forms.Label();
            this.tbDepth = new System.Windows.Forms.TextBox();
            this.cancelButton = new System.Windows.Forms.Button();
            this.okButton = new System.Windows.Forms.Button();
            this.imageList1 = new System.Windows.Forms.ImageList(this.components);
            this.tableLayoutPanel1 = new System.Windows.Forms.TableLayoutPanel();
            this.labelCatalogue = new System.Windows.Forms.Label();
            this.tbColor = new System.Windows.Forms.TextBox();
            this.label5 = new System.Windows.Forms.Label();
            this.colorDialog1 = new System.Windows.Forms.ColorDialog();
            this.tslCataloguePrompt1 = new hsbSoft.Tsl.Baufritz.TslCataloguePrompt();
            this.groupBox2.SuspendLayout();
            this.tableLayoutPanel1.SuspendLayout();
            this.SuspendLayout();
            // 
            // groupBox2
            // 
            this.groupBox2.Controls.Add(this.tbColor);
            this.groupBox2.Controls.Add(this.label5);
            this.groupBox2.Controls.Add(this.checkBoxVacuum);
            this.groupBox2.Controls.Add(this.button1);
            this.groupBox2.Controls.Add(this.tbTextheight);
            this.groupBox2.Controls.Add(this.label3);
            this.groupBox2.Controls.Add(this.label1);
            this.groupBox2.Controls.Add(this.label2);
            this.groupBox2.Controls.Add(this.label4);
            this.groupBox2.Controls.Add(this.tbToolindex);
            this.groupBox2.Controls.Add(this.tbDiameter);
            this.groupBox2.Controls.Add(this.tbScalefactor);
            this.groupBox2.Controls.Add(this.label6);
            this.groupBox2.Controls.Add(this.label7);
            this.groupBox2.Controls.Add(this.tbDepth);
            this.groupBox2.Location = new System.Drawing.Point(12, 12);
            this.groupBox2.Name = "groupBox2";
            this.groupBox2.Size = new System.Drawing.Size(236, 344);
            this.groupBox2.TabIndex = 20;
            this.groupBox2.TabStop = false;
            this.groupBox2.Text = "|Wirechase|";
            // 
            // checkBoxVacuum
            // 
            this.checkBoxVacuum.AutoSize = true;
            this.checkBoxVacuum.Location = new System.Drawing.Point(122, 106);
            this.checkBoxVacuum.Name = "checkBoxVacuum";
            this.checkBoxVacuum.Size = new System.Drawing.Size(15, 14);
            this.checkBoxVacuum.TabIndex = 24;
            this.checkBoxVacuum.UseVisualStyleBackColor = true;
            this.checkBoxVacuum.CheckedChanged += new System.EventHandler(this.checkBoxVacuum_CheckedChanged);
            // 
            // button1
            // 
            this.button1.BackColor = System.Drawing.Color.White;
            this.button1.ForeColor = System.Drawing.SystemColors.ControlLightLight;
            this.button1.Location = new System.Drawing.Point(178, 25);
            this.button1.Name = "button1";
            this.button1.Size = new System.Drawing.Size(46, 46);
            this.button1.TabIndex = 23;
            this.button1.TextImageRelation = System.Windows.Forms.TextImageRelation.ImageBeforeText;
            this.button1.UseVisualStyleBackColor = false;
            // 
            // tbTextheight
            // 
            this.tbTextheight.Location = new System.Drawing.Point(122, 155);
            this.tbTextheight.Name = "tbTextheight";
            this.tbTextheight.Size = new System.Drawing.Size(50, 20);
            this.tbTextheight.TabIndex = 23;
            this.tbTextheight.Leave += new System.EventHandler(this.tbTextheight_Leave);
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Location = new System.Drawing.Point(6, 158);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(66, 13);
            this.label3.TabIndex = 22;
            this.label3.Text = "|Text Height|";
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Location = new System.Drawing.Point(6, 106);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(50, 13);
            this.label1.TabIndex = 18;
            this.label1.Text = "|Vacuum|";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Location = new System.Drawing.Point(6, 80);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(57, 13);
            this.label2.TabIndex = 16;
            this.label2.Text = "|Toolindex|";
            // 
            // label4
            // 
            this.label4.AutoSize = true;
            this.label4.Location = new System.Drawing.Point(6, 132);
            this.label4.Name = "label4";
            this.label4.Size = new System.Drawing.Size(68, 13);
            this.label4.TabIndex = 20;
            this.label4.Text = "|Scale factor|";
            // 
            // tbToolindex
            // 
            this.tbToolindex.Location = new System.Drawing.Point(122, 73);
            this.tbToolindex.Name = "tbToolindex";
            this.tbToolindex.Size = new System.Drawing.Size(50, 20);
            this.tbToolindex.TabIndex = 17;
            this.tbToolindex.Leave += new System.EventHandler(this.tbToolindex_Leave);
            // 
            // tbDiameter
            // 
            this.tbDiameter.Location = new System.Drawing.Point(122, 51);
            this.tbDiameter.Name = "tbDiameter";
            this.tbDiameter.Size = new System.Drawing.Size(50, 20);
            this.tbDiameter.TabIndex = 15;
            this.tbDiameter.Leave += new System.EventHandler(this.tbDiameter_Leave);
            // 
            // tbScalefactor
            // 
            this.tbScalefactor.Location = new System.Drawing.Point(122, 129);
            this.tbScalefactor.Name = "tbScalefactor";
            this.tbScalefactor.Size = new System.Drawing.Size(50, 20);
            this.tbScalefactor.TabIndex = 21;
            this.tbScalefactor.Leave += new System.EventHandler(this.tbScalefactor_Leave);
            // 
            // label6
            // 
            this.label6.AutoSize = true;
            this.label6.Location = new System.Drawing.Point(6, 54);
            this.label6.Name = "label6";
            this.label6.Size = new System.Drawing.Size(53, 13);
            this.label6.TabIndex = 14;
            this.label6.Text = "|Diameter|";
            // 
            // label7
            // 
            this.label7.AutoSize = true;
            this.label7.Location = new System.Drawing.Point(6, 28);
            this.label7.Name = "label7";
            this.label7.Size = new System.Drawing.Size(40, 13);
            this.label7.TabIndex = 12;
            this.label7.Text = "|Depth|";
            // 
            // tbDepth
            // 
            this.tbDepth.Location = new System.Drawing.Point(122, 25);
            this.tbDepth.Name = "tbDepth";
            this.tbDepth.Size = new System.Drawing.Size(50, 20);
            this.tbDepth.TabIndex = 13;
            this.tbDepth.Leave += new System.EventHandler(this.tbDepth_Leave);
            // 
            // cancelButton
            // 
            this.cancelButton.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.cancelButton.Location = new System.Drawing.Point(522, 382);
            this.cancelButton.Name = "cancelButton";
            this.cancelButton.Size = new System.Drawing.Size(75, 23);
            this.cancelButton.TabIndex = 22;
            this.cancelButton.Text = "|Cancel|";
            this.cancelButton.UseVisualStyleBackColor = true;
            this.cancelButton.Click += new System.EventHandler(this.cancelButton_Click);
            // 
            // okButton
            // 
            this.okButton.Anchor = ((System.Windows.Forms.AnchorStyles)((System.Windows.Forms.AnchorStyles.Bottom | System.Windows.Forms.AnchorStyles.Right)));
            this.okButton.Location = new System.Drawing.Point(430, 382);
            this.okButton.Name = "okButton";
            this.okButton.Size = new System.Drawing.Size(75, 23);
            this.okButton.TabIndex = 21;
            this.okButton.Text = "|OK|";
            this.okButton.UseVisualStyleBackColor = true;
            this.okButton.Click += new System.EventHandler(this.okButton_Click);
            // 
            // imageList1
            // 
            this.imageList1.ColorDepth = System.Windows.Forms.ColorDepth.Depth8Bit;
            this.imageList1.ImageSize = new System.Drawing.Size(16, 16);
            this.imageList1.TransparentColor = System.Drawing.Color.Transparent;
            // 
            // tableLayoutPanel1
            // 
            this.tableLayoutPanel1.ColumnCount = 1;
            this.tableLayoutPanel1.ColumnStyles.Add(new System.Windows.Forms.ColumnStyle(System.Windows.Forms.SizeType.Absolute, 386F));
            this.tableLayoutPanel1.Controls.Add(this.tslCataloguePrompt1, 0, 1);
            this.tableLayoutPanel1.Location = new System.Drawing.Point(254, 12);
            this.tableLayoutPanel1.Name = "tableLayoutPanel1";
            this.tableLayoutPanel1.RowCount = 2;
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Percent, 100F));
            this.tableLayoutPanel1.RowStyles.Add(new System.Windows.Forms.RowStyle(System.Windows.Forms.SizeType.Absolute, 75F));
            this.tableLayoutPanel1.Size = new System.Drawing.Size(335, 350);
            this.tableLayoutPanel1.TabIndex = 25;
            // 
            // labelCatalogue
            // 
            this.labelCatalogue.AutoSize = true;
            this.labelCatalogue.Location = new System.Drawing.Point(12, 363);
            this.labelCatalogue.Name = "labelCatalogue";
            this.labelCatalogue.Size = new System.Drawing.Size(19, 13);
            this.labelCatalogue.TabIndex = 26;
            this.labelCatalogue.Text = "***";
            // 
            // tbColor
            // 
            this.tbColor.Location = new System.Drawing.Point(122, 181);
            this.tbColor.Name = "tbColor";
            this.tbColor.Size = new System.Drawing.Size(50, 20);
            this.tbColor.TabIndex = 26;
            this.tbColor.DoubleClick += new System.EventHandler(this.tbColor_DoubleClick);
            this.tbColor.Leave += new System.EventHandler(this.tbColor_Leave);
            // 
            // label5
            // 
            this.label5.AutoSize = true;
            this.label5.Location = new System.Drawing.Point(6, 184);
            this.label5.Name = "label5";
            this.label5.Size = new System.Drawing.Size(35, 13);
            this.label5.TabIndex = 25;
            this.label5.Text = "|Color|";
            // 
            // tslCataloguePrompt1
            // 
            this.tslCataloguePrompt1.Catalogue = null;
            this.tslCataloguePrompt1.Location = new System.Drawing.Point(2, 277);
            this.tslCataloguePrompt1.Margin = new System.Windows.Forms.Padding(2);
            this.tslCataloguePrompt1.Name = "tslCataloguePrompt1";
            this.tslCataloguePrompt1.SelectedEntry = null;
            this.tslCataloguePrompt1.Size = new System.Drawing.Size(325, 67);
            this.tslCataloguePrompt1.TabIndex = 24;
            this.tslCataloguePrompt1.SelectedEntryChanged += new System.EventHandler(this.tslCataloguePrompt1_SelectedEntryChanged);
            // 
            // PropertiesForm
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(609, 417);
            this.Controls.Add(this.labelCatalogue);
            this.Controls.Add(this.tableLayoutPanel1);
            this.Controls.Add(this.cancelButton);
            this.Controls.Add(this.okButton);
            this.Controls.Add(this.groupBox2);
            this.Icon = ((System.Drawing.Icon)(resources.GetObject("$this.Icon")));
            this.Name = "PropertiesForm";
            this.Text = "|Properties|";
            this.Load += new System.EventHandler(this.PropertiesForm_Load);
            this.groupBox2.ResumeLayout(false);
            this.groupBox2.PerformLayout();
            this.tableLayoutPanel1.ResumeLayout(false);
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.GroupBox groupBox2;
        private System.Windows.Forms.TextBox tbDiameter;
        private System.Windows.Forms.Label label6;
        private System.Windows.Forms.Label label7;
        private System.Windows.Forms.TextBox tbDepth;
        private System.Windows.Forms.Button cancelButton;
        private System.Windows.Forms.Button okButton;
        private System.Windows.Forms.Button button1;
        private System.Windows.Forms.ImageList imageList1;
        private System.Windows.Forms.TextBox tbTextheight;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.Label label4;
        private System.Windows.Forms.TextBox tbToolindex;
        private System.Windows.Forms.TextBox tbScalefactor;
        private System.Windows.Forms.CheckBox checkBoxVacuum;
        private TslCataloguePrompt tslCataloguePrompt1;
        private System.Windows.Forms.TableLayoutPanel tableLayoutPanel1;
        private System.Windows.Forms.Label labelCatalogue;
        private System.Windows.Forms.TextBox tbColor;
        private System.Windows.Forms.Label label5;
        private System.Windows.Forms.ColorDialog colorDialog1;

    }
}