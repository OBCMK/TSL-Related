#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
04.02.2009  -  version 1.3

#End
#Type E
#NumBeamsReq 1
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
* date: 07.01.2009
* version 1.0: 	Pilot version
* date: 15.01.2009
* version 1.1: 	Add rotation as a property
* date: 16.01.2009
* version 1.2: 	Not working of Y offset for drilling in strips solved
* date: 04.02.2009
* version 1.3: 	Add offsets
*
*/

//Script uses mm
double dEps = Unit(.01, "mm");

//Index PropDoubles
int nD = 0;
int nS = 0;

//Properties

PropDouble dRotation(nD, 15, T("|Rotation|"));nD++;
dRotation.setFormat(_kAngle);

PropDouble dOffsetWall(nD, U(15), T("|Offset wall|"));nD++;
PropDouble dOffsetBeam(nD, U(5), T("|Offset beam|"));nD++;

//Offset MP from center point
PropString sOffsetMP(nS, T("|Offset Metal Part|"), "--------------------------------"); nS++;
sOffsetMP.setReadOnly(TRUE);
PropDouble dOffsetX(nD, U(0), T("|Offset in X-direction|")); nD++;
PropDouble dOffsetY(nD, U(0), T("|Offset in Y-direction|")); nD++;

//Main Sizes MetalPart
PropString sMainSizesMP(nS, T("|Main Sizes Metal Part|"), "-------------------------------- "); nS++;
sMainSizesMP.setReadOnly(TRUE);
//Web
PropDouble dThicknessWeb(nD, U(8), T("|Thickness Web|")); nD++;
PropDouble dHeightWeb(nD, U(300), T("|Height Web|")); nD++;
PropDouble dWidthWeb(nD, U(300), T("|Width Web|")); nD++;
//Top Flange
PropDouble dThicknessTopFlange(nD, U(8), T("|Thickness Top-Flange|")); nD++;
PropDouble dDepthTopFlange(nD, U(75), T("|Depth Top-Flange|")); nD++;
PropDouble dWidthTopFlange(nD, U(300), T("|Width Top-Flange|")); nD++;
//Bottom Flange
PropDouble dThicknessBottomFlange(nD, U(8), T("|Thickness Bottom-Flange|")); nD++;
PropDouble dDepthBottomFlange(nD, U(75), T("|Depth Bottom-Flange|")); nD++;
PropDouble dWidthBottomFlange(nD, U(300), T("|Width Bottom-Flange|")); nD++;

//Cross Drill in Web
PropString sCrossDrillWeb(nS, T("|Cross Drill Web|"), "--------------------------------  "); nS++;
sCrossDrillWeb.setReadOnly(TRUE);
//1
PropDouble dxTool1(nD, U(0), T("|X-Position tool 1|")); nD++;
PropDouble dyTool1(nD, U(0), T("|Y-Position tool 1|")); nD++;
PropDouble dDiamTool1(nD, U(0), T("|Width/Diameter tool 1|")); nD++;
PropDouble dHeightTool1(nD, U(0), T("|Height tool 1|")); nD++;
//2
PropDouble dxTool2(nD, U(0), T("|X-Position tool 2|")); nD++;
PropDouble dyTool2(nD, U(0), T("|Y-Position tool 2|")); nD++;
PropDouble dDiamTool2(nD, U(0), T("|Width/Diameter tool 2|")); nD++;
PropDouble dHeightTool2(nD, U(0), T("|Height tool 2|")); nD++;
//3
PropDouble dxTool3(nD, U(0), T("|X-Position tool 3|")); nD++;
PropDouble dyTool3(nD, U(0), T("|Y-Position tool 3|")); nD++;
PropDouble dDiamTool3(nD, U(0), T("|Width/Diameter tool 3|")); nD++;
PropDouble dHeightTool3(nD, U(0), T("|Height tool 3|")); nD++;
//4
PropDouble dxTool4(nD, U(0), T("|X-Position tool 4|")); nD++;
PropDouble dyTool4(nD, U(0), T("|Y-Position tool 4|")); nD++;
PropDouble dDiamTool4(nD, U(0), T("|Width/Diameter tool 4|")); nD++;
PropDouble dHeightTool4(nD, U(0), T("|Height tool 4|")); nD++;
//5
PropDouble dxTool5(nD, U(0), T("|X-Position tool 5|")); nD++;
PropDouble dyTool5(nD, U(0), T("|Y-Position tool 5|")); nD++;
PropDouble dDiamTool5(nD, U(0), T("|Width/Diameter tool 5|")); nD++;
PropDouble dHeightTool5(nD, U(0), T("|Height tool 5|")); nD++;
//6
PropDouble dxTool6(nD, U(0), T("|X-Position tool 6|")); nD++;
PropDouble dyTool6(nD, U(0), T("|Y-Position tool 6|")); nD++;
PropDouble dDiamTool6(nD, U(0), T("|Width/Diameter tool 6|")); nD++;
PropDouble dHeightTool6(nD, U(0), T("|Height tool 6|")); nD++;
//7
PropDouble dxTool7(nD, U(0), T("|X-Position tool 7|")); nD++;
PropDouble dyTool7(nD, U(0), T("|Y-Position tool 7|")); nD++;
PropDouble dDiamTool7(nD, U(0), T("|Width/Diameter tool 7|")); nD++;
PropDouble dHeightTool7(nD, U(0), T("|Height tool 7|")); nD++;
//8
PropDouble dxTool8(nD, U(0), T("|X-Position tool 8|")); nD++;
PropDouble dyTool8(nD, U(0), T("|Y-Position tool 8|")); nD++;
PropDouble dDiamTool8(nD, U(0), T("|Width/Diameter tool 8|")); nD++;
PropDouble dHeightTool8(nD, U(0), T("|Height tool 8|")); nD++;
//9
PropDouble dxTool9(nD, U(0), T("|X-Position tool 9|")); nD++;
PropDouble dyTool9(nD, U(0), T("|Y-Position tool 9|")); nD++;
PropDouble dDiamTool9(nD, U(0), T("|Width/Diameter tool 9|")); nD++;
PropDouble dHeightTool9(nD, U(0), T("|Height tool 9|")); nD++;

