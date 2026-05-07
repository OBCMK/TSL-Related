#Version 7
#BeginDescription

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
	U(1,"mm");

	PropString sPath (0, "", T("Path"));
	PropString sPlineName(1,T("Polyline"),T("Name"));


// bOnInsert
	if(_bOnInsert){
		showDialog();
  		//_Pt0 = getPoint(); // select point
  		EntPLine epl = getEntPLine();
		PLine pl = epl.getPLine();
		_Map.readFromXmlFile(sPath);
		_Map.setPLine(sPlineName, pl);
		_Map.writeToXmlFile(sPath);
		eraseInstance();
	}

		
	



#End
#BeginThumbnail

#End
