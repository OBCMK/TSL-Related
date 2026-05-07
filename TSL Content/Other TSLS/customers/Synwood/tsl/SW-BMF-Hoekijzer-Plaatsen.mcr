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
* Change: Change thickness from 8 to 3 mm.
*
* Revised: Anno Sportel 060223 (v1.03)
* Change: Translate tsl.
*
*/

//script uses millimeters
Unit(1,"mm");

int arNNrOfBMF[] = {1,2};
String arSTxt[]  = {"BMF", "2xBMF"};
PropInt nNrOfBMF(0, arNNrOfBMF, T("Aantal BMF-Ankers"));
String sTxt = arSTxt[arNNrOfBMF.find(nNrOfBMF, 0)];

PropString sDimStyle(0,_DimStyles, T("Dimension style"));

//Insert
if(_bOnInsert){
  //Select a beam
  _Beam.append(getBeam(T("Selecteer een balk")));
  //Select a secopnd beam
  _Beam.append(getBeam(T("Selecteer tweede balk")));
  
  //Select a side
  _PtG.append(getPoint(T("Selecteer een kant")));

  showDialogOnce();
}

//Check if there are two beams selected.
if(_Beam.length() != 2 || _PtG.length() != 1){ eraseInstance();return; }

//Element where beams belong to.
Element el = _Beam[0].element();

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
Map mapBMF;
mapBMF.setDouble("Thickness", dThickness);
mapBMF.setDouble("Width", dWidth);
mapBMF.setDouble("Length", dLength);

Line lnPtG(ptInsert, vZMale);
Point3d ptBMF = lnPtG.closestPointTo(_PtG[0]);
Point3d ptTxt = ptInsert + nSide * vYMale * 0.5 * dLength - vXMale * 0.5 * dLength;
Map mapTxt;
mapTxt.setInt("Side", nSide);

//Properties of TSL.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
  
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

lstBeams.append(bmMale);
lstBeams.append(bmFemale);

if(nNrOfBMF == 2){
  ptBMF = ptBMF - vZMale * 0.25 * bmMale.dH();
  Point3d ptSecondBMF = ptBMF + vZMale * 0.5 * bmMale.dH();

  lstPoints.append(_Pt0);
  lstPoints.append(ptSecondBMF);
  
  TslInst tslSecondBMF;
  tslSecondBMF.dbCreate("SW-BMF-Hoekijzer", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,
      lstPropInt, lstPropDouble,lstPropString ); // create new instance
  tslSecondBMF.setMap(mapBMF);
}

lstPoints.setLength(0);
lstPoints.append(_Pt0);
lstPoints.append(ptBMF);

TslInst tslBMF();
tslBMF.dbCreate("SW-BMF-Hoekijzer", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,
      lstPropInt, lstPropDouble,lstPropString ); // create new instance
tslBMF.setMap(mapBMF);

//Place txt
lstBeams.setLength(0);
lstPoints.setLength(0);
lstPoints.append(ptTxt);
lstPropString.append(sDimStyle);
lstPropString.append(sTxt);

TslInst tslBMFTxt();
tslBMFTxt.dbCreate("SW-BMF-Text", vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,
      lstPropInt, lstPropDouble,lstPropString ); // create new instance
tslBMFTxt.setMap(mapTxt);

eraseInstance();
return;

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
