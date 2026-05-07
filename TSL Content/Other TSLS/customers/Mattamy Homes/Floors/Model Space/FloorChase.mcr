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
Unit(1,"inch");

PropDouble dHoleL(0, U(48.5), "Length of cable chase: A");
PropDouble dCenterHoleL(1, U(25.75), "Length of center chase: B");

if (_bOnInsert){
  PrEntity ssE("select a set of beams", Beam());
  if (ssE.go()) {
    _Beam = ssE.beamSet();
    reportMessage ("\nNumber of beams selected: " + _Beam.length());
  }
  _Pt0 = getPoint("Select an insertion point");
  //eraseInstance();
  return;
}

if(_Beam.length() == 0)return;

Beam arBm[0];
arBm.append(_Beam);

//Assign selected element to el
Element el = arBm[0].element();

//Define a coordsys of the element
CoordSys csEl = el.coordSys();
//Create a useful set of vectors.
Vector3d vx = csEl.vecX(); vx.vis(_Pt0,1);
Vector3d vy = csEl.vecY(); vy.vis(_Pt0,3);
Vector3d vz = csEl.vecZ(); vz.vis(_Pt0,150);

if(_bOnDebug){
  Display dp(-1);
  for(int i=0;i<arBm.length();i++){
    dp.color(arBm[i].color());
    dp.draw(Body(arBm[i].realBody()));
  }
}


//Loop over all beams to erase the created beams.
for(int i=0; i<arBm.length(); i++){
  Beam bm = arBm[i];
  if( bm.type() == _kDakCenterJoist){
    if(_Map.hasEntity("bmTop"+i)){
      Entity ent=_Map.getEntity("bmTop"+i);
      ent.dbErase();
    }
    if(_Map.hasEntity("bmBot"+i)){
      Entity ent=_Map.getEntity("bmBot"+i);
      ent.dbErase();
    }
    if(_Map.hasEntity("bmLeft"+i)){
      Entity ent=_Map.getEntity("bmLeft"+i);
      ent.dbErase();
    }
    if(_Map.hasEntity("bmMidL"+i)){
      Entity ent=_Map.getEntity("bmMidL"+i);
      ent.dbErase();
    }
    if(_Map.hasEntity("bmMidR"+i)){
      Entity ent=_Map.getEntity("bmMidR"+i);
      ent.dbErase();
    }
    if(_Map.hasEntity("bmRight"+i)){
      Entity ent=_Map.getEntity("bmRight"+i);
      ent.dbErase();
    }
  }
}
_Map = Map();

//Loop over all beams in this array.
for(int i=0; i<arBm.length(); i++){
  Beam bm = arBm[i];
  if( bm.type() == _kDakCenterJoist){
    double dDist = bm.vecX().dotProduct(_Pt0 - bm.ptCen());
    Point3d ptInsert = bm.ptCen()+bm.vecX() * dDist;
    
    double dBmW = bm.dW();//0.5*bm.dW();
    double dBmH = U(1.5);    

    //Put the holes in the joist.
    BeamCut bCut(ptInsert, bm.vecX(), bm.vecY(), bm.vecZ(), dHoleL, bm.dW(), bm.dH()-2*dBmH,0,0,0);
    bm.addTool(bCut);

    //Create a beam.
    Point3d ptBmTop = ptInsert + bm.vecZ() * 0.5 * (bm.dH() - 2*dBmH);
    Point3d ptBmBot = ptInsert - bm.vecZ() * 0.5 * (bm.dH() - 2*dBmH);
    Point3d ptBmLeft = ptInsert - bm.vecX() * 0.5 * dHoleL;
    Point3d ptBmMidL = ptInsert - bm.vecX() * 0.5 * dCenterHoleL;
    Point3d ptBmMidR = ptInsert + bm.vecX() * 0.5 * dCenterHoleL;
    Point3d ptBmRight = ptInsert + bm.vecX() * 0.5 * dHoleL;

    Beam bmTop;
    Beam bmBot;
    Beam bmLeft;
    Beam bmMidL;
    Beam bmMidR;
    Beam bmRight;
    bmTop.dbCreate(ptBmTop, bm.vecX(), bm.vecY(), bm.vecZ(), dHoleL, dBmW, dBmH, 0, 0, -1);
    bmTop.setType(_kAnyType);
    bmTop.assignToElementGroup(el);
    _Map.setEntity("bmTop"+i, bmTop);
    bmBot.dbCreate(ptBmBot, bm.vecX(), bm.vecY(), bm.vecZ(), dHoleL, dBmW, dBmH, 0, 0, 1);
    bmBot.setType(_kAnyType);
    bmBot.assignToElementGroup(el);
    _Map.setEntity("bmBot"+i, bmBot);
    bmLeft.dbCreate(ptBmLeft, bm.vecZ(), bm.vecY(), bm.vecX(), U(0.1), dBmH, dBmW, 0, 0, 1);
    bmLeft.setType(_kAnyType);
    bmLeft.assignToElementGroup(el);
    bmLeft.stretchDynamicTo(bmTop);
    bmLeft.stretchDynamicTo(bmBot);
    _Map.setEntity("bmLeft"+i, bmLeft);
    bmMidL.dbCreate(ptBmMidL, bm.vecZ(), bm.vecY(), bm.vecX(), U(0.1), dBmH, dBmW, 0, 0, -1);
    bmMidL.setType(_kAnyType);
    bmMidL.assignToElementGroup(el);
    bmMidL.stretchDynamicTo(bmTop);
    bmMidL.stretchDynamicTo(bmBot);
    _Map.setEntity("bmMidL"+i, bmMidL);
    bmMidR.dbCreate(ptBmMidR, bm.vecZ(), bm.vecY(), bm.vecX(), U(0.1), dBmH, dBmW, 0, 0, 1);
    bmMidR.setType(_kAnyType);
    bmMidR.assignToElementGroup(el);
    bmMidR.stretchDynamicTo(bmTop);
    bmMidR.stretchDynamicTo(bmBot);
    _Map.setEntity("bmMidR"+i, bmMidR);
    bmRight.dbCreate(ptBmRight, bm.vecZ(), bm.vecY(), bm.vecX(), U(0.1), dBmH, dBmW, 0, 0, -1);
    bmRight.setType(_kAnyType);
    bmRight.assignToElementGroup(el);
    bmRight.stretchDynamicTo(bmTop);
    bmRight.stretchDynamicTo(bmBot);
    _Map.setEntity("bmRight"+i, bmRight);

  }
}






#End
#BeginThumbnail





#End
