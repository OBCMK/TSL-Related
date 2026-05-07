#Version 8
#BeginDescription
Last modified by: 
Alberto Jena (aj@hsb-cad.com)
20.04.2010  -  version 1.1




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
* date: 24.03.2009
* version 1.0: Release Version
*/

/// <version value="1.1" date="20april10" author="AJ"></version>

Unit (1, "mm");

PropDouble dTh (0, U(1), T("Thickness"));
PropDouble dWi (1, U(50), T("Width"));
PropDouble dLe (2, U(137), T("Length"));
PropString sDispRep(0, "", T("Show in Disp Rep"));

String strModels[]={"Metal Plate", "Metal Plate 2"};
PropString sModel(1, strModels,T("Model Type"));

if (_bOnInsert)
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	showDialogOnce();
	_Pt0=getPoint(T("Pick a Point"));
	_Beam.append(getBeam(T("Select a Beam")));
	_Beam.append(getBeam(T("Select a Second Beam Parallel to 1st Beam")));
	return;
}

Vector3d vx;
Vector3d vy;
Vector3d vz;

if (_Beam.length()<1)
{
	eraseInstance();
	return;
}



if (_Map.hasVector3d("vx"))
{
	vx=_Map.getVector3d("vx");
}
else
{
	vx=_Beam[0].vecX();
}
if (_Map.hasVector3d("vy"))
{
	vy=_Map.getVector3d("vy");
}
else
{
	vy=_Beam[0].vecZ();
}
if (_Map.hasVector3d("vz"))
{
	vz=_Map.getVector3d("vz");
}
else
{
	vz=_Beam[0].vecY();
}

if (_Beam.length()<1)
{
	eraseInstance();
	return;
}

setDependencyOnEntity(_Beam[0]);

int nQty = 2;

assignToGroups(_Beam[0]);

if (_Beam.length()==1)
{
	_Pt0=Line (_Beam[0].ptCen(), _Beam[0].vecX()).closestPointTo(_Pt0);
}
else
{
	LineSeg ls (_Beam[0].ptCen(), _Beam[1].ptCen());
	Plane plnX (ls.ptMid(), vx);
	_Pt0=plnX.closestPointTo(_Pt0);
}

Plane plnZ (_Beam[0].ptCen(), vz);
_Pt0=plnZ.closestPointTo(_Pt0);

double dThBm=_Beam[0].dD(vz);

Point3d ptLeft=_Pt0+vz*dThBm*0.5;
Point3d ptRight=_Pt0-vz*dThBm*0.5;

PLine plMP(vz);
plMP.addVertex(ptLeft-vx*(dLe*0.5)+vy*(dWi*0.5));
plMP.addVertex(ptLeft+vx*(dLe*0.5)+vy*(dWi*0.5));
plMP.addVertex(ptLeft+vx*(dLe*0.5)-vy*(dWi*0.5));
plMP.addVertex(ptLeft-vx*(dLe*0.5)-vy*(dWi*0.5));
plMP.close();
Body bdMP(plMP, vz*dTh, 1);

PLine plMP2(vz);
plMP2.addVertex(ptRight-vx*(dLe*0.5)+vy*(dWi*0.5));
plMP2.addVertex(ptRight+vx*(dLe*0.5)+vy*(dWi*0.5));
plMP2.addVertex(ptRight+vx*(dLe*0.5)-vy*(dWi*0.5));
plMP2.addVertex(ptRight-vx*(dLe*0.5)-vy*(dWi*0.5));
plMP2.close();
Body bdMP2(plMP2, vz*dTh, -1);

Display dp(-1);
if (sDispRep!="")
	dp.showInDispRep(sDispRep);

dp.draw(bdMP);
dp.draw(bdMP2);

String sCompareKey = (String) sModel;
setCompareKey(sCompareKey);
	
exportToDxi(TRUE);
dxaout("U_MODEL", sModel);
dxaout("U_QUANTITY", nQty);
	

Map mp;
mp.setString("Name", sModel);
mp.setInt("Qty", nQty);

_Map.setMap("TSLBOM", mp);















#End
#BeginThumbnail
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
<SRXTE*:2OI#Y\****`"BBB@`HHHH`****`/_V1:?
`





#End
