#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
20.11.2009  -  version 1.7












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates wooden reinforcement plates on I joists. This one is used at steelconnection
/// </summary>

/// <insert>
/// Select a beam and a position
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.07" date="20.11.2009"></version>

/// <history>
/// AS - 1.00 - 06.11.2008 - 	Pilot version
/// AS - 1.01 - 07.11.2008 - 	Gap at bottom removed, 
///								Side of steelbeam added, 
///								Tooling is permanent (addToolStatic)
/// AS - 1.02 - 13.11.2008 - 	Store state in dwg, do not recalc at dwgIn
/// AS - 1.03 - 29.01.2009 - 	Add label
/// AS - 1.04 - 20.11.2009 - 	Create beam with beamtype 'sheeting'
///								Add option to set beamcode and beamtype 
///								Set default for beamtype (index 20 == sheeting)
/// AS - 1.05 - 20.11.2009 - 	Assign to element of main beam, instead of new beam
/// AS - 1.06 - 20.11.2009 - 	Remove beamtype property
/// AS - 1.07 - 20.11.2009 - 	Update & trigger subassembly tsl, if available
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

double dSymbolSize = U(50);

String sShopdrawInformation = "AH"; //AH = After Hundegger; BH = Before Hundegger; ABH = After & Before Hundegger

//Catalogue information on the extrusion profiles
String sFileLocation = _kPathHsbCompany+"\\Profile";
String sFileName = "ByggmaProfileCatalogue.xml";
String sFullPath = sFileLocation + "\\" + sFileName;
//Read this into a local map
Map mapExtrProfiles;
int bMapIsRead = mapExtrProfiles.readFromXmlFile(sFullPath);
if( !bMapIsRead ){
	reportWarning(TN("|The following file is missing:|")+"\n"+sFullPath);
	eraseInstance();
	return;
} 

//Sides
String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|")};
PropString sSide(0, arSSide, T("|Apply reinforcement plate on|"),2);

//Sizes
PropDouble dWPlate(0, U(100), T("|Length|"));
//PropDouble dHPlate(1, U(36), T("|Height|"));
PropDouble dTPlate(1, U(18), T("|Thickness|"));

//Distance to flanges
//PropDouble dGapTopFlange(2, U(4), T("|Gap top-flange|"));
double dGapTopFlange = 0;
PropDouble dGapBottomFlange(2, U(0), T("|Gap bottom-flange|"));

//Material
PropString sMaterialPlate(1, "Plywood", T("|Material|"));

//Label
PropString sLabel(2, "", T("|Label|"));

PropString sBmCode(4, "", T("|Beamcode|"));

