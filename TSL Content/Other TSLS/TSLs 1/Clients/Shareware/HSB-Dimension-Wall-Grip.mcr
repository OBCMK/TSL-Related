#Version 7
#BeginDescription









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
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
* Revised: Anno Sportel 041102
* Change:  Add check on type of connection
*
* Revised: Anno Sportel 050729
* Change: Make tsl work if viewport is mirrored.
*
* Revised: Kris Riemslagh 061115, increased version to 1.0
* Change: Added a property to toggle grippoints of the dimlocations on.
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

// --------------------------------
// KR: 15nov06 define the property to toggle the grippoint support
String arYN[]={T("Yes"),T("No")};
PropString sUseGripPoints(2,arYN,"Use grip points",1);
int bUseGrip = (sUseGripPoints==arYN[0]);
if (bUseGrip==FALSE) // reset the existing grippoints
  _PtG.setLength(0); // remove all grippoints
if (bUseGrip==TRUE) // disable other properties that do not make sense anymore
  dDimOff.setReadOnly(TRUE);
int nActiveGripIndex = -1; // variable used keep track of grippoint index
// --------------------------------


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

//Mirrored = -1; NOT mirrored = 1.
int bVpIsMirrored = 1;
Vector3d vElZPs = el.vecZ();
vElZPs.transformBy(ms2ps);
if( vElZPs.dotProduct(_ZW) < 0 ) bVpIsMirrored = -1;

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
Line lnMsX(el.ptOrg() + vy * dMaxY, bVpIsMirrored * vx);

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
DimLine dimLnBottomPlate(ptMinY - vy * dDimOff, bVpIsMirrored * vx, vy);
// --------------------------------
// KR: 15nov06 modify the location of the dimline
if (bUseGrip) { // correct dimLnBottomPlate with grip point
	Point3d ptCurr = dimLnBottomPlate.ptOrg();
	nActiveGripIndex++;
	ptCurr.transformBy(ms2ps); // grips work in PS
	for (int i=_PtG.length(); i<=nActiveGripIndex; i++) _PtG.append(ptCurr);
	Point3d ptG = _PtG[nActiveGripIndex];
	Vector3d vecMove = ptG-ptCurr;
	vecMove.transformBy(ps2ms); // move needs to be done in MS
	dimLnBottomPlate.transformBy(vecMove);
}
// --------------------------------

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
  DimLine dimLn(ptMaxY + vy * dDimOff, bVpIsMirrored * vx, vy);
// --------------------------------
// KR: 15nov06 modify the location of the dimline
if (bUseGrip) { // correct dimLnwith grip point
	Point3d ptCurr = dimLn.ptOrg();
	nActiveGripIndex++;
	ptCurr.transformBy(ms2ps); // grips work in PS
	for (int i=_PtG.length(); i<=nActiveGripIndex; i++) _PtG.append(ptCurr);
	Point3d ptG = _PtG[nActiveGripIndex];
	Vector3d vecMove = ptG-ptCurr;
	vecMove.transformBy(ps2ms); // move needs to be done in MS
	dimLn.transformBy(vecMove);
}
// --------------------------------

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
  DimLine dimLnDiag(ptMinX, bVpIsMirrored * vDiag, vPerp);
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
Point3d p = ptMin; p.transformBy(ms2ps); p.vis(3);
    //check if beam has t-connection
    Beam arBmTConnection[] = arBmTopLeft[i].filterBeamsTConnection(arBm, U(10), TRUE);
    int nHasTConnection = TRUE;
    if( arBmTConnection.length() == 0 ){
      nHasTConnection = FALSE;
    }
    if( sDim == "Shortest" ){ //Shortest length
      if(nHasTConnection){
        ptMin = ptMin + arBmTopLeft[i].vecX() * ( arBmTopLeft[i].dW() / tan(vx.angleTo(arBmTopLeft[i].vecX())) );
      }
      else{
        ptMin = ptMin + arBmTopLeft[i].vecX() * arBmTopLeft[i].dW() * tan(vx.angleTo(arBmTopLeft[i].vecX()));
      }
    }
    else if( sDim == "Overall" ){ //Overall length
      if( nHasTConnection ){
        ptMin = ptMin - arBmTopLeft[i].vecX() * ( dBottomPlateW / sin(vx.angleTo(arBmTopLeft[i].vecX())) );
      }
      else{
        //Leave ptMin as it is.
      }
    }
