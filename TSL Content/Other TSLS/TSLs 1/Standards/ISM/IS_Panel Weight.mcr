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
#MinorVersion 1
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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 09.10.2008
* version 1.1: Add Changes
*
* REVISED by: SAM DAWE
* date: 15.07.2009
* version 1.9: CHAGED DISPLYED TEXT FROM "Kg" TO "kg"
*
*/

Unit (1, "mm");
/*
////// THIS VALUES CAN BE CHANGE OR EXTEND TO ALLOW MORE NAMES AND WEIGHTS, ALWAYS THE STRING NEEDS TO HAVE
////// THE SAME NUMBER OF ITEMS THAN THE DOUBLE
////// IMPORTANT!!! ALL THE STRINGS NEEDS TO BE IN CAPITAL LETTER
//Sheets
String sSheetName[]={"A1", "A2", "OSB"};  //Name of the Sheet
double dWeightFactorSheet[]={ 1.5, 3.2, 5.3 };  // This Factor is the weight(kg) per cubic meter
//Beams
String sBeamProfile[]={"200MM STUD A", "RECTANGULAR", "ROUND", "150MM STUD"};  //Name of the Extrusion Profiles of the beams
double dWeightFactorBeam[]={ 1.4, 3.2, 5.3, 1 };  // This Factor is the weight(kg) per linear meter
*/

//////
PropDouble dSpecificMassZone00(0, 370, T("Timber Weight (Kg/m3)"));
PropDouble dSpecificMassZone01(1, 600, T("Sheeting Zone 1 (kg/m3)"));
PropDouble dSpecificMassZone02(2, 0, T("Sheeting Zone 2 (kg/m3)"));
PropDouble dSpecificMassZone03(3, 0, T("Sheeting Zone 3 (kg/m3)"));
PropDouble dSpecificMassZone04(4, 0, T("Sheeting Zone 4 (kg/m3)"));
PropDouble dSpecificMassZone05(5, 0, T("Sheeting Zone 5 (kg/m3)"));
PropDouble dSpecificMassZone06(6, 600, T("Sheeting Zone 6 (kg/m3)"));
PropDouble dSpecificMassZone07(7, 0, T("Sheeting Zone 7 (kg/m3)"));
PropDouble dSpecificMassZone08(8, 0, T("Sheeting Zone 8 (kg/m3)"));
PropDouble dSpecificMassZone09(9, 0, T("Sheeting Zone 9 (kg/m3)"));
PropDouble dSpecificMassZone10(10, 60, T("Sheeting Zone 10 (kg/m3)"));
//General Properties
PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
//PropDouble dOffset(0,U(100),T("Offset between lines"));
PropInt nColor (0,1,T("Set Color"));


Body arBody[0];				int arNZoneIndex[0];
arBody.append(Body());		arNZoneIndex.append(0);
arBody.append(Body());		arNZoneIndex.append(1);
arBody.append(Body());		arNZoneIndex.append(2);	
arBody.append(Body());		arNZoneIndex.append(3);
arBody.append(Body());		arNZoneIndex.append(4);
arBody.append(Body());		arNZoneIndex.append(5);
arBody.append(Body());		arNZoneIndex.append(-1);
arBody.append(Body());		arNZoneIndex.append(-2);
arBody.append(Body());		arNZoneIndex.append(-3);
arBody.append(Body());		arNZoneIndex.append(-4);
arBody.append(Body());		arNZoneIndex.append(-5);

double arDSpecificMass[0];								double arDVolume[0];
arDSpecificMass.append(dSpecificMassZone00);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone01);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone02);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone03);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone04);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone05);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone06);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone07);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone08);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone09);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone10);		arDVolume.append(0);


if( _bOnInsert ){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
	_Pt0=getPoint("Pick a Point");
	_Viewport.append(getViewport(T("Select a viewport")));
	
	return;
}

if( _Viewport.length()==0 ){eraseInstance(); return;}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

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
	//String sName=shAll[i].name();
	//sName.makeUpper();
	int nZone=shAll[i].myZoneIndex();
	
	int nLocation=arNZoneIndex.find(nZone, -1);
	if (nLocation!=-1)
	{
		Body bdSheet=shAll[i].realBody();
		dWeightSheets=dWeightSheets+(bdSheet.volume()* arDSpecificMass[nLocation]);
	}
}
dWeightSheets=dWeightSheets/1000000000;

for (int i=0; i<bmAll.length(); i++)
{
	//String sProfile=bmAll[i].extrProfile();
	//sProfile.makeUpper();
	//int nLocation=sBeamProfile.find(sProfile, -1);
	//if (nLocation!=-1)
	{
		//Body bdBeam=bmAll[i].realBody();
		dWeightBeams=dWeightBeams+(bmAll[i].volume()* arDSpecificMass[0]);
	}
}

dWeightBeams=dWeightBeams/1000000000;

dWeight=dWeightSheets+dWeightBeams;

String strWeight;
strWeight.formatUnit(dWeight, 2, 0);
strWeight=strWeight+ " kg";

Display dp(nColor);
dp.dimStyle(sDimStyle);

if (dWeight!=0)
{
	dp.draw ("Weight: "+strWeight, _Pt0, _XW, _YW, 1, -1);
}




#End
#BeginThumbnail








#End
