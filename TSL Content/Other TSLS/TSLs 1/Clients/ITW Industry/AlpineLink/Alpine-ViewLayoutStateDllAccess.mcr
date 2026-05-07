#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnInsert) {
	
	String strDictionary = "ViewLayout";
	String strDictEntry = "TheOne";
	String strMapKey = "key";
	String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\HSBExport.dll";
	String strType = "hsbExport.hsbTSLExport";
	String strFunctionSet = "SetViewLayoutMapToView";
   	String strFunctionGet = "GetViewLayoutMapFromTempString";

	// fill in the map with just something
	if (1) {
		MapObject mo(strDictionary, strDictEntry ); // will do lookup automatically 
		if (!mo.bIsValid()) {
			mo.dbCreate(Map());
		}
		Map mp;
		mp.setString(strMapKey ,"abcdefgh");
		mo.setMap(mp);
	}
	
	{ // get the string from our dictionary, and send it over to view
		MapObject mo(strDictionary, strDictEntry ); // will do lookup automatically 
		if (!mo.bIsValid()) {
			reportMessage("\nThe dict object did not exist");
			eraseInstance(); return;
		}
		String strFromDict = mo.map().getString(strMapKey);
		
	 	String strInAr[0];
		strInAr.append(strFromDict);	
		reportMessage("\nFollowing string send to view: "+strInAr[0]);
		callDotNetFunction1( strAssemblyPath, strType, strFunctionSet , strInAr );
	}
	
	{ // get string from view and add it to dictionary
	 	String strInAr[0];
		String strOutAr[0];
		strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunctionGet , strInAr );
		String strFromView;
		if (strOutAr.length()>0)
			strFromView = strOutAr[0];
		reportMessage("\nFollowing string returned from view: "+strFromView);
		
		MapObject mo(strDictionary, strDictEntry ); // will do lookup automatically 
		if (!mo.bIsValid()) {
			mo.dbCreate(Map());
		}
		
		strFromView = "Ret:"+strFromView;
		Map mp;
		mp.setString(strMapKey, strFromView);
		mo.setMap(mp);
	}

	eraseInstance();
	return;
}

#End
#BeginThumbnail


#End