Point3d pMin = ptMin; pMin.transformBy(ms2ps); pMin.vis(1);
    arPtDimTopLeft.append(ptMin);
    arPtDimTopLeft.append(ptMax);
  }
  Vector3d vLine = arBmTopLeft[0].vecX();
  if( vx.dotProduct(vLine) < 0 ) vLine = -vLine;
  Vector3d vPerp = vz.crossProduct(vLine);
  for(int i=0;i<arPtDimTopLeft.length(); i++){
    arPtDimTopLeft[i] = arPtDimTopLeft[i] + vPerp * 0.5 * arBmTopLeft[0].dW();
  }
  DimLine dimLnTopLeft(arPtDimTopLeft[0] + vPerp * dDimOff, bVpIsMirrored *vLine, vPerp);
// --------------------------------
// KR: 15nov06 modify the location of the dimline
if (bUseGrip) { // correct dimLnTopLeft with grip point
	Point3d ptCurr = dimLnTopLeft.ptOrg();
	nActiveGripIndex++;
	ptCurr.transformBy(ms2ps); // grips work in PS
	for (int i=_PtG.length(); i<=nActiveGripIndex; i++) _PtG.append(ptCurr);
	Point3d ptG = _PtG[nActiveGripIndex];
	Vector3d vecMove = ptG-ptCurr;
	vecMove.transformBy(ps2ms); // move needs to be done in MS
	dimLnTopLeft.transformBy(vecMove);
}
// --------------------------------

  Dim dimTopLeft(dimLnTopLeft, arPtDimTopLeft, "<>", "<>", _kDimDelta);
  
  dimTopLeft.transformBy(ms2ps);
dp.color(3);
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
    //check if beam has t-connection
    Beam arBmTConnection[] = arBmTopLeft[i].filterBeamsTConnection(arBm, U(10), TRUE);
    int nHasTConnection = TRUE;
    if( arBmTConnection.length() == 0 ){
      nHasTConnection = FALSE;
    }
    if( sDim == "Shortest" ){ //Shortest length
      if(nHasTConnection){
        ptMin = ptMin - arBmTopRight[i].vecX() * ( arBmTopRight[i].dW() / tan(vx.angleTo(arBmTopRight[i].vecX())) );
      }
      else{
        ptMin = ptMin - arBmTopRight[i].vecX() * arBmTopRight[i].dW() * tan(vx.angleTo(arBmTopRight[i].vecX()));
      }        
    }
    else if( sDim == "Overall" ){ //Overall length
      if(nHasTConnection){
        ptMin = ptMin - arBmTopRight[i].vecX() * ( dBottomPlateW / sin(vx.angleTo(arBmTopRight[i].vecX())) );
      }
      else{
        //Leave ptMin as it is.
      }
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
  DimLine dimLnTopRight(arPtDimTopRight[0] + vPerp * dDimOff, bVpIsMirrored * vLine, vPerp);
// --------------------------------
// KR: 15nov06 modify the location of the dimline
if (bUseGrip) { // correct dimLnTopRight with grip point
	Point3d ptCurr = dimLnTopRight.ptOrg();
	nActiveGripIndex++;
	ptCurr.transformBy(ms2ps); // grips work in PS
	for (int i=_PtG.length(); i<=nActiveGripIndex; i++) _PtG.append(ptCurr);
	Point3d ptG = _PtG[nActiveGripIndex];
	Vector3d vecMove = ptG-ptCurr;
	vecMove.transformBy(ps2ms); // move needs to be done in MS
	dimLnTopRight.transformBy(vecMove);
}
// --------------------------------

  Dim dimTopRight(dimLnTopRight, arPtDimTopRight, "<>", "<>", _kDimDelta);
  
  dimTopRight.transformBy(ms2ps);
  dp.draw(dimTopRight);
}

//DimLine element height
//Define dimline
DimLine dimLnElementHeight(ptMinY - vx * dDimOff, vy, bVpIsMirrored * -vx);
// --------------------------------
// KR: 15nov06 modify the location of the dimline
if (bUseGrip) { // correct dimLnElementHeight with grip point
	Point3d ptCurr = dimLnElementHeight.ptOrg();
	nActiveGripIndex++;
	ptCurr.transformBy(ms2ps); // grips work in PS
	for (int i=_PtG.length(); i<=nActiveGripIndex; i++) _PtG.append(ptCurr);
	Point3d ptG = _PtG[nActiveGripIndex];
	Vector3d vecMove = ptG-ptCurr;
	vecMove.transformBy(ps2ms); // move needs to be done in MS
	dimLnElementHeight.transformBy(vecMove);
}
// --------------------------------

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!:`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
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
<`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V10`
`








#End
