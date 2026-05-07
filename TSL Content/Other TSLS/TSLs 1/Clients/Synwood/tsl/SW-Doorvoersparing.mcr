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
* Revised: Anno Sportel 041122
* Change:  First revision
*
* Revised: Anno Sportel 050121
* Change:  Insert tube from top.
*
*/

Unit(1,"mm"); // script uses mm

// ***
// Create properties.
// This part of the scriptcreates the properties which can be changed by the user.
// These properties are visible in the OPM.
// ***

double arDDiam[] = {U(110),U(125),U(160),U(200),U(250),U(315),U(400),U(500)};
String arSArt[] = {"999990", "999991", "999992", "999993", "999980", "999981", "999982", "999983"};
PropDouble dDiamOriginal(0,arDDiam,T("Diameter"));
double dDiam = dDiamOriginal;
String sArt = arSArt[arDDiam.find(dDiamOriginal,0)];

PropDouble dDiamOverrule(1,0,T("Overrule diameter"));
if(dDiamOverrule > 0){
  dDiam = dDiamOverrule;
  sArt = "999900";
}

PropString sDimStyle(0, _DimStyles, "Dimension style");

//  ***
//  End of properties. 
//  ***

// ***
// Start insert
// This code is executed when the TSL is inserted.
// ***
if (_bOnInsert) {
  _Element.append(getElement(T("Select an element")));
  _Pt0 = getPoint(T("Select a position"));

  showDialogOnce();
  return;
}
// ***
// End insert.
// ***

if (_Element.length() == 0) { eraseInstance(); return; }

//Clear _Map.
if(_Map.hasEntity("shTop")){
  Entity ent = _Map.getEntity("shTop");
  ent.dbErase();
}
if(_Map.hasEntity("bmAbove")){
  Entity ent = _Map.getEntity("bmAbove");
  ent.dbErase();
}
if(_Map.hasEntity("bmBelow")){
  Entity ent = _Map.getEntity("bmBelow");
  ent.dbErase();
}
if(_Map.hasEntity("bmStLeft")){
  Entity ent = _Map.getEntity("bmStLeft");
  ent.dbErase();
}
if(_Map.hasEntity("bmStRight")){
  Entity ent = _Map.getEntity("bmStRight");
  ent.dbErase();
}
if(_Map.hasEntity("bmToSplit")){
  Entity ent1 = _Map.getEntity("bmToSplit");
  Beam bm1 = (Beam)ent1;
  Entity ent2 = _Map.getEntity("bmSplitted");
  Beam bm2 = (Beam)ent2;
  bm1.dbJoin(bm2);
}
_Map = Map();

CoordSys csEl = _Element[0].coordSys();
Element el = _Element[0];

assignToElementGroup(el);

//Calculate _Pt0.
Line ln(_Pt0, _ZW);
double dElThickness;
double dElThicknessBack;
for(int i=-5;i<=0;i++){ //Only look at beams and zones at the back of the element.
  double dZoneH = el.zone(i).dH();
  dElThickness = dElThickness + dZoneH;
  if(i<0)dElThicknessBack = dElThicknessBack + dZoneH;
}
_Pt0 = ln.intersect(Plane(el.ptOrg() - el.vecZ() * el.zone(0).dH(), el.vecZ()),0);
//_Pt0.vis();

//Beams of the element
Beam arBm[] = el.beam();
if(arBm.length() == 0)return;

//Angle: element to horizontal
Vector3d vYWorld = _ZW.crossProduct(el.vecX());
double dAngle = el.vecY().angleTo(vYWorld, el.vecX());
if(dAngle > 90) dAngle = 360 - dAngle;
double dSin = sin(dAngle);
double dCos = cos(dAngle);
if(dCos == 0){
  reportNotice(T("Roof is placed vertical"));
  return;
}
double dTan = tan(dAngle);

//Calculate insertion point
Point3d ptInsert = _Pt0 + _ZW * el.zone(0).dH()/cos(dAngle);


