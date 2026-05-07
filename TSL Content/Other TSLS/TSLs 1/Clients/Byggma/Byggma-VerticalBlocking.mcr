#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
14.11.2008  -  version 1.2


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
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
* date: 12.11.2008
* version 1.1: 	Assign to lowest element group
*				Add toolpalette code
* date: 14.11.2008
* version 1.2:Store state in dwg, do not recalc at dwgin
*
*/

double dEps = U(.1,"mm");

PropDouble dBmW(0, U(53), T("|Width|"));
PropDouble dBmH(1, U(200), T("|Height|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	_Element.append(getElement(T("|Select lower element|")));
	_Element.append(getElement(T("|Select upper element|")));
	_Pt0 = getPoint(T("|Select a point|"));

	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	return;
}

if( _Element.length() != 2 ){
	reportNotice(TN("|Wrong number of elements selected|"));
	eraseInstance();
	return;
}

Element elBottom = _Element[0];
Element elTop = _Element[1];

Vector3d vxTop = elTop.vecX();
Vector3d vyTop = elTop.vecY();
Vector3d vzTop = elTop.vecZ();

Line lnElementTop(elTop.ptOrg(), vxTop);
_Pt0 = lnElementTop.closestPointTo(_Pt0);

Beam arAllBm[] = elBottom.beam();
arAllBm.append(elTop.beam());

Beam bm;
bm.dbCreate(_Pt0, vyTop, vxTop, -vzTop, U(1), dBmW, dBmH, -1, 0, 1);
bm.setColor(32);
bm.assignToElementGroup(elBottom, TRUE, 0, 'Z');

Beam arBmTop[] = bm.filterBeamsHalfLineIntersectSort(arAllBm, bm.ptCen(), vyTop);
if( arBmTop.length() == 0 ){
	reportWarning(TN("|No beams found to strect beam to on the top!|"));
}
else{
	bm.stretchStaticTo(arBmTop[0], TRUE);
}

Beam arBmBottom[] = bm.filterBeamsHalfLineIntersectSort(arAllBm, bm.ptCen(), -vyTop);
if( arBmBottom.length() == 0 ){
	reportWarning(TN("|No beams found to strect beam to on the top!|"));
}
else{
	bm.stretchStaticTo(arBmBottom[0], TRUE);
}

eraseInstance();


#End
#BeginThumbnail


#End
