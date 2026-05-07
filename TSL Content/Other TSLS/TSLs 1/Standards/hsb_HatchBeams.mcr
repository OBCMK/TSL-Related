#Version 8
#BeginDescription
v: 1.2 Date: 09/03/2011  Author: Alberto Jena (aj@hsb-cad.com)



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
* date: 28.08.2008
* version 1.1: Add Spline Hatch
*
* date: 09.03.2011
* version 1.2: Add Beam Code so only beams with that code will be hatch
*/

Unit (1,"mm");
double dEps = U(0.1);

String arSYesNo[] = {T("Yes"),T("No")};
int arNTrueFalse[] = {TRUE, FALSE};

PropString sFilterBeams(2, "TP;BP;", T("|Hatch Only Beams with Code|"));
sFilterBeams.setDescription(T("|Separate multiple entries by|") +" ';'"+T("| Leave blank for |"));

PropString pHatchPattern(0,_HatchPatterns,"Hatch pattern");

//PropDouble dHatch(0, U(30), T("Distance between hatch lines"));
PropDouble dAngle(0, 45, T("Hatch Angle"));
dAngle.setFormat(_kAngle);
PropDouble dHatchScale(1,U(1),T("Hatch Scale"));
//dAngle.setReadOnly(TRUE);
//PropString sCrossHatch(0, arSYesNo, T("Cross hatch"),0);
//int nCrossHatch = FALSE;//arNTrueFalse[ arSYesNo.find(sCrossHatch,0) ];
PropInt nColorHatch(0, 1, T("Hatch Color"));

PropString pHatchPatternSPline(1,_HatchPatterns,"Hatch pattern Spline");
PropDouble dAngleSPline(2, 45, T("Hatch Angle Spline"));
dAngleSPline.setFormat(_kAngle);
PropDouble dHatchScaleSPline(3,U(1),T("Hatch Scale Spline"));
PropInt nColorHatchSPline(1, 1, T("Hatch Color SPline"));
//PropString sLineType(0, "ByLayer", T("Line type"));
//


//------------------------------------------------------------------------------------------------------------------------
//                                                                    Insert

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	
	showDialog();
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

Viewport vp = _Viewport[0];
_Pt0 = vp.ptCenPS();

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

Element el = vp.element();
if( !el.bIsValid() )return;

CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();
Point3d ptOrgEl=cs.ptOrg();

// transform filter tsl property into array
String sBeamFilter[0];
String sList = sFilterBeams;
int bBmFilter;

while (sList.length()>0 || sList.find(";",0)>-1)
{
	String sToken = sList.token(0);	
	sToken.trimLeft();
	sToken.trimRight();		
	sToken.makeUpper();
	sBeamFilter.append(sToken);
	//double dToken = sToken.atof();
	//int nToken = sToken.atoi();
	int x = sList.find(";",0);
	sList.delete(0,x+1);
	sList.trimLeft();	
	if (x==-1)
		sList = "";	
}

if (sBeamFilter.length() > 0)
	bBmFilter=TRUE;

Beam arBm[] = el.beam();
if (arBm.length()<1)
	return;

Plane pln(ptOrgEl-vz*U(10), vz);

Display dpHatch(nColorHatch);

Display dpHatchSPline(nColorHatchSPline);

Hatch hatch(pHatchPattern ,dHatchScale);
hatch.setAngle(dAngle); 

Hatch hatchSPline(pHatchPatternSPline ,dHatchScaleSPline);
hatchSPline.setAngle(dAngleSPline); 

for( int i=0; i<arBm.length(); i++ ){
	Beam bm = arBm[i];
	Body bdBm=bm.realBody();
	//bdBm.vis();
	PlaneProfile ppBm=bdBm.shadowProfile(pln);
	ppBm.shrink(U(1));
	ppBm.transformBy(ms2ps);
	String sName=bm.name();
	sName.makeUpper();
	if (sName=="SPLINE")
	{
		dpHatchSPline.draw(ppBm, hatchSPline);
	}
	else if (bBmFilter==false)
	{
		dpHatch.draw(ppBm, hatch);
	}
	else if (bBmFilter==true)
	{
		if (sBeamFilter.find(bm.beamCode().token(0), -1) != -1)
		{
			dpHatch.draw(ppBm, hatch);
		}
	}
}



#End
#BeginThumbnail




#End
