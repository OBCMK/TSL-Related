#Version 7
#BeginDescription
V1.1                                           ast 19.10.06
Vergibt Artikelnummern laut Definition (_kPathHsbCompany + (\\Articles\\FHAVWandArticles.xml")
Bei Beams wird die Dimension u. das Volumen verglichen, bei Sheets wird nur das Material betrachtet.




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

if (_bOnInsert)
	{
		//ELEMENTE WÄHLEN
		String strMessageText;
		strMessageText = T("Elemente wählen") + "," + T("<ESC> um abzubrechen");	
		while (_Element.length()<3) 
		{
   			PrEntity peSelect(strMessageText, ElementWallSF());
	    		if (peSelect.go()==_kOk)
			{
				Entity entArrSelected[0]; 
				entArrSelected = peSelect.set();
				for (int i=0; i<entArrSelected.length(); i++) 	
					_Element.append((ElementWallSF)entArrSelected[i]);
    			}
    			else		// no proper selection 
			{
    				break;
			}
    		}
	}	//_bOnInsert
	

//Standards
	if(_Element.length() < 1)
		{eraseInstance(); return;}

Map			mapBeam, mapDimension;
String			strArticleNumberTemp;
double			dbTempLength, dbTempWidth, dbTempHeight, dbTempVolume;
Vector3d		vecXElement, vecYElement, vecZElement;
CoordSys		csElement;
Beam			bmArrElement[0];
Sheet			shArrElement[0];
double			dbBeamLength, dbBeamHeight, dbBeamWidth;


//read entire map
_Map.readFromXmlFile(_kPathHsbCompany + "\\Articles\\FHAVWandArticles.xml");


// Elemente durchlaufen
 	for (int i=0; i<_Element.length(); i++)
	{
		bmArrElement = _Element[i].beam();
		shArrElement = _Element[i].sheet();
		csElement = _Element[i].coordSys();
		vecXElement = csElement.vecX();
		vecYElement = csElement.vecY();
		vecZElement = csElement.vecZ();
		
		//jeden Beam eines Elements
		for (int j=0; j<bmArrElement.length(); j++)
		{
			if (_Map.hasMap("Beam"))
			{
				//alle Article-Maps durchlaufen
				mapBeam = _Map.getMap("Beam");
				
				for (int l=0; l<mapBeam.length(); l++)
				{
					strArticleNumberTemp = mapBeam.keyAt(l);// ArticleNumber	//reportNotice("\nstrArticleNumberTemp: " + strArticleNumberTemp);
					
					if (mapBeam.hasMap(strArticleNumberTemp))
					{
						//reportNotice("\nDas Map hat einen Artikel namens: " + strArticleNumberTemp);
						mapDimension = mapBeam.getMap(strArticleNumberTemp);//reportNotice("\nmapDimension : " + mapDimension);reportNotice("\nmapDimension.indexAt(Height): " + mapDimension.indexAt("Height"));
						dbTempLength = mapDimension.getDouble(mapDimension.indexAt("Length"));
						dbTempWidth = mapDimension.getDouble(mapDimension.indexAt("Width"));
						dbTempHeight = mapDimension.getDouble(mapDimension.indexAt("Height"));
						dbTempVolume = mapDimension.getDouble(mapDimension.indexAt("Volume"));	
	
//@ thorsten:
// diese if-abfrage macht mir probleme				
		
						//ArtikelNummer in Properties schreiben
						if	(
//								(bmArrElement[j].dD(vecZElement) == dbTempWidth &&	bmArrElement[j].dD(vecXElement) == dbTempHeight)				
//								||
//								(bmArrElement[j].dD(vecXElement) == dbTempWidth && bmArrElement[j].dD(vecZElement) == dbTempHeight)	
//								&&	
//								bmArrElement[j].volume() == dbTempVolume 
//								&&
								abs(bmArrElement[j].dL() - dbTempLength) < U(0.01)
							)
							{
								//reportNotice("\n\n\n");if (dbTempVolume == bmArrElement[j].volume())reportNotice("\nVolumen gleich: " + bmArrElement[j].volume() +  " == " + dbTempVolume);if (dbTempLength == bmArrElement[j].dL())reportNotice("\nLänge gleich: " + bmArrElement[j].dL() +  " == " + dbTempLength);if (dbTempWidth == bmArrElement[j].dD(vecZElement))reportNotice("\nBreite1 gleich: " + bmArrElement[j].dD(vecZElement) +  " == " + dbTempWidth);if (dbTempWidth == bmArrElement[j].dD(vecXElement))reportNotice("\nBreite2 gleich: " + bmArrElement[j].dD(vecXElement) +  " == " + dbTempWidth);if (dbTempHeight == bmArrElement[j].dD(vecZElement))reportNotice("\nHöhe1 gleich: " + bmArrElement[j].dD(vecXElement) +  " == " + dbTempHeight );if (dbTempHeight == bmArrElement[j].dD(vecXElement))reportNotice("\nHöhe2 gleich: " + bmArrElement[j].dD(vecXElement) +  " == " + dbTempHeight );reportNotice("\n\n" + strArticleNumberTemp);
 								bmArrElement[j].setSubLabel(strArticleNumberTemp);
							}
						else															
							{
								double dGG = bmArrElement[j].dL();
								reportNotice("\n " + bmArrElement[j].dL() + " UNGLEICH " + dbTempLength);
							}
					}
				}
			}
		}
		
		Map			mapSheet;
		String			strTempMaterial;
		//jedes Sheet eines Elements
		for (int m=0; m<shArrElement.length(); m++)
		{
			if (_Map.hasMap ("Sheet")) 		//alle Article-Maps durchlaufen
				mapSheet = _Map.getMap ("Sheet");
				
				for (int n=0; n<mapSheet.length(); n++)
				{
					strArticleNumberTemp = mapSheet.keyAt(n);// ArticleNumber
					
					if (mapSheet.hasMap(strArticleNumberTemp))
					{
						mapDimension = mapSheet.getMap(strArticleNumberTemp);
						strTempMaterial = mapDimension.getString(mapDimension.indexAt("Material"));
						//reportNotice("\n" + "\nstrTempMaterial: " + strTempMaterial);
						//reportNotice("\nshArrElement[m].material(): " + shArrElement[m].material());
						
						if (shArrElement[m].material() == strTempMaterial)
							shArrElement[m].setSubLabel(strArticleNumberTemp);
					}			
				}
		}
				
	}
	
	
	
	

#End
#BeginThumbnail




#End