//Width and height of the opening.
double dWidth = dDiam;
double dHeight = dDiam/dCos + dElThickness * dTan;

// Select vertical beams of the element and put them in an array.
//Beam arBmVer[0];
//Beam arBmHor[0];
for (int i=0;i<arBm.length();i++) {
  if ( (arBm[i].vecX()).isPerpendicularTo(csEl .vecX()) ) {
    //put all beams perpendicular to the X-axis of the element in an array. 
//    arBmVer.append(arBm[i]);
  }
  else if ( (arBm[i].vecX()).isPerpendicularTo(csEl .vecY()) ) {
    //put all beams perpendicular to the Y-axis of the element in an array.
    Point3d ptA = arBm[i].ptCen() + csEl.vecZ() * 0.5 * arBm[i].dD(csEl.vecZ());ptA.vis(1);
    Point3d ptB = el.ptOrg() - csEl.vecZ() * (dElThickness - dElThicknessBack);ptB.vis(3);
    if(csEl.vecZ().dotProduct( ptA - ptB ) < U(0.5) ) {
      continue;
    }
//    arBmHor.append(arBm[i]);
  }
}

// ***
// Start find beams in and closest to the opening.
// Step through the vertical and diagonal beams of the element.
// When the beam crosses the opening; add it to the array of beams that need to be split.
// When the does not cross the opening, check if it is the closest beam on the left or right side of the opening.
// ***
Beam bmClLeft;
Beam bmClRight;
Beam bmToSplitVer[0];
double dClLeft;
double dClRight;

for (int i=0;i<arBm.length();i++) {
  //Find intersection point.
  Line lnHor(ptInsert , csEl.vecX());
  Vector3d vyBm = csEl.vecZ().crossProduct(arBm[i].vecX());
  if(vyBm.isParallelTo(csEl.vecY()))continue;
  Point3d ptIntersect = lnHor.intersect(Plane(arBm[i].ptCen(), vyBm),0);  

   // check the endpoints of the beam in cs.vecY direction that they are on the opposite side
   // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = arBm[i].ptRef() + arBm[i].dLMin()*arBm[i].vecX();
  Point3d ptMaxBm = arBm[i].ptRef() + arBm[i].dLMax()*arBm[i].vecX();
  double dBYMin = csEl .vecY().dotProduct(ptMinBm - ptIntersect);
  double dBYMax = csEl .vecY().dotProduct(ptMaxBm - ptIntersect);
  if ( dBYMin*dBYMax>0 ) {
    continue;
  }

  double dBm = csEl .vecX().dotProduct(ptIntersect - ptInsert );
  // Check if beam is in opening. If < 0 Then beam is in opening
  if ( (abs(dBm) - dWidth/2- arBm[i].dD(csEl .vecX())/2)<0 ){
    // the beam is in the X-range of the opening
    bmToSplitVer.append(arBm[i]);
  }
  else { //Beam is outside opening
    if (dBm < 0 ) { //Beam is on left side of opening
      if (dBm > dClLeft || !bmClLeft.bIsValid()) {
        dClLeft = dBm;
        bmClLeft = arBm[i];
      }
    }
    else if (dBm > 0) { //Beam is on right side of opening
      if (dBm < dClRight || !bmClRight.bIsValid()) {
        dClRight = dBm;
        bmClRight = arBm[i];
      }
    }
  }
}
double dLength = dElThickness/dCos + dDiam * dTan;
Point3d ptCenter = ptInsert  - csEl.vecY() * 0.5 * (dHeight - dDiam/dCos);
Point3d ptTubeSt = ptInsert  + _ZW * 0.5 * dDiam * dTan;
Point3d ptTubeEnd = ptTubeSt - _ZW * dLength;
ptTubeSt.vis(1);
ptTubeEnd.vis(2);
Body bdTubeOut(ptTubeSt, ptTubeEnd, 0.5 * dDiam);
Body bdTubeIn(ptTubeSt, ptTubeEnd, 0.5 * dDiam - U(2));
Body bdTop(ptInsert , csEl.vecX(), csEl.vecY(), csEl.vecZ(), 1.5*dDiam, 1.5*dDiam, 1.5*dDiam, 0, 0, 1);
Body bdBottom(ptInsert  - _ZW * dElThickness/dCos, csEl.vecX(), csEl.vecY(), csEl.vecZ(), 1.5*dDiam, 1.5*dDiam, 1.5*dDiam, 0, 0, -1);
bdTubeOut.subPart(bdTubeIn);
bdTubeOut.subPart(bdTop);
bdTubeOut.subPart(bdBottom);
MetalPart mpTube(bdTubeOut);

