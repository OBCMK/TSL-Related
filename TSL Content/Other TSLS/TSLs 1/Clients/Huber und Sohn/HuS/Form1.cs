using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Text;
using System.Windows.Forms;
using Microsoft.Win32;
using System.Collections;

namespace HuS
{

    public partial class Form1 : Form
    {
        public string[] arOut;
        String pathName;
        private Bitmap bmp;
        private Graphics graphBMP;
        private String myTag;

        public Form1()
        {
            InitializeComponent();
            //selectElectra();
            bmp = new Bitmap(39, 39);
            graphBMP = Graphics.FromImage(bmp);
        }

        public String[] selectElectra(String[] tmpIn)
        {
            //*** test array for windows application
            //String[] tmpIn = { "PropInt_Type", "2", "PropString_InstallAnt", "Rollokurbel;Steckdose","PropString_Install1", "Steckdose;Steckdose", "PropInt_Align1", "2", 
            //    "PropString_Install2", "Steckdose;Steckdose;Steckdose", "PropInt_Align2", "1", "PropString_Install3", "Steckdose", 
            //    "PropInt_Align3", "2", "PropString_Install4", "Steckdose;Steckdose", "PropString_Align4", "1", "PropInt_Align5", "1",
            //    "PropInt_Color", "3", "PropDouble_Scale", "1.8", "PropString_DimStyle", "Bem25", 
            //    "PropString_Path", "C:\\hsbCompany\\hsbSymbolRecords.xml",
            //    "PropInt_Zn1", "1","PropInt_Zn2", "2","PropInt_Zn3", "3","PropInt_Zn4", "4","PropInt_Zn5", "5",
            //    "PropDouble_Height1", "445","PropDouble_Height2", "1225","PropDouble_Height3", "1335","PropDouble_Height4", "1445","PropDouble_Height5", "1555",
            //    "PropDouble_AntOffset","150","PropInt_AlignAnt", "0","PropDouble_Diam", "68", "PropDouble_DepthInst", "30",
            //    "PropDouble_DepthDrillInside", "30","PropDouble_OffsetBaselineDrill", "30","PropDouble_MillDepth", "30","PropDouble_MillWidth", 
            //    "60","PropDouble_MillHeight", "270","PropDouble_HeightOffset", "77",
            //    "PropInt_NumBaslineDrills", "2","PropInt_ZnMill", "1","PropInt_ToolingIndexTube", "3","PropInt_ToolingIndexDr", "1",
            //    "PropInt_Mill", "1","PropInt_WPTool", "1"
            //    };



            // tmpIn is the string array passed from tsl

            // check type of all strings and count them
            int nPN = 0, nPD=0, nPS=0;
            for (int i = 0; i < tmpIn.Length;i++)
            {
                if (tmpIn[i].IndexOf("PropString",0)>-1)
                    nPS++;
                else if (tmpIn[i].IndexOf("PropDouble",0)>-1)
                    nPD++;
                else if (tmpIn[i].IndexOf("PropInt",0)>-1)
                    nPN++;
            }

            // declare type arrays
            String []sPSKey = new String[nPS] ;
            String[] sPDKey = new String[nPD];
            String[] sPNKey = new String[nPN];

            String[] sPSVal = new String[nPS];
            double[] dPDVal = new double[nPD];
            int[] nPNVal = new int[nPN];

            // write to type arrays
            nPS =0; nPD=0;nPN =0;
            for (int i = 0; i < tmpIn.Length; i++)
            {
                if (tmpIn[i].IndexOf("PropString", 0)>-1)
                {
                    sPSKey[nPS] = tmpIn[i].Substring(11);
                    sPSVal[nPS]=tmpIn[i+1];
                    nPS++;
                }
                else if (tmpIn[i].IndexOf("PropDouble", 0)>-1)
                {
                    sPDKey[nPD] = tmpIn[i].Substring(11);
                    System.Globalization.CultureInfo english = new System.Globalization.CultureInfo("en-US", false);
                    dPDVal[nPD] = double.Parse(tmpIn[i + 1], english);
                    nPD++;
                }
                else if (tmpIn[i].IndexOf("PropInt", 0)>-1)
                {
                    sPNKey[nPN] = tmpIn[i].Substring(8);
                    nPNVal[nPN] = Convert.ToInt32(tmpIn[i + 1]);
                    nPN++;
                }
                i++;
            }
            
            
            // type
            //if (tmpIn[0] != null)
            //    this.tabControl1.SelectTab(Convert.ToInt32(tmpIn[0]));

            // first installation
            Button[] btnAr0 = { this.button1, this.button2};
            Button[] btnAr1 = { this.button3, this.button4, this.button5, this.button6, this.button7 };
            Button[] btnAr2 =  { this.button8, this.button9, this.button10, this.button11, this.button12 };
            Button[] btnAr3 =  { this.button8, this.button14, this.button15, this.button16, this.button17 };
            Button[] btnAr4 =  { this.button8, this.button14, this.button15, this.button16, this.button17 };
            Button[] btnAr5 =  { this.button8, this.button14, this.button15, this.button16, this.button17 };  

            //get path properties
            for (int i = 0; i < sPSKey.Length; i++)
            {
                if (sPSKey[i] == "Path")
                {
                    this.label26.Text = sPSVal[i];
                    pathName = sPSVal[i];
                    openFileDialog1.InitialDirectory = sPSVal[i];
                }
            }
            // use standard path of xml instead
            if (pathName == null)
            {
                RegistryKey pRegKey = Registry.CurrentUser;
                pRegKey = pRegKey.OpenSubKey("SOFTWARE\\HSB-SOFT\\HSB-CAD");
                Object val = pRegKey.GetValue("HSB-COMPANY");
                pathName = val + "\\hsbSymbolRecords.xml";
            }


            TslXmlReader r = new TslXmlReader(pathName, this);
            //get string properties
            for (int i = 0; i < sPSKey.Length; i++)
            {
                if (sPSKey[i] == "InstallAnt")
                    presetButton(sPSVal[i], btnAr0);
                else if (sPSKey[i] == "Install1")
                    presetButton(sPSVal[i], btnAr1);
                else if (sPSKey[i] == "Install2")
                    presetButton(sPSVal[i], btnAr2);
                else if (sPSKey[i] == "Install3")
                    presetButton(sPSVal[i], btnAr3);
                else if (sPSKey[i] == "Install4")
                    presetButton(sPSVal[i], btnAr4);
                else if (sPSKey[i] == "Install5")
                    presetButton(sPSVal[i], btnAr5);
                else if (sPSKey[i] == "DimStyle")
                    this.comboBox13.Text = sPSVal[i];
            }

            //get int properties
            for (int i = 0; i < sPNKey.Length; i++)
            {
                if (sPNKey[i] == "Type")
                    this.tabControl1.SelectTab(nPNVal[i]);
                else if (sPNKey[i] == "Align1")
                    this.comboBox1.SelectedIndex=nPNVal[i];
                else if (sPNKey[i] == "Align2")
                    this.comboBox2.SelectedIndex = nPNVal[i];
                else if (sPNKey[i] == "Align3")
                    this.comboBox3.SelectedIndex = nPNVal[i];
                else if (sPNKey[i] == "Align4")
                    this.comboBox4.SelectedIndex = nPNVal[i];
                else if (sPNKey[i] == "Align5")
                    this.comboBox5.SelectedIndex = nPNVal[i];
                else if (sPNKey[i] == "AlignAnt")
                    this.comboBox14.SelectedIndex = nPNVal[i];

                else if (sPNKey[i] == "Mill")
                    this.comboBox11.SelectedIndex = nPNVal[i];
                else if (sPNKey[i] == "WPTool")
                    this.comboBox12.SelectedIndex = nPNVal[i];

                else if (sPNKey[i] == "Color")
                    this.textBox6.Text = nPNVal[i].ToString();
                else if (sPNKey[i] == "NumBaslineDrills")
                    this.numericUpDown1.Value = Convert.ToDecimal(nPNVal[i]);
                else if (sPNKey[i] == "ZnMill")
                {
                    this.numericUpDown2.Value = Convert.ToDecimal(nPNVal[i]);
                    this.numericUpDown3.Value = Convert.ToDecimal(nPNVal[i]);
                }
                else if (sPNKey[i] == "Zn1")
                    this.numericUpDown4.Value = Convert.ToDecimal(nPNVal[i]);
                else if (sPNKey[i] == "Zn2")
                    this.numericUpDown5.Value = Convert.ToDecimal(nPNVal[i]);
                else if (sPNKey[i] == "Zn3")
                    this.numericUpDown6.Value = Convert.ToDecimal(nPNVal[i]);
                else if (sPNKey[i] == "Zn4")
                    this.numericUpDown7.Value = Convert.ToDecimal(nPNVal[i]);
                else if (sPNKey[i] == "Zn5")
                    this.numericUpDown8.Value = Convert.ToDecimal(nPNVal[i]);
                else if (sPNKey[i] == "ToolingIndexTube")
                {
                    this.textBox17.Text = nPNVal[i].ToString();
                    this.textBox18.Text = nPNVal[i].ToString();
                }
                else if (sPNKey[i] == "ToolingIndexDr")
                    this.textBox21.Text = nPNVal[i].ToString();

            }
            //get double properties
            for (int i = 0; i < sPDKey.Length; i++)
            {
                
                if (sPDKey[i] == "Scale")
                    this.textBox13.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "Height1")
                    this.comboBox6.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "Height2")
                    this.comboBox7.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "Height3")
                    this.comboBox8.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "Height4")
                    this.comboBox9.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "Height5")
                    this.comboBox10.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "DepthDrillInside")
                    this.textBox7.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "OffsetBaselineDrill")
                    this.textBox9.Text = dPDVal[i].ToString();   
                else if (sPDKey[i] == "MillWidth")
                {
                    this.textBox11.Text = dPDVal[i].ToString();
                    this.textBox20.Text = dPDVal[i].ToString();
                }
                else if (sPDKey[i] == "MillDepth")
                {
                    this.textBox10.Text = dPDVal[i].ToString();
                    this.textBox19.Text = dPDVal[i].ToString();
                }
                else if (sPDKey[i] == "MillHeight")
                    this.textBox22.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "DepthInst")
                    this.textBox12.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "AntOffset")
                    this.textBox14.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "Diam")
                    this.textBox15.Text = dPDVal[i].ToString();
                else if (sPDKey[i] == "HeightOffset")
                    this.textBox16.Text = dPDVal[i].ToString();
            }
            if (this.ShowDialog()== DialogResult.OK)
                return arOut;
            else
                return null;
    
        }
        public void presetButton(String str, Button [] btn)
        {
            int nCnt = 0;
            // loop string
            do 
            {
                int pos = str.IndexOf(";", 0);
                string myInst;
                if (pos == -1)
                {
                    myInst = str;
                    str="";
                }
                else
                {
                    myInst = str.Substring(0, pos);
                    str = str.Substring(pos+1);
                }
                foreach (ListViewItem item in listView1.Items)
                    if (item.Text == myInst)
                    {
                        btn[nCnt].Image = imageList1.Images[item.ImageIndex];
                        btn[nCnt].Tag = item.Text;
                        btn[nCnt].ImageAlign = System.Drawing.ContentAlignment.MiddleCenter;
                        btn[nCnt].BackColor = Color.White;
                        btn[nCnt].FlatStyle = FlatStyle.Standard;
                    }
                nCnt++;

            } while(str.Length > 0);
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            this.Text = "HuS elektrische Installation";
            //TslXmlReader r = new TslXmlReader(pathName, this);
            int n = this.listView1.Items.Count;

        }

        private void listView1_ItemDrag(object sender, ItemDragEventArgs e)
        {
            ListView listview = (ListView)sender;
            ListViewItem[] items = new ListViewItem[listview.SelectedItems.Count];
            for (int i = 0; i < listview.SelectedItems.Count; i++)
                items[i] = listview.SelectedItems[i];
            myTag = items[0].Text;
            listview.DoDragDrop(items[0].ImageIndex.ToString(), DragDropEffects.Copy);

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
            if (myButton.Tag!=null)
                myTag = myButton.Tag.ToString();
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

        private void button_MouseDown(object sender, MouseEventArgs e)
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
               //contextMenuStripButton.Show(myButton,e.Location);
               myButton.BackColor = SystemColors.Control;
               myButton.FlatStyle = FlatStyle.Flat;
               myButton.Image = null;
               myButton.Tag = null;
           }
        }

        private void button_DragDrop(object sender, DragEventArgs e)
        {
            Button myButton = (Button)sender;
            // or
            if (e.Data.GetDataPresent(DataFormats.Text))
            {
                //myButton.Tag =e.Data.GetData
                myButton.Image = imageList1.Images[Convert.ToInt32(e.Data.GetData(DataFormats.Text))];
                myButton.Tag = myTag;               
            }
            else if (e.Data.GetDataPresent(DataFormats.Bitmap))
            {
                myButton.Image = (Image)e.Data.GetData(DataFormats.Bitmap);
            }
            myButton.ImageAlign = System.Drawing.ContentAlignment.MiddleCenter;
            myButton.BackColor = Color.White;
            myButton.FlatStyle = FlatStyle.Standard;
            myButton.Tag = myTag;
            //reset the global variable ToolBar 'unknown'
            myTag = "unknown";
        }
        private void button_DragOver(object sender, DragEventArgs e)
        {
            Button myButton = (Button)sender;
            myButton.BackColor = Color.OrangeRed;
        }

        private void button_DragLeave(object sender, EventArgs e)
        {
            Button myButton = (Button)sender;
            if (myButton.Image != null)
                myButton.BackColor = Color.White;
            else
                myButton.BackColor = SystemColors.Control;
        }





        private void comboBox1_TextChanged(object sender, EventArgs e)
        {
            Boolean bEnable;
            bEnable = true;
            if (comboBox1.SelectedIndex == 3)
                bEnable = false;
            
            button1.Enabled = bEnable;
            button2.Enabled = bEnable;
        }

        private void deleteToolStripMenuItem_Click(object sender, EventArgs e)
        {
            //Button myButton = (Button)contextMenuStripButton.Parent;
            //myButton.Image = null;
        }
        public int setOutArray(int startIndex, String myKey, String myValue)
        {
            arOut[startIndex] = myKey;
            startIndex++;
            arOut[startIndex] = myValue;
            startIndex++;
            return startIndex;
        }
        private void button51_Click(object sender, EventArgs e)
        {
            // set the length of the array
            arOut = new String[84];
            int nCnt = 0;

            // set installations
            Button[] btnAr0 = { this.button1, this.button2 };
            Button[] btnAr1 = { this.button3, this.button4, this.button5, this.button6, this.button7 };
            Button[] btnAr2 =  { this.button8, this.button9, this.button10, this.button11, this.button12 };
            Button[] btnAr3 =  { this.button8, this.button14, this.button15, this.button16, this.button17 };
            Button[] btnAr4 =  { this.button8, this.button14, this.button15, this.button16, this.button17 };
            Button[] btnAr5 =  { this.button8, this.button14, this.button15, this.button16, this.button17 };

            ArrayList arr = new ArrayList();
            arr.Add(btnAr0);
            arr.Add(btnAr1);
            arr.Add(btnAr2);
            arr.Add(btnAr3);
            arr.Add(btnAr4);
            arr.Add(btnAr5);
            String [] propName = {"PropString_InstallAnt", "PropString_Install1", "PropString_Install2", "PropString_Install3", "PropString_Install4", "PropString_Install5"};
            
            for (int a = 0; a < arr.Count; a++)
            {
                String InstTxt="";
                Button[] btn = (Button[])arr[a];
                for (int i = 0; i < btn.Length; i++)
                {
                    if (btn[i].Tag != null)
                        if (InstTxt.Length > 0)
                            InstTxt = InstTxt + ";" + btn[i].Tag.ToString();
                        else
                            InstTxt = btn[i].Tag.ToString();
                }
                nCnt = setOutArray(nCnt, propName[a], InstTxt);
            }

            //for (int i = 0; i < btnAr1.Length; i++)
            //{
            //    if (btnAr1[i].Tag != null)
            //        if (InstTxt.Length > 0)
            //            InstTxt = InstTxt + ";" + btnAr1[i].Tag;
            //        else
            //            InstTxt = btnAr1[i].Tag;
            //}
            //nCnt = setOutArray(nCnt, "PropString_Install1", InstTxt);

            // set strings
            nCnt = setOutArray(nCnt, "PropString_DimStyle", comboBox13.Text);
            nCnt = setOutArray(nCnt, "PropString_AlignAnt", comboBox14.Text);
            nCnt = setOutArray(nCnt, "PropString_Path", label26.Text);

            // set ints
            nCnt = setOutArray(nCnt, "PropInt_Color", textBox6.Text);
            nCnt = setOutArray(nCnt, "PropInt_NumBaslineDrills", numericUpDown1.Value.ToString());
            if (tabControl1.SelectedIndex == 0)//stickframe
            {
                nCnt = setOutArray(nCnt, "PropInt_ZnMill", numericUpDown2.Value.ToString());
                nCnt = setOutArray(nCnt, "PropInt_ToolingIndexTube", textBox17.Text);
            }
            else//solid wall
            {
                nCnt = setOutArray(nCnt, "PropInt_ZnMill", numericUpDown3.Value.ToString());
                nCnt = setOutArray(nCnt, "PropInt_ToolingIndexTube", textBox18.Text);
            }
            nCnt = setOutArray(nCnt, "PropInt_Zn1", numericUpDown4.Value.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Zn2", numericUpDown5.Value.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Zn3", numericUpDown6.Value.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Zn4", numericUpDown7.Value.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Zn5", numericUpDown8.Value.ToString());

            nCnt = setOutArray(nCnt, "PropInt_ToolingIndexDr", textBox21.Text);

            nCnt = setOutArray(nCnt, "PropInt_Type", tabControl1.SelectedIndex.ToString());

            nCnt = setOutArray(nCnt, "PropInt_Align1", comboBox1.SelectedIndex.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Align2", comboBox2.SelectedIndex.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Align3", comboBox3.SelectedIndex.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Align4", comboBox4.SelectedIndex.ToString());
            nCnt = setOutArray(nCnt, "PropInt_Align5", comboBox5.SelectedIndex.ToString());

            nCnt = setOutArray(nCnt, "PropInt_Mill", comboBox11.SelectedIndex.ToString());
            nCnt = setOutArray(nCnt, "PropInt_WPTool", comboBox12.SelectedIndex.ToString());

            // set doubles
            nCnt = setOutArray(nCnt, "PropDouble_Scale", textBox13.Text);
            nCnt = setOutArray(nCnt, "PropDouble_Height1", comboBox6.Text);
            nCnt = setOutArray(nCnt, "PropDouble_Height2", comboBox7.Text);
            nCnt = setOutArray(nCnt, "PropDouble_Height3", comboBox8.Text);
            nCnt = setOutArray(nCnt, "PropDouble_Height4", comboBox9.Text);
            nCnt = setOutArray(nCnt, "PropDouble_Height5", comboBox10.Text);

            nCnt = setOutArray(nCnt, "PropDouble_DepthDrillInside", textBox7.Text);
            nCnt = setOutArray(nCnt, "PropDouble_OffsetBaselineDrill", textBox9.Text);
            if (tabControl1.SelectedIndex == 0)//stickframe
            {
                nCnt = setOutArray(nCnt, "PropDouble_MillWidth", textBox11.Text);
                nCnt = setOutArray(nCnt, "PropDouble_MillDepth", textBox10.Text);
            }
            else//solid wall
            {
                nCnt = setOutArray(nCnt, "PropDouble_MillWidth", textBox20.Text);
                nCnt = setOutArray(nCnt, "PropDouble_MillDepth", textBox19.Text);
            }
            nCnt = setOutArray(nCnt, "PropDouble_MillHeight", textBox22.Text);
            nCnt = setOutArray(nCnt, "PropDouble_DepthInst", textBox12.Text);
            nCnt = setOutArray(nCnt, "PropDouble_AntOffset", textBox14.Text);
            nCnt = setOutArray(nCnt, "PropDouble_Diam", textBox15.Text);
            nCnt = setOutArray(nCnt, "PropDouble_HeightOffset", textBox16.Text);

            
            this.DialogResult = DialogResult.OK;
            this.Close();
            
        }

        private void button37_Click(object sender, EventArgs e)
        {
            this.DialogResult = DialogResult.Cancel;
            this.Close();
        }
        private void button28_Click(object sender, EventArgs e)
        {
            openFileDialog1.Filter = "XML-Dateien|*.xml";
            openFileDialog1.FileName = "";
            if (openFileDialog1.ShowDialog() == DialogResult.OK)
            {
                label26.Text = openFileDialog1.FileName;
                pathName = openFileDialog1.FileName;
                listView1.Clear();
                TslXmlReader r = new TslXmlReader(pathName, this);
            }
        }

        //private void contextMenuStripButton_Opening(object sender, CancelEventArgs e)
        //{

        //    Button myButton = (Button)sender;
        //    myButton.BackColor = SystemColors.Control;
        //    myButton.FlatStyle = FlatStyle.Flat;
        //}



    }
}