#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
21.10.2008  -  version 1.0




















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 20.10.2008
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,5,T("Set Color"));

String elCode[0];
String shMaterial[0];

elCode.append("AA");			
elCode.append("AB");			
elCode.append("AC");			
elCode.append("AD");			
elCode.append("AE");		
elCode.append("AF");		
elCode.append("AG");		
elCode.append("AH");		
elCode.append("AI");		
elCode.append("AJ");		
elCode.append("BA");		
elCode.append("BB");		
elCode.append("BC");		
elCode.append("BD");		
elCode.append("BE");		
elCode.append("DH");		

if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
	_Pt0=getPoint("Pick a Point");
	_Viewport.append(getViewport(T("Select a viewport")));
	
	return;
}//End On Insert

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

Viewport vp = _Viewport[0];

if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();

Element elm = vp.element();

ElementWall el= (ElementWall) elm;

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

//Element Coordsys
CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();
Point3d ptElOrg=cs.ptOrg();

Vector3d vXTxt = vx; vXTxt.transformBy(ms2ps);
Vector3d vYTxt = vy; vYTxt.transformBy(ms2ps);

String strMessage;

String strElCode=el.code();

int nLocation=elCode.find(strElCode, -1);

if (nLocation==-1)
	strMessage="";
else
	strMessage="Apply Frameshield";


Display dp(nColor);
dp.dimStyle(sDimStyle);
dp.draw (strMessage, _Pt0, _XW, _YW, 1, -1);
























#End
#BeginThumbnail


#End
