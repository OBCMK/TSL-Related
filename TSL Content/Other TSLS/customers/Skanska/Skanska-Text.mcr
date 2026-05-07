#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.09.2008  -  version 1.0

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
* date: 26.09.2008
* version 1.0:	Pilot version
*
*/

PropString sText(0, "", T("|Text|"));
PropString sDimStyle(1, _DimStyles, T("|Dimension style|"));
PropDouble dTextHeight(0, U(50), T("|Text height|"));
PropInt nColor(0, 1, T("|Color|"));

if( _bOnInsert ){
	showDialog();
	
	_Pt0 = getPoint(T("|Select reference point to object|"));
	_PtG.append(getPoint(T("|Select insertion point for text|")));
	
	_Map.setPoint3d("PtOrg", _Pt0, _kAbsolute);
	
	return;
}

if( !_Map.hasPoint3d("PtOrg") ){
	_Map.setPoint3d("PtOrg", _Pt0, _kAbsolute);
}

_Pt0 = _Map.getPoint3d("PtOrg");

if( _PtG.length() == 0 ){
	_PtG.append( _Pt0 + _XU * .5 * dTextHeight);
}

LineSeg lnSegLeader(_Pt0, _PtG[0]);

Display dp(-1);
dp.dimStyle(sDimStyle);
dp.textHeight(dTextHeight);
dp.color(nColor);

dp.draw(lnSegLeader);

Vector3d vxTxt = _XU;
if( vxTxt.dotProduct(_PtG[0] - _Pt0) < 0 ){
	vxTxt = -vxTxt;
}
Vector3d vyTxt = _YU;

dp.draw(sText, _PtG[0], vxTxt, vyTxt, 1.1, 1.1, _kDevice);

if( _Element.length() > 0 ){
	Element el = _Element[0];
	Vector3d vx = el.vecX();
	if( el.bIsValid() ){
		assignToElementGroup(el,TRUE, 0, 'I');
	}
}



#End
#BeginThumbnail


#End
