#Version 7
#BeginDescription







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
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
* Change: First revision
*
* Revised: Anno Sportel 051012 (v1.02)
* Change: Add articel numbers
*
* Revised: Anno Sportel 051110 (v1.03)
* Change: Add new anchor
*
* Revised: Anno Sportel 060223 (v1.04)
* Change: Translate tsl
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

//Insert
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Selecteer een element")));

  //Select an insert point.
  _Pt0 = getPoint(T("Selecteer een invoegpunt"));

  //Set properties to the right values
  showDialogOnce();

  //Return to drawing. _bOnInsert is FALSE.
  return;
}

//Check if there is an element selected.
if(_Element.length() == 0){ eraseInstance();return; }

//Assign to locally declared Element; el.
Element el = _Element[0];

assignToElementGroup(el);

Plane pln(el.ptOrg() - el.vecZ() * 0.5 * el.zone(0).dH(), el.vecZ());
Line ln(_Pt0, el.vecZ());
_Pt0 = ln.intersect(Plane(el.ptOrg() - el.vecZ() * 0.5 * el.zone(0).dH(), el.vecZ()),0);
//pln.projectPoints(arPtAnchor);

ElemText arElTxts[] = el.elemTexts();
ElemText arElTxtsNew[0];
for(int i=0;i<arElTxts.length();i++){
  if( arElTxts[i].idRef() == _ThisInst )continue;
  arElTxtsNew.append(arElTxts[i]);
}

//Create PLines for anchor types
double dAnchorSize = U(150);
//Anchor A
PLine plAnchorA1(el.vecZ());
plAnchorA1.addVertex(_Pt0 + el.vecX() * 0.5 * dAnchorSize + el.vecY() * 0.5 * dAnchorSize);
plAnchorA1.addVertex(_Pt0 - el.vecX() * 0.5 * dAnchorSize - el.vecY() * 0.5 * dAnchorSize);
PLine plAnchorA2(el.vecZ());
plAnchorA2.addVertex(_Pt0 - el.vecX() * 0.5 * dAnchorSize + el.vecY() * 0.5 * dAnchorSize);
plAnchorA2.addVertex(_Pt0 + el.vecX() * 0.5 * dAnchorSize - el.vecY() * 0.5 * dAnchorSize);
//Anchor B
PLine plAnchorB(el.vecZ());
plAnchorB.addVertex(_Pt0 - el.vecX() * 0.1 * dAnchorSize - el.vecY() * 0.1 * dAnchorSize);
plAnchorB.addVertex(_Pt0 + el.vecX() * 0.1 * dAnchorSize - el.vecY() * 0.1 * dAnchorSize);
plAnchorB.addVertex(_Pt0 + el.vecX() * 0.1 * dAnchorSize + el.vecY() * 0.1 * dAnchorSize);
plAnchorB.addVertex(_Pt0 - el.vecX() * 0.1 * dAnchorSize + el.vecY() * 0.1 * dAnchorSize);
plAnchorB.close();
PlaneProfile ppAnchorB(plAnchorB);
//Anchor C
PLine plAnchorC(el.vecZ());
plAnchorC.createCircle(_Pt0, el.vecZ(), dAnchorSize/4);
//Anchor D
Point3d ptAnchorD1 = _Pt0 - el.vecX() * 1/6 * dAnchorSize;
Point3d ptAnchorD2 = _Pt0 - el.vecY() * 1/6 * dAnchorSize;
Point3d ptAnchorD3 = _Pt0 + el.vecX() * 1/6 * dAnchorSize;
Point3d ptAnchorD4 = _Pt0 + el.vecY() * 1/6 * dAnchorSize;
PLine plAnchorD1(ptAnchorD1, ptAnchorD2, ptAnchorD3, ptAnchorD4);
plAnchorD1.close();
PLine plAnchorD2(ptAnchorD1, ptAnchorD3);
PLine plAnchorD3(ptAnchorD2, ptAnchorD4);
//Anchor E
Point3d ptAnchorE1 = _Pt0 - el.vecX() * 1/6 * dAnchorSize - el.vecY() * 1/6 * dAnchorSize;
Point3d ptAnchorE2 = _Pt0 + el.vecX() * 1/6 * dAnchorSize - el.vecY() * 1/6 * dAnchorSize;
Point3d ptAnchorE3 = _Pt0 + el.vecX() * 1/6 * dAnchorSize + el.vecY() * 1/6 * dAnchorSize;
Point3d ptAnchorE4 = _Pt0 - el.vecX() * 1/6 * dAnchorSize + el.vecY() * 1/6 * dAnchorSize;
PLine plAnchorE1(ptAnchorE1, ptAnchorE2, ptAnchorE3, ptAnchorE4);
plAnchorE1.close();
PLine plAnchorE2(ptAnchorE1, ptAnchorE2, _Pt0);
plAnchorE2.close();
PlaneProfile ppAnchorE2(plAnchorE2);
PLine plAnchorE3(ptAnchorE3, ptAnchorE4, _Pt0);
plAnchorE3.close();
PlaneProfile ppAnchorE3(plAnchorE3);
//Anchor F
Point3d ptAnchorF1 = _Pt0 - el.vecX() * 1/4 * dAnchorSize - el.vecY() * 1/4 * dAnchorSize;
Point3d ptAnchorF2 = _Pt0 + el.vecX() * 1/4 * dAnchorSize - el.vecY() * 1/4 * dAnchorSize;
Point3d ptAnchorF3 = _Pt0 + el.vecX() * 1/4 * dAnchorSize + el.vecY() * 1/4 * dAnchorSize;
Point3d ptAnchorF4 = _Pt0 - el.vecX() * 1/4 * dAnchorSize + el.vecY() * 1/4 * dAnchorSize;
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

ElemText elTxtsSwAnchor(_Pt0, el.vecZ(), sAnchorType);
elTxtsSwAnchor.setIdRef(_ThisInst);
arElTxtsNew.append(elTxtsSwAnchor);
el.setElemTexts(arElTxtsNew);

Map itemMapAnchor= Map();
itemMapAnchor.setString("OMSCHRIJVING", sAnchorType);
itemMapAnchor.setString("LENGTE", "");
itemMapAnchor.setString("BREEDTE", "");
itemMapAnchor.setString("DIKTE","");
itemMapAnchor.setString("DIAMETER","");
itemMapAnchor.setString("AANTAL","1"); 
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
