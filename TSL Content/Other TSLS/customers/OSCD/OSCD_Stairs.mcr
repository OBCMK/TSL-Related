#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
14.04.2008  -  version 1.0 Release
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
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 14.04.2008
* version 1.0: Release Version
*
*/

// basics and props
U(1,"mm");

String sArNY[] = { T("No"), T("Yes")};

PropDouble dThicknessFloorSheet(0, U(22), T("Thickness Floor Sheet"));
PropDouble dThicknessFloorConcrete(1, U(150), T("Thickness Floor Concrete"));
PropDouble dThicknessRoofSheet(2, U(22), T("Thickness Roof Sheet"));
PropDouble dThicknessRoofConcrete(3, U(150), T("Thickness Roof Concrete"));

PropDouble dThicknessTimber(4, U(20), T("Thickness Timber"));

PropDouble dSpan(5, U(2000), T("Span"));
PropDouble dWidth(6, U(800), T("Width"));

PropInt nSteps(0, 5, T("Number of Steps"));

double dGoing=U(20);
double dRiser=U(20);
double dWaste=U(10);
double dDepth=U(10);

//PropDouble dXX(0, 0, T("Double"));
//PropString sXX(0, "hsbCAD", T("String"));

// on insert
if (_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	showDialogOnce();	
	_Pt0=getPoint(T("Pick Starting Point"));
	_PtG.append(getPoint(T("Pick a Point to show the direction")));
	
	ERoofPlane roofplaneRoof = getERoofPlane(T("Select Roof Plane"));
	_Entity.append(roofplaneRoof );
	ERoofPlane roofplaneFloor = getERoofPlane(T("Select Floor Plane"));
	_Entity.append(roofplaneFloor);
	return;
}	
//end on insert

if (_Entity.length()==0) return;
ERoofPlane roofplRoof = (ERoofPlane)_Entity[0];
if (!roofplRoof .bIsValid()) return;

PLine plineRoof = roofplRoof.plEnvelope();
//plineRoof .vis(1);
ERoofPlane roofplFloor = (ERoofPlane)_Entity[1];
if (!roofplFloor.bIsValid()) return;
PLine plineFloor = roofplFloor.plEnvelope();
//plineFloor.vis(1);

CoordSys csRoof = roofplRoof.coordSys();
//csRoof.vis(1);
CoordSys csFloor = roofplFloor.coordSys();
//csFloor.vis(1);


//Validate if the planes are perpendicular to ZW

if (abs(csRoof.vecZ().dotProduct(_ZW))<0.99 || abs(csFloor.vecZ().dotProduct(_ZW))<0.99)
{
	reportMessage(T("The planes are not perpendicular to ZW"));
	eraseInstance();
	return;
}
Display dp (-1);

//Planes of roof and floor
Plane plnRoof (csRoof.ptOrg(), csRoof.vecZ());
Plane plnFloor (csFloor.ptOrg(), csFloor.vecZ());

Vector3d vecZ=_ZW;
vecZ.vis(_Pt0, 2);

//Project the starting point
_Pt0=plnRoof.closestPointTo(_Pt0);
Vector3d vecDirection=_PtG[0]-_Pt0;
vecDirection=vecDirection.projectVector(plnRoof);
vecDirection.normalize();
vecDirection.vis(_Pt0, 2);

//The heightest point to the stairs
Point3d ptEnd=_Pt0+vecZ*(dThicknessRoofSheet+dThicknessFloorConcrete);
ptEnd.vis();

Point3d ptAux=_Pt0+vecDirection*dSpan;
Line lnVer(ptAux, vecZ);

Point3d ptBase=lnVer.intersect(plnFloor, U(0));
//ptBase.vis();

Point3d ptStart=ptBase+vecZ*(dThicknessRoofSheet+dThicknessRoofConcrete);
ptStart.vis();


Vector3d vecAngle=ptStart-ptEnd;
vecAngle.normalize();
vecAngle.vis(_Pt0, 3);
//Find the Point in the floor




Vector3d vecLateral=_ZW.crossProduct(vecDirection);
vecLateral.vis(_Pt0, 4);

Vector3d vecZStair=vecAngle.crossProduct(vecLateral);
vecZStair.vis(_Pt0, 5);

Plane plnStair(_Pt0, vecZStair);

//Body to create the PLines
Body bdAll[0];

//Body of the base of the stair
Body bdBase (_Pt0, vecAngle, vecLateral, vecZStair, U(15000), U(dWidth), U(dThicknessTimber), 0, 0, -1 );
Cut ctTop (_Pt0, vecZ);
Cut ctBottom (ptBase+vecZ*(dThicknessFloorSheet), -vecZ);
bdBase.addTool(ctTop, 1);
bdBase.addTool(ctBottom, 1);
dp.draw(bdBase);
bdBase.vis();

bdAll.append(bdBase);


Body bdTotal=bdBase;
double dDist=((ptStart-ptEnd).length())/nSteps;

Vector3d vecUp=-vecAngle;