ptInsert .vis(1);
ptCenter.vis();
double d = dElThicknessBack * dTan;
//Mill the sheeting.
PLine plMill1(_ZW);
plMill1.createCircle(ptTubeEnd, _ZW, 0.5*dDiam);
plMill1.convertToLineApprox(0.01);
plMill1.projectPointsToPlane(Plane(ptInsert  - _ZW * dElThickness/dCos, csEl.vecZ()),_ZW);

PLine plMill2(_ZW);
plMill2.createCircle(ptTubeEnd  + vYWorld * dElThicknessBack * dSin, _ZW, 0.5*dDiam);
plMill2.convertToLineApprox(0.01);
plMill2.projectPointsToPlane(Plane(ptInsert  - _ZW * dElThickness/dCos, csEl.vecZ()),_ZW);

Body bdSS1(plMill1, U(1000) * csEl.vecZ(), 0);
Body bdSS2(plMill2, U(1000) * csEl.vecZ(), 0);
bdSS1.addPart(bdSS2);
bdSS1.vis(3);
for(int i = -5; i < 0; i++){
  Sheet shInZone[] = el.sheet(i);
  if(shInZone.length() == 0)continue;
  SolidSubtract ss(bdSS1);
  int nSheets = ss.addMeToGenBeamsIntersect(shInZone);
}

//Create sheet on top of element
double dShThickness = U(3);
Sheet shTop;
shTop.dbCreate(ptCenter, csEl.vecX(), csEl.vecY(), csEl.vecZ(), dWidth + 2 * el.dBeamHeight(), dHeight + 2 * el.dBeamHeight(), dShThickness, 0,0,1);
shTop.setColor(50);
shTop.assignToElementGroup(el,TRUE,0,'E');
shTop.setMaterial("Hardboard");
_Map.setEntity("shTop",shTop);
//Mill the sheeting.
PLine plMillShTop1(_ZW);
plMillShTop1.createCircle(ptTubeSt, _ZW, 0.5*dDiam);
plMillShTop1.convertToLineApprox(0.01);
plMillShTop1.projectPointsToPlane(Plane(ptInsert , csEl.vecZ()),_ZW);

PLine plMillShTop2(_ZW);
plMillShTop2.createCircle(ptTubeSt  + vYWorld * dShThickness * dSin, _ZW, 0.5*dDiam);
plMillShTop2.convertToLineApprox(0.01);
plMillShTop2.projectPointsToPlane(Plane(ptInsert , csEl.vecZ()),_ZW);

Body bdSSShTop1(plMillShTop1, U(1000) * csEl.vecZ(), 0);
Body bdSSShTop2(plMillShTop2, U(1000) * csEl.vecZ(), 0);
bdSSShTop1.addPart(bdSSShTop2);
bdSSShTop1.vis(2);
SolidSubtract ssShTop(bdSSShTop1);
shTop.addTool(ssShTop);

// ***
// Start find beams in and closest to the opening.
// Step through the horzontal and diagonal beams of the element.
// When the beam crosses the opening; add it to the array of beams that need to be split.
// When the does not cross the opening, check if it is the closest beam on the top or bottom side of the opening.
// ***
Beam bmTop;
Beam bmBottom;
Beam bmClAbove;
Beam bmClBelow;
Beam bmToSplitHor[0];
double dClAbove;
double dClBelow;
double dBmMinMax;
double dBmMin;
double dBmMax;

