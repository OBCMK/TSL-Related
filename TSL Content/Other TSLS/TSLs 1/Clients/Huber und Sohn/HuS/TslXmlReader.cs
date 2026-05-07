using System;
using System.Text;
using System.Xml;
using System.Windows.Forms;
using System.Drawing;
using System.IO;
using System.Collections;
using hsbSoft.Geometry;


namespace HuS
{
    public class TslXmlReader
    {
        private Bitmap bmp;
        private Graphics graphBMP;          
        private string scriptName = "HUS ELEKTRO II";
        public TslXmlReader(string fileName, Form1 myForm)
        {
            XmlDocument doc = new XmlDocument();
            doc.Load(fileName);
            // design the symbols from the xml plines
            DesignSymbols(doc, myForm);
            
        }

        public void DesignSymbols(XmlNode node, Form1 myForm)// design and add symbols to form
        {
            // loop xml
            foreach (XmlNode child in node.ChildNodes)
            {
                if (child.NodeType == XmlNodeType.Element && child.Name == "Hsb_Map")
                    DesignSymbols(child, myForm);
                // submap
                else if (child.NodeType == XmlNodeType.Element && child.Name == "lst")
                {
                    String electraName = child.Attributes.Item(0).Value;
                    Boolean bValidCat = false;
                    double minX = 1000000, minY = 1000000, maxX = -1000000, maxY = -1000000;
                    Point3d ptOrg = new Point3d(0, 0,0);
                    ArrayList arr = new ArrayList();

                    // read each lst
                    foreach (XmlNode grandchild in child.ChildNodes)
                    {
                        // collect attributes
                        int nAtt = grandchild.Attributes.Count;
                        String attName;
                        
                        String [] att = new String[nAtt];
                        attName = grandchild.Attributes.Item(0).Name;
                        for (int i = 0; i < nAtt; i++)
                            att[i] = grandchild.Attributes.Item(i).Value.ToUpper();

                        // check category
                        if (att.Length > 1 && grandchild.NodeType == XmlNodeType.Element &&
                                grandchild.Name == "str" &&
                                att[0] == "CAT" &&
                                attName == "nm" &&
                                att[1] == scriptName)
                        {
                            bValidCat = true;
                            
                            //arr = new ArrayList();
                        }
                        // get ptOrg
                        if (att.Length == 3)
                            if (att[0] == "PTORG")
                            {
                                string myString = att[2];
                                string[] myCoords = myString.Split(',');
                                if (attName == "nm" && myCoords != null && myCoords.Length > 0)
                                {
                                    System.Globalization.CultureInfo english = new System.Globalization.CultureInfo("en-US", false);
                                    double x = double.Parse(myCoords[0], english);
                                    double y = double.Parse(myCoords[1], english);
                                    ptOrg = new Point3d(x, y, 0);
                                }
                            }

                        // if a pline (crv) is detected read all plines of this submap
                        if (bValidCat && grandchild.NodeType == XmlNodeType.Element &&
                                    grandchild.Name == "crv")
                        {
                            string[] myCoords = att[2].Split(',');
                            System.Globalization.CultureInfo english = new System.Globalization.CultureInfo("en-US", false);
                            double x = double.Parse(myCoords[0], english);
                            double y = double.Parse(myCoords[1], english);
                            double z = double.Parse(myCoords[2], english);
                            Vector3d vecNorm = new Vector3d(x,y,z);
                            PLine pl = GetXMLPline(grandchild, vecNorm);
                            arr.Add(pl);
                        }
                    }//next grandchild


                    // do if entry in xml is of a valid category == scriptname
                    if (bValidCat)
                    {
                        // loop all vertices of all plines to calc bounds
                        for (int i = 0; i < arr.Count;i++)
                        {
                            PLine pl = (PLine)arr[i];
                            Point3dCollection pts = pl.VertexPoints(true);
                            for (int p = 0; p < pts.Count - 1; p++)
                            {
                                double x = pts[p].X;
                                double y = pts[p].Y;
                                double x1 = pts[p + 1].X;
                                double y1 = pts[p + 1].Y;

                                if (x < minX) minX = x;
                                if (x > maxX) maxX = x;
                                if (y < minY) minY = y;
                                if (y > maxY) maxY = y;

                                if (x1 < minX) minX = x1;
                                if (x1 > maxX) maxX = x1;
                                if (y1 < minY) minY = y1;
                                if (y1 > maxY) maxY = y1;
                            }
                        }


                        // determine biggest scale value
                        double dMax = maxX - minX;
                        if (dMax < maxY - minY)
                            dMax = maxY - minY;
                        double dScale = 34 / dMax; // the bitmap is set to 40/40

                        // declare the pen and the bmp
                        Pen pen = new Pen(Color.Black, (float)1.6);
                        bmp = new Bitmap(40, 40);
                        graphBMP = Graphics.FromImage(bmp);

                        // loop and draw all plines
                        for (int i = 0; i < arr.Count; i++)
                        {
                            PLine pl = (PLine)arr[i];

                            // transform  to origin and scale
                            Vector3d vx = new Vector3d(1, 0, 0);
                            Vector3d vy = new Vector3d(0, 1, 0);
                            Vector3d vz = new Vector3d(0, 0, 1);
                            CoordSys cs = new CoordSys();
                            cs.SetToAlignCoordSys(ptOrg, vx, vy, vz, new Point3d(0, 0, 0), -vx * dScale, vy * dScale, vz * dScale);
                            pl.TransformBy(cs);
                            cs.SetToRotation(Math.PI,vz, new Point3d(0, 0, 0));
                            pl.TransformBy(cs);

                            // build straight segments
                            pl.ConvertToLineApprox(1, 10);

                            // loop points and draw
                            Point3dCollection pts = pl.VertexPoints(false);
                            for (int p = 0; p < pts.Count - 1; p++)
                            {
                                float x = (float)pts[p].X + (float)20;
                                float y = (float)pts[p].Y + (float)20;
                                float x1 = (float)pts[p + 1].X + (float)20;
                                float y1 = (float)pts[p + 1].Y + (float)20;
                                PointF[] ptf ={ new PointF(x, y), new PointF(x1, y1) };
                                graphBMP.DrawLines(pen, ptf);
                            }
                        }

                       // add the image and the description to the imageList
                       myForm.imageList1.Images.Add(bmp);
                       myForm.listView1.Items.Add(electraName, myForm.imageList1.Images.Count - 1);
                    }   
                }// endif lst

            }// next child
        }
        public PLine GetXMLPline(XmlNode node, Vector3d vecNrm)
        {
            PLine pl = new PLine();
            // initialize bulge with 0, bulge must be taken from previous vertex
            double bulge = 0; 

            // add verteces to the pline
            foreach (XmlNode child in node.ChildNodes)
            {
                // collect attributes
                int nAtt = child.Attributes.Count;
                String attName;

                String[] att = new String[nAtt];
                attName = child.Attributes.Item(0).Name;
                for (int i = 0; i < nAtt; i++)
                    att[i] = child.Attributes.Item(i).Value;

                string[] myCoords = att[0].Split(',');
                if (attName == "vl" && myCoords != null && myCoords.Length > 0)
                {
                    System.Globalization.CultureInfo english = new System.Globalization.CultureInfo("en-US", false);
                    double x = double.Parse(myCoords[0], english);
                    double y = double.Parse(myCoords[1], english);
                    
                    Point3d pt = new Point3d(x,y,0);
                    pl.AddVertex(pt,bulge);
                    bulge = double.Parse(att[1], english);
                }
            }
            return pl;
        }
    }


