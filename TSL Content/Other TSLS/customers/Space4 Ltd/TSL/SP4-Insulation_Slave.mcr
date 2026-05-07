#Version 7
#BeginDescription
Last modified by: Alberto Jena (as@hsb-cad.com)
08.06.2009  -  version 0.6



#End
#Type O
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 6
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
* date: 26.02.2009
* version 0.3:	Add SP-BLOCKFOAMESU and change SP-BLOCKFOAM.
*
* Modify by: Alberto Jena (aj@hsb-cad.com)
* date: 26.02.2009
* version 0.4:	Change the name from "SP4-Foam" to "SP4-Insulation_Slave"
*
* date: 18.05.2009
* version 0.5:	Add a GripPoint to be able to move the Drill, Avoid Flat Studs
*
* date: 08.06.2009
* version 0.6:	Bug Fix in the location of the export of the injection holes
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

String arSType[] = {"SP-FOAM","SP-BLOCKFOAMK9", "SP-BLOCKFOAMESU","SP-MINERALWOOL"};
int arBInjectedFoam[] = {TRUE, FALSE, FALSE, FALSE};
int arNColor[] = {230, 254, 230, 53};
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
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();



//Thickness of zone 0
double dTZn0 = el.dBeamWidth();

_Pt0=csEl.ptOrg()- csEl.vecZ() * (.5*dTZn0 + dOffset);

//PLine that describes the shape of the foam
if( !_Map.hasPLine("FOAM") ){
	eraseInstance();
	return;
}
PLine plFoam = _Map.getPLine("FOAM");

Plane pln (csEl.ptOrg(), vz);
plFoam.projectPointsToPlane(pln, vz);
PlaneProfile ppFoam(csEl);
ppFoam.joinRing(plFoam, FALSE);


//Points of pline
Point3d arPtFoam[] = plFoam.vertexPoints(TRUE);

Line lnX(csEl.ptOrg(), csEl.vecX());
Line lnY(csEl.ptOrg(), csEl.vecY());

// relocate grip if _Pt0 has moved
if (_kNameLastChangedProp == "_Pt0")
{
	for (int i = 0; i < _Map.length(); i++)
		if (_Map.hasVector3d("v" +i) && _PtG.length() > i)
			_PtG[i] =  _PtW + _Map.getVector3d("v" +i);
}

Point3d arPtFoamX[] = lnX.orderPoints(arPtFoam);
Point3d arPtFoamY[] = lnY.orderPoints(arPtFoam);
//Check length of arrays
if( arPtFoamX.length()<2 || arPtFoamY.length()<2 ){
	eraseInstance();
	return;
}



//if( _Map.hasPoint3d("ptOrg") ){
//	_Pt0=_Map.getPoint3d("ptOrg");
//}
//else
//{
//	_Pt0=csEl.ptOrg() + 
//		csEl.vecX() * csEl.vecX().dotProduct((arPtFoamX[0] + arPtFoamX[arPtFoamX.length() - 1])/2 - csEl.ptOrg()) +
//		csEl.vecY() * csEl.vecY().dotProduct(arPtFoamY[0] - csEl.ptOrg()) - 
//		csEl.vecZ() * (.5*dTZn0 + dOffset);
//	_Map.setPoint3d("ptOrg", _Pt0, _kAbsolute);
//}



if (_bOnDbCreated)
{
	_PtG.append(csEl.ptOrg() + 
		csEl.vecX() * csEl.vecX().dotProduct((arPtFoamX[0] + arPtFoamX[arPtFoamX.length() - 1])/2 - csEl.ptOrg()) +
		csEl.vecY() * csEl.vecY().dotProduct(arPtFoamY[0] - csEl.ptOrg()) - 
		csEl.vecZ() * (.5*dTZn0 + dOffset));
}
/*
	//Calculate pt0
	_Pt0 = 	csEl.ptOrg() + 
			csEl.vecX() * csEl.vecX().dotProduct((arPtFoamX[0] + arPtFoamX[arPtFoamX.length() - 1])/2 - csEl.ptOrg()) +
			csEl.vecY() * csEl.vecY().dotProduct(arPtFoamY[0] - csEl.ptOrg()) - 
			csEl.vecZ() * (.5*dTZn0 + dOffset);
*/

