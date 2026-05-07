#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
* Revised: Anno Sportel 060112
* Change: First revision
*
*/
Unit(1,"mm");

PropDouble dDiam(0,U(12),T("Diameter"));

String arSAlignment[] = {T("Verticaal"), T("Horizontaal")};
int arNTrueFalse[] = {TRUE, FALSE};
PropString sAlign(0, arSAlignment, T("Richting"));
int nVertical = arNTrueFalse[ arSAlignment.find(sAlign,0)];

if( _bOnInsert ){
	_Beam.append(getBeam(T("Selecteer een balk")));
	_Pt0 = getPoint(T("Selecteer het invoegpunt"));
	
	showDialogOnce();
	return;
}

if( _Beam.length()==0 ){eraseInstance(); return;}

Beam bm = _Beam[0];
Vector3d vDrill;
double dDepth;
if( nVertical ){
	if( abs(_ZW.dotProduct(bm.vecZ())) > 0 ){
		vDrill = bm.vecZ();
		dDepth = bm.dH();
	}
	else{
		vDrill = bm.vecY();
		dDepth = bm.dW();
	}
}
else{
	if( abs(_ZW.dotProduct(bm.vecZ())) > 0 ){
		vDrill = bm.vecY();
		dDepth = bm.dW();
	}
	else{
		vDrill = bm.vecZ();
		dDepth = bm.dH();
	}
}

Line ln(_Pt0, vDrill);

_Pt0 = ln.intersect(Plane(bm.ptCen(), vDrill),0);

Drill drill(_Pt0 + vDrill * 0.5 * dDepth,_Pt0 - vDrill * 0.5 * dDepth, 0.5 * dDiam);
bm.addTool(drill);

setMarbleDiameter(U(4));

#End
#BeginThumbnail

#End
