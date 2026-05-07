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
Vector3d vCut(_PtG[0] - _Pt0);
Cut cut(_Pt0,vCut);
_Beam0.addTool(cut,1);
//set marble diamter
setMarbleDiameter(U(1));




#End
#BeginThumbnail



#End
