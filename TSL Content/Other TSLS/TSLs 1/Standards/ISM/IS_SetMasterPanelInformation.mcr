#Version 8
#BeginDescription
This TSL will set the wall name and number of the last wall selected on the previous ones.
Last modified by: Alberto Jena (aj@hsb-cad.com)
24.11.2009  -  version 1.0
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
* date: 21.05.2008
* version 1.0: Release Version
*
*/

Unit (1,"mm");
double dEps = U(0.1);

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

Display dp(-1);
dp.textHeight(U(5));

ElementWallSF el= (ElementWallSF) _Element[0];
if (!el.bIsValid())
{
	eraseInstance();
	return;
}
//setDependencyOnEntity(el);

if (_Element.length()<2)
{
	eraseInstance();
	return;
}



Element elSingle[0];
Element elMaster=_Element[_Element.length()-1];

for (int i=0; i<_Element.length()-1; i++)
{
	elSingle.append(_Element[i]);
}

CoordSys cs=elMaster.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();

Point3d ptElOrg=cs.ptOrg();
_Pt0=ptElOrg;

String strNumber=elMaster.number();

for (int i=0; i<elSingle.length(); i++)
{
	String sInfo=elSingle[i].information();
	String sNewInfo=strNumber;
	//sNewInfo=sNewInfo+sInfo;
	elSingle[i].setInformation(sNewInfo);
}

setDependencyOnEntity(elMaster);
assignToElementGroup(elMaster, TRUE, 0, 'I');

setMarbleDiameter(U(0.1));


#End
#BeginThumbnail


#End