//Main Sizes Strips
PropString sMainSizesStrips(nS, T("|Main Sizes Strips|"), "-------------------------------- "); nS++;
sMainSizesStrips.setReadOnly(TRUE);
//Strip 1
PropDouble dXPositionStrip1(nD, U(50), T("|X-position Strip 1|"));nD++;
PropDouble dYPositionStrip1(nD, U(25), T("|Y-position Strip 1|"));nD++;
PropDouble dLengthStrip1(nD, U(300), T("|Length Strip 1|"));nD++;
PropDouble dHeightStrip1(nD, U(25), T("|Height Strip 1|"));nD++;
PropDouble dThicknessStrip1(nD, U(8), T("|Thickness Strip 1|"));nD++;
//Strip 2
PropDouble dXPositionStrip2(nD, U(50), T("|X-position Strip 2|"));nD++;
PropDouble dYPositionStrip2(nD, U(25), T("|Y-position Strip 2|"));nD++;
PropDouble dLengthStrip2(nD, U(300), T("|Length Strip 2|"));nD++;
PropDouble dHeightStrip2(nD, U(25), T("|Height Strip 2|"));nD++;
PropDouble dThicknessStrip2(nD, U(8), T("|Thickness Strip 2|"));nD++;

//Cross Drill in Web
PropString sCrossDrillStrips(nS, T("|Cross Drill Strips|"), "--------------------------------  "); nS++;
sCrossDrillStrips.setReadOnly(TRUE);
//1
PropDouble dyStripTool1(nD, U(0), T("|Y-Position strip-tool 1|")); nD++;
PropDouble dzStripTool1(nD, U(0), T("|Z-Position strip-tool 1|")); nD++;
PropDouble dDiamStripTool1(nD, U(0), T("|Width/Diameter strip-tool 1|")); nD++;
PropDouble dHeightStripTool1(nD, U(0), T("|Height strip-tool 1|")); nD++;
//2
PropDouble dyStripTool2(nD, U(0), T("|Y-Position strip-tool 2|")); nD++;
PropDouble dzStripTool2(nD, U(0), T("|Z-Position strip-tool 2|")); nD++;
PropDouble dDiamStripTool2(nD, U(0), T("|Width/Diameter strip-tool 2|")); nD++;
PropDouble dHeightStripTool2(nD, U(0), T("|Height strip-tool 2|")); nD++;
//3
PropDouble dyStripTool3(nD, U(0), T("|Y-Position strip-tool 3|")); nD++;
PropDouble dzStripTool3(nD, U(0), T("|Z-Position strip-tool 3|")); nD++;
PropDouble dDiamStripTool3(nD, U(0), T("|Width/Diameter strip-tool 3|")); nD++;
PropDouble dHeightStripTool3(nD, U(0), T("|Height strip-tool 3|")); nD++;

