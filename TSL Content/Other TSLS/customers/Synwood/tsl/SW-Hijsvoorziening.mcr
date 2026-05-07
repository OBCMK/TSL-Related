#Version 7
#BeginDescription











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 041115 (v.1.0);
* Change: First revision
*
* Revised: Anno Sportel 050121 (v.1.1);
* Change: Change bolt from M20 to M10
*
* Revised: Anno Sportel 060201 (v.1.2);
* Change: Extra sheet is not exported to dxa. Correct anchor on righthand side.
*
* Revised: Anno Sportel 060201 (v.1.3);
* Change: Change articlenumbers.
*
*/

//script uses millimeters
Unit(1,"mm");

String arSType[] = {	T("Hijsstrip"),
						T("Hijstouw"),
                                    T("Geen hijsvoorziening")};
int arNType[] = {		0,
						1,
                                    2};
PropString sTypeL(0,arSType,T("Hijsvoorziening links"));
int nTypeL = arNType[arSType.find(sTypeL,0)];
PropString sTypeR(1,arSType,T("Hijsvoorziening rechts"));
int nTypeR = arNType[arSType.find(sTypeR,0)];

PropDouble dHeight(0, U(600), T("Hoogte"));

//Insert
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Selecteer een element")));

  //Set properties to the right values
  showDialogOnce();
}

//Check if there is an element selected.
if(_Element.length() == 0){ eraseInstance();return; }

if(_Map.hasEntity("shMin")){
  Entity ent = _Map.getEntity("shMin");
  ent.dbErase();
}
if(_Map.hasEntity("shMax")){
  Entity ent = _Map.getEntity("shMax");
  ent.dbErase();
}
_Map = Map();

//Assign to locally declared Element; el.
Element el = _Element[0];
_Pt0 = el.ptOrg();
assignToElementGroup(el, TRUE, 0, 'E');

Display dp(-1);

//Calculate extreme points in vx and vy direction.
Point3d ptMinY;
double dMinY;
int nYSet = FALSE;
Sheet arGenBm[] = el.sheet();
for(int i=0; i<arGenBm.length(); i++){
  Body bd = arGenBm[i].realBody();
  Point3d arPt[] = bd.allVertices();

  for(int j=0; j<arPt.length(); j++){
    double dDistY = el.vecY().dotProduct(arPt[j] - el.ptOrg());
    if( !nYSet ){
      nYSet = TRUE;
      dMinY = dDistY;
    }
    else{
      if( (dMinY - dDistY) > U(0.1) ){
        dMinY = dDistY;
      }
    }
  }
}
ptMinY = el.ptOrg() + el.vecY() * dMinY;


Plane pn(ptMinY + el.vecY() * dHeight, el.vecY());
Beam arBm[] = el.beam();

int nMinMaxSet = FALSE;
double dBmMin;
double dBmMax;
int nIndexMin;
int nIndexMax;
for(int i=0;i<arBm.length();i++){
  //Skip horizontal beams.
  if(arBm[i].vecX().isParallelTo(el.vecX())) continue;
  
  Point3d ptMin = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMin();
  Point3d ptMax = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMax();
  
  Line ln(arBm[i].ptCen(), arBm[i].vecX());
  Point3d ptInt = ln.intersect(pn,0);
  
  //Check if end points are one both sides of ptInt.
  double dMin = arBm[i].vecX().dotProduct(ptInt - ptMin);
  double dMax = arBm[i].vecX().dotProduct(ptInt - ptMax);
  if( dMin * dMax > 0 ) continue;

  //Distance to intersection point from element origin.
  double dDist = el.vecX().dotProduct(ptInt - el.ptOrg());

  //Find minimum and maximum beam.
  if( !nMinMaxSet ){
    nMinMaxSet = TRUE;
    dBmMin = dDist;
    dBmMax = dDist;
    nIndexMin = i;
    nIndexMax = i;
  }
  else{
    if(dBmMin - dDist > U(0.5)){
      dBmMin = dDist;
      nIndexMin = i;
    }
    if(dDist - dBmMax > U(0.5)){
      dBmMax = dDist;
      nIndexMax = i;
    }
  }
}

_PtG.setLength(2);

if(_kNameLastChangedProp == T("Hoogte")){
  _bOnInsert = TRUE;
}

if(!nMinMaxSet) return;
Beam bmMin = arBm[nIndexMin];
Line lnMin(bmMin.ptCen(), bmMin.vecX());
Point3d ptInsMin = lnMin.intersect(pn,0);
ptInsMin = ptInsMin + el.vecX() * 0.5 * bmMin.dW() / abs(sin(bmMin.vecX().angleTo(el.vecX(), el.vecZ())));