for (int i=0;i<arBm.length();i++) {
  Point3d ptA = arBm[i].ptCen() + csEl.vecZ() * 0.5 * arBm[i].dD(csEl.vecZ());ptA.vis(1);
  Point3d ptB = el.ptOrg() - csEl.vecZ() * (dElThickness - dElThicknessBack);ptB.vis(3);
  if(csEl.vecZ().dotProduct( ptA - ptB ) < U(0.5) ) {
    continue;
  }

  //Find intersection point.  
  Line lnVer(ptInsert , csEl.vecY());
  Vector3d vyBm = csEl.vecZ().crossProduct(arBm[i].vecX());
  if(vyBm.isParallelTo(csEl.vecX()))continue;
  Point3d ptIntersect = lnVer.intersect(Plane(arBm[i].ptCen(), vyBm),0); 

  dBmMinMax = csEl.vecY().dotProduct(arBm[i].ptCen()-csEl.ptOrg());
  
  if( (dBmMinMax < dBmMin) || (!bmBottom.bIsValid()) ){
    dBmMin = dBmMinMax;
    bmBottom = arBm[i];
  }
  else if( (dBmMinMax > dBmMax) || (!bmTop.bIsValid()) ){
    dBmMax = dBmMinMax;
    bmTop = arBm[i];
  }

  // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
  // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = arBm[i].ptRef() + arBm[i].dLMin()*arBm[i].vecX();
  Point3d ptMaxBm = arBm[i].ptRef() + arBm[i].dLMax()*arBm[i].vecX();
  double dBXMin = csEl .vecX().dotProduct(ptMinBm -ptCenter);
  double dBXMax = csEl .vecX().dotProduct(ptMaxBm -ptCenter);
  if ( dBXMin*dBXMax>0 ) {
    continue;
  }

  double dBm = csEl .vecY().dotProduct(arBm[i].ptCen()-ptCenter);
  // Check if beam is in opening. If < 0 Then beam is in opening
  if ( (abs(dBm ) - dHeight*0.5- arBm[i].dD(csEl .vecY())*0.5)<0 ){
    // the beam is in the Y-range of the opening
    if(arBm[i] == bmTop || arBm[i] == bmBottom){
      // beam should not be split 
      reportNotice(T("Opening has too much overlap with beam. (Max 0.5 * beamheight.)"));
    }
    else{
      bmToSplitHor.append(arBm[i]);
    }
  }
  else { //Beam is outside opening
    if (dBm > 0) { //Beam is above the opening
      if ( (dBm < dClAbove || !bmClAbove.bIsValid()) ) {
        dClAbove = dBm;
        bmClAbove = arBm[i];
      }
    }
    else if (dBm < 0) { //Beam below the opening
      if ( (dBm > dClBelow || !bmClBelow.bIsValid()) ){
        dClBelow = dBm;
        bmClBelow = arBm[i];
      }
    }
  }
}

// ***
// Start creating beams.
// This part of the script creates the beams around the opening.
// ***
Beam bmResSplitVer;
Beam bmAbove;
Beam bmBelow;
Beam bmStLeft;
Beam bmStRight;

double dZoneZero = csEl.vecZ().dotProduct(ptInsert  - el.ptOrg());
Point3d ptAboveC = ptCenter+(dHeight/2+el.dBeamHeight()/2)*csEl.vecY()-(el.dBeamWidth()/2 + dZoneZero)*csEl.vecZ();//ptAboveC.vis();
Point3d ptBelowC = ptCenter-(dHeight/2+el.dBeamHeight()/2)*csEl.vecY()-(el.dBeamWidth()/2 + dZoneZero)*csEl.vecZ();//ptBelowC.vis();
Point3d ptLC = ptCenter-(dWidth/2+el.dBeamHeight()/2)*csEl.vecX()-(el.dBeamWidth()/2 + dZoneZero)*csEl.vecZ();//ptLC.vis();
Point3d ptRC = ptCenter+(dWidth/2+el.dBeamHeight()/2)*csEl.vecX()-(el.dBeamWidth()/2 + dZoneZero)*csEl.vecZ();//ptRC.vis();


