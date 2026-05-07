#Version 8
#BeginDescription
On Layout show the total weight of an element.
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
*  hsbSOFT IRELAND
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
* date: 02.04.2008
* version 1.0: First version
*
*/

Unit (1, "mm");

////// THIS VALUES CAN BE CHANGE OR EXTEND TO ALLOW MORE NAMES AND WEIGHTS, ALWAYS THE STRING NEEDS TO HAVE
////// THE SAME NUMBER OF ITEMS THAN THE DOUBLE
////// IMPORTANT!!! ALL THE STRINGS NEEDS TO BE IN CAPITAL LETTER
//Sheets
String sSheetName[]={"A1", "A2", "OSB"};  //Name of the Sheet
double dWeightFactorSheet[]={ 1.5, 3.2, 5.3 };  // This Factor is the weight(kg) per cubic meter
//Beams
String sBeamProfile[]={"200MM STUD A", "RECTANGULAR", "ROUND", "150MM STUD"};  //Name of the Extrusion Profiles of the beams
double dWeightFactorBeam[]={ 1.4, 3.2, 5.3, 1 };  // This Factor is the weight(kg) per linear meter

//////

//General Properties
PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
//PropDouble dOffset(0,U(100),T("Offset between lines"));
PropInt nColor (0,1,T("Set Color"));

if( _bOnInsert ){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	_Pt0=getPoint("Pick a Point");
	_Viewport.append(getViewport(T("Select a viewport")));
	
	return;
}

if( _Viewport.length()==0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];

if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();

Element el = vp.element();


CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
Point3d ptEl = csEl.ptOrg();
//ptEl.vis(2);

Vector3d vXTxt = vx; vXTxt.transformBy(ms2ps);
Vector3d vYTxt = vy; vYTxt.transformBy(ms2ps);

double dWeight;
double dWeightSheets;
double dWeightBeams;

Sheet shAll[]=el.sheet();

Beam bmAll[]=el.beam();

for (int i=0; i<shAll.length(); i++)
{
	String sName=shAll[i].name();
	sName.makeUpper();
	int nLocation=sSheetName.find(sName, -1);
	if (nLocation!=-1)
	{
		Body bdSheet=shAll[i].realBody();
		dWeightSheets=dWeightSheets+(bdSheet.volume()* dWeightFactorSheet[nLocation]);
	}
}
dWeightSheets=dWeightSheets/1000000000;

for (int i=0; i<bmAll.length(); i++)
{
	String sProfile=bmAll[i].extrProfile();
	sProfile.makeUpper();
	int nLocation=sBeamProfile.find(sProfile, -1);
	if (nLocation!=-1)
	{
		//Body bdBeam=bmAll[i].realBody();
		dWeightBeams=dWeightBeams+(bmAll[i].solidLength()* dWeightFactorBeam[nLocation]);
	}
}

dWeightBeams=dWeightBeams/1000;

dWeight=dWeightSheets+dWeightBeams;

String strWeight;
strWeight.formatUnit(dWeight,2,2);
strWeight=strWeight+ " Kg";

Display dp(nColor);
dp.dimStyle(sDimStyle);

if (dWeight!=0)
{
	dp.draw ("Weight: "+strWeight, _Pt0, vXTxt, vYTxt, 1, -1);
}

#End
#BeginThumbnail





#End
