#Version 7
#BeginDescription
Version 1.1   29.07.2005   th@hsbcad.de
   - Postfix '_density' entfernt
Version 1.0   27.07.2005   hs@hsbcad.de
   - schreibt ein Material mit der zugehörigen Dichte in eine *.xml-File

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	PropString sPath (0, "", T("Path"));
	PropString sMat(1, "", T("Material"));
	PropDouble dDen(2, 0, T("Density" + " " + "[kg/m³]"));

// _bOnInsert
	if(_bOnInsert){
		showDialog();
		
		sMat.makeUpper();
		
		// Map
		Map map;
		map.readFromXmlFile(sPath);
		map.setDouble(sMat, dDen);
		map.writeToXmlFile(sPath);
	
	// erase
		eraseInstance();
	
		return;
	}
	



#End
#BeginThumbnail


#End
