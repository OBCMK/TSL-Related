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
* Change:  Filter zone 4 and 5
*
*/

Unit(1,"mm");

PropDouble dAngle1(0,U(270),"Angle1");
PropDouble dAngle2(1,U(180),"Angle2");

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

int nSide = -1;
if( csEl.vecX().dotProduct(_PtG[0] - _Pt0) > 0 ) nSide = 1;

Vector3d vZ = nSide * csEl.vecY().rotateBy(dAngle1, -nSide * csEl.vecX());vZ.vis(_Pt0,1);
Vector3d vDir = _PtG[1] - _Pt0;
vDir.normalize();
BeamCut bCut(_Pt0, nSide * csEl.vecX(), vDir, vZ, abs(csEl.vecX().dotProduct(_PtG[0] - _Pt0)), abs(vDir.dotProduct(_PtG[1] - _Pt0)), U(1000),1,1,-1);
Body bdBCut = bCut.cuttingBody();bdBCut.vis(3);
//int nSh = bCut.addMeToGenBeamsIntersect(el.sheet());
Sheet arSh[] = el.sheet();
for(int i=0; i<arSh.length(); i++){
  if(arSh[i].myZoneIndex() == 4 || arSh[i].myZoneIndex() == 5)continue;
  if( bdBCut.hasIntersection(Body(arSh[i].envelopeBody())) ){
    arSh[i].addTool(bCut);
  }
}

Beam arBm[] = el.beam();
String arSBmCode[] = {	"SC1A",  //frees 01
							"NK1A",  //frees 02
							"MP1A",  //frees 03
							"MP1B",  //frees 03
							"MP2A",  //frees 03
							"KS1A",  //frees 04
							"AL1A","SCHARNIER","MUURPLAAT","KNIESCHOT"}; //frees 05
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
  dp.color(1);
}   







#End
#BeginThumbnail






#End
