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

#End
