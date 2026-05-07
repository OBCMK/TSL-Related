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
* Revised: Anno Sportel 041129 (v1.01)
* Change: First revision
*
* Revised: Anno Sportel 050111 (v1.02)
* Change: Same look and feel as the HSB-Materiaallijst
*
* Revised: Anno Sportel 050211 (v1.03)
* Change: Check if there is a Block in MS. If not stop executing this script.
*
* Revised: Anno Sportel 060223 (v1.04)
* Change: Translate tsl
*
*/

Unit(1,"mm"); // script uses mm

PropDouble propDCH(0,1.7,T("Tekst hoogte"));
//PropDouble propDCW(3,2,"character width");

PropInt nColorIndex(0,3,T("Kleur"));
//PropInt propTextHeight(8,10,"Text height

PropString sHeader(0,T("Met het element meeleveren"),T("Tabel naam"));

//Used to set the dimensioning layout.
PropString sDimLayout(1,_DimStyles,"Dimension layout");

double DCH =propDCH;//10;
double DCW =propDCH;//10;

if (_bOnInsert) {
    _Pt0 = getPoint(T("Selecteer een punt.\nNOTE: Dit wordt de rechterbovenhoek van de tabel.")); // select point
  Viewport vp = getViewport(T("Selecteer de viewport waarin het element staat.")); // select viewport
  _Viewport.append(vp);

  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(-1); // use color of entity for frame
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

if (_bOnDebug) {
// draw the scriptname at insert point
//dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

String arSKey[0];
String arSValue[0];
String arSUnit[0];
TslInst arTsl[] = el.tslInst();
for(int i=0;i<arTsl.length();i++){
  if(arTsl[i].scriptName() != "SW-BlockMS") continue;
  
  Map mapBlock = arTsl[i].map();

  for(int j=0;j<mapBlock.length();j++){
    arSKey.append(mapBlock.keyAt(j));
    arSValue.append(mapBlock.getInt(mapBlock.keyAt(j)));
    arSUnit.append("stuks.");
  }
 
  break;
}

if(arSKey.length() == 0 || arSValue.length() == 0 || arSUnit.length() == 0) return;

// find out colomn widths
int nW0 = arSKey[0].length();
int nW1 = arSValue[0].length();
int nW2 = arSUnit[0].length();

int nNum = arSKey.length();

for (int l=0; l<nNum; l++) {
  if (nW0<arSKey[l].length()) nW0 = arSKey[l].length();
  if (nW1<arSValue[l].length()) nW1 = arSValue[l].length();
  if (nW2<arSUnit[l].length()) nW2 = arSUnit[l].length();
}

// ------- Draw outher border -------------
// calculate the total border width and height
int nWH = sHeader.length() + 2; // header width in number of characters
int nWC = (nW0 + nW1 + nW2 + 6); // coloms width in number of characters

int nWT = (nWH<nWC)?nWC:nWH; // total table width
double dWT = nWT*DCW;
double dHT = 2*nNum*propDCH+ 4*DCH; // 4 is the height of the header
Point3d ptLL = _Pt0 - dHT*_YW;
Point3d ptUR = _Pt0 + dWT*_XW;
Point3d ptLR = ptLL + dWT*_XW;
Point3d ptUL = _Pt0;
PLine plBorder(ptLL,ptLR,ptUR,ptUL);
plBorder.addVertex(ptLL);
dp.draw(plBorder);

// ------- Draw header -------------
Point3d ptL0 = ptUL; // start from upper left
Point3d pt = ptL0 + DCW*_XW - DCH*_YW; 	
pt.vis(); 
dp.color(nColorIndex);
dp.draw(sHeader,pt,_XW,_YW,1,-1);
dp.color(-1);
Point3d ptHL = ptL0 - 3*DCH*_YW;
PLine plHeaderLine(ptHL, ptHL + dWT*_XW ); 
dp.draw(plHeaderLine);

// ------- Draw inner vertical lines -------------
// calculate the total border width and height
Point3d ptT = ptHL;
Point3d ptB = ptLL;
PLine plLineV(ptT,ptB);
Vector3d vecMove(0,0,0);
vecMove = 2*DCW*_XW + nW0*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*DCW*_XW + nW1*DCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);

// ------- Draw text -------------
ptL0 = ptUL - 4*DCH*_YW; // start from upper left, subtract header
for (int l=0; l<nNum; l++) { // loop over each line.
  if (l==0) dp.color(nColorIndex);
  else dp.color(-1);

  Point3d ptL = ptL0 - 2*DCH*l*_YW;
  Point3d pt = ptL;

  // horizontal line.
  if (l!=0) {
    Point3d ptLn = ptL + 0.4*DCH*_YW;
    PLine plLineH(ptLn, ptLn + dWT*_XW ); 
    dp.draw(plLineH);
  }

  // left alignment
  pt =pt+ 1*DCW*_XW ; 	pt.vis(); dp.draw(arSKey[l],pt,_XW,_YW,1,-1); // left
  pt = pt + 2*DCW*_XW+ (nW0+nW1)*DCW*_XW ; 	pt.vis(); dp.draw(arSValue[l],pt,_XW,_YW,-1,-1);//right
  pt = pt + 2*DCW*_XW; 	pt.vis(); dp.draw(arSUnit[l],pt,_XW,_YW,1,-1);//left
}






















#End
#BeginThumbnail







#End