Line lnXBm (_Pt0, vx);

Point3d ptLeft=lnXBm.closestPointTo(arPtFoamX[0]);
Point3d ptRight=lnXBm.closestPointTo(arPtFoamX[arPtFoamX.length()-1]);

_PtG[0]=lnXBm.closestPointTo(_PtG[0]);
_Pt0.vis();



//Check if the point doesnt interfere with a flat stud
//Plane describing the beam
Plane pnBeam(csEl.ptOrg(), vz);
Beam arBm[]=vx.filterBeamsPerpendicularSort(el.beam());

for (int i=0; i<arBm.length(); i++)
{
	Beam bm = arBm[i];
	Point3d ptLeftBm=bm.ptCen()-bm.vecD(vx)*(bm.dD(vx)*0.5);
	ptLeftBm=lnXBm.closestPointTo(ptLeftBm);
	Point3d ptRightBm=bm.ptCen()+bm.vecD(vx)*(bm.dD(vx)*0.5);
	ptRightBm=lnXBm.closestPointTo(ptRightBm);
	PlaneProfile ppBm(csEl);
	ppBm=bm.realBody().shadowProfile(pnBeam);
	ppBm.shrink(U(2));
	ppBm.intersectWith(ppFoam);
	if (ppBm.area()>U(1)*U(1))
	{
		if( vx.dotProduct(_PtG[0] - (ptLeftBm - vx * .5 * dDiameterDrill)) > 0 && vx.dotProduct((ptRightBm + vx * .5 * dDiameterDrill) - _PtG[0]) > 0)
       		
		if( (_PtG[0]-ptLeftBm).length() < (_PtG[0]-ptRightBm).length())
			_PtG[0] = ptLeftBm - vx * .5 * dDiameterDrill;
		else
      		_PtG[0] = ptRightBm + vx * .5 * dDiameterDrill;
	}
}

if( vx.dotProduct(_PtG[0] - (ptLeft + vx * .5 * dDiameterDrill)) < 0 )
       _PtG[0] = ptLeft + vx * .5 * dDiameterDrill;

if( vx.dotProduct((ptRight - vx * .5 * dDiameterDrill) - _PtG[0]) < 0 )
       _PtG[0] = ptRight - vx * .5 * dDiameterDrill;

//Calculate information for elemItem
double dMinHeight;
double dMaxHeightLeft;
double dMaxHeightRight;
double dLeft = abs(csEl.vecX().dotProduct(_PtG[0] - arPtFoamX[0]));
double dRight = abs(csEl.vecX().dotProduct(_PtG[0] - arPtFoamX[arPtFoamX.length() - 1]));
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
	
	if( csEl.vecX().dotProduct(_PtG[0] - pt) < 0 ){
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

if(sType == "SP-FOAM" && (dVolume < dControlVolume || dMinHeight > dMaxHeightInjectedFoam || dLength < dControlLength)){
	sType.set("SP-BLOCKFOAMESU");
}
int nColor = arNColor[arSType.find(sType,0)];
//Display
Display dp(nColor);
//injected or block foam
int bInjectedFoam = arBInjectedFoam[arSType.find(sType,0)];

if( bInjectedFoam ){
	Drill drill( _PtG[0] + csEl.vecY() * U(100), _PtG[0] - csEl.vecY() * U(100), .5*dDiameterDrill );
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
ElemItem elItemFoam(0,sType,_PtG[0],csEl.vecX(),mapFoam);
elItemFoam.setShow(_kNo);
el.addTool(elItemFoam);

dp.textHeight(20);
dp.draw(dVolume , _PtG[0] + csEl.vecY() * dHeightText,csEl.vecY(),-csEl.vecX(),1,0);
dp.draw( plFoam);

Hatch hatchInfo("NET",U(24));
hatchInfo.setAngle(-1);
dp.draw(ppFoam,hatchInfo);

for (int i = 0; i < _PtG.length(); i++)
	_Map.setVector3d("v" + i, _PtG[i] - _PtW);

//_Map.setPLine("FOAM", plFoam, _kAbsolute);// , _kRelative 

assignToElementGroup(el, TRUE, 0, 'T');


#End
#BeginThumbnail






#End
