#Version 8
#BeginDescription
Last modified by: 
Alberto Jena (aj@hsb-cad.com)
05.08.2010  -  version 2.2




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 2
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
* Modify by: Alberto Jena (aj@hsb-cad.com)
* date: 01.04.2009
* version 2.0: Release Version for UK Content 
*
* Modify by: Alberto Jena (aj@hsb-cad.com)
* date: 00.06.2009
* version 2.1: 	Add Beam Properties (Name.. Label.. Material), 
*				Y/N to create beams as a module
*				Add the code to be able to run from the palette
*
* Modify by: Alberto Jena (aj@hsb-cad.com)
* date: 05.08.2010
* version 2.2: 	Set the Beam Type to Vents and the name and information is defaulted to Vent. 
*The fixed Vent option gives the studs defaulted to Stud.
*/

Unit(1,"mm"); // script uses mm

String sArNY[] = {T("No"), T("Yes")};
int arNNY[]={FALSE, TRUE};

// ***
// Create properties.
// This part of the scriptcreates the properties which can be changed by the user.
// These properties are visible in the OPM.
// ***

PropDouble dHeight(0,U(1250, 50), T("Height to underside of top timber"));
PropDouble dVentW(1,U(150,6),T("Width of vent"));
PropDouble dVentH(2,U(150,6),T("Height of vent"));

PropString sName(0,"VENT", "Name");
sName.setDescription("");

PropString sMaterial(1,"","Material");
sMaterial.setDescription("");

PropString sGrade(2,"","Grade");
sGrade.setDescription("");

PropString sInformation(3,"VENT","Information");
sInformation.setDescription("");

PropString sLabel(4,"","Label");
sLabel.setDescription("");

PropString sSublabel(5,"","Sublabel");
sSublabel.setDescription("");

PropString sSublabel2(6,"","Sublabel 2");
sSublabel2.setDescription("");


PropString sModule(7, sArNY, T("Create Vent as a Module"));
sModule.setDescription("");

PropString sFixed(8,sArNY,T("Fixed vent"));

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString sTurn(9,arSTurn,T("Turning direction"));


PropString sOShoot(10,sArNY,T("Overshoot"));


PropString sVacuum(11,sArNY,T("Vacuum"));


String arDimStyle[] = {"100mm","60mm","20mm","hsblayout"};

PropString sDimStyle(12,_DimStyles,T("Dimension style"));

PropString sDispRep(13,"",T("Display Representation"));
//  ***
//  End of properties. 
//  ***

// Load the values from the catalog
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

int nModule = arNNY[sArNY.find(sModule,0)];
int nFixed = arNNY[sArNY.find(sFixed,0)];
int nTurn = arNTurn[arSTurn.find(sTurn,0)];
int nOShoot = arNNY[sArNY.find(sOShoot,0)];
int nVacuum = arNNY[sArNY.find(sVacuum,0)];

// ***
// Start insert
// This code is executed when the TSL is inserted.
// ***
if (_bOnInsert) {
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
	
	
  _Element.append(getElement(T("Select an element")));
  _Pt0 = getPoint(T("Select a position"));

  //return;
}
// ***
// End insert.
// ***

if (_Element.length() == 0) { eraseInstance(); return; }

int bVentOnSheetJoint = FALSE;

String sModuleName="Vent"+_ThisInst.handle();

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
	bmAbove.setType(_kSFVent);
	bmAbove.setName(sName);
	bmAbove.setMaterial(sMaterial);
	bmAbove.setGrade(sGrade);
	bmAbove.setInformation(sInformation);
	bmAbove.setLabel(sLabel);
	bmAbove.setSubLabel(sSublabel);
	bmAbove.setSubLabel2(sSublabel2);
	if (nModule) bmAbove.setModule(sModuleName);
    bmAbove.assignToElementGroup(el,TRUE,0,'E');
    bmAbove.stretchDynamicTo(bmClLeft); 
    bmAbove.stretchDynamicTo(bmClRight);
    bmAbove.setHsbId(139);
    bmAbove.setBeamCode("VENT;;0;;;;;;NO;;VENT;VENT;");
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
bmBelow.setType(_kSFVent);
	bmBelow.setName(sName);
	bmBelow.setMaterial(sMaterial);
	bmBelow.setGrade(sGrade);
	bmBelow.setInformation(sInformation);
	bmBelow.setLabel(sLabel);
	bmBelow.setSubLabel(sSublabel);
	bmBelow.setSubLabel2(sSublabel2);
	if (nModule) bmBelow.setModule(sModuleName);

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
bmStLeft.setType(_kSFVent);

	bmStLeft.setName(sName);
	bmStLeft.setMaterial(sMaterial);
	bmStLeft.setGrade(sGrade);
	bmStLeft.setInformation(sInformation);
	bmStLeft.setLabel(sLabel);
	bmStLeft.setSubLabel(sSublabel);
	bmStLeft.setSubLabel2(sSublabel2);
	if (nModule) bmStLeft.setModule(sModuleName);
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
bmStRight.setType(_kSFVent);
	bmStRight.setName(sName);
	bmStRight.setMaterial(sMaterial);
	bmStRight.setGrade(sGrade);
	bmStRight.setInformation(sInformation);
	bmStRight.setLabel(sLabel);
	bmStRight.setSubLabel(sSublabel);
	bmStRight.setSubLabel2(sSublabel2);
	if (nModule) bmStRight.setModule(sModuleName);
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
bmStLeft.setType(_kStud);
	bmStLeft.setName("STUD");
	bmStLeft.setMaterial(sMaterial);
	bmStLeft.setGrade(sGrade);
	bmStLeft.setInformation("STUD");
	bmStLeft.setLabel(sLabel);
	bmStLeft.setSubLabel(sSublabel);
	bmStLeft.setSubLabel2(sSublabel2);
	if (nModule) bmStLeft.setModule(sModuleName);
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
bmStRight.setType(_kStud);
	bmStRight.setName("STUD");
	bmStRight.setMaterial(sMaterial);
	bmStRight.setGrade(sGrade);
	bmStRight.setInformation("STUD");
	bmStRight.setLabel(sLabel);
	bmStRight.setSubLabel(sSublabel);
	bmStRight.setSubLabel2(sSublabel2);
	if (nModule) bmStRight.setModule(sModuleName);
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
bmAbove.setType(_kSFVent);
	bmAbove.setName(sName);
	bmAbove.setMaterial(sMaterial);
	bmAbove.setGrade(sGrade);
	bmAbove.setInformation(sInformation);
	bmAbove.setLabel(sLabel);
	bmAbove.setSubLabel(sSublabel);
	bmAbove.setSubLabel2(sSublabel2);
	if (nModule) bmAbove.setModule(sModuleName);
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
bmBelow.setType(_kSFVent);
	bmBelow.setName(sName);
	bmBelow.setMaterial(sMaterial);
	bmBelow.setGrade(sGrade);
	bmBelow.setInformation(sInformation);
	bmBelow.setLabel(sLabel);
	bmBelow.setSubLabel(sSublabel);
	bmBelow.setSubLabel2(sSublabel2);
	if (nModule) bmBelow.setModule(sModuleName);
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
C!1110`4444`%%%%`!1110`4444`%*GWU^M)2I]]?K3`__]E1
`




#End
