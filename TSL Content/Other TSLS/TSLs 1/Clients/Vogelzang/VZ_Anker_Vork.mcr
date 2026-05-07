#Version 7
#BeginDescription
Anker geschikt gemaakt voor invoegen
Versie 1.0.1
Anker gemaakt bij HSB soft op 20 februari 2004
versie 1.0.0
E Zeeman 
aangepast 27-02-2004
E Zeeman
versie 1.0.1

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
//balk bepalen
Beam bm = _Beam0;
/*
if (_H0 < _W0) {
  eraseInstance();
  return;
}
*/
//maten basis anker
double dLengte = U(420);
double dBreedte = U(60);double dHoogte = U(85);
double dBreedteHalf = dBreedte/2;
//maten voor verhoogd vorkanker

if (_H0 > 219){  
  dHoogte = U(165);
  dLengte = U(580);
}

//maten voor extra verhoogd vorkanker
if (_H0 > 299){
  dHoogte = U(245);
}

double dDikte = U(8);
double dRuimte =_W0;

//ruimte tussen anker en balk
double dRuimteHor = U(10);
double dRuimteVer = U(0.5);
 
//ronding
double dRondBin = U(7);
double dRondBu = U(15);

//extra voor schoor
double dSchoor = U(172);
double dSchoorD = U(57);

//extra plaat
double dPlaat = U(60);
double dPlaatLengte = U(375);

if(_PtG.length()==0)return;
//uitzetten van basis anker
//Place point on axis of beam.
Line ln(bm.ptCen(),bm.vecX());
_PtG[0] = ln.closestPointTo(_PtG[0]);
Point3d ptInsert = _PtG[0] - (0.5*_W0+dRuimteVer) * _Y0 - (0.5*_H0+dRuimteHor+dDikte) * _Z0;ptInsert.vis(7);

//Point3d ptInsert = _Pt0 - (0.5*_W0+dRuimteVer) * _Y0 - (0.5*_H0+dRuimteHor+dDikte) * _Z0;ptInsert.vis(7);
Point3d ptVork = ptInsert + (dRuimte+(2*dRuimteVer)) *_Y0; ptVork.vis(5);
Point3d ptOnder = ptInsert + dRondBin*_Y0;ptOnder.vis(5);
Point3d ptAchter = ptInsert + dRondBu*_Z0;ptAchter.vis(5);

// uitzetten van ronding
Point3d ptBinB = ptInsert + (dRondBu*_Z0) + (dBreedteHalf*_X0);
Point3d ptBinO = ptBinB- (dRondBin*_Z0) + (dRondBin*_Y0);
Point3d ptBuiB = ptBinB - dDikte*_Y0;
Point3d ptBuiO = ptBinO - dDikte*_Z0;

//extra punten voor verhoogd vorkanker
Point3d ptExtra1 = ptVork + ((dDikte+dSchoor)*_Z0) + (dDikte*_Y0) + (dBreedteHalf*_X0);ptExtra1.vis(3);
Point3d ptExtra2 = ptVork + (dDikte*_Z0) + ((dDikte+dSchoor)*_Y0) + (dBreedteHalf*_X0);
if (_H0 > 299){
  ptExtra1 = ptVork + ((dDikte+dSchoor+dPlaat)*_Z0) + (dDikte*_Y0) + (dBreedteHalf*_X0);ptExtra1.vis(3);
  ptExtra2 = ptVork + (dDikte+dPlaat)*_Z0 + (dDikte+dSchoor)*_Y0 + dBreedteHalf*_X0;ptExtra2.vis(3);
}

Point3d ptExtra3 = ptExtra1 - dSchoorD*_Z0;ptExtra3.vis(3);
Point3d ptExtra4 = ptExtra2 - dSchoorD*_Y0;ptExtra4.vis(3);

