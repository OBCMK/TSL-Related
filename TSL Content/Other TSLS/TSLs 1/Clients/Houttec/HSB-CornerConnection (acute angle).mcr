#Version 7
#BeginDescription








#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 1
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
*
*/

//set marblediamter
setMarbleDiameter(U(4,"mm"));

//Stop executing script if beams are perpendicular
if( _Beam0.vecX().isPerpendicularTo(_Beam1.vecX()) ) return;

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
Point3d ptCutF;
Vector3d vecFx = _X1; // points towards cut point
if (dDp > 0)
	vecFx = -_X1;

ptCut = _Pt0+vecFx*dConL*0.5;
ptCutF=_Pt0-vecFx*dConL*0.5;

vecFx.vis(ptCut, 1);
Cut ct0(ptCut, _X0);
Cut ct1(ptCutF, -vecFx);
_Beam0.addTool(ct0,TRUE);
_Beam1.addTool(ct1,TRUE);

// check conditions
// assure both beams are coplanar
double dDpCh = abs(_Y1.dotProduct(_X0));
if (dDpCh > 0.0001)
{
	reportMessage("\nBalken liggen niet in hetzelfde vlak!");
	return;
}



#End
#BeginThumbnail







#End