//Cross Drill in Web
PropString sDrillInBeam(nS, T("|Drill in Beam|"), "--------------------------------  "); nS++;
sDrillInBeam.setReadOnly(TRUE);
PropDouble dDiamDrillBeam(nD, U(16), T("|Diameter Drill in Beam|")); nD++;



//Set properties from execute key if created with a key
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//only one loop
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select a set of beams
	PrEntity ssE(T("|Select one or two beams|"), Beam());
	if( ssE.go() ){
		_Beam = ssE.beamSet();
	}
	
	//Select a point
	_Pt0 = getPoint(T("|Select an insertion point|"));
		
	//Showdialog
	if (_kExecuteKey=="")
		showDialog("|Default|");
	
	//return
	return;
}

//Check number of selected beams
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Origin point
Point3d ptMP = _Pt0;
if( _Beam.length() > 1 ){
	Line ln(_Beam1.ptCen(), _Beam1.vecX());
	Point3d pt = ln.closestPointTo(_Pt0);
	//Mid of lineseg between two beams
	ptMP = LineSeg(_Pt0, pt).ptMid();
}

ptMP -= _X0 * (dOffsetWall/cos(dRotation) + .5 * (ptMP - _Pt0).length() * tan(dRotation));

//CoordSys Beam
Vector3d vxBm = _X0;
Vector3d vyBm = _Y0;
Vector3d vzBm = _Z0;
CoordSys csBm(_Beam0.ptCen(), vxBm, vyBm, vzBm);

//Vectors MetalPart
Vector3d vyMP = _Z0;
if( vyMP.dotProduct(_ZW) < 0 )vyMP = -vyMP;
Vector3d vzMP = -vxBm.rotateBy(dRotation, vyMP);
Vector3d vxMP = vyMP.crossProduct(vzMP);

//Offset ptMP
ptMP += vxMP * dOffsetX;
ptMP += vyMP * dOffsetY;

//Vectors MetalPart
Vector3d vyStrip = _Z0;
if( vyStrip.dotProduct(_ZW) < 0 )vyStrip = -vyStrip;
Vector3d vzStrip = -vxBm;
Vector3d vxStrip = vyStrip.crossProduct(vzStrip);

//CoordSys MetalPart
CoordSys csMP(ptMP, vxMP, vyMP, vzMP);

//Cut beams
Cut ct(ptMP - _X0 * dOffsetBeam/cos(dRotation), -vzMP);
_Beam0.addTool(ct, _kStretchOnToolChange);
if( _Beam.length() > 1 ){
	_Beam1.addTool(ct, _kStretchOnToolChange);
}

//Create MetalParts
Point3d ptTopMP = ptMP + vyMP * .5 * dHeightWeb;
Point3d ptBottomBackMP = ptMP - vyMP * .5 * dHeightWeb - vzMP * dThicknessWeb;
Point3d ptStrip1 = ptMP + vxMP * dXPositionStrip1 + vyMP * dYPositionStrip1;
Point3d ptStrip2 = ptMP + vxMP * dXPositionStrip2 + vyMP * dYPositionStrip2;
ptMP.vis(1);
ptTopMP.vis(2);
ptBottomBackMP.vis(3);
//Web
MetalPart mpWeb(ptTopMP, vxMP, vyMP, vzMP, dWidthWeb, dHeightWeb, dThicknessWeb, 0, -1, -1);
//TopFlange
MetalPart mpTopFlange(ptTopMP, vxMP, vyMP, vzMP, dWidthTopFlange, dThicknessTopFlange, dDepthTopFlange, 0, -1, -1);
//BottomFlange
MetalPart mpBottomFlange(ptBottomBackMP, vxMP, vyMP, vzMP, dWidthBottomFlange, dThicknessBottomFlange, dDepthBottomFlange, 0, 1, 1);
//Strip1
MetalPart mpStrip1(ptStrip1, vxStrip, vyStrip, vzStrip, dThicknessStrip1, dHeightStrip1, dLengthStrip1, 0, 0, 1);
//Strip2
MetalPart mpStrip2(ptStrip2, vxStrip, vyStrip, vzStrip, dThicknessStrip2, dHeightStrip2, dLengthStrip2, 0, 0, 1);