// Check if the opening is on the right place and if the beamcodes are valid,
// before start creating beams. 

// opening is above element
if (! bmClAbove.bIsValid()){
  if(bmTop.bIsValid()){
    bmAbove = bmTop;
  }
  else{
    reportNotice(T("Beamcode is not valid 1."));
    return;
  }
}
// opening is in element and also far enough away from the closest beam above.
// create a new beam in the element. 
else if ( (abs(dClAbove) - dHeight*0.5 - el.dBeamHeight() - bmClAbove.dD(csEl.vecY())*0.5) > 0 ) {
  bmAbove.dbCreate(ptAboveC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
    dWidth, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
  bmAbove.setColor(32);
  bmAbove.assignToElementGroup(el,TRUE,0,'E');
  bmAbove.stretchDynamicTo(bmClLeft); 
  bmAbove.stretchDynamicTo(bmClRight);
  bmAbove.setBeamCode("DVS");
  _Map.setEntity("bmAbove",bmAbove);
  // set bmTop invalid. So the upper part of the beam.dbSplit will not be erased.
  bmTop = Beam();
}
else{
  // opening is in element, but too close to the beam above. No extra beam will be placed.
  // set bmAbove equal to bmClAbove. The generated studs will be streched to bmAbove.
  // the upper part of the beam.dbSplit will be erased from the database.
  bmAbove = bmClAbove;
}

// opening is below element.
if (! bmClBelow.bIsValid()){
  // check if beam bottom is valid
  if(bmBottom.bIsValid()){
    bmBelow = bmBottom;
  }
  else{
    reportNotice(T("Beamcode is not valid 2."));
    return;
  }
}
// opening is in element and also far enough away from the closest beam below.
// create a new beam in the element. 
else if (bmClBelow.bIsValid() && (abs(dClBelow) - dHeight*0.5 - el.dBeamHeight() - bmClBelow.dD(csEl.vecY())*0.5) > 0 ){
  bmBelow.dbCreate(ptBelowC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
   dWidth, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
  bmBelow.setColor(32);
  bmBelow.assignToElementGroup(el,TRUE,0,'E');
  bmBelow.stretchDynamicTo(bmClLeft);
  bmBelow.stretchDynamicTo(bmClRight);
  bmBelow.setBeamCode("DVS");
  _Map.setEntity("bmBelow",bmBelow);
  // set bmBottom invalid. So the lower part of the beam.dbSplit will not be erased.
  bmBottom = Beam();
}  
else{
  // opening is in element, but too close to the beam below. No extra beam will be placed.
  // set bmBelow equal to bmClBelow. The generated studs will be streched to bmBelow.
  // the lower part of the beam.dbSplit will be erased from the database.
  bmBelow = bmClBelow;
}

//Break out of TSL if opening is too close to the side of the element.
if ( !(bmClLeft.bIsValid() && bmClRight.bIsValid()) ){
 reportNotice("Opening is very close to side of the element. Please review!!");
 return;
}

if ( (abs(dClLeft) - dWidth*0.5 - el.dBeamHeight()*1.5) > 0 ) {
  bmStLeft.dbCreate(ptLC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
   dHeight/2,  el.dBeamHeight(), el.dBeamWidth(),0,0,0);
  bmStLeft.setColor(32);
  bmStLeft.assignToElementGroup(el,TRUE,0,'E');
  bmStLeft.stretchDynamicTo(bmAbove);
  bmStLeft.stretchDynamicTo(bmBelow);
  bmStLeft.setBeamCode("DVS");
  _Map.setEntity("bmStLeft",bmStLeft);
}

if ( (abs(dClRight) - dWidth*0.5 - el.dBeamHeight()*1.5) > 0 ){
  bmStRight.dbCreate(ptRC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
    dHeight/2, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
  bmStRight.setColor(32);
  bmStRight.assignToElementGroup(el,TRUE,0,'E');
  bmStRight.stretchDynamicTo(bmAbove);
  bmStRight.stretchDynamicTo(bmBelow);
  bmStRight.setBeamCode("DVS");
  _Map.setEntity("bmStRight",bmStRight);
}

for (int i=0;i<bmToSplitVer.length();i++) {
  bmResSplitVer = bmToSplitVer[i].dbSplit(ptCenter+dHeight*0.5*csEl.vecY(),ptCenter-dHeight*0.5*csEl.vecY());
  _Map.setEntity("bmToSplit", bmToSplitVer[i]);
  _Map.setEntity("bmSplitted", bmResSplitVer);
  if (bmBelow == bmClBelow || bmBelow == bmBottom){
    bmToSplitVer[i].dbErase();
  }
  else{
    bmToSplitVer[i].stretchDynamicTo(bmBelow);
  }
  if (bmAbove == bmClAbove || bmAbove == bmTop){
    bmResSplitVer.dbErase();
  }
  else{
    bmResSplitVer.stretchDynamicTo(bmAbove);
  }
}  

// ***
// End creating beams.
// ***

Display dpText(-1);
dpText.dimStyle(sDimStyle);
dpText.draw("PVC Ø"+dDiam, ptCenter + csEl.vecX() * (0.5 * dWidth + 2 * el.dBeamHeight()), csEl.vecX(), csEl.vecY(), 1, 1.5);
dpText.draw("L = "+int(dLength + U(0.5)), ptCenter + csEl.vecX() * (0.5 * dWidth + 2 * el.dBeamHeight()), csEl.vecX(), csEl.vecY(), 1, -1.5);

Map itemMapTube= Map();
itemMapTube.setString("OMSCHRIJVING", "PVC buis");
itemMapTube.setString("LENGTE", int(dLength + U(0.5)));
itemMapTube.setString("BREEDTE", "");
itemMapTube.setString("DIKTE","");
itemMapTube.setString("DIAMETER",dDiam);
itemMapTube.setString("AANTAL",1); 
itemMapTube.setString("MATERIAAL","PVC");
itemMapTube.setString("ARTIKELNUMMER",sArt);
ElemItem itemTube(1, T("PVC-BUIS"), ptInsert , el.vecZ(), itemMapTube);
itemTube.setShow(_kNo);
el.addTool(itemTube);

Display dp(-1);
//For debugging only
//Show beams and sheeting
Beam arBms[] = el.beam();
Sheet arShs[] = el.sheet(-1);
if(_bOnDebug){
  dp.color(32);
  for(int i=0;i<arBms.length();i++){
    dp.draw(Body(arBms[i].realBody()));
  }
  dp.color(5);
  for(int i=0;i<arShs.length();i++){
    dp.draw(Body(arShs[i].realBody()));
  }
}

//place elemtext for dimensioning
ElemText arElTxts[] = el.elemTexts();
ElemText arElTxtsNew[0];
for(int i=0;i<arElTxts.length();i++){
  if( arElTxts[i].idRef() == _ThisInst )continue;
  arElTxtsNew.append(arElTxts[i]);
}

Point3d arPtDim[0];
arPtDim.append(ptCenter + csEl.vecY() * 0.5 * dHeight + csEl.vecX() * 0.5 * dWidth);
arPtDim.append(ptCenter - csEl.vecY() * 0.5 * dHeight - csEl.vecX() * 0.5 * dWidth);
for(int i=0;i<arPtDim.length();i++){
  ElemText elTxtsSwDVS(arPtDim[i], csEl.vecZ(), "DVS");
  elTxtsSwDVS.setIdRef(_ThisInst);
  arElTxtsNew.append(elTxtsSwDVS);
}
el.setElemTexts(arElTxtsNew);

assignToElementGroup(el,TRUE,0,'E');













#End
#BeginThumbnail





#End
