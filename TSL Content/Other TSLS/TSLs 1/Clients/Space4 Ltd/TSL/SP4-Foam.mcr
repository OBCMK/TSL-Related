#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
11.06.2008  -  version 0.2



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 2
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
* date: 28.05.2008
* version 0.1:	Pilot version
* date: 11.06.2008
* version 0.2:	Add mineral wool as type
*
*/

double dEps = Unit(.1,"mm");

double dHeightText = U(100);
double dDiameterDrill = U(32); 
double dOffset = U(0);
double dMaxHeightInjectedFoam = U(170);

//Minimum distance between studs
PropDouble dControlLength(0, U(100), "Min. distance");
//Minimum volume
PropDouble dControlVolume(1, U(7000000), "Min. volume");
dControlVolume.setFormat(_kVolume);

String arSType[] = {"SP-FOAM","SP-BLOCKFOAM","SP-MINERALWOOL"};
int arBInjectedFoam[] = {TRUE, FALSE, FALSE};
int arNColor[] = {230, 254, 53};
PropString sType(0, arSType, T("Type"));

//Delete this one if element is reconstructed
if( _bOnElementDeleted ){
	eraseInstance();
	return;
}

// check execute conditions
if (_Element.length()==0) return;
Element el = (Element) _Element[0];
if (!el.bIsValid()) return;

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= el.coordSys();

//Thickness of zone 0
double dTZn0 = el.dBeamWidth();

//PLine that describes the shape of the foam
if( !_Map.hasPLine("FOAM") ){
	eraseInstance();
	return;
}
PLine plFoam = _Map.getPLine("FOAM");
//Points of pline
Point3d arPtFoam[] = plFoam.vertexPoints(TRUE);
Line lnX(csEl.ptOrg(), csEl.vecX());
Line lnY(csEl.ptOrg(), csEl.vecY());
Point3d arPtFoamX[] = lnX.orderPoints(arPtFoam);
Point3d arPtFoamY[] = lnY.orderPoints(arPtFoam);
//Check length of arrays
if( arPtFoamX.length()<2 || arPtFoamY.length()<2 ){
	eraseInstance();
	return;
}
//Calculate pt0
_Pt0 = 	csEl.ptOrg() + 
		csEl.vecX() * csEl.vecX().dotProduct((arPtFoamX[0] + arPtFoamX[arPtFoamX.length() - 1])/2 - csEl.ptOrg()) +
		csEl.vecY() * csEl.vecY().dotProduct(arPtFoamY[0] - csEl.ptOrg()) - 
		csEl.vecZ() * (.5*dTZn0 + dOffset);
_Pt0.vis();

//Calculate information for elemItem
double dMinHeight;
double dMaxHeightLeft;
double dMaxHeightRight;
double dLeft = abs(csEl.vecX().dotProduct(_Pt0 - arPtFoamX[0]));
double dRight = abs(csEl.vecX().dotProduct(_Pt0 - arPtFoamX[arPtFoamX.length() - 1]));
double dVolume = plFoam.area() * dTZn0;
double dLength = dLeft + dRight;

int bMinSet = FALSE;
int bMaxLeftSet = FALSE;
int bMaxRightSet = FALSE;
for( int i=0;i<arPtFoamX.length();i++ ){
	Point3d pt = arPtFoamX[i];
	double dDistY = csEl.vecY().dotProduct(pt - el.ptOrg());
	
	if( !bMinSet ){
		dMinHeight = dDistY;
		bMinSet = TRUE;
	}
	else{
		if( (dMinHeight - dDistY) > dEps ){
			dMinHeight = dDistY;
		}
	}
	
	if( csEl.vecX().dotProduct(_Pt0 - pt) < 0 ){
		//right side
		if( !bMaxRightSet ){
			dMaxHeightRight = dDistY;
			bMaxRightSet = TRUE;
		}
		else{
			if( (dDistY - dMaxHeightRight) > dEps ){
				dMaxHeightRight = dDistY;
			}
		}
	}
	else{
		//left side
		if( !bMaxLeftSet ){
			dMaxHeightLeft = dDistY;
			bMaxLeftSet = TRUE;
		}
		else{
			if( (dDistY - dMaxHeightLeft) > dEps ){
				dMaxHeightLeft = dDistY;
			}
		}
	}
}
if( !(bMinSet && bMaxLeftSet && bMaxRightSet) ){
	reportWarning(T("\nHeights were not set. Could not apply foam!"));
	eraseInstance();
	return;
}

if( dVolume < dControlVolume || dMinHeight > dMaxHeightInjectedFoam || dLength < dControlLength){
	sType.set("SP-BLOCKFOAM");
}
int nColor = arNColor[arSType.find(sType,0)];
//Display
Display dp(nColor);
//injected or block foam
int bInjectedFoam = arBInjectedFoam[arSType.find(sType,0)];

if( bInjectedFoam ){
	Drill drill( _Pt0 + csEl.vecY() * U(100), _Pt0 - csEl.vecY() * U(100), .5*dDiameterDrill );
	int nNrOfDrills = drill.addMeToGenBeamsIntersect(el.beam());
}

reportMessage( "\n_LR_" + dMaxHeightLeft + "//" + dMaxHeightRight);
//Map with information for foam injection
Map mapFoam;
mapFoam.setDouble("VOLUME",dVolume,_kVolume);
mapFoam.setDouble( "XL", dLeft);
mapFoam.setDouble( "XR", dRight);
mapFoam.setDouble( "XLBOTTOM", dMinHeight);
mapFoam.setDouble( "XLTOP", dMaxHeightLeft);
mapFoam.setDouble( "XRBOTTOM", dMinHeight);
mapFoam.setDouble( "XRTOP", dMaxHeightRight);
mapFoam.setPLine( "PLINE", plFoam);
ElemItem elItemFoam(0,sType,_Pt0,csEl.vecX(),mapFoam);
elItemFoam.setShow(_kNo);
el.addTool(elItemFoam);

dp.textHeight(20);
dp.draw(dVolume ,_Pt0 + csEl.vecY() * dHeightText,csEl.vecY(),-csEl.vecX(),1,0);
dp.draw( plFoam);
PlaneProfile ppFoam(plFoam);
Hatch hatchInfo("NET",U(24));
dp.draw(ppFoam,hatchInfo);

assignToElementGroup(el, TRUE, 0, 'T');


#End
#BeginThumbnail

#End
