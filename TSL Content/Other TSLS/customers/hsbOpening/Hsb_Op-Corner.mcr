#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.03.2008  -  version 0.5

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 5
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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 28.02.2008
* version 0.1: Pilot version
*
* date: 29.02.2008
* version 0.2: Added the 3 type of connections
*
* date: 21.03.2008
* version 0.3: Added the Solid Substract of the female Beam
*
* date: 23.03.2008
* version 0.4: Flip Vertical and Horizontal Beams
*
* modified by: Anno Sportel (as@hsb-cad.com)
* date: 23.03.2008
* version 0.5: Change _XW, _YW, _ZW into _XU, _YU, _ZU
*
*/

String sArCornerType[] = {"Extend Vertical", "Extend Horizontal", "Mitre"};

PropString sCornerType(0, sArCornerType, T("Corner Type"));
int nCorner = sArCornerType.find(sCornerType,0);

if (_bOnInsert)
{
	showDialogOnce();
	_Beam.append(getBeam(T("Select a Beam")));
	_Beam.append(getBeam(T("Select a Second Beam")));
	return;
}

if (_Beam.length()<2)
{
	eraseInstance();
	return;
}

Vector3d vZOp=_ZU; // This value need to be get from the Opening TSL.

Beam bm1;	//Vertical Beam
Beam bm2;	//Horizontal Beam
if (abs(_Beam0.vecX().dotProduct(_XU))>abs(_Beam1.vecX().dotProduct(_XU)))
{
	bm1=_Beam0; //Vertical Beam
	bm2=_Beam1; //Horizontal Beam
}
else
{
	bm1=_Beam1; //Vertical Beam
	bm2=_Beam0; //Horizontal Beam

}


_Pt0=_L0.closestPointTo(_L1);

Vector3d vXBm1=bm1.vecX();
Vector3d vXBm2=bm2.vecX();;

if (vXBm1.dotProduct(Vector3d(_Pt0-bm1.ptCen()))<0)
	vXBm1=-vXBm1;
	
if (vXBm2.dotProduct(Vector3d(_Pt0-bm2.ptCen()))<0)
	vXBm2=-vXBm2;
	
Line lnXInsideBm1(bm1.ptCen()-bm1.vecD(vXBm2)*bm1.dD(vXBm2)*0.5, vXBm1);
Line lnXInsideBm2(bm2.ptCen()-bm2.vecD(vXBm1)*bm2.dD(vXBm1)*0.5, vXBm2);

Line lnXOutsideBm1(bm1.ptCen()+bm1.vecD(vXBm2)*bm1.dD(vXBm2)*0.5, vXBm1);
Line lnXOutsideBm2(bm2.ptCen()+bm2.vecD(vXBm1)*bm2.dD(vXBm1)*0.5, vXBm2);


_Pt0=lnXInsideBm1.closestPointTo(lnXInsideBm2);

Point3d ptOut=lnXOutsideBm1.closestPointTo(lnXOutsideBm2);



if (nCorner==0)//Extend Horizontal
{
	setExecutionLoops(2);
	
	Cut ctBm1 (_Pt0+vXBm1*U(40), bm2.vecD(vXBm1));
	Cut ctBm2 (ptOut, bm1.vecD(vXBm2));
	
	bm1.addTool(ctBm1, _kStretchOnToolChange);
	bm2.addTool(ctBm2, _kStretchOnToolChange);
	
	// construct a solidsubtract tool with Beam1, and subtract it from Beam2
	SolidSubtract ss(bm2);
	bm1.addTool(ss);
}

if (nCorner==1)//Extend Vertical
{
	setExecutionLoops(2);

	Cut ctBm1 (ptOut, bm2.vecD(vXBm1));
	Cut ctBm2 (_Pt0+vXBm2*U(40), bm1.vecD(vXBm2));
	
	bm1.addTool(ctBm1, _kStretchOnToolChange);
	bm2.addTool(ctBm2, _kStretchOnToolChange);

	// first cut the _Beam0 at the other side of _Beam1
	//Cut ct(_Pt0+_Z1 * .5 * _H1,_Z1);
	//_Beam0.addTool(ct,1);

	//_Pt0.vis(2);
	// construct a solidsubtract tool with Beam1, and subtract it from Beam2
	SolidSubtract ss(bm1);
	bm2.addTool(ss);
}


if (nCorner==2) // Mitre
{
	Vector3d vMitreDir=vXBm1+vXBm2;
	vMitreDir.normalize();
	Vector3d vMitrePerp=vZOp.crossProduct(vMitreDir);
	
	if (vMitrePerp.dotProduct(vXBm1)<0)
		vMitrePerp=-vMitrePerp;
	
	vMitrePerp.vis(_Pt0, 1);
	
	Cut ctBm1 (_Pt0, vMitrePerp);
	Cut ctBm2 (_Pt0, -vMitrePerp);
	
	bm1.addTool(ctBm1, _kStretchOnToolChange);
	bm2.addTool(ctBm2, _kStretchOnToolChange);
}

Point3d ptDraw = _Pt0;
Display dp (1);
PLine pl1(_XU);
PLine pl2(_YU);
PLine pl3(_ZU);
pl1.addVertex(ptDraw+_ZU*U(7));
pl1.addVertex(ptDraw-_ZU*U(7));
pl2.addVertex(ptDraw-_XU*U(7));
pl2.addVertex(ptDraw+_XU*U(7));
pl3.addVertex(ptDraw-_YU*U(7));
pl3.addVertex(ptDraw+_YU*U(7));

dp.draw(pl1);
dp.draw(pl2);
dp.draw(pl3);


#End
#BeginThumbnail


#End
