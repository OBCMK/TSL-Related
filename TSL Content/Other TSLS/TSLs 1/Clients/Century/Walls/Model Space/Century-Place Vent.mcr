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

// Find among all the _Element entries the element which is closest to _Pt0.
// The _bOnElementListModified will be TRUE after wall-splitting-in-length, or integrate tsl as tooling to element.
if ( _bOnElementListModified && (_Element.length()>1) ){// at least 2 items in _Element array
	reportMessage("\n"+scriptName()+" bOnElementListModified value: "+_bOnElementListModified);
	// now find closest among these elements, for that project the point into the XY plane of each element
	int nIndexWinner = -1;
	double dDistWinner;
	for (int e=0; e<_Element.length(); e++) {
		Element elE = _Element[e];
		CoordSys csElE = elE.coordSys(_Pt0);
		Point3d ptE = csElE.ptOrg(); // project point into XY plane of elE
		PlaneProfile ppEn = PlaneProfile(elE.plEnvelope());
		// but if point is not inside the envelope, find the closest point on the envelope
		if (ppEn.pointInProfile(ptE)!=_kPointInProfile) ptE = ppEn.closestPointTo(ptE);
		double dDistE = Vector3d(ptE-_Pt0).length();
		if (nIndexWinner==-1 || dDistE<=dDistWinner) {
			nIndexWinner = e;
			dDistWinner = dDistE;
		}
	}
	if (nIndexWinner>0) { // the new winner is has not index 0 (or -1)
		Element elNew = _Element[nIndexWinner];
		Element elOld = _Element[0];
		reportMessage("\n"+scriptName()+" moved from "+elOld.number()+ " to "+elNew.number());
		_Element[0] = elNew; // overwrite 0 entry will replace the existing reference to elem0
	}
}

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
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
7H`*7)]3244`%*GWU^M)2I]]?K3`__]D`
`






#End
