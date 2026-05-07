#Version 8
#BeginDescription
Last modified by: 

Mick Kelly (mk@hsb-cad.com)
10.06.2008  -  version 1.1 Release
Set TSL to show dialog box upon insertion.

Alberto Jena (aj@hsb-cad.com)
27.05.2008  -  version 1.0 Release




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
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
* date: 27.05.2008
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

PropString sDispRep(0, "", T("Show in Disp Rep"));
PropString sLineType(1, _LineTypes, T("Line Type"));

if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	showDialog();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Elements"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element) ents[i];
 			_Element.append(el);
 		 }
 	}
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

Display dp(-1);
dp.lineType(sLineType);

if (sDispRep!="")
	dp.showInDispRep(sDispRep);

for (int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	Group grp[]=el.groups();
	String strGrp=grp[0].namePart(0);
	if(strGrp=="House")
	{
		dp.color(1);
	}
	else if (strGrp=="House1")
	{
		dp.color(2);
	}
	PLine plOutWall=el.plOutlineWall();
	dp.draw(plOutWall);
}




#End
#BeginThumbnail





#End