    public class TslStreamWriter
    {
        Form form;
        public TslStreamWriter(Stream outStr, Form myForm)
        {
            this.form = myForm;
            XmlTextWriter writer = new XmlTextWriter(outStr, new UTF8Encoding());
            writer.Formatting = Formatting.Indented;
            writer.WriteStartDocument();
            //writer.WriteProcessingInstruction("xml-stylesheet", "type='text/xsl' " + "href='book.xsl'");
            WriteNode(writer);
            writer.WriteEndDocument();
            writer.Close();
        }
        public void WriteNode(XmlTextWriter writer)
        {
            writer.WriteStartElement("Hsb_Map");
            //writer.WriteAttributeString("VIN", "12345678");
            foreach (Control p in this.form.Controls)
            {
                if (p is Panel)
                {
                    foreach (Control c in p.Controls)
                    {
                        if (c is TextBox)
                        {
                            WriteDouble(writer, "gg", "L", c.Text);
                        }
                    }
                }
            }
            writer.WriteEndElement(); //Hsb_Map
        }
        public void WriteDouble(XmlTextWriter writer, string name, string unit, string value)
        {
            writer.WriteStartElement("dbl");
            writer.WriteAttributeString("nm", name);
            writer.WriteAttributeString("ut", unit);
            writer.WriteAttributeString("vl", value);
            writer.WriteEndElement();

        }
        public void WriteModelNode(XmlTextWriter writer)
        {
            writer.WriteStartElement("Model");
            writer.WriteStartElement("Year");
            writer.WriteString("1992");
            writer.WriteEndElement(); //Year
            writer.WriteStartElement("Manufacturer");
            writer.WriteString("Honda");
            writer.WriteEndElement(); //Mnfctr. 
            writer.WriteStartElement("Make");
            writer.WriteString("Civic");
            writer.WriteEndElement(); //Make 
            writer.WriteEndElement(); //Model
        }
        public void WriteMilesNode(XmlTextWriter writer)
        {
            writer.WriteStartElement("Mileage");
            writer.WriteAttributeString("Units", "Miles");
            writer.WriteString("80000");
            writer.WriteEndElement(); //Mileage 
        }
    }

}








