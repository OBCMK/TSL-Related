#Version 7
#BeginDescription






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 060127
* Change:  First revision
*
*/

Unit(1,"mm");

int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZoneIndex(0,arNZone, T("Sheet Zone"),4);

PropDouble dDepth(0,U(3),T("Depth"));	

PropInt nToolingIndex(1,0,T("Tooling index"));  	

String arSSide[]= {T("Left"),T("Right")};  	
int arNSide[]={_kLeft, _kRight};  	
PropString strSide(0,arSSide,T("Side"));  	
int nSide = arNSide[arSSide.find(strSide,0)];  	

String arSTurn[]= {T("Against course"),T("With course")};  	
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};  	
PropString strTurn(1,arSTurn,T("Turning direction"));  	
int nTurn = arNTurn[arSTurn.find(strTurn,0)];  	

String arSOShoot[]= {T("No"),T("Yes")};  	
int arNOShoot[]={_kNo, _kYes};  	
PropString strOShoot(2,arSOShoot,T("Overshoot"));  	
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)]; 	



if(_bOnInsert){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	showDialogOnce();
	_Pt0 = getPoint(T("Select start point"));
	_PtG.append(getPoint(T("Select end point")));
	_Element.append(getElement(T("Select an Element")));
	
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

Element el=_Element[0];

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

Vector3d vNormal;

CoordSys cs=el.coordSys();
Vector3d vx,vy,vz;
vx=cs.vecX();
vy=cs.vecY();
vz=cs.vecZ();

if (nZoneIndex>0)
	vNormal=vz;
else
	vNormal=-vz;

ElemSaw elSaw(nZoneIndex, _Pt0, _PtG[0], vNormal, dDepth, nToolingIndex, nSide, nTurn, nOShoot);
el.addTool(elSaw);

assignToElementGroup(el,TRUE, nZoneIndex, 'E');



#End
#BeginThumbnail

#End
