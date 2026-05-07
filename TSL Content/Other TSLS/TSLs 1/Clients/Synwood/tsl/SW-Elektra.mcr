#Version 7
#BeginDescription








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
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
* Revised: Anno Sportel 041026 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 060126 (v1.1)
* Change: Change article numbers, color electric cord
*
* Revised: Anno Sportel 060223 (v1.2)
* Change: Change article numbers
* 
* Revised: Hans Vinkers 071012 (v1.2a)
* Change: less text placed around object + different colors used
*
*/

//script uses millimeters
Unit(1,"mm");
//Specify the number of WCD
int arNNrOfWCD[] = {0,1,2,3};
String arSNrOfWCD[] = {"","wcd", "dubb wcd", "3-dubb wcd"};
PropInt nNrOfWCD(0,arNNrOfWCD,T("Aantal wandcontactdozen"),1);
String sTextWCD = arSNrOfWCD[arNNrOfWCD.find(nNrOfWCD,1)];

//Specify height of electra component.
PropDouble dHeight(0,U(500),T("Hoogte"));

//Angle
PropDouble dAngle(1, 0, T("Hoek"));

//Specify on which side of the element the electra object is inserted.
String arSSide[] = {T("Voorkant"),T("Achterkant")};
int arNSide[] = {0, 1};
PropString sSide(1,arSSide,T("Voor-/Achterkant"));
int nSide = arNSide[arSSide.find(sSide,0)];

String arSElectricCord[] = {"PVC 3/4\" flex","PVC 5/8\" flex","PVC 3/4\" hard", "PVC 5/8\" hard"};
String arSArtNrElectricCord[] = {"999983", "999984", "999985", "999986"};
PropString sElectricCord(2,arSElectricCord,T("pvc leiding"),2);
String sArtNrElectricCord = arSArtNrElectricCord[arSElectricCord.find(sElectricCord,2)];

PropDouble dExtraElCord(2,U(10),T("Extra lengte pvc leiding"));

String arSAbove[] = {T("Onder"), T("Boven")};
int arNAbove[] = {0,1};
PropString sAbove(3,arSAbove,T("Richting van pvc leiding in element"));
int nAbove = arNAbove[arSAbove.find(sAbove,0)];

String arSSideElCord[] = {T("Links"), T("Onder"), T("Rechts"), T("Boven")};
int arNSideElCord[] = {0,1,2,3};
PropString sSideElCord(4,arSSideElCord,T("Kant van pvc leiding in wcd"),1);
int nSideElCord = arNSideElCord[arSSideElCord.find(sSideElCord,1)];

if( nSideElCord == 1 && nAbove == 1 ){
  reportWarning(T("De combinatie: \"Kant van pvc leiding in wcd = Onder\" en \"Richting van pvc leiding in element = Boven\" is niet geldig.\nKant van pvc leiding in wcd is gewijzigd naar: Boven."));
  sSideElCord.set(arSSideElCord[3]);
}
else if(nSideElCord == 3 && nAbove == 0 ){
  reportWarning(T("De combinatie: \"Kant van pvc leiding in wcd = Boven\" en \"Richting van pvc leiding in element = Onder\" is niet geldig.\nKant van pvc leiding in wcd is gewijzigd naar: Onder."));
  sSideElCord.set(arSSideElCord[1]);
}

PropString sDimStyle(5,_DimStyles,T("Dimstyle"),1);

//Insert
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Selecteer een element")));
  //Select an insertion point
  _Pt0 = getPoint(T("Selecteer een invoeg punt"));
  //Set properties to the right values
  showDialogOnce();
  //Return to drawing. _bOnInsert is FALSE.
  return;
}

//Check if there is an element selected.
if(_Element.length()==0){ eraseInstance();return; }

//Assign to locally declared Element; el.
Element el = _Element[0];
assignToElementGroup(el);
//Define coordsys of element
CoordSys csEl = el.coordSys();
//Declare and initialize vectors.
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Place _Pt0 on zone 0 of the element.
Line ln(el.ptOrg(), vx);
_Pt0 = ln.closestPointTo(_Pt0) - nSide * vz * el.zone(0).dH();
_Pt0.vis();

//Calculate insertion point.
Point3d ptInsert = _Pt0 + vy * dHeight;

//Define vectors for draw electra component.
Vector3d vElZ = vz;
//Those vectors may rotate.
Vector3d vElX = vx.rotateBy(dAngle,vz);
Vector3d vElY = vy.rotateBy(dAngle,vz);

//Define display
Display dp(-1);

//Draw electra object
double dSize = 0;
double dBetween = 0;
double dEdge = 0;
if(nNrOfWCD > 0){
  dSize = U(76);
  dBetween = dSize - U(4);
  dEdge = 0.5 * dSize + (dBetween * (nNrOfWCD - 1)) / nNrOfWCD;
}