double dSRiser=abs(vecZ.dotProduct(ptStart-(ptStart+vecUp*U(dDist))));
double dSGoing=abs(vecDirection.dotProduct(ptStart-(ptStart+vecUp*U(dDist))));

PLine pLineSide(vecLateral);

Point3d ptWaste[0];
Point3d ptDepth[0];

Point3d ptGoing[0];

for (int i=0; i<nSteps; i++)
{
	if (nSteps>35 || nSteps<3)
		return;

	
	Point3d ptStep=ptStart+vecUp*U(dDist*i);
	//ptStep.vis(3+i);
	pLineSide.addVertex(ptStep);
	Point3d ptStep2=ptStep-vecDirection*(dThicknessTimber);
	//ptStep2.vis(3+i);
	pLineSide.addVertex(ptStep2);

	Point3d ptUp=ptStep-vecDirection*(dThicknessTimber)+vecZ*U(dSRiser);
	//ptUp.vis(3+i);
	pLineSide.addVertex(ptUp);

	Body bdTimber (ptStep, vecLateral, vecZ, vecDirection, U(dWidth), U(dSRiser), U(dThicknessTimber), 0, 1, -1 );
	dp.draw(bdTimber);
	bdAll.append(bdTimber);

	bdTotal.addPart(bdTimber);
	//bdTimber.vis();
	
	if (i==(nSteps-3))
	{
		ptWaste.append(ptStep2);
		ptDepth.append(ptStep2);
		ptGoing.append(ptStep+vecZ*U(dSRiser));
	}
	if (i==(nSteps-2))
	{
		//ptRise.append(ptUp);
		ptGoing.append(ptStep+vecZ*U(dSRiser));
	}

}

Line lnXWa(ptWaste[0], vecZ);
ptDepth.append(lnXWa.intersect(plnStair, 0));

ptWaste.append(plnStair.closestPointTo(ptWaste[0]));


pLineSide.addVertex(ptEnd);
pLineSide.addVertex(_Pt0);
pLineSide.addVertex(ptBase);
pLineSide.close();

pLineSide.vis(2);


PLine plLeft=pLineSide;
plLeft.transformBy(vecLateral*(dWidth*0.5));

PLine plRight=pLineSide;
plRight.transformBy(-vecLateral*(dWidth*0.5));

Body bdLeft (plLeft, vecLateral*dThicknessTimber, -1);
bdLeft.addTool(ctBottom, 1);
bdAll.append(bdLeft);

Body bdRight (plRight, vecLateral*dThicknessTimber, 1);
bdRight.addTool(ctBottom, 1);
bdAll.append(bdRight);

//bdLeft.vis();
//bdRight.vis();

bdTotal.addPart(bdLeft);
bdTotal.addPart(bdRight);
bdTotal.addTool(ctBottom, 1);

dp.draw(bdTotal);

//Add the information to the shopdraw
Plane plX (_Pt0, vecDirection); //Front
Plane plY (_Pt0+vecLateral*(dWidth*0.5), vecLateral); //Side
Plane plZ (_Pt0, vecZ); //Top

Map mapView1;
Map mapView2;
Map mapShop;

//PLine plV1[0];
for (int i=0; i<bdAll.length(); i++)
{
	PlaneProfile ppLeft=bdAll[i].shadowProfile(plY);
	PLine plDimL[] = ppLeft.allRings();
	PLine plV1=plDimL[0];
	Map mapPl1V1;
	mapPl1V1.setPLine("pl", plV1);
	mapPl1V1.setInt("nIndex", 2);
	mapView1.setMap("pl"+i, mapPl1V1);

}

//PLine plV2[0];
for (int i=0; i<bdAll.length(); i++)
{
	PlaneProfile ppTop=bdAll[i].shadowProfile(plZ);
	PLine plDimT[] = ppTop.allRings();
	PLine plV2=plDimT[0];
	Map mapPl1V2;
	mapPl1V2.setPLine("pl", plV2);
	mapPl1V2.setInt("nIndex", 2);
	mapView2.setMap("pl"+i, mapPl1V2);
}

//PLine plDimTop=plDimT[0];

// Have the PLines to do the shopdraw

//mapView1.setPLine("pl0", plDimLeft);//Side
mapView1.setInt("nIndex", 2);
mapView1.setInt("nOffsetX", 0);
mapView1.setInt("nOffsetY", 0);
mapView1.setVector3d("vx", vecDirection);
mapView1.setVector3d("vy", vecZ);

//plDimLeft.vis(1);
//plDimTop.vis(1);

int nOffsetX=dSpan*2;

//mapView2.setPLine("pl0", plDimTop);//Top
mapView2.setInt("nIndex", 2);
mapView2.setInt("nOffsetX", nOffsetX);
mapView2.setInt("nOffsetY", 0);
mapView2.setVector3d("vx", vecLateral);
mapView2.setVector3d("vy", -vecDirection);

//Project Points to Dim
Point3d ptSpan[0];
ptSpan.append(ptEnd);
ptSpan.append(ptStart+vecZ*U(dSRiser));
ptSpan=plY.projectPoints(ptSpan);

