#Version 7
#BeginDescription











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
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
* Change: Place text
*
* Revised: Anno Sportel 060123 (v1.03)
* Change: Strip movable in el.vecZ() direction, option to rotate strip.
*
* Revised: Anno Sportel 060223 (v1.04)
* Change: Translate tsl.
*
* Revised: Anno Sportel 060315 (v1.05)
* Change: Build in check for valid dimensions
*
*/

//script uses millimeters
Unit(1,"mm");

String arSType[] = {
	"Strip 8x200x265",
	"Strip 8x200x290",
	"Strip 8x200x315",
	"Strip 8x200x340",
	"Hoekstaal 100x150x8",
	"Hoekstaal 100x100x8"
};

String arSArtNr[] = {
	"900043",
	"900043",
	"900043",
	"900043",
	"900043",
	"900043"
};

double arDWidth[] = {
	U(200),
	U(200),
	U(200),
	U(200),
	U(80),
	U(80)	
};
double arDLength1[] = {
	U(120),
	U(120),
	U(120),
	U(120),
	U(100),
	U(100)
};
double arDLength2[] = {
	U(145),
	U(170),
	U(195),
	U(220),
	U(150),
	U(100)
};
PropString sType(0, arSType, T("Type"));

String sArtNr = arSArtNr[arSType.find(sType)];
double dW = arDWidth[arSType.find(sType)];
double dL1 = arDLength1[arSType.find(sType)];
double dL2 = arDLength2[arSType.find(sType)];

PropDouble dThickness(0, U(8), T("Dikte"));
PropDouble dWidth(1, dW, T("Breedte"));
PropDouble dLength1(2, dL1, T("Lengte 1"));
PropDouble dLength2(3, dL2, T("Lengte 2"));

PropDouble dAngle(4,0,T("Hoek"));
dAngle.setFormat(_kAngle);

PropString sDimStyle(2,_DimStyles, T("Dimension style"));

if( _kNameLastChangedProp == T("Type") ){
  int nIndex = arSType.find(sType);
  dThickness.set(U(8));
  dWidth.set(arDWidth[nIndex]);
  dLength1.set(arDLength1[nIndex]);
  dLength2.set(arDLength2[nIndex]);
  sArtNr = arSArtNr[nIndex];
}
if( dW != dWidth || dL1 != dLength1 || dL2 != dLength2 || U(8) != dThickness ){
  sArtNr = "900043";
}

//Check if dimensions of metalpart are set
if( dThickness == 0 || dWidth == 0 || dLength1 == 0 || dLength2 ==0 ){
	reportError("\nEén, of meer, van de afmetingen van de hoekbeugel staat op 0.\n\tDikte = "+dThickness+"\n\tBreedte = "+dWidth+"\n\tLengte 1 = "+dLength1+"\n\tLengte 2 = "+dLength2);
}


//Insert
if(_bOnInsert){
  //Select a beam
  Beam bm = getBeam(T("Selecteer een balk"));

  _Beam.append(bm);
  //Select insertion point
  _Pt0 = getPoint(T("Selecteer een invoegpunt"));
  Line ln(bm.ptCen(), bm.vecX());
  _Pt0 = ln.closestPointTo(_Pt0);
  
  //Select a side
  _PtG.append(getPoint(T("Selecteer een kant")));

  showDialogOnce();
  return;
}

//Check if there are two beams selected.
if(_Beam.length() == 0 || _PtG.length() != 1){ eraseInstance();return; }

//Element where beams belong to.
Element el = _Beam[0].element();

if( !el.bIsValid() )return;

assignToElementGroup(el);

Beam bm = _Beam[0];

//coordsys of element
CoordSys csEl = el.coordSys();

//Set vectors
Vector3d vx = bm.vecX();
Vector3d vz = csEl.vecZ();
Vector3d vy = vz.crossProduct(vx);

//Keep _Pt0 on axis of beam. Movement in the z-axis of the element allowed.
Plane pn(bm.ptCen(), vy);
Line ln(_Pt0, vy);
_Pt0 = ln.intersect(pn,0);

int nSide = 1;
if( vy.dotProduct(_PtG[0] - _Pt0) < 0 ){
  nSide = -1;
}
Plane pn2(bm.ptCen() + vy * nSide * 0.5 * bm.dD(vy), vy);
Line ln2(_PtG[0], vy);
_PtG[0] = ln2.intersect(pn2,0);
_PtG[0] = ln.closestPointTo(_PtG[0]);


//Debug, view vectors
vx.vis(_Pt0,1);
vy.vis(_Pt0,3);
vz.vis(_Pt0,150);

Point3d ptInsert = _Pt0 + nSide * vy * 0.5 * bm.dW() + vz * 0.5 * bm.dH();
ptInsert.vis(6);

MetalPart mp1(ptInsert, vx.rotateBy(dAngle,vy), vy, vz.rotateBy(dAngle,vy), dWidth, dLength1, dThickness, 0, nSide, -1);
MetalPart mp2(ptInsert, vx.rotateBy(dAngle,vy), vy, vz.rotateBy(dAngle,vy), dWidth, dThickness, dLength2, 0, nSide, -1);

//Display text.

double dDesignLength = dLength1 + dLength2;
Display dp(-1);
dp.dimStyle(sDimStyle);
Point3d ptText = ptInsert + nSide * vy * dp.textHeightForStyle("Text", sDimStyle);
dp.draw(dLength1+" x "+dLength2,ptText, -vy, vx, -nSide,1.5);
dp.draw(dWidth+" x "+dThickness,ptText, -vy, vx, -nSide,-1.5);

Map itemMap = Map();
itemMap.setString("OMSCHRIJVING", "STALEN HOEKBEUGEL "+dLength1+"/"+dLength2+"."+dWidth+"."+dThickness);
itemMap.setString("LENGTE", dDesignLength);
itemMap.setString("BREEDTE", dWidth);
itemMap.setString("DIKTE",dThickness);
itemMap.setString("DIAMETER","");
itemMap.setString("AANTAL",1); 
itemMap.setString("MATERIAAL","STAAL THERMISCH VERZINKT");
itemMap.setString("ARTIKELNUMMER",sArtNr);
ElemItem item(1, T("SCHOORSTEENBEUGEL"), _Pt0, el.vecZ(), itemMap);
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
