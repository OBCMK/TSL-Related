#Version 7
#BeginDescription
		--------------------------------------------------------------------------------
			Version: 	1.1
			Date: 	29.10.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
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
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 25.10.2007
* version 1.0: First revision
* date: 29.10.2007
* version 1.1: Project points to Plane(PtW, _ZW);
*
*/

int nPD = 0;
int nPS = 0;

double arDMarkA[0];
double arDMarkB[0];
String arSMark[0];

PropDouble dOffsetOutlineWalls(nPD, U(249), T("Offset buitenkant metselwerk"));nPD++;

PropDouble dMarkerLineEl01a(nPD, U(-6671), T("Markering 1a"));nPD++;
PropDouble dMarkerLineEl01b(nPD, U(-4076), T("Markering 1b"));nPD++;
PropString sMarkerText01(nPS, "513", T("Tekst 1"));nPS++;
arDMarkA.append(dMarkerLineEl01a);
arDMarkB.append(dMarkerLineEl01b);
arSMark.append(sMarkerText01);

PropString s1(nPS, "", T(""));nPS++;
s1.setReadOnly(TRUE);

PropDouble dMarkerLineEl02a(nPD, U(-4064), T("Markering 2a"));nPD++;
PropDouble dMarkerLineEl02b(nPD, U(-2536), T("Markering 2b"));nPD++;
PropString sMarkerText02(nPS, "514/515/516", T("Tekst 2"));nPS++;
arDMarkA.append(dMarkerLineEl02a);
arDMarkB.append(dMarkerLineEl02b);
arSMark.append(sMarkerText02);

PropDouble dMarkerLineEl03a(nPD, U(-2524), T("Markering 3a"));nPD++;
PropDouble dMarkerLineEl03b(nPD, U(-2096), T("Markering 3b"));nPD++;
PropString sMarkerText03(nPS, "537", T("Tekst 3"));nPS++;
arDMarkA.append(dMarkerLineEl03a);
arDMarkB.append(dMarkerLineEl03b);
arSMark.append(sMarkerText03);

PropDouble dMarkerLineEl04a(nPD, U(-2084), T("Markering 4a"));nPD++;
PropDouble dMarkerLineEl04b(nPD, U(-776), T("Markering 4b"));nPD++;
PropString sMarkerText04(nPS, "517", T("Tekst 4"));nPS++;
arDMarkA.append(dMarkerLineEl04a);
arDMarkB.append(dMarkerLineEl04b);
arSMark.append(sMarkerText04);

PropDouble dMarkerLineEl05a(nPD, U(-764), T("Markering 5a"));nPD++;
PropDouble dMarkerLineEl05b(nPD, U(764), T("Markering 5b"));nPD++;
PropString sMarkerText05(nPS, "518/519/520", T("Tekst 5"));nPS++;
arDMarkA.append(dMarkerLineEl05a);
arDMarkB.append(dMarkerLineEl05b);
arSMark.append(sMarkerText05);

PropDouble dMarkerLineEl06a(nPD, U(776), T("Markering 6a"));nPD++;
PropDouble dMarkerLineEl06b(nPD, U(2084), T("Markering 6b"));nPD++;
PropString sMarkerText06(nPS, "517", T("Tekst 6"));nPS++;
arDMarkA.append(dMarkerLineEl06a);
arDMarkB.append(dMarkerLineEl06b);
arSMark.append(sMarkerText06);

PropDouble dMarkerLineEl07a(nPD, U(2096), T("Markering 7a"));nPD++;
PropDouble dMarkerLineEl07b(nPD, U(2524), T("Markering 7b"));nPD++;
PropString sMarkerText07(nPS, "537", T("Tekst 7"));nPS++;
arDMarkA.append(dMarkerLineEl07a);
arDMarkB.append(dMarkerLineEl07b);
arSMark.append(sMarkerText07);

PropDouble dMarkerLineEl08a(nPD, U(2536), T("Markering 8a"));nPD++;
PropDouble dMarkerLineEl08b(nPD, U(4064), T("Markering 8b"));nPD++;
PropString sMarkerText08(nPS, "521/522/523", T("Tekst 8"));nPS++;
arDMarkA.append(dMarkerLineEl08a);
arDMarkB.append(dMarkerLineEl08b);
arSMark.append(sMarkerText08);

