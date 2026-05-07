#Version 7
#BeginDescription









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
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
* Revised: Anno Sportel 041117 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 050125 (v1.02)
* Change: Place text in BMF-anchor
*
* Revised: Anno Sportel 060223 (v1.03)
* Change: Translate tsl & add article number
*
*/

//script uses millimeters
Unit(1,"mm");

//Insert
if(_bOnInsert){
  //Select a beam
  _Beam.append(getBeam(T("Selecteer een balk")));
  //Select a secopnd beam
  _Beam.append(getBeam(T("Selecteer een tweede balk")));
  
  //Select a side
  _PtG.append(getPoint(T("Selecteer een kant")));
}

//Check if there are two beams selected.
if(_Beam.length() != 2 || _PtG.length() != 1){ eraseInstance();return; }

//Element where beams belong to.
Element el = _Beam[0].element();

assignToElementGroup(el);

Beam bmMale;
Beam bmFemale;
if(_Beam[0].hasTConnection(_Beam[1], 0, TRUE)){
  bmMale = _Beam[0];
  bmFemale = _Beam[1];
}
else{
  bmMale = _Beam[1];
  bmFemale = _Beam[0];
}

//Set vectors of male beam
Vector3d vXMale = bmMale.vecX();
if( bmMale.vecX().dotProduct(bmFemale.ptCen() - bmMale.ptCen()) < 0 ){
  vXMale = -bmMale.vecX();
}
Vector3d vZMale = bmMale.vecZ();
if( _ZW.dotProduct(bmMale.vecZ()) < 0 ){
  vZMale = -bmMale.vecZ();
}
Vector3d vYMale = vZMale.crossProduct(vXMale);

//Set _Pt0
Line ln(bmMale.ptCen(), vXMale);
_Pt0 = ln.intersect(Plane(bmFemale.ptCen(), vXMale),0) - vXMale * 0.5 * bmFemale.dW();
_Pt0.vis();

//Set insert point = grippoint
int nSide = 1;
if( vYMale.dotProduct(_PtG[0] - _Pt0) < 0 ){
  nSide = -1;
}
Point3d ptInsert = _Pt0 + nSide * vYMale * 0.5 * bmMale.dW();

if(_bOnInsert){
  _PtG[0] = ptInsert;
  //Return to drawing. _bOnInsert is FALSE.
  return;
}

double dThickness = U(3);
double dWidth = U(65);
double dLength = U(90);

if(_Map.hasDouble("Thickness")){
  dThickness = _Map.getDouble("Thickness");
}
if(_Map.hasDouble("Width")){
  dWidth = _Map.getDouble("Width");
}
if(_Map.hasDouble("Length")){
  dLength = _Map.getDouble("Length");
}

Line lnPtG(ptInsert, vZMale);
Point3d ptBMF = lnPtG.closestPointTo(_PtG[0]);ptBMF.vis(2);

_PtG[0] = ptBMF;

Display dp(6);
Body bdMp1(ptBMF, vXMale, vYMale, vZMale, dLength, dThickness, dWidth, -1, nSide, 0);
Body bdMp2(ptBMF, vXMale, vYMale, vZMale, dThickness, dLength, dWidth, -1, nSide, 0);
dp.draw(bdMp1);
dp.draw(bdMp2);

Map itemMap = Map();
itemMap.setString("OMSCHRIJVING", "BMF ANKER");
itemMap.setString("LENGTE", dLength);
itemMap.setString("BREEDTE", dWidth);
itemMap.setString("DIKTE",dThickness);
itemMap.setString("DIAMETER","");
itemMap.setString("AANTAL",1); 
itemMap.setString("MATERIAAL","STAAL THERMISCH VERZINKT");
itemMap.setString("ARTIKELNUMMER","900081");
ElemItem item(1, T("BMF ANKER"), _Pt0, el.vecZ(), itemMap);
item.setShow(_kNo);
el.addTool(item);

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
