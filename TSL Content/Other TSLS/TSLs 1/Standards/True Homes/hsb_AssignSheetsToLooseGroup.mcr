#Version 8
#BeginDescription
Created by: Alberto Jena (aj@hsb-cad.com)
date: 01.02.2010
version 1.0: Release Version
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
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
* date: 01.02.2011
* version 1.0: Release Version
*
*/

int nValidZones[]={1,2,3,4,5,6,7,8,9,10};
int nRealZones[]={1,2,3,4,5,-1,-2,-3,-4,-5};
PropInt nZones (0, nValidZones, T("Sheeting Zone to Assign to Loose Group"));

//PropString sGrpNm0(7, "House Level", T("House Level group name"));
PropString sGrpNm1(0, "00_GF-Loose", T("House Level group name"));
sGrpNm1.setDescription("");
PropString sGrpNm2(1, "GF-Loose", T("Floor Level group name"));
sGrpNm2.setDescription("");

// Load the values from the catalog
if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

int nZone=nRealZones[nValidZones.find(nZones, 0)];

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE(T("\nSelect a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	return;
};

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }


if (sGrpNm1=="" && sGrpNm2=="")
{
	reportMessage("Group Name not valid to assign the beams");
	eraseInstance();
	return;
}

Group gpToAssign(sGrpNm1+"\\"+sGrpNm2);

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];
	
	Sheet shAll[]=el.sheet(nZone);
	
	for( int i=0;i<shAll.length();i++ )
	{
		Sheet sh = shAll[i];
		gpToAssign.addEntity(sh ,TRUE);
	}
}

eraseInstance();

#End
#BeginThumbnail


#End
