#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
02.02.2009  -  version 1.5








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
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
* date: 21.10.2008
* version 1.0: 	Pilot version
* date: 11.11.2008
* version 1.1:	Tsl assigned to element.
*				FreeProfile added static
* date: 12.11.2008
* version 1.2:	Toolpalette code added
* date: 13.11.2008
* version 1.3:	Added a property to remove this tsl.
*				Store state in dwg, do not recalc on dwgIn
* date: 02.02.2009
* version 1.4:	Tool (freeProfile) replaced with a House
* version 1.5:	Make it a freeprofile again.. radius is a property
*
*/
//Script uses mm
double dEps = U(.1,"mm");

//Symbol size
double dSymbolSize = U(50);

//Properties
PropDouble dWidthCut(0, U(10), T("|Width of cut|"));
PropDouble dDepthCut(1, U(50), T("|Depth of cut|"));
PropDouble dOffsetBottomFlange(2, U(150), T("|Offset from bottom-flange|"));

PropDouble dRadiusCorners(3, U(5), T("|Radius corners|"));

String arSYesNo[] = {
	T("|Yes|"),
	T("|No|")
};
int arNYesNo[] = {
	_kYes,
	_kNo
};
PropString sRemoveThisInstance(0, arSYesNo, T("Remove this tsl after the tooling is added"),1);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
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

		_Pt0 = getPoint(T("|Select a point for a side|"));

		String strScriptName = "Byggma-CutAtFloorBeams"; // name of the script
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
			
			lstBeams[0] = selectedBm;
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

int bRemoveThisInstance = arNYesNo[arSYesNo.find(sRemoveThisInstance, 1)];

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

Element el = bm.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}
assignToElementGroup(el, TRUE, 0, 'E');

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

//Shape of beam
PlaneProfile ppBm(CoordSys(ptOrgBm, vzBm, vxBm, vyBm));
Body bdBm = bm.realBody();
ppBm = bdBm.shadowProfile(Plane(ptOrgBm, vyBm));

//Project point on beam axis, at beam-end
Point3d ptBmMin = bm.ptCen() - vxBm * .5 * bm.solidLength();//bm.ptRef() + vxBm * bm.dLMin() - vzBm * .5 * bm.dD(vzBm);
Point3d ptBmMax = bm.ptCen() + vxBm * .5 * bm.solidLength();//bm.ptRef() + vxBm * bm.dLMax() - vzBm * .5 * bm.dD(vzBm);

Vector3d vxTool;
int bDirection;
if( abs(vxBm.dotProduct(ptBmMin - _Pt0)) < abs(vxBm.dotProduct(ptBmMax - _Pt0)) ){
	_Pt0 = ptBmMin;
	vxTool = vxBm;
	bDirection = _kCWise;
}
else{
	_Pt0 = ptBmMax;
	vxTool = -vxBm;
	bDirection = _kCCWise;
}

_Pt0 = Line(bm.ptCen(), vxBm).closestPointTo(_Pt0);
_Pt0  -= vzBm * .5 * bm.dD(vzBm);

//Draw symbol
Display dp(-1);
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

Point3d ptCutB = _Pt0 + vzBm * (dOffsetBottomFlange - .5 * dWidthCut);
//House tool(ptCutB, vxTool, vzBm, vyBm, 2*dDepthCut, dWidthCut, U(500), 0, 0, 0, _kFemaleSide, _kRound);

Point3d ptCutBInside = ptCutB + vxTool * (dDepthCut - .5 * dRadiusCorners);
PLine plTool(vyBm);
plTool.addVertex(ptCutB);
plTool.addVertex(ptCutBInside);
plTool.addVertex(ptCutBInside + vxTool * dRadiusCorners + vzBm * dRadiusCorners, dRadiusCorners, bDirection);
plTool.addVertex(ptCutBInside + vxTool * dRadiusCorners + vzBm * (dWidthCut - dRadiusCorners));
plTool.addVertex(ptCutBInside + vzBm * dWidthCut, dRadiusCorners, bDirection);
plTool.addVertex(ptCutB + vzBm * dWidthCut);
plTool.close();

FreeProfile tool(plTool, Body(plTool,vyBm).ptCen());
bm.addTool(tool);

if( bRemoveThisInstance ){
	bm.addToolStatic(tool);
	eraseInstance();
	return;
}



#End
#BeginThumbnail





#End