//Apply tooling to web
Point3d arPtToolWeb[0];														double arDDiamTool[0];					double arDHeightTool[0];
arPtToolWeb.append(ptMP + vxMP * dxTool1 + vyMP * dyTool1);			arDDiamTool.append(dDiamTool1);		arDHeightTool.append(dHeightTool1);
arPtToolWeb.append(ptMP + vxMP * dxTool2 + vyMP * dyTool2);			arDDiamTool.append(dDiamTool2);		arDHeightTool.append(dHeightTool2);
arPtToolWeb.append(ptMP + vxMP * dxTool3 + vyMP * dyTool3);			arDDiamTool.append(dDiamTool3);		arDHeightTool.append(dHeightTool3);
arPtToolWeb.append(ptMP + vxMP * dxTool4 + vyMP * dyTool4);			arDDiamTool.append(dDiamTool4);		arDHeightTool.append(dHeightTool4);
arPtToolWeb.append(ptMP + vxMP * dxTool5 + vyMP * dyTool5);			arDDiamTool.append(dDiamTool5);		arDHeightTool.append(dHeightTool5);
arPtToolWeb.append(ptMP + vxMP * dxTool6 + vyMP * dyTool6);			arDDiamTool.append(dDiamTool6);		arDHeightTool.append(dHeightTool6);
arPtToolWeb.append(ptMP + vxMP * dxTool7 + vyMP * dyTool7);			arDDiamTool.append(dDiamTool7);		arDHeightTool.append(dHeightTool7);
arPtToolWeb.append(ptMP + vxMP * dxTool8 + vyMP * dyTool8);			arDDiamTool.append(dDiamTool8);		arDHeightTool.append(dHeightTool8);
arPtToolWeb.append(ptMP + vxMP * dxTool9 + vyMP * dyTool9);			arDDiamTool.append(dDiamTool9);		arDHeightTool.append(dHeightTool9);

for( int i=0;i<arPtToolWeb.length();i++ ){
	Point3d ptTool = arPtToolWeb[i];
	double dDiamTool = arDDiamTool[i];
	double dHeightTool = arDHeightTool[i];
	
	ptTool.vis(i);
	
	if( dDiamTool == 0 ){
		continue;
	}
	else if( dHeightTool == 0 ){
		Drill drill(ptTool + vzMP * .5 * dThicknessWeb, ptTool - vzMP * 2 * dThicknessWeb, .5*dDiamTool);
		mpWeb.addTool(drill);
	}
	else{
		BeamCut bmCut(ptTool, vxMP, vyMP, vzMP, dDiamTool, dHeightTool, 3 * dThicknessWeb, 0, 0, 0);
		mpWeb.addTool(bmCut);
	}
}

//Apply tooling to strips
Point3d arPtToolStrips[0];															double arDDiamStripTool[0];					double arDHeightStripTool[0];
arPtToolStrips.append(ptStrip1 + vyStrip * dyStripTool1 + vzStrip * dzStripTool1);		arDDiamStripTool.append(dDiamStripTool1);		arDHeightStripTool.append(dHeightStripTool1);
arPtToolStrips.append(ptStrip1 + vyStrip * dyStripTool2 + vzStrip * dzStripTool2);		arDDiamStripTool.append(dDiamStripTool2);		arDHeightStripTool.append(dHeightStripTool2);
arPtToolStrips.append(ptStrip1 + vyStrip * dyStripTool3 + vzStrip * dzStripTool3);		arDDiamStripTool.append(dDiamStripTool3);		arDHeightStripTool.append(dHeightStripTool3);

for( int i=0;i<arPtToolStrips.length();i++ ){
	Point3d ptTool = arPtToolStrips[i];
	double dDiamTool = arDDiamStripTool[i];
	double dHeightTool = arDHeightStripTool[i];
	
	ptTool.vis(i);
	
	if( dDiamTool == 0 ){
		continue;
	}
	else if( dHeightTool == 0 ){
		Drill drill(ptTool + vxStrip * U(500), ptTool - vxStrip * U(500), .5*dDiamTool);
		mpStrip1.addTool(drill);
		mpStrip2.addTool(drill);
	}
	else{
		BeamCut bmCut(ptTool, vxStrip, vyStrip, vzStrip, U(1000), dHeightTool, dDiamTool, 0, 0, 0);
		mpStrip1.addTool(bmCut);
		mpStrip2.addTool(bmCut);
	}
	
	if( dDiamDrillBeam > 0 ){
		Drill drill(ptTool + vxStrip * U(500), ptTool - vxStrip * U(500), .5*dDiamDrillBeam );
		_Beam0.addTool(drill);
		_Beam1.addTool(drill);
	}
}


#End
#BeginThumbnail


#End
