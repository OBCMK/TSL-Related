#Version 8
#BeginDescription


#End
#Type X
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
;


PropDouble Di(1,5,"Dikte");
double DiKw = (Di* sqrt(2));
_PtMin.vis(3);
_PtMax.vis(3);

Point3d KTop, KBot,KTop1,KTop2,KTop3,KTop4, KB1,KB3;


KTop = _Pt0 ;
KTop1 = KTop + _Y1 * _W1/2+ _Y0* _W0/2;
KTop2 = KTop + _Y1 * _W1/2- _Y0* _W0/2;
KTop3 = KTop - _Y1 * _W1/2+ _Y0* _W0/2;
KTop4 = KTop- _Y1 * _W1/2- _Y0* _W0/2;

KTop.vis(2);

KTop1.vis(2);
KTop2.vis(2);
KTop3.vis(2);
KTop4.vis(2);



Point3d B0A,B0B,B1A,B1B;

B0A = _Pt0 + _Y0*_W0/2;
B0B = _Pt0 - _Y0*_W0/2;

B1A = _Pt0 + _Y1*_W1/2;
B1B = _Pt0 - _Y1*_W1/2;

B0A.vis(3);
B0B.vis(3);
B1A.vis(1);
B1B.vis(1);

BeamCut BcB0A (B0A,_Z0,_X0,_Y0,1000,_W1- Di*2,Di*2);
_Beam0.addTool (BcB0A);

BeamCut BcB0B (B0B,_Z0,_X0,_Y0,1000,_W1- Di*2,Di*2);
_Beam0.addTool (BcB0B);

BeamCut BcB1A (B1A,_Z0,_Y0,_X0,1000,_W1- Di*2,Di*2);
//_Beam1.addTool (BcB1A);

BeamCut BcB1B (B1B,_Z0,_Y0,_X0,1000,_W1- Di*2,Di*2);
//_Beam1.addTool (BcB1B);

BeamCut B1(_Beam0.ptCen() - _Z0*50,_X0,_Y0,_Z0,10000,_W0-Di*2,_H0 + 100);
_Beam1.addTool(B1);

_Beam2.addTool(B1);

_Beam3.addTool(B1);



KBot = _PtMax -_Z1 * _H1 / 2;

KBot.vis(2);



#End
#BeginThumbnail


#End
