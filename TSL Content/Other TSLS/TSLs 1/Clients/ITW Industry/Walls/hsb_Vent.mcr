#Version 8
#BeginDescription





































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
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
* Revised: Thorsten Huck 061109
* Version 1.0
* Change: pline for no insulation area published 
*
* Revised: Alberto Jena 080124
* Version 1.1
* Change: Top and Front View and DispRep 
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

PropString sDimStyle(4,_DimStyles,T("Dimension style"));

PropString sDispRep(5,"",T("Display Representation"));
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

//_Pt0.vis(1);
//ptInsert.vis();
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
//pl.vis();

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


PLine plOut=el.plOutlineWall();
Point3d ptAround[]=plOut.vertexPoints(TRUE);
Line lnOrigin(el.ptOrg(), -el.vecZ());
ptAround=lnOrigin.projectPoints(ptAround);
ptAround=lnOrigin.orderPoints(ptAround);
double dWidth=(ptAround[0]-ptAround[ptAround.length()-1]).length();
Plane plFront (ptAround[0], el.vecZ());


//Place cross in opening
PLine plCross1(csEl.vecZ());
plCross1.addVertex(ptUppL.projectPoint(plFront, 0));
plCross1.addVertex(ptLowR.projectPoint(plFront, 0));
PLine plCross2(csEl.vecZ());
plCross2.addVertex(ptUppR.projectPoint(plFront, 0));
plCross2.addVertex(ptLowL.projectPoint(plFront, 0));

Display dp(-1);
dp.color(3);
if (sDispRep!="")
	dp.showInDispRep(sDispRep);
	
PLine plDisplay=pl;
plDisplay.projectPointsToPlane(plFront, el.vecZ());
dp.draw(plDisplay);
dp.draw(plCross1);
dp.draw(plCross2);

el.ptOrg().vis();
//ptLowR.vis();
//Display for top view
PLine plY(csEl.vecZ());
plY.addVertex(ptLowR.projectPoint(plFront, 0));
plY.addVertex(ptLowL.projectPoint(plFront, 0));
plY.addVertex(ptLowL-csEl.vecZ()*U(abs(el.dPosZOutlineBack())));
plY.addVertex(ptLowR-csEl.vecZ()*U(abs(el.dPosZOutlineBack())));
plY.close();


PLine plCrossY1(csEl.vecY());
plCrossY1.addVertex(ptLowR.projectPoint(plFront, 0));
plCrossY1.addVertex(ptLowL-csEl.vecZ()*U(abs(el.dPosZOutlineBack())));
PLine plCrossY2(csEl.vecY());
plCrossY2.addVertex(ptLowL.projectPoint(plFront, 0));
plCrossY2.addVertex(ptLowR-csEl.vecZ()*U(abs(el.dPosZOutlineBack())));

dp.draw(plCrossY1);
dp.draw(plCrossY2);
dp.draw(plY);


dp.dimStyle(sDimStyle);
String str = ("Vent");
Point3d pt = ptLowL-csEl.vecZ()*U(abs(el.dPosZOutlineBack()));
Vector3d vecRead = csEl.vecX();
Vector3d vecUp = csEl.vecZ();
dp.draw(str, pt, vecRead, - vecUp, 1, 2 );


// publish pl to map Thorsten Huck 061109
_Map.setPLine("noinsulation", pl);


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

/*
//Display dp(-1);
dp.dimStyle(sDimStyle);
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
*/
assignToElementGroup(el,TRUE,0,'I');















#End
#BeginThumbnail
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
?`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__V2B@
`

#End
