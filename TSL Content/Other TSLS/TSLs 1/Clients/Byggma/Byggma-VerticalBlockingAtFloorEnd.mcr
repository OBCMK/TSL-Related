#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
02.02.2009  -  version 1.1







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
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 29.01.2009
* version 1.0: 	Pilot version
* date: 02.02.2009
* version 1.1: 	Swap width and height on bm.dbCreate(...);
*
*/
//Script uses mm
double dEps = U(.1,"mm");

//Symbol size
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

//Properties
//Sides
String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|")};
PropString sSide(0, arSSide, T("|Apply vertical blocking on|"),2);

PropDouble dBmW(0, U(53), T("|Width of blocking|"));
PropDouble dBmH(1, U(200), T("|Height of blocking|"));

PropString sLabel(1, "", T("|Label|"));

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(2, arSPriceLevel, T("|Price level|"));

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

		_Pt0 = getPoint(T("|Select an insertion point|"));
		
		String strScriptName = "Byggma-VerticalBlockingAtFloorEnd"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[1];
		Element lstElements[0];
		
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedBeams.length();i++ ){
			Beam selectedBm = arSelectedBeams[i];
			Element el = selectedBm.element();
			
			lstBeams[0] = selectedBm;
			
			Line lnBm(selectedBm.ptCen(), selectedBm.vecX());
			_Pt0 = lnBm.closestPointTo(_Pt0);
			
			lstPoints[0] = _Pt0;
				
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
	eraseInstance();
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

int nSide = arSSide.find(sSide,2);

//Check if there is a valid beam present
if( _Beam.length() != 1 ){
	eraseInstance();
	return;
}

//Get selected beam
Beam bm = _Beam[0];
if( !bm.bIsValid() ){
	eraseInstance();
	return;
}

//CoordSys of beam
Point3d ptOrgBm = bm.ptCen();
Vector3d vxBm = bm.vecX();
if( vxBm.dotProduct(_Pt0 - bm.ptCen()) < 0 ){
	vxBm = -bm.vecX();
}
Vector3d vzBm = bm.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//Project point on beam axis
Line lnBmX(ptOrgBm, vxBm);
_Pt0 = lnBmX.closestPointTo(_Pt0);

//Draw symbol
Display dp(-1);
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

//Get information on the extrusion profile
String sExtrProfile = bm.extrProfile();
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

//Remove old beam first
for( int i=0;i<_Map.length();i++ ){
	if( _Map.keyAt(i) == "CreatedEntity" ){
		Entity ent = _Map.getEntity(i);
		ent.dbErase();
		_Map.removeAt(i, TRUE);
		i--;
	}
}

//Create plates on the one or two sides of the beam
Entity arCreatedEntity[0];
for( int s=0;s<arNSide.length();s++ ){
	int nSide = arNSide[s];
	
	//Insertion point
	Point3d ptInsertEntity = _Pt0 - vyBm * nSide * .5 * (dBmW + dFlangeWidth);
	
	Beam bm;
	bm.dbCreate(ptInsertEntity, vzBm, -vyBm, -vxBm, dProfileHeight, dBmW, dBmH, 0, 0, 1);
	_Map.appendEntity("CreatedEntity", bm);
	bm.setColor(32);
	bm.setLabel(sLabel);
	bm.setSubLabel(sPriceLevel);
	bm.assignToElementGroup(bm.element(), TRUE, 0, 'Z');

	arCreatedEntity.append(bm);
}

//Subassembly
TslInst tslSubAssembly = bm.subAssembly();
if( !tslSubAssembly.bIsValid() ){
	String strScriptName = "Byggma-SubAssembly"; // name of the script
	Vector3d vecUcsX(vxBm);
	Vector3d vecUcsY(vzBm);
	Beam lstBeams[1];
	lstBeams[0] = bm;
	Element lstElements[0];
	
	Point3d lstPoints[1];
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

//Erase this tsl
eraseInstance();











#End
#BeginThumbnail

#End