PropDouble dMarkerLineEl09a(nPD, U(4076), T("Markering 9a"));nPD++;
PropDouble dMarkerLineEl09b(nPD, U(6671), T("Markering 9b"));nPD++;
PropString sMarkerText09(nPS, "524", T("Tekst 9"));nPS++;
arDMarkA.append(dMarkerLineEl09a);
arDMarkB.append(dMarkerLineEl09b);
arSMark.append(sMarkerText09);

PropDouble dMarkerLineEl10a(nPD, U(0), T("Markering 10a"));nPD++;
PropDouble dMarkerLineEl10b(nPD, U(0), T("Markering 10b"));nPD++;
PropString sMarkerText10(nPS, "513", T("Tekst 10"));nPS++;
arDMarkA.append(dMarkerLineEl10a);
arDMarkB.append(dMarkerLineEl10b);
arSMark.append(sMarkerText10);

PropDouble dMarkerLineEl11a(nPD, U(0), T("Markering 11a"));nPD++;
PropDouble dMarkerLineEl11b(nPD, U(0), T("Markering 11b"));nPD++;
PropString sMarkerText11(nPS, "513", T("Tekst 11"));nPS++;
arDMarkA.append(dMarkerLineEl11a);
arDMarkB.append(dMarkerLineEl11b);
arSMark.append(sMarkerText11);

if( _bOnInsert ){
	_Beam.append(getBeam(T("Selecteer een ringbalk")));
	_Pt0 = getPoint(T("Selecteer beginpunt voor maatvoering"));
	
	showDialogOnce("|_Default|");
	return;
}

if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

Beam bm = _Beam[0];

Vector3d vx =  bm.vecX();
if( vx.dotProduct(bm.ptCen() - _Pt0) < 0 ){
	vx = -vx;
}
Vector3d vz = _ZW;
Vector3d vy = vz.crossProduct(vx);

vx.vis(_Pt0, 1);
vy.vis(_Pt0, 3);
vz.vis(_Pt0, 150);

Point3d ptCentre = bm.ptCenSolid();
Point3d arPtDim[0];
for( int i=0;i<arDMarkA.length();i++ ){
	double dMarkA = arDMarkA[i];
	double dMarkB = arDMarkB[i];
	
	if( (dMarkA * dMarkB) == 0 )continue;
	
	String sMark = arSMark[i];
	
	Point3d ptA = ptCentre + vx * dMarkA;
	Point3d ptB = ptCentre + vx * dMarkB;
	
	arPtDim.append(ptA);
	arPtDim.append(ptB);
	
	Mark mark(ptA, ptB, -vy, sMark);
	mark.setTextPosition(_kCenter, _kCenter, 1);
	bm.addTool(mark);
}

Line lnX(_Pt0, vx);
arPtDim = lnX.orderPoints(arPtDim);

Point3d arPtDimTotal[0];

if( arPtDim.length() > 2 ){
	arPtDimTotal.append(arPtDim[0] - vx * dOffsetOutlineWalls);
	arPtDimTotal.append(arPtDim[0]);
	arPtDimTotal.append(arPtDim[arPtDim.length() - 1]);
	arPtDimTotal.append(arPtDim[arPtDim.length() - 1] + vx * dOffsetOutlineWalls);
}

Plane pn(_PtW, _ZW);
arPtDimTotal = pn.projectPoints(arPtDimTotal);

Point3d arPtDimElement[0];
arPtDimElement.append(arPtDim[0] - vx * dOffsetOutlineWalls);
arPtDimElement.append(arPtDim);
arPtDimElement.append(arPtDim[arPtDim.length() - 1] + vx * dOffsetOutlineWalls);

arPtDimElement = pn.projectPoints(arPtDimElement);

DimLine dimLineElement(_Pt0, vx, vy);
Dim dimElement(dimLineElement, arPtDimElement, "<>","<>", _kDimDelta, _kDimNone);

DimLine dimLineTotal(_Pt0 - vy * U(300), vx, vy);
Dim dimTotal(dimLineTotal, arPtDimTotal, "<>","<>", _kDimDelta, _kDimNone);

Display dp(4);
dp.dimStyle("Floorplan");
dp.draw(dimElement);
dp.draw(dimTotal);




#End
#BeginThumbnail


#End
