#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
Date: 21.04.2008 (v1.0)



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 1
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
* date: 21.04.2008
* version 0.1: 	Pilot version
*
*/


//Properties
String arSPossibleColors[] = {"Color 1", "Color 2", "Color 3"};

PropString sColorZn0(0,arSPossibleColors,T("Color beams"));
PropString sColorZn1(1,arSPossibleColors,T("Color zone 1"));
PropString sColorZn2(2,arSPossibleColors,T("Color zone 2"));
PropString sColorZn3(3,arSPossibleColors,T("Color zone 3"));
PropString sColorZn4(4,arSPossibleColors,T("Color zone 4"));
PropString sColorZn5(5,arSPossibleColors,T("Color zone 5"));
PropString sColorZn6(6,arSPossibleColors,T("Color zone 6"));
PropString sColorZn7(7,arSPossibleColors,T("Color zone 7"));
PropString sColorZn8(8,arSPossibleColors,T("Color zone 8"));
PropString sColorZn9(9,arSPossibleColors,T("Color zone 9"));
PropString sColorZn10(10,arSPossibleColors,T("Color zone 10"));

PropString sColorOpening(11,arSPossibleColors,T("Color openings"));

int arNZone[0];			String arSColor[0];
arNZone.append(0);		arSColor.append(sColorZn0);
arNZone.append(1);		arSColor.append(sColorZn1);
arNZone.append(2);		arSColor.append(sColorZn2);
arNZone.append(3);		arSColor.append(sColorZn3);
arNZone.append(4);		arSColor.append(sColorZn4);
arNZone.append(5);		arSColor.append(sColorZn5);
arNZone.append(-1);		arSColor.append(sColorZn6);
arNZone.append(-2);		arSColor.append(sColorZn7);
arNZone.append(-3);		arSColor.append(sColorZn8);
arNZone.append(-4);		arSColor.append(sColorZn9);
arNZone.append(-5);		arSColor.append(sColorZn10);

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialog("_Default");
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];

	GenBeam arGBm[] = el.genBeam();
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		if( gBm.subLabel2() != "" ){
			gBm.setSubLabel(sColorOpening);
			continue;
		}
		gBm.setSubLabel( arSColor[arNZone.find(gBm.myZoneIndex(), 0)] );
	}
	
}	

eraseInstance();



#End
#BeginThumbnail




#End
