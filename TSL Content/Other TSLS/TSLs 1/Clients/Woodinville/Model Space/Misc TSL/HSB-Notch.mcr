#Version 7
#BeginDescription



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
Unit(1,"mm");

String arSSide[] = {T("Left"), T("Right")};
int arNSide[] = {1, -1};
PropString sSide(0,arSSide,T("Side"));
int nSide = arNSide[arSSide.find(sSide,0)];

String arSCut[] = {T("Top Plate"), T("End Stud"), T("End Stud + Top Plate"), T("Cut None")};
int arNCut[] = {0, 1, 2, 3};
PropString sCut(1,arSCut,T("Cut"));
int nCut = arNCut[arSCut.find(sCut,0)];

PropInt nNrOfBms(0,2,T("Number of beams"));

PropDouble dHeight(0,U(2000),T("Height A"));

if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));

  showDialogOnce();
  return;
}

if(_Element.length()==0){eraseInstance(); return; }

Element el = _Element[0];

CoordSys csEl = el.coordSys();
Vector3d vX = csEl.vecX();
Vector3d vY = csEl.vecY();
Vector3d vZ = csEl.vecZ();

Beam arBm[] = el.beam();

//Collect all Vertical beams and sort them along vX.
Beam arBmV[] = vX.filterBeamsPerpendicularSort(arBm);

//Create arrays for blocking,topplate,endstud
Beam arBlocking[0];
Beam arTopPlate[0];
Beam arEndStud[0];
//Add beams to arrays blocking,topplate,endstud
for(int j=0;j<arBm.length();j++){
  Beam bm = arBm[j];
  if (bm.type() == _kSFBlocking){
    arBlocking.append(bm);
  }
  else if (bm.type() == _kSFTopPlate){
    arTopPlate.append(bm);
  }
  else if (bm.type() == _kSFStudRight || bm.type() == _kSFStudLeft){
    arEndStud.append(bm);
    bm.setColor(1);
  }
  else{
  }
}

//check length of array
if(arBmV.length() == 0)return;

//remove the created beams from the drawing.
for(int i=0;i<arBmV.length();i++){
  if(_Map.hasEntity("bmNew"+i)){
    Entity ent = _Map.getEntity("bmNew"+i);
    ent.dbErase();
  }
}
if(_Map.hasEntity("bmStud")){
  Entity ent = _Map.getEntity("bmStud");
  ent.dbErase();
}
//Clean the map.
_Map = Map();

//bm is the beam where the notch is attached to.
Beam bm = arBmV[0];
if(nSide == -1){//right
  bm = arBmV[arBmV.length() - 1];
}

//dimensions of beam
double dBmW = bm.dW();
double dBmH = bm.dH();
double dBmL = dHeight;

//Calculate insertion point.
Point3d ptInsert = bm.ptRef() + bm.vecX() * bm.dLMin() + vX * nSide * 0.5 * dBmW;ptInsert.vis(3);
if( !bm.vecX().isCodirectionalTo(vY) ){
  ptInsert = bm.ptRef() + bm.vecX() * bm.dLMax() + vX * nSide * 0.5 * dBmW;
}
//Place _Pt0 on ptInsert
_Pt0 = ptInsert;


//Create the beams.
for(int i=0;i<nNrOfBms;i++){
  Point3d ptBm = ptInsert + vX * nSide * i * dBmW;

  Beam bmNew;
  bmNew.dbCreate(ptBm, vY, vX, vZ, dBmL, dBmW, dBmH, 1, nSide, 0);
  bmNew.setColor(32);
  bmNew.assignToElementGroup(el);

  //Put the created beams in a map.
  _Map.setEntity("bmNew"+i, bmNew);
}

//Create the full stud.
Point3d ptBmStud = ptInsert + vX * nSide * nNrOfBms * dBmW;
Beam bmStud;
bmStud.dbCreate(ptBmStud, vY, vX, vZ, bm.dL(), dBmW, dBmH, 1, nSide, 0);
bmStud.setColor(32);
bmStud.assignToElementGroup(el);
//Put the created beams in a map.
_Map.setEntity("bmStud", bmStud);

//Create a beam cut for the sheeting.
Point3d ptBmCutSh = ptInsert + vX * nSide * nNrOfBms * dBmW + vY * dHeight; ptBmCutSh.vis(1);
BeamCut bmCutSh(ptBmCutSh, vY, vX, vZ, U(1000), U(1000), U(1000), 1, -nSide, 0);
bmCutSh.addMeToGenBeamsIntersect(el.sheet());
if(nCut == 0){
  bmCutSh.addMeToGenBeamsIntersect(arTopPlate);
}
else if(nCut == 1){
  bmCutSh.addMeToGenBeamsIntersect(arEndStud);
}
else if (nCut == 2){
  bmCutSh.addMeToGenBeamsIntersect(arTopPlate);
  bmCutSh.addMeToGenBeamsIntersect(arEndStud);
}
else{
}

//Create a beam cut for the blocking only.
Point3d ptBmCut = ptInsert + vX * nSide * nNrOfBms * dBmW + bm.dW() * vX * nSide; ptBmCut.vis(1);
BeamCut bmCut(ptBmCut, vX, vY, vZ, U(4000), U(4000), U(4000), -nSide, 1 , 0);
bmCut.addMeToGenBeamsIntersect(arBlocking);



#End
#BeginThumbnail



#End