Point3d ptCenterWCD = ptInsert - vElX * 0.5 * dBetween * (nNrOfWCD - 1);

//Calculate element height at a specific point.
double dElHeight;
Plane pln(_Pt0, vx);
Beam arBm[] = el.beam();
int nMaxSet = FALSE;
double dMax;
Beam bmMax;
for(int i=0;i<arBm.length();i++){
  //Skip vertical beams
  if(arBm[i].vecX().isParallelTo(vy)) continue;
  Line ln(arBm[i].ptCen(), arBm[i].vecX());
  Point3d ptIntersect = ln.intersect(pln,0);

  //check if endpoints are on both sides of ptIntersect
  Point3d ptMin = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMin();
  Point3d ptMax = arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMax();
  if( (vx.dotProduct(ptMin - ptIntersect) * vx.dotProduct(ptMax - ptIntersect)) > 0 ) continue;

  double dDist = vy.dotProduct(ptIntersect - el.ptOrg());
  if( !nMaxSet ){
    nMaxSet = TRUE;
    dMax = dDist;
    bmMax = arBm[i];
  }
  else{
    if( (dDist - dMax) > U(0.5) ){
      dMax = dDist;
      bmMax = arBm[i];
    }
  }
}
dElHeight = dMax + 0.5 * bmMax.dW() / cos( abs(bmMax.vecX().angleTo(vx,vz)) );

//Draw dim. DIAMETER
//Vector3d vDim = vElX.rotateBy(45, vElZ);
//Point3d ptDimWCD[0];
//ptDimWCD.append(ptCenterWCD - vDim * 0.5 * dSize);
//ptDimWCD.append(ptCenterWCD + vDim * 0.5 * dSize);
//DimLine dLineWCD(ptDimWCD[0], vDim, vElZ.crossProduct(vDim));
//Dim dWCD(dLineWCD, ptDimWCD, "ø<>","<>", _kDimDelta);
//dp.dimStyle(sDimStyle);
//dp.draw(dWCD);

//Draw electric cord
dp.color(2);
dp.lineType("DASHDOT");
Point3d ptInsElCord = ptInsert - vy * 0.5 * dSize;
double dLCord;
if(nAbove){
  ptInsElCord = ptInsert + vy * 0.5 * dSize;
}
if(nSideElCord == 0){//Left
  ptInsElCord = ptInsElCord - vx * dSize * (1 + 0.5 * (nNrOfWCD - 1));
  PLine plArc(vz);
  plArc.addVertex(ptInsElCord);
  plArc.addVertex(ptInsert - vx * dEdge, 0.5*dSize, !nAbove);
  dp.draw(plArc);
  dLCord = dLCord + 0.25 * 3.14 * dSize;
}
else if(nSideElCord == 2){//Right
  ptInsElCord = ptInsElCord + vx * dSize * (1 + 0.5 * (nNrOfWCD - 1));
  PLine plArc(vz);
  plArc.addVertex(ptInsElCord);
  plArc.addVertex(ptInsert + vx * dEdge, 0.5*dSize, nAbove);
  dp.draw(plArc);
  dLCord = dLCord + 0.25 * 3.14 * dSize;
}
Point3d ptEndElCord = _Pt0 - vy * dExtraElCord + vx * vx.dotProduct(ptInsElCord - _Pt0);
if(nAbove){
  ptEndElCord = _Pt0 + vy * (dElHeight + dExtraElCord) + vx * vx.dotProduct(ptInsElCord - _Pt0);
}

PLine plElCord(ptInsElCord, ptEndElCord);
dp.draw(plElCord);
dLCord = dLCord + Vector3d( (ptInsElCord - ptEndElCord) ).length();
//Place text
dp.color(11);
Point3d ptTextElCord = _Pt0 + vx * vx.dotProduct(ptInsElCord - _Pt0) +
                              vy * 0.5 * ( vy.dotProduct(ptInsElCord - _Pt0) + dElHeight * nAbove );
if( _PtG.length() == 0 ){
	_PtG.append(ptTextElCord);
}

dp.draw(sElectricCord, _PtG[0], vy, -vx, 0,1.25);
dp.draw(sSide, _PtG[0], vy, -vx, 0,-1.25);

ElemText arElTxts[] = el.elemTexts();
ElemText arElTxtsNew[0];
for(int i=0;i<arElTxts.length();i++){
  if( arElTxts[i].idRef() == _ThisInst )continue;
  arElTxtsNew.append(arElTxts[i]);
}
if(nNrOfWCD == 0){
  ElemText elTxtSwElectra(ptInsert,vz,"SW-Elektra-WCD");
  elTxtSwElectra.setIdRef(_ThisInst);
  arElTxtsNew.append(elTxtSwElectra);  
}

