#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
20.11.2009  -  version 1.8








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates wooden reinforcement plates on I joists. This one is especially for overhangs
/// </summary>

/// <insert>
/// Select a beam and a position
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.06" date="20.11.2009"></version>

/// <history>
/// AS - 1.00 - 04.11.2008 - 	Pilot version
/// AS - 1.01 - 05.11.2008 - 	Assign tsl to element layer
/// AS - 1.02 - 12.11.2008 - 	Add price level and shopdraw info
/// AS - 1.03 - 14.11.2008 - 	Store state in dwg, do not recalc at dwgin
/// AS - 1.04 - 29.01.2009 - 	Add label
/// AS - 1.05 - 20.11.2009 - 	Create beam with beamtype 'sheeting'
/// 								Add option to set beamcode and beamtype 
///								Set default for beamtype (index 20 == sheeting)
/// AS - 1.06 - 20.11.2009 - 	Assign to element of main beam, instead of new beam
/// AS - 1.07 - 20.11.2009 - 	Remove beamtype property
/// AS - 1.08 - 20.11.2009 - 	Update & trigger subassembly tsl, if available
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

double dSymbolSize = U(50);

String sShopdrawInformation = "ABH"; //AH = After Hundegger; BH = Before Hundegger; ABH = After & Before Hundegger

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
PropDouble dWPlate(0, U(100), T("|Width|"));
PropDouble dHPlate(1, U(36), T("|Height|"));
PropDouble dTPlate(2, U(18), T("|Thickness|"));

//Material
PropString sMaterialPlate(1, "36 mm Spikerslag", T("|Material|"));

//Label
PropString sLabel(2, "", T("|Label|"));

PropString sBmCode(4, "", T("|Beamcode|"));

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
		
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more beams|"), Beam());
	if (ssE.go()) {
		Beam arSelectedBeams[] = ssE.beamSet();
		
		String strScriptName = "Byggma-WoodenPlateAtOverhang"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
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
			
			lstBeams.setLength(0);
			lstBeams.append(selectedBm);
			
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

//Side
int nSide = arSSide.find(sSide,2);
int nBmType = _kSheeting;

int bCreateAsBeam = TRUE;

//Check if there is a valid beam present
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected beam
Beam bmMain = _Beam[0];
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
if( vxBm.dotProduct(_ZW) < 0 ){
	vxBm = -bmMain.vecX();
}
Vector3d vzBm = bmMain.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//Find _Pt0
Line lnBmX(ptOrgBm, vxBm);
Point3d arPtBm[] = bmMain.realBody().allVertices();
Point3d arPtBmX[] = lnBmX.orderPoints(arPtBm);
if( arPtBmX.length() == 0 ){
	eraseInstance();
	return;
}
_Pt0 = arPtBmX[0];
Line lnBmY(_Pt0, vyBm);
_Pt0 = lnBmY.intersect(Plane(bmMain.ptCen(), vyBm), U(0));

//CoordSys world aligned to beam
Vector3d vyW = vyBm;
Vector3d vzW = _ZW;
Vector3d vxW = vyW.crossProduct(vzW);
vxW.vis(_Pt0, 1);
vyW.vis(_Pt0, 3);
vzW.vis(_Pt0, 150);

//Roof angle
double dRoofAngle = _ZW.angleTo(vzBm, -vyBm);

//Display
Display dp(-1);

//Draw symbol
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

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

//Apply on the right side
int arNSide[0];
if( nSide == 0 ){//left
	arNSide.append(-1);
}
else if( nSide == 1 ){//right
	arNSide.append(1);
}
else{//both
	arNSide.append(-1);
	arNSide.append(1);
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
for( int i=0;i<arNSide.length();i++ ){
	int nSide = arNSide[i];
	
	Point3d ptNewEntity = _Pt0 - vyBm * nSide * .5 * dWebWidth;
	
	GenBeam gBm;
	if( bCreateAsBeam ){
		Beam bm;
		bm.dbCreate(ptNewEntity, vxW, vyW, vzW, dWPlate, dTPlate, dHPlate, 1, -nSide, 1);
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
		sh.dbCreate(ptNewEntity, vzW, vxW, vyW, dHPlate, dWPlate, dTPlate, 1, 1, -nSide);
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

/*
//Subassembly
TslInst tslSubAssembly = bm.subAssembly();
if( !tslSubAssembly.bIsValid() ){
	String strScriptName = "Byggma-SubAssembly"; // name of the script
	Vector3d vecUcsX(vxBm);
	Vector3d vecUcsY(vzBm);
	Beam lstBeams[1];
	lstBeams[0] = bm;
	Element lstElements[0];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	tslSubAssembly.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

//Add those plates to the sub assembly tsl
Map mapSubAssembly = tslSubAssembly.map();
for( int i=0;i<arCreatedEntity.length();i++ ){
	mapSubAssembly.appendEntity("LinkedEntity", arCreatedEntity[i]);
}
tslSubAssembly.setMap(mapSubAssembly);
tslSubAssembly.transformBy(_XW*0);
*/

eraseInstance();






#End
#BeginThumbnail






#End
