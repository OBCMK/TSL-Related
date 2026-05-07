#Version 7
#BeginDescription
KR: 27-9-04: Some more cleanup
KR: 20-9-04: Changed the reading orientation.
MK:13-8-04: This is the first sample showing text on the elevation using elemtext.


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");
PropString dimstyle (0,_DimStyles,"Dimension Style");

if (_bOnInsert) {           
  showDialog();
  _Pt0 = getPoint("Select point to place tsl");
  _Viewport.append(getViewport());
  return;
}

_Pt0.vis(); //allows us to visualthe point.

setMarbleDiameter(U(10));//set the diameter of the tsl indictor
if (_Viewport.length() == 0) eraseInstance();

Viewport vp = _Viewport[0];
CoordSys ms2ps = vp.coordSys();

Element el = vp.element();
if (!el.bIsValid()) return;

ElemText et[] = el.elemTexts(); 
Display autotext (-1);
autotext.dimStyle(dimstyle);

for (int i = 0; i <et.length(); i++){

    Point3d textorig = et[i].ptOrg();
    textorig.transformBy(ms2ps);

    Vector3d vecHead = et[i].vecDir();
    vecHead.transformBy(ms2ps);
    Vector3d vecRead = vecHead.crossProduct(_ZW);

    String text = et[i].text();

    autotext.draw( text , textorig, vecRead , vecHead, 0, 0, _kDevice); 
}






#End
#BeginThumbnail




#End
