#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
21.08.2009  -  version 1.0









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl loads the database
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="21.08.2009"></version>

/// <history>
/// AS - 1.00 - 09.03.2009 	- Pilot version
/// </history>

//Used for logging
int nLogLevel = 0;

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

if( _bOnInsert ){
	_Pt0 = getPoint();
	return;
}

Group floorGroup = _kCurrentGroup;

Entity arEnt[] = floorGroup.collectEntities(TRUE, Element(), _kModelSpace);
arEnt.append(floorGroup.collectEntities(TRUE, GenBeam(), _kModelSpace));

//Show a message with the number of entities to export
reportMessage("\n"+arEnt.length()+" possible beams and sheets to number");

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
mmOut.setEntities(arEnt);
mmOut.dbComposeMap(mmOutFlags);

int modelMapExported = mmOut.writeToDxxFile("C:\\temp\\linex.dxx");

String strAssemblyPath = _kPathHsbInstall + "\\Utilities\\HsbDatabase\\hsbCadDbase.exe";
String strType = "hsbCadDbase.HsbDatabase";
String strFunction = "LoadTslDatabase";
Map mapIn;
mapIn.setMap("Model",mmOut.map());

Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
reportNotice("\nReturned map: "+mapOut);

//Display
Display dp(-1);
dp.dimStyle(sDimStyle);
dp.textHeight(U(150));

//Draw insertion time
dp.draw("Floorgroup: " + floorGroup.name(), _Pt0, _XW, _YW, 1, 3);






#End
#BeginThumbnail

#End
