#Version 8
#BeginDescription
* Last modified by: Alberto Jena (aj@hsb-cad.com)
* 24.02.2011  -  version 1.4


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
*  Copyright (C) 2010 by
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
* --------------------------------
*

* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 09.06.2010
* version 1.1: Bugfix
*
* date: 20.10.2010
* version 1.2: Add sequence number
*
* date: 24.02.2011
* version 1.3: Add special set of rules
*/

_ThisInst.setSequenceNumber(50);

String sArYesNo[] = {T("No"), T("Yes")};

PropString sUseSpecialRules (0, sArYesNo, T("Set Special Rules"), 0);

// Load the values from the catalog
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

int nUseSpecialRules = sArYesNo.find(sUseSpecialRules);

if(_bOnInsert)
{
	if( insertCycleCount()>1 )
	{
		eraseInstance();
		return;
	}

	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE(T("Select one or More Elements"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

int nBmType[0];

nBmType.append(_kSFAngledTPLeft);
nBmType.append(_kSFAngledTPRight);

for( int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	if (!el.bIsValid())
		continue;

	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0=csEl.ptOrg();
	
	Plane plnZ (csEl.ptOrg(), vz);
	//String sModules[0];
	Beam bmAll[]=el.beam();
	//Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
	
	PlaneProfile ppEl=el.profBrutto(0);
	LineSeg lsX=ppEl.extentInDir(vx);
	LineSeg lsY=ppEl.extentInDir(vy);
	
	double dElHeight=abs(vy.dotProduct(lsY.ptStart()-lsY.ptEnd()));
	double dElLength=abs(vx.dotProduct(lsX.ptStart()-lsX.ptEnd()));
	
	int nSpecial=FALSE;
	
	if (dElHeight<U(1500, 60) || dElHeight>U(3200, 125))
		nSpecial=TRUE;
	
	if (dElLength<U(1500, 60))
		nSpecial=TRUE;
	
	int nShape=FALSE;
	for (int b=0; b<bmAll.length(); b++)
	{
		Beam bm=bmAll[b];
		int nBeamType=bm.type();
		if (nBmType.find(nBeamType, -1) != -1)
		{
			nShape=TRUE;
		}
	}
	if (nShape==TRUE)
	{
		el.setInformation("Shaped");
	}
	else
	{
		if(nSpecial==TRUE && nUseSpecialRules==TRUE)
			el.setInformation("Special");
		else
			el.setInformation("Square");
	}
}

if (_bOnElementConstructed)
{
	eraseInstance();
	return;
}






#End
#BeginThumbnail





#End
