#Version 8
#BeginDescription
Modified by: Alberto Jena (aj@hsb-cad.com)
23.02.2011  -  version 1.0


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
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
* date: 23.02.2011
* version 1.0: Release Version
*/

//basics and props
U(1,"mm");

String sArNY[] = {T("No"), T("Yes")};

PropString sWallCode1 (0, "A", T("Wall Code 1"));
PropString sInformation1 (1, "", T("Wall Information 1"));
PropString sSubType1 (2, "", T("Wall Subtype 1"));

PropString sWallCode2 (3, "B", T("Wall Code 2"));
PropString sInformation2 (4, "", T("Wall Information 2"));
PropString sSubType2 (5, "", T("Wall Subtype 2"));

PropString sWallCode3 (6, "C", T("Wall Code 3"));
PropString sInformation3 (7, "", T("Wall Information 3"));
PropString sSubType3 (8, "", T("Wall Subtype 3"));

PropString sWallCode4 (9, "D", T("Wall Code 4"));
PropString sInformation4 (10, "", T("Wall Information 4"));
PropString sSubType4 (11, "", T("Wall Subtype 4"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if(_bOnInsert)
{
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}

	return;
}

// declare standards
if (_Element.length() < 1)
{
	eraseInstance();
	return;
}


String sWallCode[0];
String sInformation[0];
String sSubType[0];

sWallCode1.trimLeft();
sWallCode1.trimRight();
sInformation1.trimLeft();
sInformation1.trimRight();
sSubType1.trimLeft();
sSubType1.trimRight();
if (sWallCode1!="")
{
	sWallCode.append(sWallCode1);
	sInformation.append(sInformation1);
	sSubType.append(sSubType1);
}

sWallCode2.trimLeft();
sWallCode2.trimRight();
sInformation2.trimLeft();
sInformation2.trimRight();
sSubType2.trimLeft();
sSubType2.trimRight();
if (sWallCode2!="")
{
	sWallCode.append(sWallCode2);
	sInformation.append(sInformation2);
	sSubType.append(sSubType2);
}

sWallCode3.trimLeft();
sWallCode3.trimRight();
sInformation3.trimLeft();
sInformation3.trimRight();
sSubType3.trimLeft();
sSubType3.trimRight();
if (sWallCode3!="")
{
	sWallCode.append(sWallCode3);
	sInformation.append(sInformation3);
	sSubType.append(sSubType3);
}

sWallCode4.trimLeft();
sWallCode4.trimRight();
sInformation4.trimLeft();
sInformation4.trimRight();
sSubType4.trimLeft();
sSubType4.trimRight();
if (sWallCode4!="")
{
	sWallCode.append(sWallCode4);
	sInformation.append(sInformation4);
	sSubType.append(sSubType4);
}

for (int e=0; e<_Element.length(); e++)
{
	ElementWall el = (ElementWall) _Element[e];
	if (!el.bIsValid()) continue;

	CoordSys cs= el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	_Pt0=cs.ptOrg();
	
	//setMarbleDiameter(U(0.1));

	String sCode=el.code();
	
	int nLoc=sWallCode.find(sCode, -1);
	
	if (nLoc!=-1)
	{
		if (sInformation[nLoc]!="")
			el.setInformation(sInformation[nLoc]);
		if(sSubType[nLoc]!="")
			el.setSubType(sSubType[nLoc]);	
	}
}

eraseInstance();
return;
#End
#BeginThumbnail

#End
