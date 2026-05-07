#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
16.12.2009  -  version 1.4



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// 
/// </summary>

/// <insert>
/// Select the steel beam and the beams which must be cut out. 
/// Satelite tsls will be inserted for each connection.
/// </insert>

/// <remark Lang=en>
/// This tsl uses the Byggma-SteelBeamConnection
/// </remark>

/// <version  value="1.04" date="16.12.2009"></version>

/// <history>
/// AS - 1.00 - 03.11.2009	- Pilot version
/// AS - 1.01 - 17.11.2009	- Change gap to radius of web
/// AS - 1.02 - 18.11.2009	- Undo the 'readonly' status of the properties
/// AS - 1.03 - 10.12.2009	- Add properties to create plates in satelite tsl
/// AS - 1.04 - 16.12.2009 - 	Add option for side positioning of plates: 'No plates' is added
/// </hsitory>

// gap between two beams
PropDouble dGapToWebRadius(0, U(3), T("|Gap to radius of web|"));
//dGapToWebRadius.setReadOnly(TRUE);

// gap to side
PropDouble dGapToSide(1, U(10), T("|Gap to side|"));
//dGapToSide.setReadOnly(TRUE);

// width at top
PropDouble dWidthTopMill(2, U(40), T("|Width milling at top|"));

String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|"), T("|No plates|")};
PropString sSide(0, arSSide, T("|Apply reinforcement plate on|"),2);

PropDouble dLReinforcementPlate(3, U(500), T("|Length of reinforcement plate|"));
PropDouble dWReinforcementPlate (4, U(18), T("|Thickness of reinforcement plate|"));

PropString sMaterial(1, "18 mm Plywood", T("|Material|"));

PropString sLabel(2, "", T("|Label|"));

PropString sBmCode(3, "", T("|Beamcode|"));

PropDouble dGapTopFlange(5, U(4), T("|Gap top-flange|"));
PropDouble dGapBottomFlange(6, U(0), T("|Gap bottom-flange|"));

//Apply cuts
String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sApplyFrontCut(4, arSYesNo, T("|Apply front cut|"));

PropString sApplyEndCut(5, arSYesNo, T("|Apply end cut|"));

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(6, arSPriceLevel, T("|Price level|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();
	
	Beam bmSteel = getBeam(T("|Select steel beam|"));
	_Beam.setLength(0);
	_Beam.append(bmSteel);
	
	PrEntity ssE(T("|Select beams to attach to the steel beam|"), Beam());
	if( ssE.go() ){
		Beam arSelectedBeam[] = ssE.beamSet();
		_Beam.append(arSelectedBeam);
	}
	
	return;
}

Beam bmSteel = _Beam[0];
Plane pnSteel(bmSteel.ptCen(), bmSteel.vecY());

// attributes for dbcreate of tslinst
String strScriptName = "Byggma-SteelBeamConnection";
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[2];
lstBeams[1] = bmSteel;
Element lstElements[0];

Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[5];
lstPropDouble[0] = dGapToWebRadius;
lstPropDouble[1] = dGapToSide;
lstPropDouble[2] = dWidthTopMill;
lstPropDouble[3] = dLReinforcementPlate;
lstPropDouble[4] = dWReinforcementPlate;
String lstPropString[7];
lstPropString[0] = sSide;
lstPropString[1] = sMaterial;
lstPropString[2] = sLabel;
lstPropString[3] = sBmCode;
lstPropString[4] = sApplyFrontCut;
lstPropString[5] = sApplyEndCut;
lstPropString[6] = sPriceLevel;
Map mapTsl;

for( int i=1;i<_Beam.length();i++ ){
	// selected beam
	Beam selectedBm = _Beam[i];
	// line along with beam axis, used to find split location
	Line lnBm(selectedBm.ptCen(), selectedBm.vecX());
	
	// split beam
	Point3d ptSplit = lnBm.intersect(pnSteel, 0);
	Beam bmNew = selectedBm.dbSplit(ptSplit, ptSplit);
	
	// create connections
	Beam arBm[] = {selectedBm, bmNew};
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		lstBeams[0] = bm;
					
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
	}
}

eraseInstance();


#End
#BeginThumbnail





#End