Beam bmMax = arBm[nIndexMax];
Line lnMax(bmMax.ptCen(), bmMax.vecX());
Point3d ptInsMax = lnMax.intersect(pn,0);
ptInsMax = ptInsMax - el.vecX() * 0.5 * bmMax.dW() / abs(sin(bmMax.vecX().angleTo(el.vecX(), el.vecZ())));

if(_bOnInsert){
  _PtG[0] = ptInsMin;
  _PtG[1] = ptInsMax;
  //Return to drawing. _bOnInsert is FALSE.
  //return;
}

Line lnPtGMin(ptInsMin, bmMin.vecX());
_PtG[0] = lnPtGMin.closestPointTo(_PtG[0]);

Line lnPtGMax(ptInsMax, bmMax.vecX());
_PtG[1] = lnPtGMax.closestPointTo(_PtG[1]);

Display dpAnchor(-1);
dpAnchor.addViewDirection(el.vecZ());
Display dpRope(-1);

int nSide = 1;
if(el.vecX().dotProduct(bmMin.vecY()) < 0) nSide = -1;


double dBoltL = U(70);
double dBoltD = U(10);
double dStripL = U(300);
double dStripW = U(45);
double dStripT = U(3);
double dRopeL = U(1000);
if(nTypeL == 0){ //place anchor

  Body bdMin(_PtG[0], bmMin.vecX(), bmMin.vecY(), bmMin.vecZ(), U(400), U(18), bmMin.dH(),0,nSide,0);
  dp.draw(bdMin);

  //Create MP
  Body bdRingOut(_PtG[0] + nSide * bmMin.vecY() * U(18), _PtG[0] + nSide * bmMin.vecY() * U(20), U(12.5));
  Body bdRingIn( _PtG[0] + nSide * bmMin.vecY() * U(18), _PtG[0] + nSide * bmMin.vecY() * U(20), U(5.5));
  bdRingOut.subPart(bdRingIn);
  MetalPart mpRing(bdRingOut);

  Body bdBolt(_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(3)), _PtG[0] + nSide * bmMin.vecY() * (dBoltL - (bmMin.dW() + U(3))), 0.5*dBoltD);
  Body bdBoltHead(_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(3)), _PtG[0] - nSide * bmMin.vecY() * (U(4) + (bmMin.dW() + U(3))), dBoltD);
  MetalPart mpBolt(bdBolt);
  MetalPart mpBoltHead(bdBoltHead);

  for(int j=0; j<180; j = j + 60){
    Body bdNut(	_PtG[0] + nSide * bmMin.vecY() * U(20),
					bmMin.vecX().rotateBy(j, bmMin.vecY()),
					bmMin.vecY(),
					bmMin.vecZ().rotateBy(j, bmMin.vecY()),
					U(7.5*sqrt(3)),U(7.5),U(7.5),0,nSide,0);
    MetalPart mpNut(bdNut);
  }

  Vector3d vPlateY = bmMin.vecY() * nSide;
  Vector3d vPlateZ = _ZW;
  Vector3d vPlateX = vPlateY.crossProduct(vPlateZ);
  Body bdPlate(	_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(3)) - vPlateZ * U(50),
					vPlateX, vPlateY, vPlateZ, U(75), U(3), U(350), 0, 1, 1);
  Body bdPlateDr1(	_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(3)),
						_PtG[0] - nSide * bmMin.vecY() * bmMin.dW(), U(5.5));
  Body bdPlateDr2(	_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(3)) + vPlateZ * U(250),
						_PtG[0] - nSide * bmMin.vecY() * bmMin.dW() + vPlateZ * U(250), U(15));
  bdPlate.subPart(bdPlateDr1);
  bdPlate.subPart(bdPlateDr2);
  MetalPart mpPlate(bdPlate);

  //Draw symbol to visualize anchor in paperspace.
  Vector3d vBmMinX = bmMin.vecX();
  if( vBmMinX.dotProduct(el.vecX()) < 0 ){
    vBmMinX = -bmMin.vecX();
  }
  PLine plAnchor(el.vecZ());
  plAnchor.addVertex(_PtG[0] - nSide * bmMin.vecY() * bmMin.dW() - vBmMinX * 0.5 * U(75));
  plAnchor.addVertex(_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(300)) - vBmMinX * 0.5 * U(75));
  plAnchor.addVertex(_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(300)) + vBmMinX * 0.5 * U(75),-1);
  plAnchor.addVertex(_PtG[0] - nSide * bmMin.vecY() * bmMin.dW() + vBmMinX * 0.5 * U(75));
  PLine plAnchorDr(el.vecZ());
  plAnchorDr.createCircle(_PtG[0] - nSide * bmMin.vecY() * (bmMin.dW() + U(275)), el.vecZ(), U(5.5));
  
  dpAnchor.draw(plAnchor);
  dpAnchor.draw(plAnchorDr);

  Map itemMapAnchor= Map();
  itemMapAnchor.setString("OMSCHRIJVING", "Hijsstrip");
  itemMapAnchor.setString("LENGTE", dStripL);
  itemMapAnchor.setString("BREEDTE", dStripW);
  itemMapAnchor.setString("DIKTE",dStripT);
  itemMapAnchor.setString("DIAMETER","");
  itemMapAnchor.setString("AANTAL",1); 
  itemMapAnchor.setString("MATERIAAL","Verzinkt staal");
  itemMapAnchor.setString("ARTIKELNUMMER","900044");
  ElemItem itemAnchor(1, T("HIJSSTRIP"), _PtG[0], el.vecZ(), itemMapAnchor);
  itemAnchor.setShow(_kNo);
  el.addTool(itemAnchor);
}
else if(nTypeL == 1){ //Diagonal beam, place rope
  PLine plRope(el.vecZ());
  Point3d ptRope = _PtG[0] - nSide * bmMin.vecY() * 0.5 * bmMin.dW();
  plRope.addVertex(ptRope + el.vecY() * 0.5 * U(300));
  plRope.addVertex(ptRope - el.vecY() * 0.5 * U(300), U(200), _kCWise);
  plRope.addVertex(ptRope + el.vecY() * 0.5 * U(300), U(200), _kCWise);
  dpRope.draw(plRope);

  Map itemMapRope= Map();
  itemMapRope.setString("OMSCHRIJVING", "Hijstouw");
  itemMapRope.setString("LENGTE", dRopeL);
  itemMapRope.setString("BREEDTE", "");
  itemMapRope.setString("DIKTE","");
  itemMapRope.setString("DIAMETER","");
  itemMapRope.setString("AANTAL",1); 
  itemMapRope.setString("MATERIAAL","Touw");
  itemMapRope.setString("ARTIKELNUMMER","999999");
  ElemItem itemRope(1, T("HIJSTOUW"), _PtG[0], el.vecZ(), itemMapRope);
  itemRope.setShow(_kNo);
  el.addTool(itemRope);
}
else{
}

