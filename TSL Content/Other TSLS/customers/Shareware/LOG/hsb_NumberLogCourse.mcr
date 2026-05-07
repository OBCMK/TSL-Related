#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
14.03.2008  -  version 1.1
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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 23.01.2008
* version 0.1: Pilot version
*
* date: 11.01.2008
* version 0.5: Erase implemented / Made the Scriptnames variables
* date: 20.02.2008
* version 0.6: Adjust layout of table
*
*/

Unit(1,"mm"); // script uses mm

PropString sDimStyle (0, _DimStyles, T("Dimension Style"));

if (_bOnInsert) {
	_Viewport.append(getViewport()); // select viewport
	showDialogOnce();
	return;
}

Display dp(-1); // use color red
dp.dimStyle(sDimStyle);

// check running conditions
if (_Viewport.length()<1) return;
Viewport vp = _Viewport[0];

CoordSys ms2ps=vp.coordSys();

Element el = vp.element();

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

ElementLog elLog = (ElementLog) el;

if (!_Map.hasInt("Store"))
{
	_Pt0=elLog.ptOrg();
	_Pt0.transformBy(ms2ps);
}

_Map.setInt("Store", TRUE);

Vector3d vecView=elLog.vecY();
vecView.transformBy(ms2ps);
vecView.normalize();

Line lnY (_Pt0, vecView);

LogCourse lcEl[] = elLog.logCourses();

for (int i=0; i<lcEl.length(); i++)
{
	double dHeightLC=lcEl[i].dYMin();
	Point3d ptTopCourse = _PtW+_ZW*(dHeightLC);
	ptTopCourse.transformBy(ms2ps);
	
	ptTopCourse=lnY.closestPointTo(ptTopCourse);
	ptTopCourse.vis();
	//String str = el.code() + el.number() + "_" + (i+1);
	String str = (i+1);
	dp.draw(str ,ptTopCourse, _XW,_YW,1,1);
 
}

#End
#BeginThumbnail

#End
