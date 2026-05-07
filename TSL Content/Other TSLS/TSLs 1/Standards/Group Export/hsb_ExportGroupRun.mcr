#Version 8
#BeginDescription
Runs Export Group
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2011 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
*/

Unit(1,"mm");

// Get the list of available Export Groups add as property for user to select.
String strAssemblyPath = _kPathHsbInstall + "\\Export\\hsbSoft.Cad.IO.dll";
String strType = "hsbSoft.Cad.IO.HsbIOTslHelper";
String strFunction = "GetGroups";
String strInAr[0];
String arGroupNames[] = callDotNetFunction1(strAssemblyPath, strType, strFunction, strInAr);

// Setup the property to show the list of reports.
PropString strGroup(0, arGroupNames, "Group", 0);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();

	// Let the user select the entities they want to include in the export.
	PrEntity ssE(T("|Select entities to be exported|"));
	if (!ssE.go()) {
		eraseInstance();
		return;
	}
		
	_Entity = ssE.set();
	reportMessage (T("\n|Number of entities selected:| ") + _Entity.length());

	return;
}

if (_Entity.length()<1)
{
	reportMessage (T("\n|No Entities selected:| ") + _Entity.length());
	eraseInstance();
	return;
}

// set some export flags
ModelMapComposeSettings mmFlags;
mmFlags.addSolidInfo(TRUE); // default FALSE
mmFlags.addAnalysedToolInfo(TRUE); // default FALSE
mmFlags.addElemToolInfo(TRUE); // default FALSE
mmFlags.addConstructionToolInfo(FALSE); // default FALSE
mmFlags.addHardwareInfo(TRUE); // default FALSE
mmFlags.addRoofplanesAboveWallsAndRoofSectionsForRoofs(FALSE); // default FALSE
mmFlags.addCollectionDefinitions(TRUE); // default FALSE
// compose ModelMap
ModelMap mm;
mm.setEntities(_Entity);
mm.dbComposeMap(mmFlags);
// write modelmap to dxx file
String strFileName = _kPathPersonalTemp + "\\export.dxx";
String strOutput = _kPathDwg;
mm.writeToDxxFile(strFileName);

// Call the hsbExporter program.
// e.g. /file:"C:\MyFile\export.dxx" /output:"C:\My output folder" /mode:Group /export:"My Group"
String parameter = "\"" + strFileName + "\" /mode:Group /export:\"" + strGroup + "\" /output:\"" + strOutput + "\"";
reportMessage("\n" + parameter + "\n");
int nRet = spawn_detach("",_kPathHsbInstall+"\\Export\\hsbExporter.exe", parameter, "");

eraseInstance();
return;

#End
#BeginThumbnail


#End
