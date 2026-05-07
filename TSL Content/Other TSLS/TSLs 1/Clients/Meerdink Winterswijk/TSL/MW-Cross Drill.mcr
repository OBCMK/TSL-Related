#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
15.01.2009  -  version 1.1

#End
#Type X
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 1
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
* date: 15.01.2009
* version 1.1: 	Add property to switch Z-direction
*
*/
Unit(1,"mm");

//Symbol size
double dSymbolSize = U(10);

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sSwitchZDirection(0, arSYesNo, T("|Switch Z-Direction|"));
int nSwitchZDirection = arNYesNo[arSYesNo.find(sSwitchZDirection)];

int nD = 0;
PropDouble dxTool1(nD, 50, T("|X-Position tool 1|")); nD++;
PropDouble dyTool1(nD, -35, T("|Y-Position tool 1|")); nD++;
PropDouble dDiamTool1(nD, U(8), T("|Diameter tool 1|")); nD++;

PropDouble dxTool2(nD, 50, T("|X-Position tool 2|")); nD++;
PropDouble dyTool2(nD, 0, T("|Y-Position tool 2|")); nD++;
PropDouble dDiamTool2(nD, U(8), T("|Diameter tool 2|")); nD++;

PropDouble dxTool3(nD, 50, T("|X-Position tool 3|")); nD++;
PropDouble dyTool3(nD, 35, T("|Y-Position tool 3|")); nD++;
PropDouble dDiamTool3(nD, U(8), T("|Diameter tool 3|")); nD++;

PropDouble dxTool4(nD, 0, T("|X-Position tool 4|")); nD++;
PropDouble dyTool4(nD, 0, T("|Y-Position tool 4|")); nD++;
PropDouble dDiamTool4(nD, U(8), T("|Diameter tool 4|")); nD++;

PropDouble dxTool5(nD, 0, T("|X-Position tool 5|")); nD++;
PropDouble dyTool5(nD, 0, T("|Y-Position tool 5|")); nD++;
PropDouble dDiamTool5(nD, U(8), T("|Diameter tool 5|")); nD++;

PropDouble dxTool6(nD, 0, T("|X-Position tool 6|")); nD++;
PropDouble dyTool6(nD, 0, T("|Y-Position tool 6|")); nD++;
PropDouble dDiamTool6(nD, U(8), T("|Diameter tool 6|")); nD++;

PropDouble dxTool7(nD, 0, T("|X-Position tool 7|")); nD++;
PropDouble dyTool7(nD, 0, T("|Y-Position tool 7|")); nD++;
PropDouble dDiamTool7(nD, U(8), T("|Diameter tool 7|")); nD++;

PropDouble dxTool8(nD, 0, T("|X-Position tool 8|")); nD++;
PropDouble dyTool8(nD, 0, T("|Y-Position tool 8|")); nD++;
PropDouble dDiamTool8(nD, U(8), T("|Diameter tool 8|")); nD++;

PropDouble dxTool9(nD, 0, T("|X-Position tool 9|")); nD++;
PropDouble dyTool9(nD, 0, T("|Y-Position tool 9|")); nD++;
PropDouble dDiamTool9(nD, U(8), T("|Diameter tool 9|")); nD++;

//vx cannot flip when the beam is made shorter or moved. Store it in the map.
Vector3d vx = _X0;
if( _Map.hasVector3d("vx") ){
	vx = _Map.getVector3d("vx");
}
else{
	_Map.setVector3d("vx", vx);
}
Vector3d vz = _Z0;
if( nSwitchZDirection ){
	vz = -vz;
}
Vector3d vy = vz.crossProduct(vx);
//CoordSys
CoordSys cs(_Pt0, vx, vy, vz);
//cs.vis();

Point3d arPtTool[0];												double arDDiamTool[0];					//String s
arPtTool.append(_Pt0 + vx * dxTool1 + vy * dyTool1);			arDDiamTool.append(dDiamTool1);
arPtTool.append(_Pt0 + vx * dxTool2 + vy * dyTool2);			arDDiamTool.append(dDiamTool2);
arPtTool.append(_Pt0 + vx * dxTool3 + vy * dyTool3);			arDDiamTool.append(dDiamTool3);
arPtTool.append(_Pt0 + vx * dxTool4 + vy * dyTool4);			arDDiamTool.append(dDiamTool4);
arPtTool.append(_Pt0 + vx * dxTool5 + vy * dyTool5);			arDDiamTool.append(dDiamTool5);
arPtTool.append(_Pt0 + vx * dxTool6 + vy * dyTool6);			arDDiamTool.append(dDiamTool6);
arPtTool.append(_Pt0 + vx * dxTool7 + vy * dyTool7);			arDDiamTool.append(dDiamTool7);
arPtTool.append(_Pt0 + vx * dxTool8 + vy * dyTool8);			arDDiamTool.append(dDiamTool8);
arPtTool.append(_Pt0 + vx * dxTool9 + vy * dyTool9);			arDDiamTool.append(dDiamTool9);

for( int i=0;i<arPtTool.length();i++ ){
	Point3d ptTool = arPtTool[i];
	double dDiamTool = arDDiamTool[i];
	
	ptTool.vis(i);
	
	Drill drill(ptTool + vz * U(500), ptTool - vz * U(500), .5*dDiamTool);
	_Beam0.addTool(drill);
	_Beam1.addTool(drill);
}

//Displays
Display dp(-1);
dp.textHeight(.2*dSymbolSize);
//Draw symbol
dp.draw(PLine(_Pt0 + vx * dSymbolSize, _Pt0 - vx * dSymbolSize));
dp.draw(PLine(_Pt0 + vx * .8 * dSymbolSize + vy * .1 * dSymbolSize, _Pt0 + vx * dSymbolSize, _Pt0 + vx * .8 * dSymbolSize  - vy * .1 * dSymbolSize, _Pt0 + vx * .8 * dSymbolSize + vy * .1 * dSymbolSize));
dp.draw("X", _Pt0 + vx * 1.1 * dSymbolSize, vx, vy, 1, 0, _kDeviceX);
dp.draw(PLine(_Pt0 + vy * dSymbolSize, _Pt0 - vy * dSymbolSize));
dp.draw(PLine(_Pt0 + vy * .8 * dSymbolSize + vx * .1 * dSymbolSize, _Pt0 + vy * dSymbolSize, _Pt0 + vy * .8 * dSymbolSize  - vx * .1 * dSymbolSize, _Pt0 + vy * .8 * dSymbolSize + vx * .1 * dSymbolSize));
dp.draw("Y", _Pt0 + vy * 1.3 * dSymbolSize, vx, vy, 0, 1, _kDeviceX);
dp.draw(PLine(_Pt0 + vz * dSymbolSize, _Pt0 - vz * dSymbolSize));
dp.draw(scriptName(), _Pt0, vx, vy, 1.2, 4, _kDeviceX);


// Automatic recorded v1.1
#End
#BeginThumbnail


#End