//Place elemtext's for dimensioning
ElemText elTxtSwElectra(ptCenterWCD,vz,"SW-Elektra-WCD");
elTxtSwElectra.setIdRef(_ThisInst);
arElTxtsNew.append(elTxtSwElectra);
//Place elemtext's for dimensioning
ElemText elTxtSwElectraCord(ptEndElCord,vz,"SW-Elektra-Cord");
elTxtSwElectraCord.setIdRef(_ThisInst);
arElTxtsNew.append(elTxtSwElectraCord);

dp.lineType("CONTINUOUS");
dp.color(2);
for(int i=0;i<nNrOfWCD;i++){
  PLine pLineWCD(vElZ);
  pLineWCD.createCircle(ptCenterWCD, vElZ, 0.5 * dSize);
  if(nSide == 0){//Front
    Body bdWCD(pLineWCD, -vElZ*U(50),1);
    dp.draw(bdWCD);
  }
  else{
    Body bdWCD(pLineWCD, vElZ*U(50),1);
    dp.draw(bdWCD);
  }

  dp.color(2);
  PLine plCenHor(ptCenterWCD - vElX * 1/10 * dSize, ptCenterWCD + vElX * 1/10 * dSize);
  dp.draw(plCenHor);
  PLine plCenVer(ptCenterWCD - vElY * 1/10 * dSize, ptCenterWCD + vElY * 1/10 * dSize);
  dp.draw(plCenVer);

  PLine plL(ptCenterWCD - vElX * 1/4 * dSize, ptCenterWCD - vElX * 2/3 * dSize);
  dp.draw(plL);
  PLine plR(ptCenterWCD + vElX * 1/4 * dSize, ptCenterWCD + vElX * 2/3 * dSize);
  dp.draw(plR);
  PLine plT(ptCenterWCD + vElY * 1/4 * dSize, ptCenterWCD + vElY * 2/3 * dSize);
  dp.draw(plT);
  PLine plB(ptCenterWCD - vElY * 1/4 * dSize, ptCenterWCD - vElY * 2/3 * dSize);
  dp.draw(plB);

  Body bdWcd(ptCenterWCD - vz * U(500), ptCenterWCD + vz * U(500), 0.5*dSize);
  SolidSubtract ssWcd(bdWcd);
  Sheet arSh[] = el.sheet();
  for(int j=0;j<arSh.length();j++){
    if(nSide == 0 && arSh[j].myZoneIndex() > 0){
//      arSh[j].addTool(ssWcd);
    }
    else if(nSide == 1 && arSh[j].myZoneIndex() < 0){
//      arSh[j].addTool(ssWcd);
    }
  }

  dp.color(2);
  if( i != nNrOfWCD - 1 ){
    ptCenterWCD = ptCenterWCD + vElX * dBetween;
  }
}

el.setElemTexts(arElTxtsNew);
//Place text
dp.color(11);
if( _PtG.length() == 1 ){
	_PtG.append(ptInsert - vElY * 1.5 * dSize);
}

//dp.draw(sTextWCD, _PtG[1], vElX, vElY, 0, 1.25);
dp.draw(sSide, _PtG[1], vElX, vElY, 0, -1.25);

//Export WCD to dxa as elem item
if( nNrOfWCD > 0){
  Map itemMapWCD = Map();
  itemMapWCD.setString("OMSCHRIJVING", "ELEKTRADOOS");
  itemMapWCD.setString("LENGTE", "");
  itemMapWCD.setString("DIAMETER",76);
  itemMapWCD.setString("AANTAL",nNrOfWCD); 
  itemMapWCD.setString("MATERIAAL","");
  itemMapWCD.setString("ARTIKELNUMMER","999982");
  ElemItem itemWCD(1, T("ELEKTRADOOS"), _Pt0, vz, itemMapWCD);
  itemWCD.setShow(_kNo);
  el.addTool(itemWCD);
}

dLCord = int(dLCord) + 1;
Map itemMapElCord = Map();
itemMapElCord.setString("OMSCHRIJVING", "ELEKTRALEIDING");
itemMapElCord.setString("LENGTE", dLCord);
itemMapElCord.setString("DIAMETER",sElectricCord);
itemMapElCord.setString("AANTAL",1); 
itemMapElCord.setString("MATERIAAL","PVC");
itemMapElCord.setString("ARTIKELNUMMER",sArtNrElectricCord);
ElemItem itemElCord(1, T("ELEKTRALEIDING"), _Pt0, vz, itemMapElCord);
itemElCord.setShow(_kNo);
el.addTool(itemElCord);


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
