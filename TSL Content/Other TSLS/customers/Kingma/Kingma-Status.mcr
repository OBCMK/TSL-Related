#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

String arSStatus[] = {T("Concept"), T("Voorlopig"), T("Definitief")};
PropString sStatus(0,arSStatus,T("Status"));

PropString sDimStyle(0, _DimStyles, T("DimStyle"));

Display dp(-1);
dp.dimStyle(sDimStyle);

dp.draw(sStatus,_Pt0,_XW,_YW,0,0);
#End
#BeginThumbnail

#End
