#Version 8
#BeginDescription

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
* date: 08.11.2010
* version 1.0: Release Version
*
*/

// filter beams with beamcode
PropString sBeamCodeFloor(0,"",T("Beams with beamcode to Group(; - separated list)"));
sBeamCodeFloor.setDescription(T("Fill the Code of the beams that need to be added to the Group describe below, use ; to separate them"));

//PropString sGrpNm0(7, "House Level", T("House Level group name"));
PropString sGrpNm1(1, "00_GF-Soleplates", T("House Level group name"));
sGrpNm1.setDescription("");
PropString sGrpNm2(2, "GF-Loose", T("Floor Level group name"));
sGrpNm2.setDescription("");

// Load the values from the catalog
if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

String sBCFloor = sBeamCodeFloor + ";";
String arSBCFloor[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sBCFloor.length()-1)
{
	String sTokenBC = sBCFloor.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0)
	{
		sIndexBC++;
		continue;
	}
	sIndexBC = sBCFloor.find(sTokenBC,0);
	
	arSBCFloor.append(sTokenBC);
}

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
	
	Beam bmAll[]=el.beam();
	
	for( int i=0;i<bmAll.length();i++ )
	{
		Beam bm = bmAll[i];
		String sBmCode = bm.beamCode().token(0);

		if( arSBCFloor.find(sBmCode ) != -1 )
		{
			gpToAssign.addEntity(bm ,TRUE);
		}
	}
}

eraseInstance();
#End
#BeginThumbnail

#End
