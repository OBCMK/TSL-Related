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
*  Copyright (C) 2005 by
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
* Revised: Anno Sportel 050125
* Change:  First revision
*
*/

//script uses millimeters
Unit(1,"mm");

PropDouble dHeight(0, U(1250), T("Height"));

PropDouble dHAboveRafter(1, U(50), T("Height above rafter"));

//Insert
if(_bOnInsert){
  //Select a beam
  _Beam.append(getBeam(T("Select a beam")));

  showDialogOnce();
}

//Check if there are two beams selected.
if(_Beam.length() == 0){ eraseInstance();return; }

//Element where beams belong to.
Element el = _Beam[0].element();
assignToElementGroup(el, TRUE, 0, 'I');

//coordsys of element
CoordSys csEl = el.coordSys();
//Set vectors
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Beam bm = _Beam[0];

if( !el.bIsValid() )return;

if(_bOnInsert){
  //Calculate _Pt0.
  _Pt0 = el.ptOrg() + vy * dHeight;
  return;
}

//Update _Pt0 if prop is adjusted.
if(_kNameLastChangedProp == T("Height")){
  _Pt0 = el.ptOrg() + vy * dHeight;
}

//Keep _Pt0 on axis of beam.
Line ln(bm.ptCen() + el.vecZ() * (0.5 * bm.dD(el.vecZ()) + dHAboveRafter), bm.vecX());
_Pt0 = ln.closestPointTo(_Pt0);

//Adjust the prop height when _Pt0 is moved
dHeight.set( vy.dotProduct(_Pt0 - el.ptOrg()) );

//Debug, view vectors
vx.vis(_Pt0,1);
vy.vis(_Pt0,3);
vz.vis(_Pt0,150);

//Draw Acnhor
Vector3d arVDrawX[0];
arVDrawX.append(vx);
arVDrawX.append(vz);
arVDrawX.append(vx);
Vector3d arVDrawY[0];
arVDrawY.append(vy);
arVDrawY.append(vy);
arVDrawY.append(vz);
//Display achor in three viewdirections
Display dp(3);
for(int i=0;i<arVDrawX.length();i++){
  //Define vectors
  Vector3d vDrawX = arVDrawX[i];
  Vector3d vDrawY = arVDrawY[i]; 
  Vector3d vSlash = vDrawX + vDrawY;
  vSlash.normalize();
  Vector3d vBackSlash = -vDrawX + vDrawY;
  vBackSlash.normalize();
  //Create polylines
  double dSize = U(60);
  PLine plHor(_Pt0 - vDrawX * dSize, _Pt0 + vDrawX * dSize);
  PLine plVer(_Pt0 - vDrawY * dSize, _Pt0 + vDrawY * dSize);
  PLine plSlash(_Pt0 - vSlash * dSize, _Pt0 + vSlash * dSize);
  PLine plBackSlash(_Pt0 - vBackSlash * dSize, _Pt0 + vBackSlash * dSize);
  //Draw polylines
  dp.draw(plHor);
  dp.draw(plVer);
  dp.draw(plSlash);
  dp.draw(plBackSlash);
}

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
