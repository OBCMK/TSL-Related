#Version 8
#BeginDescription

#End
#Type G
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Cut ct0(_Pt0, _Xf);
Cut ct1(_Pt0, -_Xf);
_Beam0.addToolStatic(ct0,1);
_Beam1.addToolStatic(ct1,1);

Body bd0 = _Beam0.realBody();
Body bd1 = _Beam1.realBody();

Body bdNew = bd0;
bdNew.addPart(bd1);

bdNew.vis();

Beam bmNew;
bmNew.dbCreate(bdNew);

bmNew.setColor(5);


_Beam0.dbErase();
_Beam1.dbErase();
eraseInstance();
#End
#BeginThumbnail

#End
