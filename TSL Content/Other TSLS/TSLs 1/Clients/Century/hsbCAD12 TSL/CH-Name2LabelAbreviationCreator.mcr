#Version 7
#BeginDescription
Version 1.0   02.12.2005   th@hsbCAD.de
   - creates label abreviations from name
   - writes external xml-file in the current hsbCompany folder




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
// basics and props
	PropString sName(0, "", T("Name"));
	PropString sLab(1, "", T("Label Abreviation"));
	PropInt nColor(0, -2, T("Color"));
	
	String sPath = _kPathHsbCompany + "\\hsbName2Label.xml";
	
	_Map.readFromXmlFile(sPath);
	String sList[0];
	for (int i=0; i<_Map.length(); i++) {
		if (_Map.hasString(i)) { //&& (_Map.keyAt(i)=="Key")
		
			// color
			int nCol;
			if (_Map.hasInt(i))
				nCol = _Map.getInt(i);
			else
				nCol = -2;
		
			// name and abrev
			String sVal = _Map.keyAt(i) + " - " + _Map.getString(i) + " - " + T("Color") + ": " + nCol;
			sList.append(sVal);
		}	
	}
	
	for (int i = 0; i < sList.length();i++)
		for (int j = 0; j < sList.length()-1;j++)	
			if (sList[j] > sList[j+1]){
				String sTmp = sList[j];
				sList[j] = sList[j+1];
				sList[j+1] = sTmp;	
			}		
	
	
	
	
	PropString sName2Lab(2, sList, T("Name - Label (read only)"));
	sName.setDescription(T("The Name of the entity must be unique.") + "\n" + T("An entry of the same name will overwrite the previous entry in the file"));
	sLab.setDescription(T("The abreviation as label may cover multiple names."));	
	nColor.setDescription(T("Sets the default color of the selected entity. -1 = ByLayer, -2 = do not change"));
	sName2Lab.setDescription(T("information only"));
	

// _bOnInsert
	if(_bOnInsert){
		showDialog();	
		sName.makeUpper();
		sLab.makeUpper();
		if (sName == "" || sLab == ""){
			reportMessage("\n" + T("Name and Label must have more than 1 character.") + "\n" +
				T("No entry added"));
			eraseInstance();
			return;
		}			
		_Map.readFromXmlFile(sPath);
		_Map.setString(sName, sLab);
		_Map.setInt(sName + "_Color", nColor);
		_Map.writeToXmlFile(sPath);
	
	// erase
		eraseInstance();
		return;
	}




#End
#BeginThumbnail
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
C`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!__]D`
`




#End
