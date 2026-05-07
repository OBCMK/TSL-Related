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
	
	PrEntity ssE(T("|Select entities to be exported|"));
	if (!ssE.go()) {
		eraseInstance();
		return;
	}
	Entity ents[] = ssE.set();
	reportMessage (T("\n|Number of entities selected:| ") + ents.length());
	
	// set some export flags
	ModelMapComposeSettings mmOutFlags;
	mmOutFlags.addSolidInfo(TRUE); // default FALSE
	mmOutFlags.addAnalysedToolInfo(TRUE); // default FALSE
	mmOutFlags.addElemToolInfo(TRUE); // default FALSE
	mmOutFlags.addConstructionToolInfo(TRUE); // default FALSE
	mmOutFlags.addHardwareInfo(TRUE); // default FALSE
	mmOutFlags.addRoofplanesAboveWallsAndRoofSectionsForRoofs(TRUE); // default FALSE
	mmOutFlags.addCollectionDefinitions(TRUE); // default FALSE
	
	// compose ModelMap
	ModelMap mmOut;
	mmOut.setEntities(ents);
	mmOut.dbComposeMap(mmOutFlags);
	
	String strAssemblyPath = _kPathHsbInstall + "\\Export\\hsbSoft.Cad.IO.dll";
	String strType = "hsbSoft.Cad.IO.HsbIOTslHelper";
	String strFunction = "RunExporter";
	Map mapIn;
	mapIn.setInt("Save",0);
	mapIn.setMap("EntityMap",mmOut.map());
	mapIn.setString("Output", _kPathDwg);
	mapIn.setString("Group", "My Group");
	Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
	
	if (mapOut.hasMap("ExportMap[]") == FALSE) {
		reportNotice("\nUnexpected data returned.");
		eraseInstance();
		return;
	}

	// be sure to request some input if you do not call eraseInstance
	eraseInstance();
	return;
}



#End
#BeginThumbnail


#End
