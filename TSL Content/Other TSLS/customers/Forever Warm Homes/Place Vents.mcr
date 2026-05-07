#Version 7
#BeginDescription
* Version 1.05 *** 16-11-2004 *** mk@hsb-cad.com
Nailing removed from Vent
* Version 1.04 *** 3-11-2004 *** mk@hsb-cad.com
* hsbID set to 139 as per all other Vents.
* Version 1.03 *** 24-06-2004 *** as@hsb-cad.com
* Add option to create a fixed vent..
* Version 1.02 *** 24-06-2004 *** as@hsb-cad.com
* Place vent next to closest stud.
* Version 1.01 *** 24-06-2004 *** as@hsb-cad.com
* Add dimension.
* Version 1.00 *** 24-06-2004 *** as@hsb-cad.com
* Initial version



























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
int arNFixed[]={_kNo, _kYes};
PropString sFixed(0,arSFixed,T("Fixed vent"));
int nFixed = arNFixed[arSFixed.find(sFixed,0)];

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString sTurn(1,arSTurn,T("Turning direction"));
int nTurn = arNTurn[arSTurn.find(sTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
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
  return;
}
// ***
// End insert.
// ***

if (_Element.length() == 0) { eraseInstance(); return; }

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
_Map = Map();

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

//Mill the sheeting.
for(int i = -5; i < 5; i++){
  if (i == 0)continue;
  Sheet shInZone[] = el.sheet(i);
  if(shInZone.length() == 0)continue;
  ElemMill elMill(i, pl, el.zone(i).dH(), nToolingIndex, _kLeft, nTurn, nOShoot);
  elMill.setVacuum(nVacuum);
  el.addTool(elMill);
  SolidSubtract ss(Body(pl,U(1000, 40) * csEl.vecZ(),0));
  int nSheets = ss.addMeToGenBeamsIntersect(shInZone);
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

 //Break out of TSL if opening is too close to the side of the element.
if ( !(bmClLeft.bIsValid() && bmClRight.bIsValid()) ){
 reportNotice("Vent is very close to Opening. Please review!!");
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
//bmAbove.setBeamCode("Vent;;0;;NO;NO;;;NO;;Vent;Vent;");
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
    // set bmBelow equal to bmClBeow. The generated studs will be streched to bmBelow.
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
DimLine dLine(ptInsert + csEl.vecX() * (0.5 * dVentW + U(-10, 5)), csEl.vecY(), -csEl.vecX());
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

assignToElementGroup(el,TRUE,1,'I');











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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!:P.8*`"@!*"NGS?Z"T$B4
M%0^)"T$A0`4`%`!0`4#3:V$H'S/^D@H"Z[?F%`:>?Y_Y!0%EW_,*`Y7_`$T+
M0)IK<*!!0`4`%`!0`4`%`!0`4`%`!0`4#04""@!*!M;"T""@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`2@K[*]7^@M!(E!4?B7J%`67?[_P"F%`<K_IA0)IK<
M6@04`%`!0`4`%`!0`4`%`TVMA*!\S_I(*`NNW]?B%`M+_P!/_(6@';H)0%G>
MW_!%H!IK<*!!0`4`%`!0`4`%`!0`E!3V7I^K%H)"@`H`*`"@`H`*`"@`H`*`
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
1SG%)7188`8Q45(I;&:DP_]D2
`









#End
