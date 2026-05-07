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
* Revised: Anno Sportel 041118 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 050210 (v1.02)
* Change: Remove dimensioning overlap
*
* Revised: Anno Sportel 060223 (v1.03)
* Change: Translate tsl
*
*/

//script uses millimeters
Unit(1,"mm");

PropDouble dLength(0,U(500),T("Lengte (per 100 mm)"));

double arDWidth[] = {U(100),U(150),U(200),U(250),U(300),U(350),U(400)};
PropDouble dWidth(1,arDWidth,T("Breedte"));

double arDQuality[] = {12, 15, 18, 20};
PropDouble dQuality(2, arDQuality, T("Kwaliteit [ponds]"));

PropString sDimStyle(0,_DimStyles,T("Dimension style"));

//Insert
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Selecteer een element")));

  //Element.
  Element el = _Element[0];
  
  //Select center point
  _Pt0 = getPoint(T("Selecteer het middelpunt"));

  showDialogOnce(); 
 
  double dTmp = dLength;
  dTmp = int(dTmp/50 + 0.5) * 50;
  dLength.set(dTmp);

  Point3d ptLeft = _Pt0 - el.vecX() * 0.5 * dLength;
  Point3d ptRight = ptLeft + el.vecX() * dLength;

  _PtG.setLength(0);
  _PtG.append(ptLeft);
  _PtG.append(ptRight);
  return;
}

//Check if there is an element selected.
if(_Element.length() == 0){ eraseInstance();return; }
Element el = _Element[0];

//assign this tsl to the element
assignToElementGroup(el);

//update grippoint if length is changed by prop.
if(_kNameLastChangedProp == T("Lengte (per 100 mm)")){
  _PtG[1] = _PtG[0] + el.vecX() * dLength;
}

//project grippoints on plane
Point3d ptDPC[0];
ptDPC.append(_PtG);
Plane pn(el.ptOrg(), el.vecZ());
_PtG = pn.projectPoints(ptDPC);
Point3d ptsTmp[] = {_Pt0};
Point3d pts[] = pn.projectPoints(ptsTmp);
_Pt0 = pts[0];

//Draw line
PLine plDPC(_PtG[0] - el.vecY() * dWidth, _PtG[1] - el.vecY() * dWidth, _PtG[1], _PtG[0]);
plDPC.close();
Display dp(7);
dp.dimStyle(sDimStyle);
dp.lineType("ACAD_ISO10W100");
dp.draw(plDPC);
dp.lineType("CONTINUOUS");
dLength.set( int(abs(el.vecX().dotProduct(_PtG[1] - _PtG[0]))/100 + 0.5) * 100 );
dp.draw(dQuality + "pnds lood; " + dWidth + " x "+ dLength + " mm.",(_PtG[0]+_PtG[1])/2, el.vecX(), el.vecY(), 0,-1.5);

//Create elemitem for dxaoutput.
Map itemMapDPC= Map();
itemMapDPC.setString("OMSCHRIJVING", "Lood slabbe " + dQuality + " ponds");
itemMapDPC.setString("LENGTE", dLength + U(100) * int(dLength/U(1100)));
itemMapDPC.setString("BREEDTE", dWidth);
itemMapDPC.setString("DIKTE","");
itemMapDPC.setString("DIAMETER","");
itemMapDPC.setString("AANTAL",1); 
itemMapDPC.setString("MATERIAAL","Lood");
itemMapDPC.setString("ARTIKELNUMMER","5500" + dQuality);
ElemItem itemDPC(1, T("LOOD-SLABBE"), _Pt0, el.vecZ(), itemMapDPC);
itemDPC.setShow(_kNo);
el.addTool(itemDPC);

/*
//Place dimension for overlap.
PlaneProfile ppEl = el.profBrutto(0);
PLine arPlEl[] = ppEl.allRings();
if(arPlEl.length()==0)return;
PLine plEl = arPlEl[0];
Point3d arPtDim[0];
if(ppEl.pointInProfile(_PtG[0]) == _kPointOutsideProfile){
  arPtDim.append(plEl.closestPointTo(_PtG[0]));
  arPtDim.append(_PtG[0]);
}
else if(ppEl.pointInProfile(_PtG[1]) == _kPointOutsideProfile){
  arPtDim.append(plEl.closestPointTo(_PtG[1]));
  arPtDim.append(_PtG[1]);
}

if(arPtDim.length() > 0){
  DimLine dimL(arPtDim[0] + el.vecY() * U(25), el.vecX(), el.vecY());
  Dim dim(dimL, arPtDim, "<>", "<>", _kDimDelta);
  dp.draw(dim);
}
*/

//For debugging purpose only. Draw entities.
if(_bOnDebug){
  Beam arBm[] = el.beam();
  Display dpDebug(32);
  for(int i=0; i<arBm.length(); i++){
//    dpDebug.draw(arBm[i].realBody());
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





#End
