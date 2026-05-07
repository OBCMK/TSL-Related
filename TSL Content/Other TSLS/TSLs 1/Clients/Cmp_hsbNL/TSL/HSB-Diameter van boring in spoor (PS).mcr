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
* Revised: Anno Sportel 061109
* Change: First revision
*
*/

PropString sDimStyle(0, _DimStyles, T("DimStyle"));
PropDouble dOffsetX(0,U(25),T("Offset X"));
PropDouble dOffsetY(1,U(25),T("Offset Y"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	return;
}

if( _Viewport.length()==0 ){eraseInstance();return;}

Viewport vp = _Viewport[0];

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
double dVpScale = ps2ms.scale();

Display dp(-1);
dp.dimStyle(sDimStyle, dVpScale);

Element el = vp.element();

if( _bOnDebug ){
	GenBeam arGBm[] = el.genBeam();
	Display dpDB(-1);
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		dpDB.color(gBm.color());
		Body bd = gBm.realBody();
		bd.transformBy(ms2ps);
		dpDB.draw(bd);
	}
}

if( !el.bIsValid() )return;

TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	
	if( tsl.scriptName() == "CNC_DrillElement" ){
		Point3d ptTxt = tsl.ptOrg();
		ptTxt.transformBy(ms2ps);
		ptTxt = ptTxt + _XW * dOffsetX / dVpScale + _YW * dOffsetY / dVpScale;
		dp.draw("ø"+tsl.propDouble(0), ptTxt, _XW, _YW, 0, 0);
	}
}



#End
#BeginThumbnail


#End
