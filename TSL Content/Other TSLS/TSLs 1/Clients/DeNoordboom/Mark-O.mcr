#Version 8
#BeginDescription
KR: test tsl to experiment with text on beam suface



#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");
PropString pText(1,"","Text");
PropInt pSuppressLine(0,0,"Suppress line");
PropInt pTextorient(1,0,"orientation");
PropInt pYPos(2,0,"y pos");
PropInt pXPos(3,0,"x pos");

if (_Beam.length()==0)
	return;
Beam bm = _Beam[0];

Vector3d vecFaceDir = _Pt0-bm.ptCen();
Vector3d vecMark = bm.vecD(vecFaceDir );
double dD = bm.dD(vecFaceDir );
Point3d ptPlane =  bm.ptCen() + 0.5*dD*vecMark;
_Pt0 = Plane(ptPlane, vecMark).closestPointTo(_Pt0);
_Pt0.vis(1);

Point3d pt1=_Pt0;
Point3d pt2=_Pt0;

Mark mrk;
mrk = Mark(pt1,pt2,vecMark ,pText);
if (pSuppressLine)
	mrk.suppressLine();
mrk.setTextPosition(pYPos,pXPos,pTextorient);
mrk.setTextHeight(U(20));
bm.addTool(mrk);





#End
#BeginThumbnail




#End
