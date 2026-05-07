#Version 7
#BeginDescription





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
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
* Revised: Anno Sportel 041116 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 050222 (v1.02)
* Change: Filter on beamtypes
*
* Revised: Anno Sportel 050222 (v1.03)
* Change: Translate tsl
*
*/

//script uses millimeters
Unit(1,"mm");

int arNFilterBmType[] = {
  _kSFBlocking
};

//Insert
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Selecteer een element")));

  //Return to drawing. _bOnInsert is FALSE.
  return;
}

//Check if there is an element selected.
if(_Element.length() == 0){ eraseInstance();return; }

//Assign to locally declared Element; el.
Element el = _Element[0];
_Pt0 = el.ptOrg();

//Define coordsys
CoordSys csEl = el.coordSys();

//Array of beams
Beam arBm[] = el.beam();

PlaneProfile pProfEl = el.profBrutto(0);
PLine arPlEl[] = pProfEl.allRings();
if(arPlEl.length() == 0) return;

PLine plBms = arPlEl[0];
plBms.vis(3);
Point3d ptCenter;
ptCenter.setToAverage(plBms.vertexPoints(TRUE));

for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
//for debug, uncomment next two lines
//Body b(bm.realBody());
//b.vis(1);
  if( arNFilterBmType.find(bm.type()) != -1 ){ bm.setLabel("");continue; }
  Vector3d vBm = csEl.vecZ().crossProduct(bm.vecX());
  Point3d ptBm = bm.ptCen() + csEl.vecZ() * csEl.vecZ().dotProduct(el.ptOrg() - bm.ptCen());
  if( Vector3d(ptBm - plBms.closestPointTo(ptBm)).length() < 0.75 * bm.dD(vBm) ){
    String sLabel;
    if( bm.vecX().isParallelTo(csEl.vecX())){ //bm = horizontal
      if( csEl.vecY().dotProduct(ptCenter - bm.ptCen()) < 0 ){ //bm = on top
        sLabel = sLabel + "B;KL;KR";
      }
      else if( csEl.vecY().dotProduct(ptCenter - bm.ptCen()) > 0 ){ //bm = on bottom
        sLabel = sLabel + "O;KL;KR";
      }
    }
    else if( bm.vecX().isParallelTo(csEl.vecY())){ //bm = vertical
      if( csEl.vecX().dotProduct(ptCenter - bm.ptCen()) < 0 ){ //bm = at right side
        sLabel = sLabel + "R";
      }
      else if( csEl.vecX().dotProduct(ptCenter - bm.ptCen()) > 0 ){ //bm = at left side
        sLabel = sLabel + "L";
      }
    }
    else{ //bm = diagonal
      double dBmX = csEl.vecX().dotProduct(ptCenter - bm.ptCen());
      double dBmY = csEl.vecY().dotProduct(ptCenter - bm.ptCen());
      if( dBmX > 0 && dBmY > 0 ){ //Bottom left
        sLabel = sLabel + "LO;KL;KR";
      }
      else if( dBmX > 0 && dBmY < 0 ){ //Top left
        sLabel = sLabel + "LB;KL;KR";
      }
      else if( dBmX < 0 && dBmY < 0 ){ //Top right
        sLabel = sLabel + "RB;KL;KR";
      }
      else{ //Bottom right
        sLabel = sLabel + "RO;KL;KR";
      }
    }
    bm.setLabel(sLabel);
  }
  else if( bm.type() == _kSFStudLeft ){
    bm.setLabel("L");
  }
  else if( bm.type() == _kSFStudRight ){
    bm.setLabel("R");
  }
  else if( bm.type() == _kSFAngledTPLeft || bm.type() == _kSFAngledTPRight ){
    bm.setLabel("KL;KR");
  }
  else if( bm.type() == _kSFTopPlate || bm.type() == _kSFBottomPlate ){
    bm.setLabel("KL;KR");
  }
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
//      dpDebug.draw(arSh[i].realBody());
    }
    else if(arSh[i].myZoneIndex() == -1){
      dpDebug.color(2);
//      dpDebug.draw(arSh[i].realBody());
    }
  }
}







#End
#BeginThumbnail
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
=10`4444`%%%%`!1110`4444`%%%%`!1110!__]D`
`

#End
