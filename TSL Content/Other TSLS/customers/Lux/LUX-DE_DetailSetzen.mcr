#Version 8
#BeginDescription
/// Version 1.3   30.01.2009   th@hsbCAD.de
/// Beschreibung erg‰nzt

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL definiert weiﬂt einem Deckenelement ein Detail aus einer TSL basierten Detailbibliothek zu
/// </summary>

/// <remark Lang=de>
/// Restiktive Abh‰ngigkeiten zu allen LUX-DE_xxx TSL's
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <version  value="1.3" date="30january09"></version>

/// History
/// Version 1.3   30.01.2009   th@hsbCAD.de
/// Beschreibung erg‰nzt
/// Version 1.2   25.01.2008   th@hsbCAD.de
/// Version 1.1   10.01.2008   th@hsbCAD.de


// basics and props
	U(1,"mm");
	
// query catalog
	String sDetailPath= _kPathHsbWallDetail+ "\\\\LUX-DetailCatalog.xml";
	_Map.readFromXmlFile(sDetailPath);	

// query project catalog and append to _Map
	String sProjectPath = dwgFullName().left(dwgFullName().length() - dwgName().length()-5)+ "\LUX-ProjectDetailCatalog.xml";	
	Map mapProj;
	mapProj.readFromXmlFile(sProjectPath);
	for (int i=0; i < mapProj.length();i++)
	{
		if (mapProj.hasMap(i))
			_Map.setMap(mapProj.keyAt(i),mapProj.getMap(i));	
		if (mapProj.hasInt(i))
			_Map.setInt(mapProj.keyAt(i),mapProj.getInt(i));	
		if (mapProj.hasDouble(i))
			_Map.setDouble(mapProj.keyAt(i),mapProj.getDouble(i));	
		if (mapProj.hasString(i))
			_Map.setString(mapProj.keyAt(i),mapProj.getString(i));							
	}


// append all details found in map
	String sArDefaultDetail[0];
	
	for (int i = 0; i < _Map.length();i++)
		if (_Map.hasMap(i))
			sArDefaultDetail.append(_Map.keyAt(i));	

//order entries
	for (int i = 0; i < sArDefaultDetail.length();i++)	
		for (int j = 0; j < sArDefaultDetail.length()-1;j++)	
		{
			String s1 = sArDefaultDetail[j];
			String s2 = sArDefaultDetail[j+1];
			if (s1>s2)
			{
				String sTmp = sArDefaultDetail[j];
				sArDefaultDetail[j] = sArDefaultDetail[j+1];
				sArDefaultDetail[j+1] = sTmp;
			}
		}
	sArDefaultDetail.append(T("|None|"));
		
	PropString sCurrentDetail(0,"", T("|Current detail|"));
	sCurrentDetail.setReadOnly(TRUE);
	PropString sNewDetail(1,sArDefaultDetail , T("|New detail|"));		
	
	
// on insert
	if (_bOnInsert)
	{
		ElementRoof el = getElementRoof();
		_Pt0 = getPoint();

	// determine closest edge
		ElemRoofEdge edges[] = el.elemRoofEdges();
		double dDistMin=U(200000);
		int nEdge = -1;
		for (int t=0; t<edges.length(); t++)
		{
			PLine pl(edges[t].ptNodeOther(),edges[t].ptNode());
			Point3d pt = pl.closestPointTo(_Pt0);
			double dDist = Vector3d(pt-_Pt0).length();
			if (dDist<dDistMin)
			{
				dDistMin=dDist;
				nEdge = t;	
			}
		}
		sCurrentDetail.set(edges[nEdge].constrDetail());
		
	showDialog(T("|_Default|")); 

	// change the detail name
		if (nEdge>-1)
		{
			edges[nEdge].setBIsDefault(false);
			// assign blank detailname if NONE selected
			if (sNewDetail == sArDefaultDetail[sArDefaultDetail.length()-1])
				sNewDetail.set("");
			edges[nEdge].setConstrDetail(sNewDetail);
			el.setElemRoofEdges(edges);
		}		

		eraseInstance();
		return;
	}

	



#End
#BeginThumbnail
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
+````245.1*Y"8((`
`


#End
