#Version 8
#BeginDescription
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 16.01.2011











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 12.06.2009
* version 1.0: Release Version
*
* date: 12.08.2009
* version 1.1: 	Offset the horizontal battens 5mm on openings
*				Fix the interference of vertical batens above and bellow the openings with the horizontal ones.
*
* date: 12.01.2011
* version 1.1: 	Offset the horizontal battens 5mm on openings
*/

Unit(1,"mm"); // script uses mm

int nValidZones[]={1,2,3,4,5,6,7,8,9,10};
int nRealZones[]={1,2,3,4,5,-1,-2,-3,-4,-5};
PropInt nZones (0, nValidZones, T("Zone to Convert the Battens"));

PropDouble dDist (0, 0, T("Size to cut the Top of the Battens"));

PropString sName(0, " ", T("Beam Name"),1);
sName.setDescription(T("Set the name of the battens"));

PropString sMaterial(1, " ", T("Beam Material"),1);
sMaterial.setDescription(T("Set the material of the battens"));

PropString sGrade(2, " ", T("Beam Grade"),1);
sGrade.setDescription(T("Set the grade of the battens"));

PropInt nColor (1, -1, T("Beam Color"));
nColor.setDescription("Set the color of the battens");

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

int nZone=nRealZones[nValidZones.find(nZones, 0)];

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
		
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length()==0 ){
	eraseInstance();
	return;
}

int nErase=FALSE;

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (!el.bIsValid()) continue;

	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrgEl=cs.ptOrg();
	_Pt0=ptOrgEl;

	//Some values and point needed after
	Point3d ptFront=el.zone(nZone).coordSys().ptOrg(); ptFront.vis(1);
	
	Plane plnFront (ptFront, vz);
	
	PlaneProfile ppAllOpenings[0];
	Point3d ptCentArr[0];
	
	Sheet shAll[]=el.sheet(nZone);
	ElemZone ez=el.zone(nZone);
	
	Beam bmAll[0];	
	Beam bmToCheck[0];
	
	double dBattenWidth=ez.dVar("width");
	double dBattenHeight=ez.dH();

	//reportNotice ("\n"+ bmToCheck.length());
	for (int n=0; n<shAll.length(); n++)
	{
		shAll[n].setDH(ez.dH());
		Body bdSheet=shAll[n].realBody();
		Beam bm;
		bm.dbCreate(bdSheet);
		bm.setName(sName);
		bm.setMaterial(sMaterial);
		bm.setGrade(sGrade);
		bm.setType(_kBeam);
		if (nColor>-1)
			bm.setColor(nColor);
		bm.assignToElementGroup(el, TRUE, nZone, 'Z');
		bmAll.append(bm);
		
		if (bm.solidLength()<=dDist)
			bm.dbErase();
		else
			bmToCheck.append(bm);
	}
	
	for (int n=0; n<shAll.length(); n++)
	{
		shAll[n].dbErase();
	}
	
	if (bmToCheck.length()>0)
		nErase=TRUE;
	
	if (shAll.length()<=0)
		nErase=TRUE;
	
	Point3d ptTopBattens=el.ptOrg();
	
	for (int n=0; n<bmToCheck.length(); n++)
	{
		Beam bm=bmToCheck[n];
		PlaneProfile ppBm=bm.realBody().shadowProfile(plnFront);
		LineSeg ls=ppBm.extentInDir(vy);
		Point3d ptTop=ls.ptEnd();
		if (ptTop.Z()>ptTopBattens.Z())
			ptTopBattens=ptTop;
	}

	ptTopBattens=ptTopBattens-vy*dDist;
	
	Body bdCut (ptTopBattens, vx, vy, vz, U(10000), U(10), U(200));
	
	Beam bmToCut[0];
	bmToCut=bdCut.filterGenBeamsIntersect(bmToCheck);
	
	Cut ct(ptTopBattens, vy);
	
	for (int n=0; n<bmToCut.length(); n++)
	{
		bmToCut[n].addToolStatic(ct, _kStretchOnToolChange);
	}
}

if (_bOnElementConstructed || nErase)
{
	eraseInstance();
	return;
}











#End
#BeginThumbnail









#End
