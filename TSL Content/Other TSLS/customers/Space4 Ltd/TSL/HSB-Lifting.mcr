#Version 7
#BeginDescription
This tsl creates two lifting holes. It creates an element tool which will be outputted for CNC operations

	--------------------------------------------------------------------------------------------------------------------------
				as@hsb-cad.com
				      version 1.0
	--------------------------------------------------------------------------------------------------------------------------


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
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
* Revised: Anno Sportel 070220 (v1.0)
* Change: First revision
*
*/

double dEps = Unit(0.01,"mm");

PropDouble dDistFromTop(0, U(250), T("|Height from top|"));
PropDouble dDiam(1, U(10), T("|Diamter|"));
PropDouble dDepth(2, U(100), T("|Depth|"));

int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZoneIndex(0, arNZone, T("Start at zone"),5); 
int nSide = 1;
if( nZoneIndex < 0 )
	nSide = -1;

PropInt nToolingIndex(1,0,T("Tooling index"));

//insert
if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	
	showDialogOnce("|_Default|");
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
CoordSys csEl = el.coordSys();

assignToElementGroup(el);

_Pt0 = el.ptOrg();

Beam arBm[] = el.beam();
Beam arBmStud[] = csEl.vecX().filterBeamsPerpendicularSort(arBm);

if( arBmStud.length() < 2 )return;

Beam bmLeft = arBmStud[0];
Beam bmRight = arBmStud[arBmStud.length() - 1];

Body bdBmLeft = bmLeft.realBody();
Body bdBmRight = bmRight.realBody();

double dDistToFrontOfZone = 0;
if( nZoneIndex > 0 ){
	for( int i=1;i<=nZoneIndex;i++ ){
		dDistToFrontOfZone += el.zone(i).dH();
	}
}
else{
	for( int i=0;i>=nZoneIndex;i--){
		dDistToFrontOfZone -= el.zone(i).dH();
	}
}

Point3d ptZn0 = el.ptOrg();

Point3d ptDrillLeft = bdBmLeft.ptCen() + csEl.vecY() * (.5 * bdBmLeft.lengthInDirection(csEl.vecY()) - dDistFromTop) + 
	csEl.vecZ() * (csEl.vecZ().dotProduct(ptZn0 - bdBmLeft.ptCen()) + dDistToFrontOfZone);
Point3d ptDrillRight = bdBmRight.ptCen() + csEl.vecY() * (.5 * bdBmRight.lengthInDirection(csEl.vecY()) - dDistFromTop) + 
	csEl.vecZ() * (csEl.vecZ().dotProduct(ptZn0 - bdBmRight.ptCen()) + dDistToFrontOfZone);

ElemDrill drillLeft(nZoneIndex, ptDrillLeft, -nSide * csEl.vecZ(), dDepth, dDiam, nToolingIndex);
ElemDrill drillRight(nZoneIndex, ptDrillRight, -nSide * csEl.vecZ(), dDepth, dDiam, nToolingIndex);
el.addTool(drillLeft);
el.addTool(drillRight);

#End
#BeginThumbnail


#End
