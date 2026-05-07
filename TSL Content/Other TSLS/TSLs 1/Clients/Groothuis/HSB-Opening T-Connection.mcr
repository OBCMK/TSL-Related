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
// first cut the _Beam0 at the other side of _Beam1
Cut ct(_Pt0+_Z1 * .5 * _H1,_Z1);
_Beam0.addTool(ct,1);

_Pt0.vis(2);
// construct a solidsubtract tool with _Beam1, and subtract it from _Beam0
SolidSubtract ss(_Beam1);
_Beam0.addTool(ss);

#End
#BeginThumbnail

#End
