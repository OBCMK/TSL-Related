#Version 7
#BeginDescription





#End
#Type E
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

if (_Beam.length()<2) {
	eraseInstance();
	return;
}

Point3d ptC0 = _Beam[0].ptCen();
Point3d ptC1 = _Beam[1].ptCen();
_Pt0 = 0.5*(ptC0+ptC1);

Display dp(1);
String str ( "<= No Instance" );
dp.textHeight(U(20));
dp.draw (str, _Pt0, -_X0, -_Y0,1 ,1);






#End
#BeginThumbnail





#End
