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
* Revised: Anno Sportel 041115 (v1.01)
* Change:  First revision
*
* Revised: Anno Sportel 041214 (v1.02)
* Change:  Place anchors at a certain height, with distance to edge and a maximum centerspacing.
*
* Revised: Anno Sportel 051012 (v1.03)
* Change: Add articel numbers
*
* Revised: Anno Sportel 051110 (v1.04)
* Change: Add new anchor
*
* Revised: Anno Sportel 060223 (v1.05)
* Change: Translate tsl.
*
*/

//script uses millimeters
Unit(1,"mm");

String arSAnchorType[] =	{
	"Anker Type A",
	"Anker Type B",
	"Anker Type C",
	"Anker Type D",
	"Anker Type E",
	"Anker Type F"
};
String arSArtNr[] = {
	"900001",
	"900002",
	"900003",
	"900004",
	"900005",
	"900006"
};

int arNAnchorType[] = { 0, 1, 2, 3, 4, 5};
PropString sAnchorType(0,arSAnchorType,T("Anker Type"));
String sArtNr = arSArtNr[arSAnchorType.find(sAnchorType,0)];
int nAnchorType = arNAnchorType[arSAnchorType.find(sAnchorType,0)];

PropDouble dEdge(0, U(300), T("Afstand tot de rand"));
PropDouble dCentreSpacing(1, U(600),T("H.o.h. afstand"));

//Insert
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Selecteer een element")));

  //Select a point for the height.
  _Pt0 = getPoint(T("Selecteer een punt voor de hoogte"));

  //Set properties to the right values
  showDialogOnce();

  //Return to drawing. _bOnInsert is FALSE.
  return;
}

//Check if there is an element selected.
if(_Element.length() == 0){ eraseInstance();return; }

//Assign to locally declared Element; el.
Element el = _Element[0];
CoordSys csEl = el.coordSys();

assignToElementGroup(el);

GenBeam arGBm[] = el.genBeam();
double dMin;
double dMax;
int nMinMaxSet = FALSE;
for(int i=0; i<arGBm.length();i++){
  Body bdGBm = arGBm[i].realBody();
  Point3d arPts[] = bdGBm.allVertices();
  for(int j=0;j<arPts.length();j++){
    Point3d pt = arPts[j];
    double dDist = csEl.vecX().dotProduct(pt - el.ptOrg());
    if( !nMinMaxSet ){
      nMinMaxSet = TRUE;
      dMin = dDist;
      dMax = dDist;
    }
    else{
      if( (dMin - dDist) > U(0.5) ){
        dMin = dDist;
      }
      if( (dDist - dMax) > U(0.5) ){
        dMax = dDist;
      }
    }
  }  
}
Point3d ptElMin = el.ptOrg() - csEl.vecX() * dMin + csEl.vecY() * csEl.vecY().dotProduct(_Pt0 - el.ptOrg());
Point3d ptElMax = el.ptOrg() + csEl.vecX() * dMax + csEl.vecY() * csEl.vecY().dotProduct(_Pt0 - el.ptOrg());

double dElLength = csEl.vecX().dotProduct(ptElMax - ptElMin);

double dLength = dElLength - 2*dEdge;
int nNrOfAnchors = int(dLength)/dCentreSpacing + 1;
if(nNrOfAnchors ==0)return;
double dBetweenAnchors = dLength/nNrOfAnchors;

Point3d ptStartAnchor = ptElMin + csEl.vecX() * dEdge;
Point3d arPtAnchor[0];
for(int i=0;i<nNrOfAnchors + 1;i++){
  arPtAnchor.append(ptStartAnchor + csEl.vecX() * i * dBetweenAnchors);
}
Plane pln(el.ptOrg() - csEl.vecZ() * 0.5 * el.zone(0).dH(), csEl.vecZ());
arPtAnchor = pln.projectPoints(arPtAnchor);

ElemText arElTxts[] = el.elemTexts();
ElemText arElTxtsNew[0];
for(int i=0;i<arElTxts.length();i++){
  if( arElTxts[i].idRef() == _ThisInst )continue;
  arElTxtsNew.append(arElTxts[i]);
}

