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
* Revised: Anno Sportel 040803
* Change:  First revision
*
*/


Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
//Used to set the distance of the text to the dimline
PropDouble dTextOff(1,U(100),T("Distance text"));
//Used to define the dimpoints (default: longest)
String arSDim[] = {T("Shortest"), T("Longest"), T("Overall")};
PropString sDim(0,arSDim,T("Diagonal dimension style"),1);
//Used to set the dimensioning layout.
PropString sDimLayout(1,_DimStyles,T("Dimension layout"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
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
CoordSys csEl = el.coordSys();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Vectors in paper space
Vector3d vxps = _XW;//vx; vxps.transformBy(ms2ps);
Vector3d vyps = _YW;//vy; vyps.transformBy(ms2ps);
Vector3d vzps = _ZW;//vz; vzps.transformBy(ms2ps);

Beam arBm[] = el.beam();
//Calculate top beam

double dBottomPlateW = el.dBeamHeight(); // default value

Point3d ptTop;

int nMinMaxSet = FALSE;
double dMin;
double dMax;
Beam arBmBottomPlate[0];
Beam arBmTopPlate[0];
Beam arBmTopLeft[0];
Beam arBmTopRight[0];
for(int i=0; i<arBm.length(); i++){
  if( arBm[i].name("hsbId") == "3" ) arBmTopLeft.append(arBm[i]);
  if( arBm[i].name("hsbId") == "5" ) arBmTopRight.append(arBm[i]);
  if( !arBm[i].vecX().isParallelTo(vx) ) continue;
  double dDist = vy.dotProduct(arBm[i].ptCen() - el.ptOrg());
  if( !nMinMaxSet ){
    nMinMaxSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    arBmBottomPlate.append(arBm[i]);
    arBmTopPlate.append(arBm[i]);
  }
  else{
    if( dMin - dDist > U(0.5) ){
      dMin = dDist;
      arBmBottomPlate.setLength(0);
      arBmBottomPlate.append(arBm[i]);
    }
    if( abs(dDist - dMin) < U(0.5) ){
      arBmBottomPlate.append(arBm[i]);
    }
    if( dDist - dMax > U(0.5) ){
      dMax = dDist;
      arBmTopPlate.setLength(0);
      arBmTopPlate.append(arBm[i]);
    }
    if( abs(dDist - dMax) < U(0.5) ){
      arBmTopPlate.append(arBm[i]);
    }
  }
}

//Calculate extreme points in vx and vy direction. Only zone 0.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
for(int i=0; i<arBm.length(); i++){
  Body bd = arBm[i].realBody();
  Point3d arPt[] = bd.allVertices();

  for(int j=0; j<arPt.length(); j++){
    double dDistY = vy.dotProduct(arPt[j] - el.ptOrg());
    if( !nYSet ){
      nYSet = TRUE;
      dMaxY = dDistY;
      dMinY = dDistY;
    }
    else{
      if( (dDistY - dMaxY) > U(0.1) ){
        dMaxY = dDistY;
      }
      else if( (dMinY - dDistY) > U(0.1) ){
        dMinY = dDistY;
      }
    }
    
    //exclude beams with specified beamcode in calculation in el.vecX() direction. (OPM)
    if(arBmTopPlate.find(arBm[i]) != -1 && arBmBottomPlate.find(arBm[i]) == -1) continue;
    double dDistX = vx.dotProduct(arPt[j] - el.ptOrg());
    if( !nXSet ){
      nXSet = TRUE;
      dMaxX = dDistX;
      dMinX = dDistX;
    }
    else{
      if( (dDistX - dMaxX) > U(0.1) ){
        dMaxX = dDistX;
      }
      else if( (dMinX - dDistX) > U(0.1) ){
        dMinX = dDistX;
      }
    }    
  }
}
ptMaxX = el.ptOrg() + vx * dMaxX + vy * dMinY;
ptMinX = el.ptOrg() + vx * dMinX + vy * dMinY;
ptMaxY = el.ptOrg() + vy * dMaxY + vx * dMinX;
ptMinY = el.ptOrg() + vy * dMinY + vx * dMinX;
//extreme points calculated
ptTop = ptMaxY;

Point3d p1 = ptMinX; p1.transformBy(ms2ps); p1.vis(3);

//Line to order points
Line lnMsX(el.ptOrg() + vy * dMaxY, vx);

//array's with dimpoints for bottom plate.
Point3d arPtDimBottomPlate[0];
for(int i=0; i<arBmBottomPlate.length(); i++){
  dBottomPlateW = arBmBottomPlate[i].dW();
  arPtDimBottomPlate.append(arBmBottomPlate[i].ptRef() + 
                            arBmBottomPlate[i].vecX() * arBmBottomPlate[i].dLMin() - 
                            vy * 0.5 * arBmBottomPlate[i].dW());
  arPtDimBottomPlate.append(arBmBottomPlate[i].ptRef() +
                            arBmBottomPlate[i].vecX() * arBmBottomPlate[i].dLMax() -
                            vy * 0.5 * arBmBottomPlate[i].dW());
}

//DimLine bottom plate
//Define dimline
DimLine dimLnBottomPlate(ptMinY - vy * dDimOff, vx, vy);
Dim dimBottomPlate(dimLnBottomPlate, arPtDimBottomPlate, "<>", "<>", _kDimDelta);
dimBottomPlate.transformBy(ms2ps);
//Draw dimline
dp.draw(dimBottomPlate);
//Draw name of dimline
//Point3d ptName = dimLn.ptOrg() - vx * dTextOff;
//ptName.transformBy(ms2ps);
//dp.draw(sName, ptName, vxps, vyps, -1, 0);


//array's with dimpoints/objects.
Point3d arPtDimTopPlate[0];
for(int i=0; i<arBmTopPlate.length(); i++){
  if( arBmBottomPlate.find(arBmTopPlate[i]) == -1){
    arPtDimTopPlate.append(arBmTopPlate[i].ptRef() +
                           arBmTopPlate[i].vecX() * arBmTopPlate[i].dLMin() +
                           vy * 0.5 * arBmTopPlate[i].dW());
    arPtDimTopPlate.append(arBmTopPlate[i].ptRef() +
                           arBmTopPlate[i].vecX() * arBmTopPlate[i].dLMax() +
                           vy * 0.5 * arBmTopPlate[i].dW());
  }
}

if(arPtDimTopPlate.length() != 0){
  arPtDimTopPlate.append(ptMinX + vy * dMaxY);
  arPtDimTopPlate.append(ptMaxX + vy * dMaxY);

  //Dimline Topplate.
  ////Order points
  //arPtDim = lnMsX.projectPoints(arPtDim);
  arPtDimTopPlate = lnMsX.orderPoints(arPtDimTopPlate);
  //Define dimline
  DimLine dimLn(ptMaxY + vy * dDimOff, vx, vy);
  Dim dim(dimLn, arPtDimTopPlate, "<>", "<>", _kDimDelta);
  dim.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dim);
  ////Draw name of dimline
  //Point3d ptName = dimLn.ptOrg() - vx * dTextOff;
  //ptName.transformBy(ms2ps);
  //dp.draw(sName, ptName, vxps, vyps, -1, 0);

  //Diagonal dim line.
  Vector3d vDiag = (el.ptOrg() + vx * dMaxX + vy * dMaxY) - (el.ptOrg() + vx * dMinX + vy * dMinY);
  vDiag.normalize();
  Vector3d vPerp = vz.crossProduct(vDiag);
  DimLine dimLnDiag(ptMinX, vDiag, vPerp);
  Dim dimDiag(dimLnDiag, "<>", "<>", _kDimDelta);
  dimDiag.append(el.ptOrg() + vx * dMaxX + vy * dMaxY);
  dimDiag.append(el.ptOrg() + vx * dMinX + vy * dMinY);
  dimDiag.transformBy(ms2ps);
  //Draw dimline
  dp.draw(dimDiag);
}

if( arBmTopLeft.length() != 0 ){
  Point3d arPtDimTopLeft[0];
  for( int i=0;i<arBmTopLeft.length();i++ ){
    Point3d ptMin = arBmTopLeft[i].ptRef() + arBmTopLeft[i].vecX() * arBmTopLeft[i].dLMin();
    Point3d ptMax = arBmTopLeft[i].ptRef() + arBmTopLeft[i].vecX() * arBmTopLeft[i].dLMax();
    if( vx.dotProduct(arBmTopLeft[i].vecX()) < 0 ){
      Point3d ptTemp = ptMin;
      ptMin = ptMax;
      ptMax = ptTemp;
    }
    ptTop = ptMax + vy * vy.dotProduct(ptMaxY - ptMax);
Point3d p = ptTop; p.transformBy(ms2ps); p.vis(1);
    if( sDim == "Shortest" ){ //Shortest length
      ptMin = ptMin + vx * ( arBmTopLeft[i].dW() / sin(vx.angleTo(arBmTopLeft[i].vecX())) );
    }
    else if( sDim == "Overall" ){ //Overall length
      ptMin = ptMin - arBmTopLeft[i].vecX() * ( dBottomPlateW / sin(vx.angleTo(arBmTopLeft[i].vecX())) );
    }
    arPtDimTopLeft.append(ptMin);
    arPtDimTopLeft.append(ptMax);
  }
  Vector3d vLine = arBmTopLeft[0].vecX();
  if( vx.dotProduct(vLine) < 0 ) vLine = -vLine;
  Vector3d vPerp = vz.crossProduct(vLine);
  for(int i=0;i<arPtDimTopLeft.length(); i++){
    arPtDimTopLeft[i] = arPtDimTopLeft[i] + vPerp * 0.5 * arBmTopLeft[0].dW();
  }
  DimLine dimLnTopLeft(arPtDimTopLeft[0] + vPerp * dDimOff, vLine, vPerp);
  Dim dimTopLeft(dimLnTopLeft, arPtDimTopLeft, "<>", "<>", _kDimDelta);
  
  dimTopLeft.transformBy(ms2ps);
  dp.draw(dimTopLeft);
}

if( arBmTopRight.length() != 0 ){
  Point3d arPtDimTopRight[0];
  for( int i=0;i<arBmTopRight.length();i++ ){
    Point3d ptMin = arBmTopRight[i].ptRef() + arBmTopRight[i].vecX() * arBmTopRight[i].dLMin();
    Point3d ptMax = arBmTopRight[i].ptRef() + arBmTopRight[i].vecX() * arBmTopRight[i].dLMax();
    if( vx.dotProduct(arBmTopRight[i].vecX()) > 0 ){
      Point3d ptTemp = ptMin;
      ptMin = ptMax;
      ptMax = ptTemp;
    }
    if( sDim == "Shortest" ){ //Shortest length
      ptMin = ptMin - vx * ( arBmTopRight[i].dW() / sin(vx.angleTo(arBmTopRight[i].vecX())) );
    }
    else if( sDim == "Overall" ){ //Overall length
      ptMin = ptMin - arBmTopRight[i].vecX() * ( dBottomPlateW / sin(vx.angleTo(arBmTopRight[i].vecX())) );
    }
    arPtDimTopRight.append(ptMin);
    arPtDimTopRight.append(ptMax);
  }
  Vector3d vLine = arBmTopRight[0].vecX();
  if( vx.dotProduct(vLine) < 0 ) vLine = -vLine;
  Vector3d vPerp = vz.crossProduct(vLine);
  for(int i=0;i<arPtDimTopRight.length(); i++){
    arPtDimTopRight[i] = arPtDimTopRight[i] + vPerp * 0.5 * arBmTopRight[0].dW();
  }
  DimLine dimLnTopRight(arPtDimTopRight[0] + vPerp * dDimOff, vLine, vPerp);
  Dim dimTopRight(dimLnTopRight, arPtDimTopRight, "<>", "<>", _kDimDelta);
  
  dimTopRight.transformBy(ms2ps);
  dp.draw(dimTopRight);
}

//DimLine element height
//Define dimline
DimLine dimLnElementHeight(ptMinY - vx * dDimOff, vy, -vx);
Dim dimElementHeight(dimLnElementHeight, "<>", "<>", _kDimDelta);
dimElementHeight.append(ptMinX);
dimElementHeight.append(ptTop);
dimElementHeight.transformBy(ms2ps);
//Draw dimline
dp.draw(dimElementHeight);

// Debug only
if(_bOnDebug){
  Beam arBm[] = el.beam(); // collect all beams
  Sheet arShs1[] = el.sheet(1);
  Sheet arShs6[] = el.sheet(-1);
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs1.length();i++){
    Body bdSh1 = arShs1[i].realBody();
    bdSh1.transformBy(ms2ps);
    dp.color(2);
  //  dp.draw(bdSh1);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(5);
    dp.draw(bdSh6);
  }
  dp.color(1);
}   





#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#BA"!CT-*^MA75[!M.S=VSBB^M@OK8
M=Y+8)XX&:7,A<R_&PUHV49(X/O333&I)Z#:8PH`*`"@`H`*`"@!\<9DS@CCU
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
1%`!0`4`%`!0`4`%`!0``_]D4
`

#End
