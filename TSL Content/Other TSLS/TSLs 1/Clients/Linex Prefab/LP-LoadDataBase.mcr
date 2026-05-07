#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
25.08.2009  -  version 1.1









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
/// <summary Lang=en>
/// This tsl loads the database
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.01" date="25.08.2009"></version>

/// <history>
/// AS - 1.00 - 21.08.2009 	- Pilot version
/// AS - 1.00 - 25.08.2009 	- Function name changed
/// </history>

//Used for logging
int nLogLevel = 0;

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

String sTriggerRequestReload = T("Reload database for this floorgroup");
addRecalcTrigger(_kContext, sTriggerRequestReload );

//Insert
if( _bOnInsert || _kExecuteKey == sTriggerRequestReload ){
	if( _bOnInsert && insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	Group floorGroup;
	if( _bOnInsert ){
		int bFloorGroupIsCurrent = FALSE;
		if( (_kCurrentGroup.namePart(1) != "") && (_kCurrentGroup.namePart(2) == "") ){
			bFloorGroupIsCurrent = TRUE;
			_Map.setString("FloorGroup", _kCurrentGroup.name());
		}
		if( !bFloorGroupIsCurrent ){
			reportWarning("\nSet floorgroup current!");
			eraseInstance();
			return;
		}
		floorGroup = _kCurrentGroup;
	}
	else{
		if( _Map.hasString("FloorGroup") ){
			floorGroup = Group(_Map.getString("FloorGroup"));
			floorGroup.addEntity(_ThisInst, TRUE);
			
			_Map.removeAt("FloorGroup", TRUE);
		}
		else{
			Group arGrp[] = _ThisInst.groups();
			for( int i=0;i<arGrp.length();i++ ){
				floorGroup= arGrp[0];
				break;
			}
		}
	}
	
	Entity arEnt[] = floorGroup.collectEntities(TRUE, Element(), _kModelSpace);
	arEnt.append(floorGroup.collectEntities(TRUE, GenBeam(), _kModelSpace));

	//Show a message with the number of entities to export
	reportMessage("\n"+arEnt.length()+" possible beams and sheets to number");
	
	//Select an insertion point..
	if( _bOnInsert ){
		_Pt0 = getPoint(T("Select a point"));
	
		//Make this tsl 'The one and only!'..
		Entity arEntTslInst[] = _kCurrentGroup.collectEntities(TRUE, TslInst(), _kModelSpace);
		for( int i=0;i<arEntTslInst.length();i++ ){
			TslInst tsl = (TslInst)arEntTslInst[i];
			if( !tsl.bIsValid() )continue;
			
			//check if there is already a tsl with this name. Erase that one
			if( tsl.scriptName() == "LP-LoadDataBase" ){
				//Erase tsl which has the same name
				tsl.dbErase();
			}
		}
		//This tsl is 'The one and only!'
	}
	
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
	
	//Store the head information
	_Map.setMap("Heads", mapOut);
	
	//Add time of insertion
	String sInsertionTime;
	sInsertionTime.formatTime("%B %d, %Y, %H:%M:%S");
	_Map.setString("InsertionTime", sInsertionTime);
	
	if( _bOnInsert )
		return;
}

Group grpFloor = Group();
if( _Map.hasString("FloorGroup") ){
	grpFloor = Group(_Map.getString("FloorGroup"));
	grpFloor.addEntity(_ThisInst, TRUE);
	
	_Map.removeAt("FloorGroup", TRUE);
}
else{
	Group arGrp[] = _ThisInst.groups();
	for( int i=0;i<arGrp.length();i++ ){
		grpFloor = arGrp[0];
		break;
	}
}

//Display
Display dp(-1);
dp.dimStyle(sDimStyle);
dp.textHeight(U(150));

//Draw insertion time
String sInsertionTime;
sInsertionTime = _Map.getString("InsertionTime");
dp.draw("Floorgroup: " + grpFloor.name(), _Pt0, _XW, _YW, 1, 3);
dp.draw("Database loaded at: ", _Pt0, _XW, _YW, 1, 0);
dp.draw(sInsertionTime, _Pt0, _XW, _YW, 1, -3);





#End
#BeginThumbnail

#End
