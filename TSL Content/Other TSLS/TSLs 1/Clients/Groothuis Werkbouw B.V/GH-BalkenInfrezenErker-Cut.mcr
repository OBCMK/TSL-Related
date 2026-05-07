#Version 7
#BeginDescription










#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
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
* Revised: Anno Sportel 060130
* Change: First revision
*
*/

Unit (1,"mm");

if( _Beam.length() == 0 ){eraseInstance(); return;}

Display dp(-1);

PropDouble dDepth(0,U(15),T("Depth"));
dDepth.setFormat(_kLength);

Cut cut(_Pt0 + _X0 * dDepth, _Z1);
_Beam0.addTool(cut, 1);

_X0.vis(_Pt0,1);

double dH0 = _H0;
double dW0 = _W0;
Vector3d vZ0 = _Z0;
Vector3d vY0 = _Y0;
Vector3d vy = vZ0.crossProduct(_Z1);
if( vy.length() < 1 ){
	dH0 = _W0;
	dW0 = _H0;
	vZ0 = _Y0;
	vY0 = _Z0;
	vy = vZ0.crossProduct(_Z1);
}

if( dH0 < dW0 ){
	dH0 = U(39);
}
else if( dW0 < dH0 ){
	dW0 = U(39);
}
else{
	dH0 = U(39);
	dW0 = U(39);
}

if( _X0.dotProduct(vy) < 0 ) vy = -vy;
vy.vis(_Pt0,3);
vZ0.vis(_Pt0, 150);

double dAngle = _X0.angleTo(_Z1,vZ0);

Point3d ptBmCut = _Pt0 + vy * 0.5 * dW0/cos(dAngle) + _X0 * dDepth - vZ0 * (0.5 * dH0 - U(89));// / cos(dAngle);
ptBmCut.vis();

BeamCut bmCut(ptBmCut, vZ0, vy, _Z1, 1.001*dH0, (dW0/cos(dAngle) + dDepth * abs(sin(dAngle))), 1.001*dDepth * cos(dAngle), 1, -1, -1);
_Beam1.addTool(bmCut);



#End
#BeginThumbnail

#End
