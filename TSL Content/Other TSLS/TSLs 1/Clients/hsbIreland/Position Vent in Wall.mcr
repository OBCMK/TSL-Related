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
* Revised: Mick Kelly 060202
* Change: Dim line has been removed and height of vent has been added as text above the vent.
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
//Point3d arPnts[0];
//points to dimension
//Point3d ptDim1 = ptInsert - csEl.vecY() * csEl.vecY().dotProduct(ptInsert - csEl.ptOrg());
//Point3d ptDim2 = ptDim1 + csEl.vecY() * dHeight;
//add them to the array
//arPnts.append(ptDim1);
//arPnts.append(ptDim2);
//Define the dimline
//DimLine dLine(ptInsert + csEl.vecX() * (0.5 * dVentW + U(200, 8)), csEl.vecY(), -csEl.vecX());
//Dim dim(dLine, arPnts,"<>","<>",_kDimDelta);
//dp.dimStyle(sDimStyle);
//dp.elemZone(el, 0, 'D');
//dp.draw(dim);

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
dp.draw(str,_Pt0,csEl.vecX(), csEl.vecY(),0,9);
dp.draw("Ho "+str1,_Pt0,csEl.vecX(), csEl.vecY(),0,6);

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
.0`4`%`!0`4`%`!0`_]D`
`

#End
