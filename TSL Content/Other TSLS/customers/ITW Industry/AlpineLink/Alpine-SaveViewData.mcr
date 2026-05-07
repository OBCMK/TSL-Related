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
	
	String strDictionary = "ViewData";
	String strDictEntry = "LayoutMap";
	String strMapKey = "key";
	String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\HSBExport.dll";
	String strType = "hsbExport.hsbTSLExport";
	String strFunctionSet = "SetViewLayoutMapToView";
   	String strFunctionGet = "GetViewLayoutMapFromTempString";

	{ // get string from view and add it to dictionary
	 	String strInAr[0];
		String strOutAr[0];
		strOutAr = callDotNetFunction1( strAssemblyPath, strType, "StoreViewLayoutMapInTempString", strInAr );

		//strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunctionGet , strInAr );
		String strFromView;
		if (strOutAr.length()>0)
			strFromView = strOutAr[0];
		//reportMessage("\nFollowing string returned from view: "+strFromView);
		
		MapObject mo(strDictionary, strDictEntry ); // will do lookup automatically 
		if (!mo.bIsValid()) {
			mo.dbCreate(Map());
		}
		
		//strFromView = "Ret:"+strFromView;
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
