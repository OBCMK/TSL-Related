#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
28.01.2009  -  version 1.04








#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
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
* Revised: TSL-team 060109 (v1.01)
* Change: First revision
* Revised: as@hsb-cad.com 090127 (v1.02)
* Change: Reposition cut on new beam
* Revised: as@hsb-cad.com 090127 (v1.03)
* Change: Change color and beamcode
* Revised: as@hsb-cad.com 090128 (v1.04)
* Change: Change beamheight in valley-rafter
*
*/

//set marblediamter
setMarbleDiameter(U(4,"mm"));

//Stop executing script if beams are perpendicular
if( _Beam0.vecX().isPerpendicularTo(_Beam1.vecX()) ) return;


// extra beam props
double dBmL = U(200);
double dBmW = _W0;
double dBmH = _H0;

double dTransformation = 0;
if( _Beam1.hsbId() == "41148" ){
	dBmH -= U(18);
	dTransformation = U(18);
}

_X0.vis(_Pt0,1);
_Y0.vis(_Pt0,2);
_Z0.vis(_Pt0,3);
_X1.vis(_Pt0,4);
_Y1.vis(_Pt0,5);
_Z1.vis(_Pt0,6);

// calc conection length
double dDp = _X0.dotProduct(_X1);
double dAngle = acos(dDp);
double dMw = _Beam0.dD(_Z1);
double dConL = dMw;
if (dDp != 0)
{
	dConL /= sin(dAngle);
}

// define +add square cut
Point3d ptCut;
Vector3d vecFx = _X1; // points towards cut point
if (dDp > 0)
	vecFx = -_X1; 
ptCut = _Pt0+vecFx*dConL*0.5;

vecFx.vis(ptCut, 1);
Cut ct0(ptCut, _X0);
_Beam0.addTool(ct0,TRUE);

Point3d ptCutNwBeam = ptCut - vecFx * dMw * cos(90-dAngle);
ptCutNwBeam.vis();

// check conditions
// assure both beams are coplanar
double dDpCh = abs(_Y1.dotProduct(_X0));
if (dDpCh > 0.0001)
{
	reportMessage("\nBeams are not coplanar!");
	return;
}

// create extra beam

double dMh = _Beam0.dD(_Y1);
Point3d ptBm = ptCutNwBeam - vecFx*dBmL*0.5-_Z1*dBmW*0.5-_Y1*(.5*dBmH + dTransformation)+_Y1*dMh*0.5;
ptBm.vis(5);



Cut ct1(ptCutNwBeam, vecFx);//-_X0);
Entity ent = _Map.getEntity("addBm") ;
Beam bmAdd =  (Beam) ent;

Vector3d vecBmZ = vecFx.crossProduct(-_Z1);
vecBmZ.normalize();
vecBmZ.vis(ptCut,8);

Cut ct5(ptCutNwBeam - dBmL*vecFx, -vecFx);


if (!bmAdd.bIsValid() )
{
	// create beam
	Beam bm;
	Vector3d vecBmZ = vecFx.crossProduct(-_Z1);
	vecBmZ.normalize();
	bm.dbCreate(ptBm, vecFx, -_Z1, vecBmZ, dBmL, dBmW, dBmH);
	bm.assignToElementGroup(_Beam0.element(), TRUE, 0, 'Z');
	bm.setColor(253);
	bm.setBeamCode("@");
	_Beam.append(bm);
	_Map.setEntity("addBm", bm);


	// add cut to extra beam
	bm.addTool(ct1,_kStretchOnToolChange);
	bm.addTool(ct5,_kStretchOnToolChange);
	
}
else
{
	// reposition
	CoordSys cs (ptBm, vecFx, -_Z1, vecBmZ);
	bmAdd.setCoordSys(cs);
	
	// resize
	bmAdd.setD(-_Z1,dBmW);
	bmAdd.setD(vecBmZ,dBmH);
	
	//cut of beam with the new size
	bmAdd.addTool(ct1);
	bmAdd.addTool(ct5);
}







#End
#BeginThumbnail








#End
