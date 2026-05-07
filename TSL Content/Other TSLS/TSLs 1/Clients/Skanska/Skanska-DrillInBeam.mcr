#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
22.05.2008  -  version 0.1

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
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
* date: 22.05.2008
* version 0.1:	Pilot version
*
*/

//Set units
double dEps(U(.1, "mm"));

//Properties
PropDouble dDiameter(0, U(8), T("Diameter"));

PropDouble dOffset(1, U(25), T("Offset"));

//Insert
if( _bOnInsert ){
	_Beam.append(getBeam(T("Select a beam to drill")));
	_Pt0 = getPoint(T("Select a point to place drill"));
	
	showDialog();
	return;
}

//Check if there is a beam selected
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Small marble
setMarbleDiameter(U(1));

//Beam
Beam bm = _Beam[0];

//assign to element group
Element el = bm.element();
assignToElementGroup(el, TRUE, 0, 'T');

//Position _Pt0 at right position
Line lnBm(bm.ptCen(), bm.vecX());
_Pt0 = lnBm.closestPointTo(_Pt0);
double dBmH = bm.dD(_ZU);
_Pt0 += _ZU * (dOffset - .5 * dBmH);

Vector3d vDrill = _ZU.crossProduct(bm.vecX());
Drill drill( _Pt0 - vDrill * U(250), _Pt0 + vDrill * U(250), .5 * dDiameter );
bm.addTool(drill);

#End
#BeginThumbnail

#End
