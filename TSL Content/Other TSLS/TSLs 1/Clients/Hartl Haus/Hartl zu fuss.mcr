#Version 7
#BeginDescription

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

PropDouble dDiam(0, U(10), T("Diameter"));
PropDouble dBlechD(1, U(10), T("Thickness"));
PropDouble dBlechL(2, U(200), T("Length"));

Cut ct(_Pt0,_Z1);
_Beam[0].addTool(ct,1);

_Pt0.vis(1);
_X0.vis(_Pt0,1);
_Y0.vis(_Pt0,3);
_Z0.vis(_Pt0,150);

_X1.vis(_Pt0 + _X0 * U(100),1);
_Y1.vis(_Pt0 + _X0 * U(100),3);
_Z1.vis(_Pt0 + _X0 * U(100),150);


_Pt1.vis(5);

MetalPart mp(_Pt1, _X0, _Y0, _Z0, dBlechL, dBlechD, U(100), -1,1,-1 );
MetalPart mp1(_Pt1, _X1, _Z1, _Y1, dBlechL, dBlechD, U(100), -1,-1,-1 );

Point3d ptDr(_Pt1 -_Z0 * U(50)+_Y0 * dBlechD - _X0 * U(50));
ptDr.vis(6);
Drill dr(ptDr, ptDr - _Y0 * (_W0 + dBlechD), dDiam);
_Beam[0].addTool(dr);
mp.addTool(dr);
//Point3d ptIns = _Pt0 - 





#End
#BeginThumbnail

#End