//plaat voor extra verhoogd vorkanker
Point3d ptPlaat1 = ptInsert + dBreedteHalf*_X0 + ((dRuimteVer*2)+dRuimte+dDikte)*_Y0 + dDikte*_Z0;ptPlaat1.vis(1);
Point3d ptPlaat2 = ptVork + dBreedteHalf*_X0 + (dPlaatLengte+dDikte)*_Y0 + dDikte*_Z0;ptPlaat2.vis(1);
Point3d ptPlaat3 = ptPlaat1 + dPlaat*_Z0;ptPlaat3.vis(1);
Point3d ptPlaat4 = ptPlaat2 + (0.5*dPlaat)*_Z0;ptPlaat4.vis(1);
Point3d ptPlaat5 = ptPlaat4 + (0.5*dPlaat)*_Z0 - (0.5*dPlaat)*_Y0;ptPlaat5.vis(1);

//gaten
Point3d ptGat1 = ptOnder + (dLengte-U(25))*_Y0;ptGat1.vis(2);
Point3d ptGat2 = ptGat1 - U(220)*_Y0;
if (_H0 > 219) {  
  ptGat2 = ptGat1 - U(440)*_Y0;ptGat2.vis(2);
}
Point3d ptGat3 = ptAchter + (dHoogte - U(20))*_Z0;ptGat3.vis(2);
Point3d ptGat4 = ptVork + (dDikte+dRondBin+dHoogte-U(20))*_Z0;ptGat4.vis(2);

//slobgat voor verhoogd en extra verhoogd vorkanker
Point3d ptSlob1 = ptOnder + (dLengte-U(237))*_Y0 - ( U(6.5))*_X0;ptSlob1.vis(3);
Point3d ptSlob2 = ptSlob1 + U(13)*_X0;ptSlob2.vis(3);
Point3d ptSlob3 = ptSlob2 - U(17)*_Y0;ptSlob3.vis(3);
Point3d ptSlob4 = ptSlob1 - U(17)*_Y0;ptSlob4.vis(3);


// polyline for round section
PLine plRond;
plRond.addVertex(ptBuiO);
plRond.addVertex(ptBuiB,0.5);
plRond.addVertex(ptBinB);
plRond.addVertex(ptBinO,-0.5);
plRond.close();

//pline voor schoor
PLine plSchoor;
plSchoor.addVertex(ptExtra1);
plSchoor.addVertex(ptExtra2);
plSchoor.addVertex(ptExtra4);
plSchoor.addVertex(ptExtra3);
plSchoor.close();

//pline voor slobgat
PLine plSlob;
plSlob.addVertex(ptSlob1);
plSlob.addVertex(ptSlob2,-1);
plSlob.addVertex(ptSlob3);
plSlob.addVertex(ptSlob4,-1);
plSlob.close();

//pline voor plaat
PLine plPlaat;
plPlaat.addVertex(ptPlaat1);
plPlaat.addVertex(ptPlaat2);
plPlaat.addVertex(ptPlaat4);
plPlaat.addVertex(ptPlaat5);
plPlaat.addVertex(ptPlaat3);
plPlaat.close();


Body bdSlob (plSlob,30*_Z0);

MetalPart mpRond(plRond,-60*_X0);

//Display disp1(3);
//disp1.draw (plSlob);

//bepalen van metaaldelen
Body bdMpOnder (ptOnder, _X0,_Y0,_Z0, dBreedte, dLengte, dDikte, 0, 1, 1);
if (_H0 > 219){
  bdMpOnder.subPart(bdSlob);
}
MetalPart mpOnder (bdMpOnder);
Drill dr1 (ptGat1,_Z0,dDikte*2,0.5*U(13));
Drill dr2 (ptGat2,_Z0,dDikte*2,0.5*U(13));
Drill dr3 (ptGat3,-_Y0,dDikte*2,0.5*U(11));
Drill dr4 (ptGat4,_Y0,dDikte*2,0.5*U(11));

mpOnder.addTool(dr1);
mpOnder.addTool(dr2);

MetalPart mpAchter (ptAchter, _X0, _Y0, _Z0, dBreedte, dDikte, dHoogte, 0, -1, 1);
MetalPart mpVork (ptVork, _X0, _Y0, _Z0, dBreedte, dDikte, (dHoogte+dRondBu), 0, 1, 1);
mpAchter.addTool(dr3);
mpVork.addTool(dr4);


if (_H0 > 219) {
  MetalPart mpSchoor(plSchoor,-8*_X0);
}
if (_H0 > 299) {
  MetalPart mpPlaat(plPlaat,-8*_X0);
}

#End
#BeginThumbnail



#End
