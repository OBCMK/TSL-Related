#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.10.2008  -  version 1.2



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/*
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 03.11.2006
* version 1.0: Pilot version
* date: 03.09.2008
* version 1.1: Change layer to I0 (info layer for zone 0)
* date: 24.10.2008
* version 1.2: Add return if no elements available
*
*/

U(1,"mm");

int nColor = 1;
if ( _Map.hasInt("COLOR")) nColor = _Map.getInt("COLOR");
int nTDir = 0;
if ( _Map.hasInt("TDIR")) nTDir = _Map.getInt("TDIR");
double dFact = 1;
if ( _Map.hasInt("FACTOR")) dFact = _Map.getInt("FACTOR");
double dYDist = U(200);
if ( _Map.hasInt("YDIST")) dYDist = _Map.getInt("YDIST");


PropInt pnColor ( 0, nColor, "Display Color");
PropInt pnTextDir ( 1, nTDir, "Text Direction 1/0/-1");
PropDouble pdFactor ( 0, dFact, "Display Factor");
PropDouble pdYDist ( 1, dYDist, "Distance in Y Dir.");

if (_bOnInsert) {
	_Element.append( getElement( "select wall"));
	Point3d ptLast = _Pt0;

	return;
}

if ( _Element.length() == 0 ){
	eraseInstance();
	return;
}
ElementWall elToUse = (ElementWall)_Element[0];

Point3d ptToUse = elToUse.ptArrow();

ptToUse.transformBy( elToUse.vecZ()* pdYDist);

Display dpInfo( pnColor);
dpInfo.textHeight( U(50) * pdFactor);

String sText = elToUse.information();
if ( sText == "") sText = "No Information";
dpInfo.draw( sText, ptToUse, elToUse.vecX(), -elToUse.vecZ(), pnTextDir, 0);
dpInfo.draw( elToUse.subType(), ptToUse, elToUse.vecX(), -elToUse.vecZ(), pnTextDir, -3);
assignToElementGroup( elToUse, TRUE, 0, 'I');






#End
#BeginThumbnail




#End