//Gaps to steel beam
PropDouble dGapWeb(3, U(10), T("|Clearance to the steel beam web|"));
PropDouble dGapFlange(4, U(6), T("|Clearance to the steel beam flange|"));

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(3, arSPriceLevel, T("|Price level|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	Beam bmSteel = getBeam(T("|Select steel beam|"));
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more beams|"), Beam());
	if (ssE.go()) {
		Beam arSelectedBeams[] = ssE.beamSet();
		
		String strScriptName = "Byggma-WoodenPlateAtSteelBeam"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[2];
		lstBeams[0] = bmSteel;
		Element lstElements[0];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedBeams.length();i++ ){
			Beam selectedBm = arSelectedBeams[i];
			lstBeams[1] = selectedBm;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

int nSide = arSSide.find(sSide,2);
int nBmType = _kSheeting;

int bCreateAsBeam = TRUE;

//Check if there is a valid beam present
if( _Beam.length() < 2 ){
	eraseInstance();
	return;
}

//Get selected beams
Beam bmSteel = _Beam[0];
if( !bmSteel.bIsValid() ){
	eraseInstance();
	return;
}

Beam bmMain = _Beam[1];
if( !bmMain.bIsValid() ){
	eraseInstance();
	return;
}

Element el = bmMain.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}
assignToElementGroup(el, TRUE, 0, 'E');

//CoordSys of beam
Point3d ptOrgBm = bmMain.ptCen();
Vector3d vxBm = bmMain.vecX();
if( vxBm.dotProduct((_XW + _YW)) < 0 ){
	vxBm = -bmMain.vecX();
}
Vector3d vzBm = bmMain.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//CoordSys of steel beam
Point3d ptOrgBmSteel = bmSteel.ptCen();
Vector3d vxBmSteel = bmSteel.vecX();
if( vxBmSteel.dotProduct(vyBm) < 0 ){
	vxBmSteel = -bmSteel.vecX();
}
Vector3d vzBmSteel = bmSteel.vecD(_ZW);
if( vzBmSteel.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBmSteel = -vzBmSteel;
}
Vector3d vyBmSteel = vzBmSteel.crossProduct(vxBmSteel);

//Find _Pt0
Line lnBmX(ptOrgBm + vzBm * .5 * (dGapBottomFlange - dGapTopFlange), vxBm);
_Pt0 = lnBmX.intersect(Plane(bmSteel.ptCen(), vyBmSteel), U(0));

//CoordSys world aligned to beam
Vector3d vyW = vyBm;
Vector3d vzW = _ZW;
Vector3d vxW = vyW.crossProduct(vzW);
vxW.vis(_Pt0, 1);
vyW.vis(_Pt0, 3);
vzW.vis(_Pt0, 150);

//Display
Display dp(-1);

//Draw symbol
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

//Get information on the extrusion profile
String sExtrProfileBmSteel = bmSteel.extrProfile();
double dProfileHeightBmSteel;
double dFlangeWidthBmSteel;
double dFlangeHeightBmSteel;
double dWebWidthBmSteel;
if( mapExtrProfiles.hasMap(sExtrProfileBmSteel) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfileBmSteel);
	
	dProfileHeightBmSteel = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidthBmSteel = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeightBmSteel = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidthBmSteel = mapThisExtrProfile.getDouble("WebWidth");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeightBmSteel = dProfileHeightBmSteel - 2 * dFlangeHeightBmSteel;

//Get information on the extrusion profile
String sExtrProfile = bmMain.extrProfile();
PlaneProfile ppBmProfileShape = ExtrProfile(sExtrProfile).planeProfile();
ppBmProfileShape.vis();
double dProfileHeight;
double dFlangeWidth;
double dFlangeHeight;
double dWebWidth;
if( mapExtrProfiles.hasMap(sExtrProfile) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfile);
	
	dProfileHeight = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidth = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeight = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidth = mapThisExtrProfile.getDouble("WebWidth");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeight = dProfileHeight - 2 * dFlangeHeight;

//Height of plate
double dHPlate = dWebHeight - (dGapBottomFlange + dGapTopFlange);

//Points to create a plate
Point3d arPtPlate[0];
Point3d arPtBmCut[0];		int arNFlagX[0];		int arNFlagY[0];

//Apply on the right side
int arNSideBmSteel[0];
if( nSide == 0 ){//left
	arNSideBmSteel.append(-1);
}
else if( nSide == 1 ){//right
	arNSideBmSteel.append(1);
}
else{//both
	arNSideBmSteel.append(-1);
	arNSideBmSteel.append(1);
}

int arNSide[] = {
	-1,
	1
};
for( int i=0;i<arNSideBmSteel.length();i++ ){
	int nSideBmSteel = arNSideBmSteel[i];
	for( int j=0;j<arNSide.length();j++ ){
		int nSideBm = arNSide[j];
		arPtPlate.append(
			_Pt0 + 
			vxBm * nSideBmSteel * (.5 * dWebWidthBmSteel + .5 * dWPlate + dGapWeb) + 
			vyBm * nSideBm * .5 * (dWebWidth + dTPlate)			
		);
		
		Point3d ptBmCut = ptOrgBmSteel + vyBmSteel * -nSideBmSteel * (.5 * dFlangeWidthBmSteel + dGapFlange) + vzBmSteel * nSideBm * (.5 * dWebHeightBmSteel - dGapFlange);
		if( nSideBm == -1 ) ptBmCut -= vzBmSteel * dGapFlange;
		
		arPtBmCut.append(ptBmCut);
		arNFlagX.append(-nSideBmSteel);
		arNFlagY.append(nSideBm);
	}
}

//Erase previously created entities
for( int i=0;i<_Map.length();i++ ){
	if( _Map.keyAt(i) == "CreatedEntity" ){
		Entity ent = _Map.getEntity(i);
		ent.dbErase();
		_Map.removeAt(i, FALSE);
		i--;
	}
}

Entity arCreatedEntity[0];
GenBeam arCreatedGenBeam[0];
for( int i=0;i<arPtPlate.length();i++ ){
	Point3d ptNewEntity = arPtPlate[i];
	
	GenBeam gBm;
	if( bCreateAsBeam ){
		Beam bm;
		bm.dbCreate(ptNewEntity, vxBm, vyBm, vzBm, dWPlate, dTPlate, dHPlate, 0, 0, 0);
		_Map.appendEntity("CreatedEntity", bm);
		bm.setMaterial(sMaterialPlate);
		bm.setColor(40);
		bm.setLabel(sLabel);
		bm.setSubLabel(sPriceLevel);
		bm.setSubLabel2(sShopdrawInformation);
		bm.setBeamCode(sBmCode);
		bm.setType(nBmType);
	
		bm.assignToElementGroup(bmMain.element(), TRUE, 0, 'Z');
		
		gBm = bm;
	}
	else{
		Sheet sh;
		sh.dbCreate(ptNewEntity, vxBm, vzBm, vyBm, dWPlate, dHPlate, dTPlate, 0, 0, 0);
		sh.setColor(40);
		sh.setMaterial(sMaterialPlate);
		sh.setLabel(sLabel);
		sh.setSubLabel(sPriceLevel);
		sh.setSubLabel2(sShopdrawInformation);
		sh.assignToElementGroup(bmMain.element(), TRUE, 0, 'Z');
		_Map.appendEntity("CreatedEntity", sh);
		
		gBm = sh;
	}
	
	arCreatedEntity.append(gBm);
	arCreatedGenBeam.append(gBm);
}

for( int i=0;i<arPtBmCut.length();i++ ){
	Point3d ptBmCut = arPtBmCut[i] + vxBmSteel * vxBmSteel.dotProduct(_Pt0 - arPtBmCut[i]);ptBmCut.vis(1);
	int nFlagX = arNFlagX[i];
	int nFlagY = arNFlagY[i];
	
	BeamCut bmCut(ptBmCut, vxBm, vzBm, vyBm, dGapFlange + .5 * dFlangeWidthBmSteel, U(500), U(500), nFlagX, nFlagY, 0);
	Body bdBmCut = bmCut.cuttingBody();
	for( int j=0;j<arCreatedGenBeam.length();j++ ){
		GenBeam gBm = arCreatedGenBeam[j];
		
		gBm.addToolStatic(bmCut);		
	}
	//int nNrOfToolsApplied = bmCut.addMeToGenBeamsIntersect(arCreatedGenBeam);
}

//Subassembly
TslInst tslSubAssembly = bmMain.subAssembly();
if( tslSubAssembly.bIsValid() ){
	//Add those plates to the sub assembly tsl
	Map mapSubAssembly = tslSubAssembly.map();
	for( int i=0;i<arCreatedEntity.length();i++ ){
		mapSubAssembly.appendEntity("SubEntity", arCreatedEntity[i]);
	}
	tslSubAssembly.setMap(mapSubAssembly);
	
	tslSubAssembly.transformBy(_XW*0);
}

eraseInstance();







#End
#BeginThumbnail









#End
