#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
21.04.2009  -  version 1.0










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
/// Split sheeting at the specified (property) length
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="21.04.2009"></version>

/// <history>
/// AS - 1.00 - 21.04.2009 - Pilot version

//Script uses mm
Unit (1,"mm");
double dEps = U(0.1);

//Maximum sheet length
PropDouble dMaximumSheetLength(0, U(6000), T("Maximum sheet length"));

//Created with an execute key?
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	//Only show the dialog if the execute key is not empty
	if (_kExecuteKey=="")
		showDialog();
	
	//Select a set of elements
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	String strScriptName = "Op-SheetSplit"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[1];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTsl;
	mapTsl.setInt("MasterToSatellite", TRUE);
	//Store the properties to the catalog
	setCatalogFromPropValues("MasterToSatellite");
	
	//Create the satellites
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
	
		lstElements[0] = el;
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
	
	eraseInstance();
	return;
}

//Set the properties from the master to this satellite
if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

//Is there an element selected?
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Selected element
Element el = _Element[0];

//Coordsys
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//line used for sorting
Line lnY(ptEl, vyEl);

Sheet arShZn06[] = el.sheet(-1);

for( int i=0;i<arShZn06.length();i++ ){
	Sheet sh = arShZn06[i];
		
	//No split needed
	int bSplitNeeded = FALSE;
	
	//Point to split.... if needed
	Point3d ptSplit;
	
	//Check the sheet-length
	double dShLength = sh.solidLength();
	if( (dShLength - dEps) > dMaximumSheetLength ){
		bSplitNeeded = TRUE;
		
		//Get the extremes
		Body bdSh = sh.realBody();
		Point3d arPtSh[] = bdSh.allVertices();
		Point3d arPtShY[] = lnY.orderPoints(arPtSh);
		if( arPtShY.length() == 0 )
			continue;
		
		//Set the split location
		ptSplit = arPtShY[0] + vyEl * dMaximumSheetLength;
	}
	else{
		continue;
	}
	
	//Splut needed....?
	if( bSplitNeeded ){
		Sheet arSh[] = sh.dbSplit(Plane(ptSplit, vyEl), 0);
		//Add splitted sheet to the main array.. so they will be checked again
		arShZn06.append(arSh);
	}
}

//Job's done
eraseInstance();

#End
#BeginThumbnail











#End