Display dp(-1);
for(int i=0;i<arPtAnchor.length();i++){
  Point3d pt = arPtAnchor[i];

  //Create PLines for anchor types
  double dAnchorSize = U(150);
  //Anchor A
  PLine plAnchorA1(el.vecZ());
  plAnchorA1.addVertex(pt + el.vecX() * 0.5 * dAnchorSize + el.vecY() * 0.5 * dAnchorSize);
  plAnchorA1.addVertex(pt - el.vecX() * 0.5 * dAnchorSize - el.vecY() * 0.5 * dAnchorSize);
  PLine plAnchorA2(el.vecZ());
  plAnchorA2.addVertex(pt - el.vecX() * 0.5 * dAnchorSize + el.vecY() * 0.5 * dAnchorSize);
  plAnchorA2.addVertex(pt + el.vecX() * 0.5 * dAnchorSize - el.vecY() * 0.5 * dAnchorSize);
  //Anchor B
  PLine plAnchorB(el.vecZ());
  plAnchorB.addVertex(pt - el.vecX() * 0.1 * dAnchorSize - el.vecY() * 0.1 * dAnchorSize);
  plAnchorB.addVertex(pt + el.vecX() * 0.1 * dAnchorSize - el.vecY() * 0.1 * dAnchorSize);
  plAnchorB.addVertex(pt + el.vecX() * 0.1 * dAnchorSize + el.vecY() * 0.1 * dAnchorSize);
  plAnchorB.addVertex(pt - el.vecX() * 0.1 * dAnchorSize + el.vecY() * 0.1 * dAnchorSize);
  plAnchorB.close();
  PlaneProfile ppAnchorB(plAnchorB);
  //Anchor C
  PLine plAnchorC(el.vecZ());
  plAnchorC.createCircle(pt, el.vecZ(), dAnchorSize/4);
  //Anchor D
  Point3d ptAnchorD1 = pt - el.vecX() * 1/6 * dAnchorSize;
  Point3d ptAnchorD2 = pt - el.vecY() * 1/6 * dAnchorSize;
  Point3d ptAnchorD3 = pt + el.vecX() * 1/6 * dAnchorSize;
  Point3d ptAnchorD4 = pt + el.vecY() * 1/6 * dAnchorSize;
  PLine plAnchorD1(ptAnchorD1, ptAnchorD2, ptAnchorD3, ptAnchorD4);
  plAnchorD1.close();
  PLine plAnchorD2(ptAnchorD1, ptAnchorD3);
  PLine plAnchorD3(ptAnchorD2, ptAnchorD4);
  //Anchor E
  Point3d ptAnchorE1 = pt - el.vecX() * 1/6 * dAnchorSize - el.vecY() * 1/6 * dAnchorSize;
  Point3d ptAnchorE2 = pt + el.vecX() * 1/6 * dAnchorSize - el.vecY() * 1/6 * dAnchorSize;
  Point3d ptAnchorE3 = pt + el.vecX() * 1/6 * dAnchorSize + el.vecY() * 1/6 * dAnchorSize;
  Point3d ptAnchorE4 = pt - el.vecX() * 1/6 * dAnchorSize + el.vecY() * 1/6 * dAnchorSize;
  PLine plAnchorE1(ptAnchorE1, ptAnchorE2, ptAnchorE3, ptAnchorE4);
  plAnchorE1.close();
  PLine plAnchorE2(ptAnchorE1, ptAnchorE2, pt);
  plAnchorE2.close();
  PlaneProfile ppAnchorE2(plAnchorE2);
  PLine plAnchorE3(ptAnchorE3, ptAnchorE4, pt);
  plAnchorE3.close();
  PlaneProfile ppAnchorE3(plAnchorE3);
  //Anchor F
  Point3d ptAnchorF1 = pt - el.vecX() * 1/4 * dAnchorSize - el.vecY() * 1/4 * dAnchorSize;
  Point3d ptAnchorF2 = pt + el.vecX() * 1/4 * dAnchorSize - el.vecY() * 1/4 * dAnchorSize;
  Point3d ptAnchorF3 = pt + el.vecX() * 1/4 * dAnchorSize + el.vecY() * 1/4 * dAnchorSize;
  Point3d ptAnchorF4 = pt - el.vecX() * 1/4 * dAnchorSize + el.vecY() * 1/4 * dAnchorSize;
  PLine plAnchorF1(ptAnchorF1, ptAnchorF2, ptAnchorF3, ptAnchorF4);
  plAnchorF1.close();
  Display dp(-1);
  dp.draw(plAnchorA1);
  dp.draw(plAnchorA2);

  if(nAnchorType <= 2 && nAnchorType > 0){//Type B or C
    dp.draw(ppAnchorB,_kDrawFilled);
    if(nAnchorType == 2){//Type C
      dp.draw(plAnchorC);
    }  
  }
  else if(nAnchorType == 3){//Type D
    dp.draw(plAnchorD1);
    dp.draw(plAnchorD2);
    dp.draw(plAnchorD3); 
  }
  else if(nAnchorType == 4){//Type E
    dp.draw(plAnchorE1);
    dp.draw(ppAnchorE2, _kDrawFilled);
    dp.draw(ppAnchorE3, _kDrawFilled);
  }
  else if(nAnchorType == 5){//Type F
    dp.draw(plAnchorE1);
    dp.draw(plAnchorF1);
    dp.draw(ppAnchorE2, _kDrawFilled);
    dp.draw(ppAnchorE3, _kDrawFilled);
  }
  else{
  
  }

  ElemText elTxtsSwAnchor(arPtAnchor[i], csEl.vecZ(), sAnchorType);
  elTxtsSwAnchor.setIdRef(_ThisInst);
  arElTxtsNew.append(elTxtsSwAnchor);  
}
el.setElemTexts(arElTxtsNew);

Map itemMapAnchor= Map();
itemMapAnchor.setString("OMSCHRIJVING", sAnchorType);
itemMapAnchor.setString("LENGTE", "");
itemMapAnchor.setString("BREEDTE", "");
itemMapAnchor.setString("DIKTE","");
itemMapAnchor.setString("DIAMETER","");
itemMapAnchor.setString("AANTAL",arPtAnchor.length()); 
itemMapAnchor.setString("MATERIAAL","");
itemMapAnchor.setString("ARTIKELNUMMER",sArtNr);
ElemItem itemAnchor(1, sAnchorType, _Pt0, el.vecZ(), itemMapAnchor);
itemAnchor.setShow(_kNo);
el.addTool(itemAnchor);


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