Point3d ptHeight[0];
ptHeight.append(ptEnd);
ptHeight.append(ptStart);

Point3d ptWidth[0];
ptWidth.append(ptEnd+vecLateral*U(dWidth)*.5);
ptWidth.append(ptEnd-vecLateral*U(dWidth)*.5);

Map mapPoints1;

Map mapPt1V1;
mapPt1V1.setPoint3dArray("pt", ptSpan);
mapPt1V1.setVector3d("vec", vecDirection);
mapPt1V1.setVector3d("vecOff", vecZ);
mapPoints1.setMap("mappt0", mapPt1V1);

Map mapPt2V1;
mapPt2V1.setPoint3dArray("pt", ptHeight);
mapPt2V1.setVector3d("vec", vecZ);
mapPt2V1.setVector3d("vecOff", -vecDirection);
mapPoints1.setMap("mappt1", mapPt2V1);

Map mapPt3V1;//Going
mapPt3V1.setPoint3dArray("pt", ptGoing);
mapPt3V1.setVector3d("vec", vecDirection);
mapPt3V1.setVector3d("vecOff", vecZ);
mapPoints1.setMap("mappt2", mapPt3V1);

Map mapPt4V1;//Rise
mapPt4V1.setPoint3dArray("pt", ptGoing);
mapPt4V1.setVector3d("vec", vecZ);
mapPt4V1.setVector3d("vecOff", vecDirection);
mapPoints1.setMap("mappt3", mapPt4V1);

Map mapPt5V1;//Waste
mapPt5V1.setPoint3dArray("pt", ptWaste);
mapPt5V1.setVector3d("vec", vecZStair);
mapPt5V1.setVector3d("vecOff", vecAngle);
mapPoints1.setMap("mappt4", mapPt5V1);

Map mapPt6V1;//Depth
mapPt6V1.setPoint3dArray("pt", ptDepth);
mapPt6V1.setVector3d("vec", vecZ);
mapPt6V1.setVector3d("vecOff", -vecDirection);
mapPoints1.setMap("mappt5", mapPt6V1);


Map mapPoints2;

Map mapPt1V2;
mapPt1V2.setPoint3dArray("pt", ptSpan);
mapPt1V2.setVector3d("vec", -vecDirection);
mapPt1V2.setVector3d("vecOff", vecLateral);
mapPoints2.setMap("mappt0", mapPt1V2);

Map mapPt2V2;
mapPt2V2.setPoint3dArray("pt", ptWidth);
mapPt2V2.setVector3d("vec", vecLateral);
mapPt2V2.setVector3d("vecOff", -vecDirection);
mapPoints2.setMap("mappt1", mapPt2V2);



mapShop.setMap("View0", mapView1);
mapShop.setMap("Points0", mapPoints1);
mapShop.setMap("View1", mapView2);
mapShop.setMap("Points1", mapPoints2);


mapShop.setPoint3d("pt", _Pt0);
mapShop.setVector3d("vx", vecDirection);
mapShop.setVector3d("vy", vecLateral);
mapShop.setVector3d("vz", vecZ);
_Map.setMap("ShopDrawing", mapShop);



#End
#BeginThumbnail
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
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0!J:)J4-G<?9M06272+ET%Y"@!;:#]^/)`$J@L5/N0<JS*>LT[][$^AZK_IL
MD\2"SD@^87UN%=(VC)QOFB;:8E.QR%E@9@2L8\_K8TR^MYM.ET749/*M991-
M!=%2WV64`J20,GRW!`?:-WR(PW;`C`%/4M-FTRX6.1HY8Y$$D%Q$28YXR2`Z
M$@'&0000"""K`,"!VGA+_DD/Q%_[AG_I0U2203>*`=%OHI$UB-Q*4A4RL\K1
MHINDV9,Z2JD;2XW/TFC+J9$KH/"/AQM)\`^/M/U!M-NKU7L5N+!K]85A=)F(
M668XCP3U"29X*Y1\8`/*],T>XU3S9$>"WM8,>?=7,HCCC!SCD\LV`Q"*&=@K
M;5.#786$>E^'/LUS*9["UDV2I>W%G_Q,[J)L'=:Q%FB@4?+ME+!LJS([8,:U
M]8\3:=91)::>8-6FAV-:SR0M]AL%*_O(K>UE!#Y.,RR@LQ&[;N_>'BYYYKJX
MEN+B62:>5R\DDC%F=B<DDGDDGG-`&I?:^\EG)IVF0?V;IDF/-MX968W)!!5I
MV)_>,,#C"H#DJB[CG'HHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@#K-$\>W.CV_ER:+HVI3;$B%U?P.TPB48$6Y77*;25(.=
MR'8V4`4;&N?%$:AX.O\`PUI^DR6MG>/#Q-<1R^3'%MVJA2&-F.(XEW2,YVH!
MUYKSNB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
K`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/_V8HH
`

#End
