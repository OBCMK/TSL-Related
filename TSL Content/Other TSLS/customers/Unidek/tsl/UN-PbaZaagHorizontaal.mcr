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
* Revised: Anno Sportel 040901
* Change:  First revision
*
* Revised: Anno Sportel 050207
* Change:  Filter zone 4 and 5.
*
*/

Unit(1,"mm");

if(_bOnInsert){
  _Element.append(getElement(T("Select an element")));
  _Pt0 = getPoint(T("Select a point."));
  _PtG.append(getPoint(T("Select a second  point.")));
  _PtG.append(getPoint(T("Select a third  point.")));
  return;
}

if(_Element.length()==0){eraseInstance(); return;}

if(_bOnElementDeleted){eraseInstance();return;}

//set marble diamter
setMarbleDiameter(U(1));

Element el = _Element[0];
assignToElementGroup(el);

CoordSys csEl = el.coordSys();

Vector3d vx = _PtG[0] - _Pt0;
Point3d p = _PtG[0];
p.vis();
_Pt0.vis(3);
vx.normalize();
Vector3d vz = csEl.vecZ();
Vector3d vy = vz.crossProduct(vx);

int nSide = 1;
if(vy.dotProduct(_Pt0 - _PtG[1]) < 0) nSide = -1;

double dLength = abs(vx.dotProduct(_PtG[0] - _Pt0));
double dWidth = abs(vy.dotProduct(_PtG[1] - _Pt0));
double dHeight = abs(vz.dotProduct(_PtG[1] - _Pt0));
if(dLength == 0 || dWidth == 0 || dHeight == 0){
  eraseInstance();
  return;
}
BeamCut bCut(_PtG[1],vx, vy, vz, dLength, 1.5*dWidth, dHeight, 1, nSide, 1);
Body bdBCut = bCut.cuttingBody();bdBCut.vis(3);
//bCut.addMeToGenBeamsIntersect(el.genBeam());
Sheet arSh[] = el.sheet();
for(int i=0; i<arSh.length(); i++){
  if( arSh[i].myZoneIndex() == 4 || arSh[i].myZoneIndex() == 5 )continue;
  if( bdBCut.hasIntersection(Body(arSh[i].envelopeBody())) ){
    arSh[i].addTool(bCut);
  }
}

Beam arBm[] = el.beam();
String arSBmCode[] = {	"WS1A", //wisselstrook
							"WB1A", //wisselbalk
                        "WL1A"  //wissellat
                     };
for(int i=0; i<arBm.length(); i++){
  String sBmCode = arBm[i].beamCode();
  if( arSBmCode.find(sBmCode) != -1 )continue;
  arBm[i].addTool(bCut);
}


// Debug only
if(_bOnDebug){
  Display dp(-1);
  Beam arBm[] = el.beam(); // collect all beams
  Sheet arShs1[] = el.sheet(1);
  Sheet arShs6[] = el.sheet(-1);
  Sheet arShs10[] = el.sheet(-5);
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs1.length();i++){
    Body bdSh1 = arShs1[i].realBody();
    dp.color(2);
    dp.draw(bdSh1);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    dp.color(5);
    dp.draw(bdSh6);
  }
  for(int i=0;i<arShs10.length();i++){
    Body bdSh10 = arShs10[i].realBody();
    dp.color(7);
    dp.draw(bdSh10);
  }
  dp.color(1);
}   









#End
#BeginThumbnail



#End
