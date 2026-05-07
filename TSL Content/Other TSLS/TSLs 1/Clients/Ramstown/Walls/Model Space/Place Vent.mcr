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
* Revised: Anno Sportel 040624
* Change:  First revision
*
* Revised: Anno Sportel 040624
* Change: Add dimension
*
* Revised: Anno Sportel 040624
* Change: Place vent next to closest stud 
*
* Revised: Anno Sportel 040624
* Change: Add option to create a fixed vent 
*
* Revised: Anno Sportel 050417
* Change: Split sheeting if FIXED vent is placed on a sheet joint.
*
* Revised: Anno Sportel 050422
* Change: Do not mill the sheeting if vent is placed on sheet joint.
*
*/

Unit(1,"mm"); // script uses mm

// ***
// Create properties.
// This part of the scriptcreates the properties which can be changed by the user.
// These properties are visible in the OPM.
// ***
PropDouble dHeight(0,U(1250, 50), T("Height to underside of top timber"));
PropDouble dVentW(1,U(150,6),T("Width of vent"));
PropDouble dVentH(2,U(150,6),T("Height of vent"));

String arSFixed[]= {T("No"),T("Yes")};
int arNFixed[]={FALSE, TRUE};
PropString sFixed(0,arSFixed,T("Fixed vent"));
int nFixed = arNFixed[arSFixed.find(sFixed,0)];

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString sTurn(1,arSTurn,T("Turning direction"));
int nTurn = arNTurn[arSTurn.find(sTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={FALSE, TRUE};
PropString sOShoot(2,arSOShoot,T("Overshoot"));
int nOShoot = arNOShoot[arSOShoot.find(sOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={FALSE, TRUE};
PropString sVacuum(3,arSVacuum,T("Vacuum"));
int nVacuum = arNVacuum[arSVacuum.find(sVacuum,0)];

String arDimStyle[] = {"100mm","60mm","20mm","hsblayout"};
PropString sDimStyle(4,arDimStyle,T("Dimstyle"));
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
  //return;
}
// ***
// End insert.
// ***

if (_Element.length() == 0) { eraseInstance(); return; }

int bVentOnSheetJoint = FALSE;

//Clear _Map.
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
if(_Map.hasInt("bVentOnSheetJoint")){
  bVentOnSheetJoint = TRUE;
}
_Map = Map();

if( bVentOnSheetJoint ){
  _Map.setInt("bVentOnSheetJoint", TRUE);
}

CoordSys csEl = _Element[0].coordSys();
assignToElementGroup(_Element[0],TRUE,0,'E');

//Calculate _Pt0.
Line ln(csEl.ptOrg(), csEl.vecX());
_Pt0 = ln.closestPointTo(_Pt0);
_Pt0 = _Pt0 + csEl.vecY() * (dHeight - 0.5 * dVentH);
//_Pt0.vis();

Element el = _Element[0];
Beam arBm[] = el.beam();

// Select vertical beams of the element and put them in an array.
Beam arBmVer[0];
Beam arBmHor[0];
for (int i=0;i<arBm.length();i++) {
  if ( (arBm[i].vecX()).isPerpendicularTo(csEl .vecX()) ) {
    //put all beams perpendicular to the X-axis of the element in an array. 
    arBmVer.append(arBm[i]);
  }
  else if ( (arBm[i].vecX()).isPerpendicularTo(csEl .vecY()) ) {
    //put all beams perpendicular to the Y-axis of the element in an array.
    arBmHor.append(arBm[i]);
  }
}

// ***
// Start find beams in and closest to the opening.
// Step through the vertical beams of the element.
// When the beam crosses the opening; add it to the array of beams that need to be split.
// When the does not cross the opening, check if it is the closest beam on the left or right side of the opening.
// ***
Beam bmClLeft;
Beam bmClRight;
Beam bmToSplitVer[0];
double dClLeft;
double dClRight;

for (int i=0;i<arBmVer.length();i++) {
   // check the endpoints of the beam in cs.vecY direction that they are on the opposite side
   // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = arBmVer[i].ptRef() + arBmVer[i].dLMin()*arBmVer[i].vecX();
  Point3d ptMaxBm = arBmVer[i].ptRef() + arBmVer[i].dLMax()*arBmVer[i].vecX();
  double dBYMin = csEl .vecY().dotProduct(ptMinBm -_Pt0);
  double dBYMax = csEl .vecY().dotProduct(ptMaxBm -_Pt0);
  if ( dBYMin*dBYMax>0 ) {
    continue;
  }

  double dBm = csEl .vecX().dotProduct(arBmVer[i].ptCen()-_Pt0);
  // Check if beam is in opening. If < 0 Then beam is in opening
  if ( (abs(dBm) - dVentW/2- arBmVer[i].dD(csEl .vecX())/2)<0 ){
    // the beam is in the X-range of the opening
    bmToSplitVer.append(arBmVer[i]);
  }
  else { //Beam is outside opening
    if (dBm < 0 ) { //Beam is on left side of opening
      if (dBm > dClLeft || !bmClLeft.bIsValid()) {
        dClLeft = dBm;
        bmClLeft = arBmVer[i];
      }
    }
    else if (dBm > 0) { //Beam is on right side of opening
      if (dBm < dClRight || !bmClRight.bIsValid()) {
        dClRight = dBm;
        bmClRight = arBmVer[i];
      }
    }
  }
}
Point3d ptInsert = _Pt0;
if( !nFixed ){ //Recalculate insert point if vent is NOT fixed.
  if(abs(dClLeft) < abs(dClRight)){
    ptInsert = _Pt0 - csEl.vecX() * ( abs(dClLeft) - 0.5 * (bmClLeft.dW() + dVentW) );
  }
  else{
    ptInsert = _Pt0 + csEl.vecX() * ( abs(dClRight) - 0.5 * (bmClRight.dW() + dVentW) );
  }
  dClLeft = csEl .vecX().dotProduct(bmClLeft.ptCen()-ptInsert);
  dClRight = csEl .vecX().dotProduct(bmClRight.ptCen()-ptInsert);
}

_Pt0.vis(1);
ptInsert.vis();
//Corner points of opening on the front side of zone 0.
Point3d ptUppL = ptInsert - dVentW/2*csEl.vecX() + dVentH/2*csEl.vecY(); //ptUppL.vis();
Point3d ptUppR = ptInsert + dVentW/2*csEl.vecX() + dVentH/2*csEl.vecY(); //ptUppR.vis();
Point3d ptLowL = ptInsert - dVentW/2*csEl.vecX() - dVentH/2*csEl.vecY(); //ptLowL.vis();
Point3d ptLowR = ptInsert + dVentW/2*csEl.vecX() - dVentH/2*csEl.vecY(); //ptLowR.vis();

//Create poly line of opening
PLine pl(csEl.vecZ());
pl.addVertex(ptUppR);
pl.addVertex(ptUppL);
pl.addVertex(ptLowL);
pl.addVertex(ptLowR);
pl.close();
pl.vis();

//uncomment next line while debugging.
//return;

//Mill the sheeting.
for(int i = -5; i < 5; i++){
  if (i == 0)continue;
  Sheet shInZone[] = el.sheet(i);
  if(shInZone.length() == 0)continue;

  Body bdCut(pl,U(1000) * csEl.vecZ(),0);
  int nNrOfSheetsInvolved = 0;
  Sheet arShCut[0];
  for(int j=0;j<shInZone.length();j++){
    Body bdTmp = bdCut;
    if( bdTmp.intersectWith(Body(shInZone[j].realBody())) ){
        nNrOfSheetsInvolved++;
        arShCut.append(shInZone[j]);
    }
  }
  
  if(nNrOfSheetsInvolved > 1){
    Sheet arShToBeJoined[0];
    for(int j=0;j<arShCut.length();j++){
      Sheet sh = arShCut[j];
      PlaneProfile ppSheet = sh.profShape(); ppSheet.vis(5);
      if(ppSheet.pointInProfile(ptUppL) == _kPointInProfile){
        Sheet arShSplitted[] = sh.dbSplit(Plane(ptUppL - csEl.vecX() * 0.5 * el.dBeamHeight(), csEl.vecX()),0);
        arShSplitted.append(sh);
        for(int k=0;k<arShSplitted.length();k++){
          double dSide = csEl.vecX().dotProduct(arShSplitted[k].ptCen() - ptUppL);Body bdT = arShSplitted[k].realBody();bdT.vis(4);
          if(dSide > 0){
            arShToBeJoined.append(arShSplitted[k]);
          }
        }
      }
      else if(ppSheet.pointInProfile(ptUppR) == _kPointInProfile){
        Sheet arShSplitted[] = sh.dbSplit(Plane(ptUppR + csEl.vecX() * 0.5 * el.dBeamHeight(), csEl.vecX()),0);
        arShSplitted.append(sh);
        for(int k=0;k<arShSplitted.length();k++){
          double dSide = csEl.vecX().dotProduct(arShSplitted[k].ptCen() - ptUppR);Body bdT = arShSplitted[k].realBody();bdT.vis(6);
          if(dSide < 0){
            arShToBeJoined.append(arShSplitted[k]);
          }
        }

      }
      else{
        reportError("Something is wrong with the splitting of the sheeting!\nContact hsbSOFT N.V.: as@hsb-cad.com.");
      }
    }
    Sheet shSplit;
    if(arShToBeJoined.length() > 0){
      shSplit = arShToBeJoined[0];
    }
    for(int j=0;j<(arShToBeJoined.length()-1);j++){
      shSplit.dbJoin(arShToBeJoined[j+1]);
    }
    Sheet arShSndSplit[] = shSplit.dbSplit(Plane(ptInsert, csEl.vecY()),dVentH);
    _Map.setInt("bVentOnSheetJoint", TRUE);
  }
  else{
    if( !bVentOnSheetJoint ){
      ElemMill elMill(i, pl, el.zone(i).dH(), nToolingIndex, _kLeft, nTurn, nOShoot);
      elMill.setVacuum(nVacuum);
      el.addTool(elMill);
      SolidSubtract ss(bdCut);
      int nSheets = ss.addMeToGenBeamsIntersect(shInZone);
    }
  }
}

//Place cross in opening
PLine plCross1(csEl.vecZ());
plCross1.addVertex(ptUppL);
plCross1.addVertex(ptLowR);
PLine plCross2(csEl.vecZ());
plCross2.addVertex(ptUppR);
plCross2.addVertex(ptLowL);

Display dp(-1);
dp.color(3);
dp.draw(pl);
dp.draw(plCross1);
dp.draw(plCross2);

// ***
// Start find beams in and closest to the opening.
// Step through the horzontal beams of the element.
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

for (int i=0;i<arBmHor.length();i++) {
  dBmMinMax = csEl.vecY().dotProduct(arBmHor[i].ptCen()-csEl.ptOrg());
  
  if( (dBmMinMax < dBmMin) || (!bmBottom.bIsValid()) ){
    dBmMin = dBmMinMax;
    bmBottom = arBmHor[i];
  }
  else if( (dBmMinMax > dBmMax) || (!bmTop.bIsValid()) ){
    dBmMax = dBmMinMax;
    bmTop = arBmHor[i];
  }

  // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
  // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = arBmHor[i].ptRef() + arBmHor[i].dLMin()*arBmHor[i].vecX();
  Point3d ptMaxBm = arBmHor[i].ptRef() + arBmHor[i].dLMax()*arBmHor[i].vecX();
  double dBXMin = csEl .vecX().dotProduct(ptMinBm -ptInsert);
  double dBXMax = csEl .vecX().dotProduct(ptMaxBm -ptInsert);
  if ( dBXMin*dBXMax>0 ) {
    continue;
  }

  double dBm = csEl .vecY().dotProduct(arBmHor[i].ptCen()-ptInsert);
  // Check if beam is in opening. If < 0 Then beam is in opening
  if ( (abs(dBm ) - dVentH*0.5- arBmHor[i].dD(csEl .vecY())*0.5)<0 ){
    // the beam is in the Y-range of the opening
    if(arBmHor[i] == bmTop || arBmHor[i] == bmBottom){
      // beam should not be split 
      reportNotice(T("Opening has too much overlap with beam. (Max 0.5 * beamheight.)"));
    }
    else{
      bmToSplitHor.append(arBmHor[i]);
    }
  }
  else { //Beam is outside opening
    if (dBm > 0) { //Beam is above the opening
      if ( (dBm < dClAbove || !bmClAbove.bIsValid()) ) {
        dClAbove = dBm;
        bmClAbove = arBmHor[i];
      }
    }
    else if (dBm < 0) { //Beam below the opening
      if ( (dBm > dClBelow || !bmClBelow.bIsValid()) ){
        dClBelow = dBm;
        bmClBelow = arBmHor[i];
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

Point3d ptAboveC = ptInsert+(dVentH/2+el.dBeamHeight()/2)*csEl.vecY()-el.dBeamWidth()/2*csEl.vecZ();//ptAboveC.vis();
Point3d ptBelowC = ptInsert-(dVentH/2+el.dBeamHeight()/2)*csEl.vecY()-el.dBeamWidth()/2*csEl.vecZ();//ptBelowC.vis();
Point3d ptLC = ptInsert-(dVentW/2+el.dBeamHeight()/2)*csEl.vecX()-el.dBeamWidth()/2*csEl.vecZ();//ptLC.vis();
Point3d ptRC = ptInsert+(dVentW/2+el.dBeamHeight()/2)*csEl.vecX()-el.dBeamWidth()/2*csEl.vecZ();//ptRC.vis();


// Check if the opening is on the right place and if the beamcodes are valid,
// before start creating beams. 

// Break out of TSL if opening is too close to the side of the element.
if ( !(bmClLeft.bIsValid() && bmClRight.bIsValid()) ){
  return;
}

if( !nFixed ){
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
  else if ( (abs(dClAbove) - dVentH*0.5 - el.dBeamHeight() - bmClAbove.dD(csEl.vecY())*0.5) > 0 ) {
    bmAbove.dbCreate(ptAboveC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
      dVentW, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmAbove.setColor(32);
    bmAbove.assignToElementGroup(el,TRUE,0,'E');
    bmAbove.stretchDynamicTo(bmClLeft); 
    bmAbove.stretchDynamicTo(bmClRight);
    bmAbove.setHsbId(139);
    bmAbove.setBeamCode("Vent;;0;;;;;;NO;;Vent;Vent;");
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
  else if (bmClBelow.bIsValid() && (abs(dClBelow) - dVentH*0.5 - el.dBeamHeight() - bmClBelow.dD(csEl.vecY())*0.5) > 0 ){
   bmBelow.dbCreate(ptBelowC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
      dVentW, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmBelow.setColor(32);
    bmBelow.assignToElementGroup(el,TRUE,0,'E');
    bmBelow.stretchDynamicTo(bmClLeft);
    bmBelow.stretchDynamicTo(bmClRight);
    bmBelow.setHsbId(139);
    bmBelow.setBeamCode("Vent;;0;;;;;;NO;;Vent;Vent;");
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

  if ( (abs(dClLeft) - dVentW*0.5 - el.dBeamHeight()*1.5) > 0 ) {
    bmStLeft.dbCreate(ptLC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
     dVentH/2,  el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmStLeft.setColor(32);
    bmStLeft.assignToElementGroup(el,TRUE,0,'E');
    bmStLeft.stretchDynamicTo(bmAbove);
    bmStLeft.stretchDynamicTo(bmBelow);
    bmStLeft.setHsbId(139);
    bmStLeft.setBeamCode("Vent;;0;;;;;;NO;;Vent;Vent;");
    _Map.setEntity("bmStLeft",bmStLeft);
  }

  if ( (abs(dClRight) - dVentW*0.5 - el.dBeamHeight()*1.5) > 0 ){
    bmStRight.dbCreate(ptRC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
      dVentH/2, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmStRight.setColor(32);
    bmStRight.assignToElementGroup(el,TRUE,0,'E');
    bmStRight.stretchDynamicTo(bmAbove);
    bmStRight.stretchDynamicTo(bmBelow);
    bmStRight.setHsbId(139);
    bmStRight.setBeamCode("Vent;;0;;;;;;NO;;Vent;Vent;");
    _Map.setEntity("bmStRight",bmStRight);
  }

  for (int i=0;i<bmToSplitVer.length();i++) {
    bmResSplitVer = bmToSplitVer[i].dbSplit(ptInsert+dVentH*0.5*csEl.vecY(),ptInsert-dVentH*0.5*csEl.vecY());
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
}
else{
  if ( (abs(dClLeft) - dVentW*0.5 - el.dBeamHeight()*1.5) > 0 ) {
    bmStLeft.dbCreate(ptLC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
     dVentH/2,  el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmStLeft.setColor(32);
    bmStLeft.assignToElementGroup(el,TRUE,0,'E');
    bmStLeft.stretchDynamicTo(bmClAbove);
    bmStLeft.stretchDynamicTo(bmClBelow);
    bmClLeft = bmStLeft;
    bmStLeft.setHsbId(114);
    _Map.setEntity("bmStLeft",bmStLeft);
  }

  if ( (abs(dClRight) - dVentW*0.5 - el.dBeamHeight()*1.5) > 0 ){
    bmStRight.dbCreate(ptRC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
      dVentH/2, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmStRight.setColor(32);
    bmStRight.assignToElementGroup(el,TRUE,0,'E');
    bmStRight.stretchDynamicTo(bmClAbove);
    bmStRight.stretchDynamicTo(bmClBelow);
    bmClRight = bmStRight;
 bmStRight.setHsbId(114);
    _Map.setEntity("bmStRight",bmStRight);
  }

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
  else if ( (abs(dClAbove) - dVentH*0.5 - el.dBeamHeight() - bmClAbove.dD(csEl.vecY())*0.5) > 0 ) {
    bmAbove.dbCreate(ptAboveC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
      dVentW, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmAbove.setColor(32);
    bmAbove.assignToElementGroup(el,TRUE,0,'E');
    bmAbove.stretchDynamicTo(bmClLeft); 
    bmAbove.stretchDynamicTo(bmClRight);
    bmAbove.setHsbId(139);
    bmAbove.setBeamCode("Vent;;0;;;;;;NO;;Vent;Vent;");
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
  else if (bmClBelow.bIsValid() && (abs(dClBelow) - dVentH*0.5 - el.dBeamHeight() - bmClBelow.dD(csEl.vecY())*0.5) > 0 ){
   bmBelow.dbCreate(ptBelowC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
      dVentW, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmBelow.setColor(32);
    bmBelow.assignToElementGroup(el,TRUE,0,'E');
    bmBelow.stretchDynamicTo(bmClLeft);
    bmBelow.stretchDynamicTo(bmClRight);
    bmBelow.setHsbId(139);
    bmBelow.setBeamCode("Vent;;0;;;;;;NO;;Vent;Vent;");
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
  for (int i=0;i<bmToSplitVer.length();i++) {
    bmToSplitVer[i].dbErase();
  }  
}
// ***
// End creating beams.
// ***

//For debugging only
//Show beams and sheeting
Beam arBms[] = el.beam();
Sheet arShs[] = el.sheet();
if(_bOnDebug){
  dp.color(32);
  for(int i=0;i<arBms.length();i++){
    dp.draw(Body(arBms[i].realBody()));
  }
  dp.color(3);
  for(int i=0;i<arShs.length();i++){
    dp.draw(Body(arShs[i].realBody()));
  }
}


//Add dimlines
//Array of points to dimension
Point3d arPnts[0];
//points to dimension
Point3d ptDim1 = ptInsert - csEl.vecY() * csEl.vecY().dotProduct(ptInsert - csEl.ptOrg());
Point3d ptDim2 = ptDim1 + csEl.vecY() * dHeight;
//add them to the array
arPnts.append(ptDim1);
arPnts.append(ptDim2);
//Define the dimline
DimLine dLine(ptInsert + csEl.vecX() * (0.5 * dVentW + U(200, 8)), csEl.vecY(), -csEl.vecX());
Dim dim(dLine, arPnts,"<>","<>",_kDimDelta);
dp.dimStyle(sDimStyle);
dp.elemZone(el, 0, 'D');
dp.draw(dim);

//Display dp(-1);
dp.dimStyle("60mm");
String str = ("Vent");
String str1 = (dHeight);
String str2 = (dVentW);
String str3 = (dVentH);
//String str = scriptName();
Point3d pt = _Pt0;
Vector3d vecRead = csEl.vecX();
Vector3d vecUp = csEl.vecZ();
dp.draw(str, pt, vecRead, - vecUp, 0,-3 );
dp.draw(str1, pt, vecRead, - vecUp, 0,-6 );
//dp.draw(str,_Pt0,- csEl.vecX(), csEl.vecZ(),0,3);

assignToElementGroup(el,TRUE,0,'I');




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
J`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``/_9
`

#End
