#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
27.05.2008  -  version 1.0 Release



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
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
* date: 27.05.2008
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

int nBmType[0];
String sBmName[0];

nBmType.append(_kSFJackOverOpening);			sBmName.append("JACKS");
nBmType.append(_kSFJackUnderOpening);			sBmName.append("JACKS");
nBmType.append(_kCrippleStud);					sBmName.append("CRIPPLE");
nBmType.append(_kSFTransom);						sBmName.append("TRANSOM");
nBmType.append(_kKingStud);						sBmName.append("STUD");
nBmType.append(_kSill);								sBmName.append("SILL");
nBmType.append(_kSFAngledTPLeft);				sBmName.append("TOPPLATE");
nBmType.append(_kSFAngledTPRight);				sBmName.append("TOPPLATE");
nBmType.append(_kSFBlocking);						sBmName.append("BLOCKING");
nBmType.append(_kSFSupportingBeam);			sBmName.append("CRIPPLE");
nBmType.append(_kStud );							sBmName.append("STUD");




if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	//showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Elements"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element) ents[i];
 			_Element.append(el);
 		 }
 	}
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

for (int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	Beam bmAll[]=el.beam();
	if (bmAll.length()<1)	
	{
		return;
	}
	_Pt0=el.ptOrg();
	String sGrade;
	String sMat;
	
	for (int i=0; i<bmAll.length(); i++)
	{
		if (bmAll[i].hsbId()=="114")
		{
			sGrade=bmAll[i].grade();
			sMat=bmAll[i].material();
			break;
		}
	}
	
	for (int i=0; i<bmAll.length(); i++)
	{
		int nBeamType=bmAll[i].type();
		int nLocation=nBmType.find(nBeamType, -1);
		if (nLocation!=-1)
		{
			bmAll[i].setName(sBmName[nLocation]);
			bmAll[i].setGrade(sGrade);
			bmAll[i].setMaterial(sMat);
		}
		bmAll[i].setSubLabel2("Manufactured Element");
		bmAll[i].setColor(53);
	}
	
	Sheet sh1[]=el.sheet(1);
	for (int i=0; i<sh1.length(); i++)
	{
		sh1[i].setName(sh1[i].material());
	}
	Sheet sh6[]=el.sheet(-1);
	for (int i=0; i<sh6.length(); i++)
	{
		sh6[i].setName(sh6[i].material());
	}
	Sheet sh2[]=el.sheet(2);
	for (int i=0; i<sh2.length(); i++)
	{
		sh2[i].setName(sh2[i].material());
	}

	Sheet sh7[]=el.sheet(-2);
	for (int i=0; i<sh7.length(); i++)
	{
		sh7[i].setName(sh7[i].material());
	}
	
	Sheet sh3[]=el.sheet(3);
	for (int i=0; i<sh3.length(); i++)
	{
		sh3[i].setName(sh3[i].material());
	}
	
	Sheet sh8[]=el.sheet(-5);
	for (int i=0; i<sh8.length(); i++)
	{
		sh8[i].setName(sh8[i].material());
	}
	
	Sheet sh4[]=el.sheet(4);
	for (int i=0; i<sh4.length(); i++)
	{
		sh4[i].setName(sh4[i].material());
	}
	
	Sheet sh9[]=el.sheet(-4);
	for (int i=0; i<sh9.length(); i++)
	{
		sh9[i].setName(sh9[i].material());
	}
}

eraseInstance();
return;



#End
#BeginThumbnail




#End
