#Version 7
#BeginDescription
Versie 1.02 (05-03-2004)
E Zeeman
Versie 1.01 (24-02-2004) as@hsb-cad.com
TSL geschikt maken voor invoegen via hoofd tsl
Versie 1.00  E Zeeman
Test voor ankers gemaakt bij HSB Soft op 20 februari 2004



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
Unit (1,"mm");

//balk bepalen
Beam bm = _Beam0;

//bepalen wat voor anker 450 of 600
String sAnker[] = {"Anker 450","Anker 600"};
PropString sAnkerType (0,sAnker,"Type Anker");

//afmetingen basis anker
double dLengte = U(425);
if (sAnkerType==sAnker[1]) {
  dLengte = U(590);
}

double dBreedte = U(60);
double dHoogte = U(40);
double dDikte = U(8);
double dRondBi = U(2);

if(_PtG.length()==0)return;
//uitzetten van basis anker
//Place point on axis of beam.

Line ln(bm.ptCen(),bm.vecX());
_PtG[0] = ln.closestPointTo(_PtG[0]);
Point3d ptInsert = _PtG[0] - (0.5*_W0)*_Y0 - (0.5*_H0+dDikte)*_Z0; ptInsert.vis(7);
Point3d ptOnder = ptInsert + (dRondBi*_Y0);ptOnder.vis(3);
Point3d ptAchter = ptInsert + ((dDikte+dRondBi)*_Z0);ptAchter.vis(3);

//ronding
Point3d ptRondBi1 = ptInsert + ((dDikte+dRondBi)*_Z0) + ((0.5*dBreedte)*_X0);ptRondBi1.vis(6);
Point3d ptRondBi2 = ptRondBi1 + (dRondBi*_Y0) - (dRondBi*_Z0);ptRondBi2.vis(6);
Point3d ptRondBu1 = ptRondBi1 - (dDikte*_Y0);ptRondBu1.vis(6);
Point3d ptRondBu2 = ptRondBi2 - (dDikte*_Z0);ptRondBu2.vis(6);
// vectoren van de balk
bm.vecX().vis(_Pt0,1);
bm.vecY().vis(_Pt0,3);
bm.vecZ().vis(_Pt0,150);

PLine plRond;
plRond.addVertex(ptRondBi1);
plRond.addVertex(ptRondBi2,-0.5);
plRond.addVertex(ptRondBu2);
plRond.addVertex(ptRondBu1,0.5);
plRond.close();

MetalPart mpRond(plRond,-dBreedte*_X0);

Body bdMpOnder(ptOnder, _X0,_Y0,_Z0, dBreedte, dLengte, dDikte, 0, 1, 1);
//Body bd(ptInsert + (dLengte - U(58.5))*_Y0, _X0,_Y0,_Z0, U(13), U(17), 2*dDikte);
//bdMpOnder.subPart(bd);
MetalPart mpOnder (bdMpOnder);
Drill dr1(ptOnder + (dLengte - U(25))*_Y0, _Z0, dDikte*2,0.5*U(13));
Drill dr2(ptOnder + (dLengte - U(245))*_Y0, _Z0, dDikte*2,0.5*U(13));
mpOnder.addTool(dr1);
mpOnder.addTool(dr2);

Body bdMpAchter(ptAchter, _X0,_Y0,_Z0, dBreedte, dDikte,dHoogte, 0,-1,1);
MetalPart mpAchter (bdMpAchter);
Drill dr3(ptInsert + U(30)*_Z0,_Y0,-dDikte*2,0.5*U(11));
mpAchter.addTool(dr3);

#End
#BeginThumbnail



#End