nSide = 1;
if(el.vecX().dotProduct(bmMax.vecY()) < 0) nSide = -1;

if(nTypeR == 0){ //Vertical beam, place anchor
  
  Body bdMax(_PtG[1], bmMax.vecX(), bmMax.vecY(), bmMax.vecZ(), U(400), U(18), bmMax.dH(),0,-nSide,0);
  dp.draw(bdMax);

  //Create MP
  Body bdRingOut(_PtG[1] - nSide * bmMax.vecY() * U(18), _PtG[1] - nSide * bmMax.vecY() * U(20), U(12.5));
  Body bdRingIn( _PtG[1] - nSide * bmMax.vecY() * U(18), _PtG[1] - nSide * bmMax.vecY() * U(20), U(5.5));
  bdRingOut.subPart(bdRingIn);
  MetalPart mpRing(bdRingOut);

  Body bdBolt(_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(3)), _PtG[1] - nSide * bmMax.vecY() * (U(70) - (bmMin.dW() + U(3))), 0.5*dBoltD);
  Body bdBoltHead(_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(3)), _PtG[1] + nSide * bmMax.vecY() * (U(4) + (bmMax.dW() + U(3))), dBoltD);
  MetalPart mpBolt(bdBolt);
  MetalPart mpBoltHead(bdBoltHead);

  for(int j=0; j<180; j = j + 60){
    Body bdNut(	_PtG[1] - nSide * bmMax.vecY() * U(20),
					bmMax.vecX().rotateBy(j, bmMax.vecY()),
					bmMax.vecY(),
					bmMax.vecZ().rotateBy(j, bmMax.vecY()),
					U(7.5*sqrt(3)),U(7.5),U(7.5),0,-nSide,0);
    MetalPart mpNut(bdNut);
  }

  Vector3d vPlateY = bmMax.vecY() * nSide;
  Vector3d vPlateZ = _ZW;
  Vector3d vPlateX = vPlateY.crossProduct(vPlateZ);
  Body bdPlate(	_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(3)) - vPlateZ * U(50),
					vPlateX, vPlateY, vPlateZ, U(75), U(3), U(350), 0, -1, 1);
  Body bdPlateDr1(	_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(3)),
						_PtG[1] + nSide * bmMax.vecY() * bmMax.dW(), U(5.5));
  Body bdPlateDr2(	_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(3)) + vPlateZ * U(250),
						_PtG[1] + nSide * bmMax.vecY() * bmMax.dW() + vPlateZ * U(250), U(15));
  bdPlate.subPart(bdPlateDr1);
  bdPlate.subPart(bdPlateDr2);
  MetalPart mpPlate(bdPlate);

  //Draw symbol to visualize anchor in paperspace.
  PLine plAnchor(el.vecZ());
  Vector3d vBmMaxX = bmMax.vecX();
  if( vBmMaxX.dotProduct(el.vecX()) < 0 ){
    vBmMaxX = -bmMax.vecX();
  }
  plAnchor.addVertex(_PtG[1] + nSide * bmMax.vecY() * bmMax.dW() - vBmMaxX * 0.5 * U(75));
  plAnchor.addVertex(_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(300)) - vBmMaxX * 0.5 * U(75));
  plAnchor.addVertex(_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(300)) + vBmMaxX* 0.5 * U(75), 1);
  plAnchor.addVertex(_PtG[1] + nSide * bmMax.vecY() * bmMax.dW() + vBmMaxX * 0.5 * U(75));
  PLine plAnchorDr(el.vecZ());
  plAnchorDr.createCircle(_PtG[1] + nSide * bmMax.vecY() * (bmMax.dW() + U(275)), el.vecZ(), U(5.5));
  
  dpAnchor.draw(plAnchor);
  dpAnchor.draw(plAnchorDr);

  Map itemMapAnchor= Map();
  itemMapAnchor.setString("OMSCHRIJVING", "Hijsstrip");
  itemMapAnchor.setString("LENGTE", dStripL);
  itemMapAnchor.setString("BREEDTE", dStripW);
  itemMapAnchor.setString("DIKTE",dStripT);
  itemMapAnchor.setString("DIAMETER","");
  itemMapAnchor.setString("AANTAL",1); 
  itemMapAnchor.setString("MATERIAAL","Verzinkt staal");
  itemMapAnchor.setString("ARTIKELNUMMER","900044");
  ElemItem itemAnchor(1, T("HIJSSTRIP"), _PtG[0], el.vecZ(), itemMapAnchor);
  itemAnchor.setShow(_kNo);
  el.addTool(itemAnchor);
}
else if(nTypeR == 1){ //Diagonal beam, place rope
  PLine plRope(el.vecZ());
  Point3d ptRope = _PtG[1] + nSide * bmMin.vecY() * 0.5 * bmMin.dW();
  plRope.addVertex(ptRope + el.vecY() * 0.5 * U(300));
  plRope.addVertex(ptRope - el.vecY() * 0.5 * U(300), U(200), _kCWise);
  plRope.addVertex(ptRope + el.vecY() * 0.5 * U(300), U(200), _kCWise);
  dpRope.draw(plRope);

  Map itemMapRope= Map();
  itemMapRope.setString("OMSCHRIJVING", "Hijstouw");
  itemMapRope.setString("LENGTE", dRopeL);
  itemMapRope.setString("BREEDTE", "");
  itemMapRope.setString("DIKTE","");
  itemMapRope.setString("DIAMETER","");
  itemMapRope.setString("AANTAL",1); 
  itemMapRope.setString("MATERIAAL","Touw");
  itemMapRope.setString("ARTIKELNUMMER","999999");
  ElemItem itemRope(1, T("HIJSTOUW"), _PtG[0], el.vecZ(), itemMapRope);
  itemRope.setShow(_kNo);
  el.addTool(itemRope);
}
else{
}

//For debugging purpose only. Draw entities.
if(_bOnDebug){
  Beam arBm[] = el.beam();
  Display dpDebug(32);
  for(int i=0; i<arBm.length(); i++){
    dpDebug.draw(arBm[i].realBody());
  }
  Sheet arSh[] = el.sheet();
  for(int i=0; i<arSh.length(); i++){
    if(arSh[i].myZoneIndex() == 1){
      dpDebug.color(5);
      dpDebug.draw(arSh[i].realBody());
    }
    else if(arSh[i].myZoneIndex() == -1){
      dpDebug.color(2);
      dpDebug.draw(arSh[i].realBody());
    }
  }
}












#End
#BeginThumbnail








#End
