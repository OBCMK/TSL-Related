#Version 7
#BeginDescription



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
if(_Beam.length()==0){eraseInstance();return;}

Line lnBmX(_Beam0.ptCen(), _X0);
Point3d ptA = _Pt0;
Point3d ptB = _PtG[0];
ptA = lnBmX.closestPointTo(ptA);
ptB = lnBmX.closestPointTo(ptB);

Cut cut(_Pt0,Vector3d(ptA - ptB));
_Beam0.addTool(cut);
//set marble diamter
setMarbleDiameter(U(1));


#End
#BeginThumbnail



#End
