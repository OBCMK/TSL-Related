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
Unit (1,"mm");
if (_bOnInsert) {
	
	String strAssemblyPath = _kPathHsbInstall + "\\Custom\\iPro\\hsbiProIO.dll";
	String strType = "hsbSoft.Cad.iPro.HsbiProIOTslHelper";
	String strFunction = "LoadFromiPro";
	Map mapIn;
	Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
	
	//reportNotice("\nReturned map: "+mapOut);
	
	if (mapOut.hasMap("Model") == FALSE) {
		reportNotice("\nUnexpected data returned.");
		eraseInstance();
		return;
	}
	
	Map importMap = mapOut.getMap("Model");
		
	// read modelmap dxx file into mm.map
	ModelMap mm;
	mm.setMap(importMap);
		
	// set some import flags
	ModelMapInterpretSettings mmFlags;
	mmFlags.resolveEntitiesByHandle(TRUE); // default FALSE
	mmFlags.resolveElementsByNumber(FALSE); // default FALSE
	mmFlags.setBeamTypeNameAndColorFromHsbId(TRUE); // default FALSE
	
	// interpret ModelMap
	mm.dbInterpretMap(mmFlags);
	
	// report the entities imported/updated/modified
	Entity importEnts[] = mm.entity();
	reportMessage (T("\n|Number of entities imported:| ") + importEnts.length());

	
	// be sure to request some input if you do not call eraseInstance
	eraseInstance();
	return;
}



#End
#BeginThumbnail


#End
