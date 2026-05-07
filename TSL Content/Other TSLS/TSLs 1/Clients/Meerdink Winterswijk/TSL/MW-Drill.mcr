#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.01.2009  -  version 1.0
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2009 by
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
*
* REVISION HISTORY
* ----------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 06.01.2009
* version 1.0: 	Pilot version
*
*/
Unit(1,"mm");

//Symbol size
double dSymbolSize = U(10);

int nD = 0;
PropDouble dxTool1(nD, 50, T("|X-Position|")); nD++;
PropDouble dyTool1(nD, -35, T("|Y-Position|")); nD++;
PropDouble dDiamTool1(nD, U(8), T("|Diameter|")); nD++;
PropDouble dDepthTool1(nD, U(0), T("|Depth|")); nD++;

PropString sFastener(0, "Fastener", T("|Fastener|"));
PropString sArticleNumber(1, "00000", T("|Articlenumber|"));

//vx cannot flip when the beam is made shorter or moved. Store it in the map.
Vector3d vx = _X0;
if( _Map.hasVector3d("vx") ){
	vx = _Map.getVector3d("vx");
}
else{
	_Map.setVector3d("vx", vx);
}
Vector3d vz = _Z0;
Vector3d vy = vz.crossProduct(vx);
//CoordSys
CoordSys cs(_Pt0, vx, vy, vz);
//cs.vis();
//Reference point
Point3d ptFace = _Pt0 + _Z0 * .5 * _H0;

//Displays
Display dp(-1);
dp.textHeight(.2*dSymbolSize);

//Origin point for tool											Diameter									Depth
Point3d arPtTool[0];												double arDDiamTool[0];					double arDDepthTool[0];
arPtTool.append(ptFace + vx * dxTool1 + vy * dyTool1);			arDDiamTool.append(dDiamTool1);		arDDepthTool.append(dDepthTool1);

for( int i=0;i<arPtTool.length();i++ ){
	Point3d ptTool = arPtTool[i];
	double dDiamTool = arDDiamTool[i];
	double dDepthTool = arDDepthTool[i];
	if( dDepthTool == 0 )dDepthTool = U(1000);
	
	ptTool.vis(i);
	
	Drill drill(ptTool + vz * U(10), ptTool - vz * (dDepthTool + U(10)), .5*dDiamTool);
	_Beam0.addTool(drill);
	dp.draw(sFastener, ptTool, vx, vy, 1, 0, _kDevice);
	
	assignToGroups(_Beam0);
	exportToDxi(TRUE);
	dxaout("HSBARTICLENUMBER",sArticleNumber);
	dxaout("HSBDESCRIPTION01",sFastener);
	dxaout("HSBQUANTITY",1);
}


//Draw symbol
dp.draw(PLine(_Pt0 + vx * dSymbolSize, _Pt0 - vx * dSymbolSize));
dp.draw(PLine(_Pt0 + vx * .8 * dSymbolSize + vy * .1 * dSymbolSize, _Pt0 + vx * dSymbolSize, _Pt0 + vx * .8 * dSymbolSize  - vy * .1 * dSymbolSize, _Pt0 + vx * .8 * dSymbolSize + vy * .1 * dSymbolSize));
dp.draw("X", _Pt0 + vx * 1.1 * dSymbolSize, vx, vy, 1, 0, _kDeviceX);
dp.draw(PLine(_Pt0 + vy * dSymbolSize, _Pt0 - vy * dSymbolSize));
dp.draw(PLine(_Pt0 + vy * .8 * dSymbolSize + vx * .1 * dSymbolSize, _Pt0 + vy * dSymbolSize, _Pt0 + vy * .8 * dSymbolSize  - vx * .1 * dSymbolSize, _Pt0 + vy * .8 * dSymbolSize + vx * .1 * dSymbolSize));
dp.draw("Y", _Pt0 + vy * 1.3 * dSymbolSize, vx, vy, 0, 1, _kDeviceX);
dp.draw(PLine(_Pt0 + vz * dSymbolSize, _Pt0 - vz * dSymbolSize));
dp.draw(scriptName(), _Pt0, vx, vy, 1.2, 4, _kDeviceX);
#End
#BeginThumbnail

#End
