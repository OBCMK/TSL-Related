#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
08.09.2008  -  version 1.3

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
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
* date: 04.09.2008
* version 1.0: 	Pilot version
* version 1.1: 	Make it a master-child tsl
* date: 05.09.2008
* version 1.2: 	Add length and thickness as a property
* date: 08.09.2008
* version 1.3: 	Use planeprofiles to find the right shape of the reinforcement plate
*
*/
//Script uses mm
double dEps = U(.1,"mm");

//Symbol size
double dSymbolSize = U(50);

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
PropDouble dOffset(0, U(0), T("|Offset along beam-axis|"));

//Alignment
double arDFlagX[] = {-1, 0, 1};
String arSFlagX[] = {T("|Towards insertion point|"), T("|Centred|"), T("|Away from insertion point|")};
PropString sAlignmentX(0, arSFlagX, T("Alignment relative to beam-axis"),1);
double dAlignmentX = arDFlagX[arSFlagX.find(sAlignmentX,1)];

//Sides
String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|")};
PropString sSide(1, arSSide, T("|Apply reinforcement plate on|"),2);
int nSide = arSSide.find(sSide,2);

PropDouble dLReinforcementPlate(1, U(500), T("|Length of reinforcement plate|"));
PropDouble dWReinforcementPlate (2, U(18), T("|Thickness of reinforcement plate|"));

PropString sMaterial(2, "18 mm Plywood", T("|Material|"));

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more beams|"), Beam());
	if (ssE.go()) {
		Beam arSelectedBeams[] = ssE.beamSet();

		//insertion point
		_Pt0 = getPoint(T("|Select an insertion point|"));
		
		String strScriptName = "Byggma-ReinforcementPlate"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[0];
		
		Point3d lstPoints[1];
		lstPoints[0] = _Pt0;
		int lstPropInt[0];
		double lstPropDouble[0];
		lstPropDouble.append(dOffset);
		String lstPropString[0];
		lstPropString.append(sAlignmentX);
		lstPropString.append(sSide);
		
		for( int i=0;i<arSelectedBeams.length();i++ ){
			Beam selectedBm = arSelectedBeams[i];
			
			lstBeams.setLength(0);
			lstBeams.append(selectedBm);
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
		}
	}
	
	return;
}

//Check if there is a valid beam present
if( _Beam.length() == 0 ){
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
if( vxBm.dotProduct(_ZW) < 0 ){
	vxBm = -bm.vecX();
}
Vector3d vzBm = bm.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//Shape of beam
PlaneProfile ppBm(CoordSys(ptOrgBm, vzBm, vxBm, vyBm));
ppBm = bm.realBody().shadowProfile(Plane(ptOrgBm, vyBm));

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
double dVerticalGap;
if( mapExtrProfiles.hasMap(sExtrProfile) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfile);
	
	dProfileHeight = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidth = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeight = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidth = mapThisExtrProfile.getDouble("WebWidth");
	dVerticalGap = mapThisExtrProfile.getDouble("VerticalGap");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}

double dWebHeight = dProfileHeight - 2 * dFlangeHeight;

//Insertion point for reinforcement plate
Point3d ptReinforcementPlate = _Pt0 + vxBm * dOffset;

//Calculate insertion point
//double dWReinforcementPlate = (dFlangeWidth - dWebWidth)/2;
double dHReinforcementPlate = dProfileHeight - 2 * dFlangeHeight - dVerticalGap;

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
	if( _Map.keyAt(i) == "ReinforcementPlate" ){
		Entity ent = _Map.getEntity(i);
		ent.dbErase();
		_Map.removeAt(i, TRUE);
		i--;
	}
}

//Create plates on the one or two sides of the beam
for( int s=0;s<arNSide.length();s++ ){
	int nSide = arNSide[s];
	
	//Insertion point
	Point3d ptInsertReinforcementPlate = ptReinforcementPlate - vyBm * nSide * .5 * (dWReinforcementPlate + dWebWidth);
	
	//Main shape of reinforcement plate
	Point3d ptA = ptInsertReinforcementPlate - vzBm * .5 * dHReinforcementPlate - vxBm * -(dAlignmentX-1) * .5 * dLReinforcementPlate;
	Point3d ptB = ptA + vxBm * dLReinforcementPlate;
	Point3d ptC = ptB + vzBm * dHReinforcementPlate;
	Point3d ptD = ptC - vxBm * dLReinforcementPlate;
	PLine plSh(ptA, ptB, ptC, ptD);
	plSh.close();
	PlaneProfile ppSh(CoordSys(ptInsertReinforcementPlate, vzBm, vxBm, vyBm));
	ppSh.joinRing(plSh, _kAdd);
	
	//Subtract original beam shape
	int bSheetProfileModified = ppSh.intersectWith(ppBm);
	
	//Create sheet
	Sheet shPlate;
	shPlate.dbCreate(ppSh, dWReinforcementPlate);
	_Map.appendEntity("ReinforcementPlate", shPlate);
	shPlate.setMaterial(sMaterial);
	shPlate.setColor(40);
}

#End
#BeginThumbnail


#End
