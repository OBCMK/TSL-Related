#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
14.11.2008  -  version 1.3




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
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
* date: 02.10.2008
* version 1.0: 	Pilot version
* date: 15.10.2008
* version 1.1: 	Adjust the insertion of the nailplates after the nail plate modification
* date: 12.11.2008
* version 1.2: 	Add toolpalette code
*				Assign created beams to elementGroup
* date: 14.11.2008
* version 1.3:Store state in dwg, do not recalc at dwgin
*
*/
//Script uses mm
double dEps = U(.1,"mm");

double dSymbolSize = U(50);

//Properties
PropDouble dColumnHeight(0, U(125), T("|Column height|"));

PropDouble dLPlate(1, U(50), T("|Length nailplate|"));
PropDouble dWPlate(2, U(100), T("|Width nailplate|"));
PropDouble dTPlate(3, U(1.2), T("|Thickness nailplate|"));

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
	
	Beam bmWall = getBeam(T("|Select beam from wall|"));
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more rafters|"), Beam());
	if (ssE.go()) {
		Beam arSelectedBeams[] = ssE.beamSet();

		String strScriptName = "Byggma-WedgeBetweenRafterAndWall"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[2];
		lstBeams[0] = bmWall;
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

//Check if there is a valid beam present
if( _Beam.length() != 2 ){
	eraseInstance();
	return;
}

//Get selected beam
Beam bmWall = _Beam[0];

Beam bm = _Beam[1];
if( !bmWall.bIsValid() || !bm.bIsValid()){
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

//CoordSys world aligned to beam
Vector3d vyW = vyBm;
Vector3d vzW = _ZW;
Vector3d vxW = vyW.crossProduct(vzW);

Point3d ptTopRightBmWall = bmWall.ptCen() + vxW * .5 * bmWall.dD(vxW) + vzW * .5 * bmWall.dD(vzW);
_Pt0 = ptTopRightBmWall;

vxW.vis(_Pt0, 1);
vyW.vis(_Pt0, 3);
vzW.vis(_Pt0, 150);

//Roof angle
double dRoofAngle = _ZW.angleTo(vzBm, -vyBm);

//Project point on beam axis
Line lnBmX(ptOrgBm - vzBm * .5 * bm.dD(vzBm), vxBm);
_Pt0 = lnBmX.intersect(Plane(_Pt0, vxW),0);

//Display
Display dp(-1);

//Draw symbol
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

double dColumnLength = vzW.dotProduct(_Pt0 - ptTopRightBmWall);
double dColumnWidth = bm.dD(vyW);

Beam bmColumn;
bmColumn.dbCreate(_Pt0, vzW, vyW, -vxW, dColumnLength, dColumnWidth, dColumnHeight, -1, 0, 1);
Cut cut(_Pt0, vzBm);
bmColumn.addToolStatic(cut);
bmColumn.setColor(32);
bmColumn.assignToElementGroup(bm.element(), TRUE, 0, 'Z');

//Insert nailPlates
Point3d arPtNailplate[0];
arPtNailplate.append(_Pt0);

String strScriptName = "Byggma-Nailplate"; // name of the script
Vector3d vecUcsX(vxBm);
Vector3d vecUcsY(vzBm);
Beam lstBeams[1];
lstBeams[0] = bm;
Element lstElements[0];
Point3d lstPoints[0];

int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

for( int i=0;i<arPtNailplate.length();i++ ){
	Point3d ptNailplate = arPtNailplate[i];
		
	lstPropDouble.setLength(0);
	lstPropDouble.append(-.5 * dLPlate);
	lstPropDouble.append(dLPlate);
	lstPropDouble.append(dWPlate);
	lstPropDouble.append(dTPlate);
	lstPropDouble.append(-dWPlate);
	
	lstPoints.setLength(0);
	lstPoints.append(ptNailplate);
	
	lstPropString.setLength(0);
	lstPropString.append(T("|Towards insertion point|"));
	lstPropString.append(T("Left"));
	lstPropString.append(T("|Bottom flange|"));
	TslInst tslNailplateLeft;
	tslNailplateLeft.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);

	lstPropString.setLength(0);
	lstPropString.append(T("|Towards insertion point|"));
	lstPropString.append(T("Right"));
	lstPropString.append(T("|Bottom flange|"));
	TslInst tslNailplateRight;
	tslNailplateRight.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

eraseInstance();





#End
#BeginThumbnail



#End
