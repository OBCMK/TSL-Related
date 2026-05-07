#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
14.04.2008  -  version 1.0 Release
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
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
* date: 14.04.2008
* version 1.0: Release Version
*
*/

PropDouble dText(0, U(20), "Text Height");

if (_bOnInsert){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	//showDialogOnce(TRUE);
	_Pt0=getPoint("Pick a Point");
	_Viewport.append(getViewport("Get Viewport"));
	return;
}

Viewport vp=_Viewport[_Viewport.length()-1];
CoordSys ms2ps=vp.coordSys();

Element el=vp.element();
if (!el.bIsValid())	return;


String barCodeText=el.code()+el.number();
Display dp(-1); // choose default color: -1
dp.dimStyle("128font"); 
dp.textHeight(20);
String strAssemblyPath = "C:\\hsbCode128Lib.dll";
String strType = "hsbSoft.Cad.Code128";
String strFunction = "ToCode128Tsl";
String strInAr[0];
strInAr.append(barCodeText);
String strOutAr[] = callDotNetFunction1(strAssemblyPath, strType, strFunction, strInAr);

//double height = dp.textHeightForStyle(strOutAr[0], "128font")*1.2;
//dp.dimStyle("Annotative-UK");
dp.textHeight(dText);
dp.draw(strOutAr[0],_Pt0,_XW,_YW,1,1); 

//dp.draw(barCodeText, _Pt0 - _YW*height, _XW,_YW,1,1);




#End
#BeginThumbnail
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
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
7`%%%%`!1110`4444`%%%%`!1110!_]E%
`

#End
