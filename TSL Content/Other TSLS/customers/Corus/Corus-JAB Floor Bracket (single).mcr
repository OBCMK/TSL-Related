#Version 7
#BeginDescription



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

String arSType[] = {T("Bracket A"), T("Bracket B")};
int arNType[] = {0, 1};
PropString sType(0, arSType, T("Type bracket"));
int nType = arNType[ arSType.find(sType,0) ];

PropDouble dWidth(0,U(25),T("Width of bracket"));
PropDouble dThickness(1, U(0.6), T("Thickness of bracket"));

Beam bm = _Beam0;
Element el = bm.element();
if( !el.bIsValid() ){
	reportError(T("\nSelected beam does not belong to any element!"));
}


Vector3d vy = el.vecX(); 
if( bm.type() == _kDakLeftEdge ) vy = -vy;vy.vis(_Pt0, 3);
Vector3d vz = el.vecZ(); vz.vis(_Pt0, 150);
Vector3d vx = vy.crossProduct(vz); vx.vis(_Pt0, 1);

double dHeightLeft = U(100);
double dLengthLeft = U(15);
double dHeightRight = U(125);
if( nType==1 )dHeightRight = U(135);
double dLengthRight = U(75);

double dBmH = _H0;
double dBmW = _W0;
if( el.vecZ().isPerpendicularTo(_Z0) ){
	dBmH = _W0;
	dBmW = _H0;
}

Point3d ptLeft = _Pt0 + vz * (0.5 * dBmH - dHeightLeft) + vy * 0.5 * dBmW;ptLeft.vis(10);
Point3d ptRight = _Pt0 + vz * (0.5 * dBmH - dHeightRight) - vy * 0.5 * dBmW;ptRight.vis(60);
Point3d ptTop = _Pt0 + vz * 0.5 * dBmH - vy * 0.5 * dBmW;ptTop.vis(130);


MetalPart mpRight1(ptRight, vx, vy, vz, dWidth, dThickness, dHeightRight+dThickness, 0, -1, 1);
Body bdRight2a(ptRight, vx, vy, vz, dWidth, dLengthRight+dThickness, dThickness, 0, -1, 1);
PLine plRight2b(vz);
Point3d ptA = ptRight - vy * (dLengthRight+U(5)) - vx * (0.5 * dWidth+U(5)) + vz * 0.5 * dThickness; ptA.vis();
Point3d ptB = ptA + vx * (dWidth + U(10));
Point3d ptC = ptB + vy * (dWidth + U(10));
plRight2b.addVertex(ptA);
plRight2b.addVertex(ptB);
plRight2b.addVertex(ptC);
Body bdRight2b(plRight2b, vz * 2*dThickness,0);
bdRight2a.subPart(bdRight2b);
MetalPart mpRight2(bdRight2a);

String sDescription = "BRACKET B";
String sArt = "'BRACKET B' STILL NEEDS AN ARTICLE NUMBER";
if( nType == 0 ){
	sDescription = "BRACKET A";
	sArt = "'BRACKET A' STILL NEEDS AN ARTICLE NUMBER"; 
	MetalPart mpTop(ptTop, vx, vy, vz, dWidth, dBmW, dThickness, 0, 1, 1);
	MetalPart mpLeft1(ptLeft, vx, vy, vz, dWidth, dThickness, dHeightLeft+dThickness, 0, 1, 1);
	MetalPart mpLeft2(ptLeft, vx, vy, vz, dWidth, dLengthLeft+dThickness, dThickness, 0, 1, 1);
}

Map itemMapJABFloorBracket= Map();
itemMapJABFloorBracket.setString("DESCRIPTION", sDescription);
itemMapJABFloorBracket.setString("ARTICLENUMBER",sArt);
itemMapJABFloorBracket.setString("AMOUNT",1); 
itemMapJABFloorBracket.setString("MATERIAL", "25 x 0.6 GALV STRIP");
ElemItem itemJABFloorBracket(1, T("JAB FLOOR BRACKET"), _Pt0 , el.vecZ(), itemMapJABFloorBracket);
itemJABFloorBracket.setShow(_kNo);
el.addTool(itemJABFloorBracket);


#End
#BeginThumbnail



#End
