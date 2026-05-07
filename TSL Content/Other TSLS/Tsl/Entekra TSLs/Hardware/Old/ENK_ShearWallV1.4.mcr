#Version 8
#BeginDescription
Modified by: Mick Kelly
Date: 26.11.2018  -  version 1.4
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2009 by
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
* Created by: Alberto Jena
* date: 31.10.2018
* version 1.0: Release Version
*
* Modified by: Alberto Jena
* date: 07.11.2018
* version 1.1: Changes to nailing solution  
*
* Modified by: Mick Kelly
* date: 08.11.2018
* version 1.2: Inclusion of SW properties & adjustments to display of text 
*
* Modified by: Alberto Jena
* date: 11.11.2018
* version 1.3: Inclusion of option to define sheet colour and auto inclusion of shear wall length.  
*
* Modified by: Mick Kelly
* date: 26.11.2018
* version 1.4: Changes to text displayed - 2 to 3 lines - set display set to zone 5 - Fixing Down option changed
*
*/

Unit(1,"mm"); // script uses mm

int nValidZones[]={1,2,3,4,5,6,7,8,9,10};
int nRealZones[]={1,2,3,4,5,-1,-2,-3,-4,-5};

PropString sSWLabel(0," ", T("|Shear Wall Label|"));
PropString sSWHolddown(1," ", T("|Holddown Type & Centres|"));
//PropString sSWHolddownCC(2," ", T("|Holddown Centers|"));

PropString sDimStyle(3,_DimStyles, T("|Dim Style|"));

PropDouble dOffset (0, U(100, 7), T("|Offset|"));

PropInt nColor(0,1,T("|Text Color|"));

PropInt nZone (1, nValidZones, T("|Nailing Zone|"), 0); nZone.setCategory(T("|Nailing|"));

PropDouble dSpacingEdge(1, U(100, 4), T("|Edge Nail Spacing|")); dSpacingEdge.setCategory(T("|Nailing|"));

PropDouble dSpacingCenter (2, U(200, 8), T("|Field Nail Spacing|")); dSpacingCenter.setCategory(T("|Nailing|"));

PropInt nSheetColor(2,5,T("|Sheet Color Overwrite|"));

if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	if( insertCycleCount()>1 )
	{
		eraseInstance();
		return;
	}

	if (_kExecuteKey=="")
		showDialog();

	_Element.append(getElement(T("Please select a Element")));
	_Pt0=getPoint(T("Pick Starting Point"));
	_PtG.append(getPoint(T("Pick End Point")));

	_Map.setInt("ExecutionMode",0);

	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

int nZoneIndex = nRealZones[nValidZones.find(nZone, 99)];

if (nZoneIndex==99)
{ 
	eraseInstance();
	return;
}

ElementWallSF el= (ElementWallSF) _Element[0];

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
//_Pt0=csEl.ptOrg();

_Map=Map();

PlaneProfile ppThisElement = el.profBrutto(0);
LineSeg lsHeight = ppThisElement.extentInDir(vy);

double dElementHeight = vy.dotProduct(lsHeight.ptEnd() - lsHeight.ptStart());

//Beam bmAll[]=el.beam();
//Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
//Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAll);
//if (bmVer.length()<1)	
//{
//	return;
//}
//double dBeamWidth=bmVer[0].dD(vx);
//double dBeamHeight=bmVer[0].dD(vz);

Plane plnZ (csEl.ptOrg(), vz);
Plane plnY (csEl.ptOrg(), vy);

Point3d ptStart=_Pt0;
Point3d ptEnd=_PtG[0];

ptStart=plnZ.closestPointTo(ptStart);
ptEnd=plnZ.closestPointTo(ptEnd);

ptStart=plnY.closestPointTo(ptStart);
ptEnd=plnY.closestPointTo(ptEnd);

Vector3d vAux=ptEnd-ptStart;
vAux.normalize();

if (vx.dotProduct(vAux)<0)
{
	Point3d ptA=ptStart;
	ptStart = ptEnd;
	ptEnd = ptA;
}

