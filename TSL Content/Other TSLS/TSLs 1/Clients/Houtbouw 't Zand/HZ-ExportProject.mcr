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

Unit(1,"mm");
if (_bOnInsert) {
	PrEntity ssE(T("|Select entities to be exported|"));
	if (!ssE.go()) {
		eraseInstance();
		return;
	}
	
	Entity ents[] = ssE.set();
	reportMessage (T("\n|Number of entities selected:| ") + ents.length());
	
	// set some export flags
	ModelMapComposeSettings mmFlags;
	mmFlags.addSolidInfo(TRUE); // default FALSE
	mmFlags.addAnalysedToolInfo(TRUE); // default FALSE
	mmFlags.addElemToolInfo(TRUE); // default FALSE
	mmFlags.addConstructionToolInfo(TRUE); // default FALSE
	mmFlags.addHardwareInfo(TRUE); // default FALSE
	mmFlags.addRoofplanesAboveWallsAndRoofSectionsForRoofs(TRUE); // default FALSE
	mmFlags.addCollectionDefinitions(TRUE); // default FALSE
	
	// compose ModelMap
	ModelMap mm;
	mm.setEntities(ents);
	mm.dbComposeMap(mmFlags);
	
	// write modelmap to dxx file
	String sProjectNumber = projectNumber();
	String sFileName = sProjectNumber.token(0,".") + sProjectNumber.token(1,".");
	
	String sFullFileName = _kPathDwg + "\\" + sFileName + ".dxx";
	mm.writeToDxxFile(sFullFileName);
	
	// launch viewer
	String strViewerExe = _kPathHsbInstall + "\\Utilities\\DxxExplorer\\DXExplorer.exe";
	spawn("", strViewerExe, sFullFileName, "");
	
	eraseInstance();
	return;
}


#End
#BeginThumbnail

#End
