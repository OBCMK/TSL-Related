#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.02.2009  -  version 1.3

Deze tsl biedt de mogelijkheid om anker te plaasten. Deze tsl wordt ook automatisch geplaatst via de tsl: VL-Ankers Plaatsen




#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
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
* date: 2008
* version 1.0: 	Pilot version
* date: 10.12.2008
* version 1.1: 	Export anchors
* date: 05.02.2009
* version 1.2: 	Change into E-type
* date: 06.02.2009
* version 1.3: 	Offset vector received from master tsl
*
*/

PropString sType(0, "a", T("Type"));
PropString sDimStyle(1, _DimStyles, T("Dimension style"));
PropDouble dOffset(0, U(200), T("|Offset|"));


if( _bOnInsert ){
	_Beam.append(getBeam(T("Select  a beam")));
	_Pt0 = getPoint(T("Select a point to indicate the direction"));
	
	return;
}

if( _Beam.length() == 0 ){
	reportMessage(T("No beam selected"));
	eraseInstance();
	return;
}

Beam bm = _Beam[0];

Element el = bm.element();
CoordSys csEl = el.coordSys();

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Display dp(-1);
dp.dimStyle(sDimStyle);

Vector3d vxTxt = bm.vecX();
if( vxTxt.dotProduct(vx+vy) < 0 ){
	vxTxt = -vxTxt;
}
Vector3d vyTxt = vz.crossProduct(vxTxt);

double dTxtLength = dp.textLengthForStyle(sType, sDimStyle);
double dTxtHeight = dp.textHeightForStyle(sType, sDimStyle);


Vector3d vDir = vyTxt;
if( vDir.dotProduct(_Pt0 - bm.ptCen()) < 0 ){
	vDir = -vDir;
}

Vector3d vOffset = vDir;
if( _Map.hasVector3d("Offset") ){
	vOffset = _Map.getVector3d("Offset");
}

PLine pl(_Pt0 - vxTxt * dTxtLength + vOffset * dOffset, _Pt0 + vxTxt * dTxtLength + vOffset * dOffset);
dp.draw(pl);
Point3d ptTxt = _Pt0 + vOffset * (dTxtHeight + dOffset);
dp.draw(sType, ptTxt, vxTxt, vyTxt, 0, 0);

assignToElementGroup(el, TRUE, 0, 'T');

//Export to DXA
Map itemMap= Map();
itemMap.setString("OMSCHRIJVING", sType);
itemMap.setString("LENGTE", "");
itemMap.setString("BREEDTE", "");
itemMap.setString("DIKTE","");
itemMap.setString("DIAMETER","");
itemMap.setString("AANTAL",1); 
itemMap.setString("MATERIAAL","");
itemMap.setString("ARTIKELNUMMER","");
ElemItem item(1, T("Anker"), _Pt0 , vz, itemMap);
item.setShow(_kNo);
el.addTool(item);


#End
#BeginThumbnail





#End
