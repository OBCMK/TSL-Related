#Version 7
#BeginDescription
macro for uplift connection

to be used:
select position
select beam

INFO: CHG - 07.12.2004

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
String arIA[] = {"Inside","Outside"};
PropString IA (0,arIA,"change Side");

if (_bOnInsert) {
	_Pt0 = getPoint("select Point");
	_Beam.append(getBeam());
	return;
}

// definition __________________________________________________________

Beam bmToUse = _Beam[0];
Element elToUse = bmToUse.element();
Beam arBeam[] = elToUse.beam();

double ve;int sSide= 1;
double opeWidth, opeHeight;

assignToElementGroup(elToUse,TRUE,0,'T');

Vector3d vecBX = bmToUse.vecX();
Vector3d vecBY = bmToUse.vecY();
Vector3d vecBZ = bmToUse.vecZ();

Vector3d vecEX = elToUse.vecX();
Vector3d vecEY = elToUse.vecY();
Vector3d vecEZ = elToUse.vecZ();

String code = elToUse.code();
ElemZone zToUse;

if (code == "I" ){
	if (IA == "Inside"){
		zToUse = elToUse.zone(1);
	}
	else {
		zToUse = elToUse.zone(-1);
		vecEZ = -vecEZ; sSide = -1;
	}
	opeWidth = U(110);
	opeHeight = U(65);
}
else {
	zToUse = elToUse.zone(2);
	opeWidth = U(110);
	opeHeight = U(450);
}

ve= bmToUse.dH()/2;

_Pt0 = Line(_Pt0,vecEY).closestPointTo(elToUse.ptOrg());
Point3d ptBmCen = Line(_Pt0,vecEZ).closestPointTo(bmToUse.ptCen());
ptBmCen.vis(8);
// edit beam __________________________________________________________

double bmWidth;String bmName;
double bmOWidth = bmToUse.dW();
if ( code == "I"){
	bmWidth = U(120);
	BeamCut bc1 (ptBmCen + vecEZ*ve , vecEX, vecEZ, vecEY, U(100),U(20),U(500),0,0,1);
	
	for (int i = 0; i < arBeam.length(); i ++) {
		arBeam[i].addTool(bc1);
	}
}
// create element tools__________________________________________________

Point3d zPt0 = Line(_Pt0,vecEZ).closestPointTo(zToUse.ptOrg());
Point3d z1Pt0 = Line(ptBmCen,vecEZ).closestPointTo(elToUse.zone(1).ptOrg());
z1Pt0 = z1Pt0 + U(30)*vecEY;

z1Pt0.vis(9);
if ( IA == "Innen"){
	
}
else {
	z1Pt0 = z1Pt0 + vecEZ*U(125);
}

PLine plZ(vecEZ);
plZ.addVertex(z1Pt0 - vecEX*(opeWidth/2));
plZ.addVertex(z1Pt0 - vecEX*(opeWidth/2) + vecEY*opeHeight);
plZ.addVertex(z1Pt0 + vecEX*(opeWidth/2) + vecEY*opeHeight);
plZ.addVertex(z1Pt0 + vecEX*(opeWidth/2));

Body bd(plZ , U(1000)*vecEZ*sSide, 0);
bd.vis();
bd.ptCen().vis(9);
SolidSubtract SoSu (bd, _kSubtract);
Sheet aSheet[] = elToUse.sheet(zToUse.zoneIndex());
for ( int i = 0; i < aSheet.length(); i++){
	aSheet[i].addTool(SoSu);
}


//Grundrissdarstellung_____________________________________________________

Point3d grpt1 = zPt0 + U(180)*vecEZ;
Display dp(3);
dp.textHeight(40);dp.showInDxa(TRUE);
PLine pl1(zPt0 ,grpt1);
dp.draw(pl1);
PLine pl2(grpt1 + U(50)*vecEX,grpt1 - U(50)*vecEX);
dp.draw(pl2);
PLine pl4(grpt1  - U(50)*vecEX ,grpt1  - U(50)*vecEX - U(50)*vecEZ);
dp.draw(pl4);
dp.draw( "Uplift", zPt0 + vecEY*U(200), vecEY, vecEX, 1, 0);




#End
#BeginThumbnail



#End
