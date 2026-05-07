#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
25.02.2010  -  version 1.6











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl starts the analyzeHead function of the database in the background.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.06" date="25.02.2010"></version>

/// <history>
/// AS - 1.00 - 21.08.2009 	- Pilot version
/// AS - 1.01 - 25.08.2009 	- Function name changed
/// AS - 1.02 - 14.09.2009 	- Renamed from LoadDatabase to AnalyzeHeads
/// AS - 1.03 - 11.01.2010 	- Only analyze heads from current delivery
/// AS - 1.04 - 13.01.2010 	- Only export genbeams from current delivery
/// AS - 1.05 - 15.01.2010 	- Change text for custom action
/// AS - 1.06 - 25.02.2010 	- Add a check if there is a delivery selected
/// </history>

//Used for logging
int nLogLevel = 0;

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

String sTriggerRequestReload = T("Analyze heads for the current delivery");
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
	
	//Select an insertion point..
	if( _bOnInsert )
		_Pt0 = getPoint(T("Select a point"));
	
	//Make this tsl 'The one and only!'.. and find the delivery tsl for this floorgroup
	Entity arEntTslInst[] = _kCurrentGroup.collectEntities(TRUE, TslInst(), _kModelSpace);
	TslInst tslDelivery;
	for( int i=0;i<arEntTslInst.length();i++ ){
		TslInst tsl = (TslInst)arEntTslInst[i];
		if( !tsl.bIsValid() )continue;
		
		//check if there is already a tsl with this name. Erase that one
		if( _bOnInsert && tsl.scriptName() == "LP-AnalyzeHeads" ){
			//Erase tsl which has the same name
			tsl.dbErase();
		}
		else if( tsl.scriptName() == "LP-Delivery" ){
			tslDelivery = tsl;
		}
	}
	//This tsl is 'The one and only!'
	if( !tslDelivery.bIsValid() ){
		reportWarning(TN("|Create a delivery first!|"));
		eraseInstance();
		return;
	}
	
	// collect the entities to analyze, they must be part of the current delivery.
	String arSElNameInCurrentDelivery[0];
	// all deliveries
	Map mapAllDeliveries = tslDelivery.map();
	
	String arSDeliveryName[0];
	Map arMapDelivery[0];
	for( int i=0;i<mapAllDeliveries.length();i++ ){
		if( mapAllDeliveries.hasMap(i) && mapAllDeliveries.keyAt(i) == "DELIVERY" ){
			Map mapDelivery = mapAllDeliveries.getMap(i);
			arMapDelivery.append(mapDelivery);
			arSDeliveryName.append(mapDelivery.getString("NAME"));
		}
	}
	
	String sDeliveryName = tslDelivery.propString(T("|Delivery name|"));
	int nDeliveryIndex = arSDeliveryName.find(sDeliveryName,0);
	
	// information of this delivery
	Map mapDelivery = arMapDelivery[nDeliveryIndex];
	Map mapDeliveryGroup = mapDelivery.getMap("DELIVERYGROUP");
	int nAmountGroup = mapDeliveryGroup.getInt("AMOUNT");
	int nAmountItem = 0;
	
	for( int i=0;i<mapDeliveryGroup.length();i++ ){
		if( mapDeliveryGroup.hasMap(i) && mapDeliveryGroup.keyAt(i) == "DELIVERYITEM" ){
			Map mapDeliveryItem = mapDeliveryGroup.getMap(i);
			String sElementNumber = mapDeliveryItem.getString("NAME");
			if( mapDeliveryItem.getInt("AMOUNT") > 0 )
				arSElNameInCurrentDelivery.append(sElementNumber);
		}
	}
	
	Entity arEntTmp[] = floorGroup.collectEntities(TRUE, Element(), _kModelSpace);
	Entity arEnt[0];
	for( int i=0;i<arEntTmp.length();i++ ){
		Element el = (Element)arEntTmp[i];
		if( arSElNameInCurrentDelivery.find(el.number()) != -1 ){
			arEnt.append(el);
			GenBeam arGenBeam[] = el.genBeam();
			for( int j=0;j<arGenBeam.length();j++ )
				arEnt.append(arGenBeam[j]);
		}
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
	
	String strAssemblyPath = _kPathHsbInstall + "\\Utilities\\HsbDatabase\\hsbCadDbase.exe";
	String strType = "hsbCadDbase.HsbDatabase";
	String strFunction = "LoadTslDatabase";
	Map mapIn;
	mapIn.setMap("Model",mmOut.map());
	
	int modelMapExported = mapIn.writeToDxxFile("C:\\temp\\linexMapIn.dxx");
	Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
	int modelMapOutExported = mapOut.writeToDxxFile("C:\\temp\\linexMapOut.dxx");

	//Store the head information
	_Map.setMap("HEADS", mapOut);
	
	//Add time of insertion
	String sInsertionTime;
	sInsertionTime.formatTime("%B %d, %Y, %H:%M:%S");
	_Map.setString("InsertionTime", sInsertionTime);
	
	if( _bOnInsert )
		return;
}

String sTriggerResetShopdrawStatus = T("Reset shopdraw status");
addRecalcTrigger(_kContext, sTriggerResetShopdrawStatus );

//reset shopdraw status
if( _kExecuteKey == sTriggerResetShopdrawStatus ){
	Map mpHeads = _Map.getMap("HEADS");
	for( int i=0;i<mpHeads.length();i++ ){
		if( mpHeads.keyAt(i) != "HEAD" )
			continue;
		
		Map mpHead = mpHeads.getMap(i);
		mpHead.setInt("Shopdrawn", FALSE);
		mpHeads.appendMap("HEAD", mpHead);
		mpHeads.swapLastWith(i);
		mpHeads.removeAt(mpHeads.length()-1, FALSE);
	}
	_Map.setMap("HEADS", mpHeads);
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
dp.draw("Heads analyzed at: ", _Pt0, _XW, _YW, 1, 0);
dp.draw(sInsertionTime, _Pt0, _XW, _YW, 1, -3);







#End
#BeginThumbnail



#End