_Pt0=ptStart;
_PtG[0]=ptEnd;

double dShearWallLength = (ptStart - ptEnd).length();
String sSWLength; 
sSWLength.formatUnit(dShearWallLength, _kLength);

Map mpNailingOverwrite();
mpNailingOverwrite.setInt("Zone", nZoneIndex);
mpNailingOverwrite.setPoint3d("Start", ptStart);
mpNailingOverwrite.setPoint3d("End", ptEnd);
mpNailingOverwrite.setDouble("Perimeter", dSpacingEdge);
mpNailingOverwrite.setDouble("Intermediate", dSpacingCenter);

_Map.setMap("NailingOverwrite", mpNailingOverwrite);

Sheet shThisZone[] = el.sheet(nZoneIndex);

int nDefaultColor = el.zone(nZoneIndex).color();

//nSheetColor
LineSeg lsThisArea(ptStart, ptEnd + vy * dElementHeight);
PLine plShear (vz);
plShear.createRectangle(lsThisArea, vx, vy);

PlaneProfile ppShearArea(plnZ);
ppShearArea.joinRing(plShear, false);

for (int i=0; i<shThisZone.length(); i++)
{ 
	Sheet sh = shThisZone[i];
	PlaneProfile ppThisSheet = sh.profShape();
	int nSuccess = ppThisSheet.intersectWith(ppShearArea);
	if (nSuccess && ppThisSheet.area()>U(1, 0.1)*U(1, 0.1))
	{ 
		sh.setColor(nSheetColor);
	}
	else
	{
		sh.setColor(nDefaultColor);
	}
}


Display dp(nColor);
dp.dimStyle(sDimStyle);
LineSeg ls (_Pt0+vz*dOffset, _PtG[0]+vz*dOffset);
LineSeg ls1 (_Pt0+vz*(dOffset-U(10,0.5)), _Pt0+vz*(dOffset+U(10,0.5)));
dp.draw("Type " + sSWLabel +" - Length " + sSWLength, ls.ptMid(), vx, -vz, 0, -1.5);
dp.draw("Fix down - " + sSWHolddown, ls.ptMid(), vx, -vz, 0, -4.5);
dp.draw("Sheath Nailing @ Edge " + dSpacingEdge +"in / Field " + dSpacingCenter + "in", ls.ptMid(), vx, -vz, 0, -7.5);
dp.draw(ls);
dp.draw(ls1);
dp.addViewDirection(vy);

Display dp2(nColor);
dp2.dimStyle(sDimStyle);
LineSeg lsB (_Pt0+vy*(dElementHeight+U(50, 2)), _PtG[0]+vy*(dElementHeight+U(50, 2)));
LineSeg lsB1 (_Pt0+vy*(dElementHeight+U(50, 2))-vy*(U(10,0.5)), _Pt0+vy*(dElementHeight+U(50, 2))+vy*(U(10,0.5)));
dp2.draw(lsB);
dp2.draw(lsB1);
dp2.draw("Type " + sSWLabel +" - Length " + sSWLength, lsB.ptMid(), vx, vy, 0, 7.5);
dp2.draw("Fix down - " + sSWHolddown, lsB.ptMid(), vx, vy, 0, 4.5);
dp2.draw("Sheath Nailing@ Edge " + dSpacingEdge +"in / Field " + dSpacingCenter +"in", lsB.ptMid(), vx, vy, 0, 1.5);
dp2.addViewDirection(vz);
dp2.addViewDirection(-vz);

TslInst tslAll[]=el.tslInstAttached();
for (int i=0; i<tslAll.length(); i++)
{
	if ( tslAll[i].scriptName() == "hsb_Apply Naillines to Elements" )
	{
		tslAll[i].recalc();
	}
}

/* when the ENK_Apply Naillines to Elements is corrected, then we will switch back to the option below. 
{
	if ( tslAll[i].scriptName() == "ENK_Apply Naillines to Elements" )
	{
		tslAll[i].recalc();
	}
}
*/

assignToElementGroup(el, TRUE, 5, 'I');









#End
#BeginThumbnail











#End