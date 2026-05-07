#Version 7
#BeginDescription
Deze TSL, maatvoert de sporen die tegen een balk/plank aanlopen met de balkcode die boven in de tsl staat.
Als de TSL in de template geplaatst wordt moet er een kant opgegeven worden waar de tsl geplaatst wordt. Als er aan alle vier de kanten (links-boven, rechts-boven, links-onder, rechts-onder) maatvoering moet komen te staan, moet de tsl 4 keer ingevoegd worden.
Op het moment dat er niets te maatvoeren valt, zal er in de linkeronderhoek van de layout een tekst (de kant van de maatvoering) komen te staan.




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
* Revised: Anno Sportel 040712
* Change:  First revision
*
* Revised: Anno Sportel 050214
* Change:  Improve this TSL
*
* Revised: Anno Sportel 050217
* Change:  Filter points that are not touching main bean.
*
* Revised: Anno Sportel 050817
* Change: Correct way of finding the right side for the dimline..
*
*/

String arSBeamCode[] = {
  "K","H"
};

Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));

//Used to set the dimension line to specific side of the element.
String sArAlignment[] = {T("Top-left"),T("Bottom-left"), T("Bottom-right"), T("Top-right")};
PropString sAlignment(1,sArAlignment,T("Alignment"));
int nAlignment = sArAlignment.find(sAlignment,0);

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Right")};
int nArSide[]={-1, 1};
PropString sSide(2,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(3,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];
 
String sArStartDim[]={T("Left"),T("Right")};
int nArStartDim[]={1,-1};
PropString sStartDim(4,sArStartDim,T("Start dimensionsing"));
int nStartDim = nArStartDim[sArStartDim.find(sStartDim,0)];

//Used to set the dimension style
String sArDimStyle[] =		{	T("Delta")+" "+T("perpendicular"),
								T("Delta")+" "+T("parallel"),
								T("Cummulative")+" "+T("perpendicular"),
								T("Cummalative")+" "+T("parallel"),
								T("Both")+" "+T("perpendicular"),
								T("Both")+" "+T("parallel"),
								T("Delta")+" "+T("parallel")+", "+T("Cummalative")+" "+T("perpendicular"),
								T("Delta")+" "+T("perpendicular")+", "+T("Cummalative")+" "+T("parallel")
							};
PropString sDimStyle(5,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

PropString sDimLayout(6,_DimStyles,T("Dimension layout"),0);

//Color of dimlines
PropInt nDimColor(0,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);

//Insert
if (_bOnInsert) {
  //select viewport
  Viewport vp = getViewport(T("Select a viewport."));
  _Viewport.append(vp);

  //Show dialog to fill in properties
  showDialogOnce();
  //return to drawing, _bOnInsert is set to false, and script is executed again.
  return;
}

//set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
//dimstyle was adjusted for display in paper space, sets textHeight
Display dp(nDimColor);
dp.dimStyle(sDimLayout);

//do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

//check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

//Coordinate systems
//coordsys of paperspace
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

//Set vectors.
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

int nZoneIndex = vp.activeZoneIndex();
GenBeam arGBms[] = el.genBeam(); // collect all 

Beam arBm[] = el.beam(); // collect all beams
Sheet arShs4[] = el.sheet(4);
Sheet arShs5[] = el.sheet(5);
Sheet arShs6[] = el.sheet(-1);
if(_bOnDebug){
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs4.length();i++){
    Body bdSh4 = arShs4[i].realBody();
    bdSh4.transformBy(ms2ps);
    dp.color(6);
    //dp.draw(bdSh4);
  }
  for(int i=0;i<arShs5.length();i++){
    Body bdSh5 = arShs5[i].realBody();
    bdSh5.transformBy(ms2ps);
    dp.color(3);
    //dp.draw(bdSh5);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(5);
    //dp.draw(bdSh6);
  }
  dp.color(1);
}

// ***
// Start finding the points for diagonal dimensioning.
// ***
Beam arBms[] = el.beam();
Body arBd[0];
for(int i=0;i<arBms.length();i++){

  arBd.append(arBms[i].realBody());// collect diagonal beams.
}

Point3d ptsMinX[0];
Point3d ptsMaxX[0];
Point3d ptsMinY[0];
Point3d ptsMaxY[0];
   
double dMinX;
double dMaxX;
double dMinY;
double dMaxY;

int boundXSet = FALSE;  
int boundYSet = FALSE;
for (int i=0; i<arBd.length();i++){
  /*  
  if (_bOnDebug) {
    Body drBd = arBd[i];
    drBd.transformBy(ms2ps);
    dp.color(3);
    dp.draw(drBd);
  }
  */
  Point3d pts[] = arBd[i].allVertices();
  for (int j=0;j<pts.length();j++){
    //Place all points in the same plane
    double dCorr = vz.dotProduct(pts[j]-el.ptOrg());
    pts[j] = pts[j]-dCorr*vz;
    
    double dDist = vx.dotProduct(pts[j]-el.ptOrg());
    if(!boundXSet){
      boundXSet = TRUE;
      dMinX = dDist;
      dMaxX = dDist;
      ptsMinX.append(pts[j]);
      ptsMaxX.append(pts[j]);
    }
    else{
      if( (dDist - dMinX)<=0.05 && (dDist - dMinX)>=-0.05 ){ //is dDist between -0.05 and 0.05?
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)<=0.05 && (dDist -dMaxX)>=-0.05 ){
        ptsMaxX.append(pts[j]);
      }
      else if( (dDist - dMinX)<-0.05 ){
        dMinX = dDist;
        ptsMinX.setLength(0);
        ptsMinX.append(pts[j]);
      }
      else if( (dDist - dMaxX)>0.05 ){
        dMaxX = dDist;
        ptsMaxX.setLength(0);
        ptsMaxX.append(pts[j]);
      }
      else{
      }
    }
  
    dDist = vy.dotProduct(pts[j]-el.ptOrg());
    if(!boundYSet){
      boundYSet = TRUE;
      dMinY = dDist;
      dMaxY = dDist;
      ptsMinY.append(pts[j]);
      ptsMaxY.append(pts[j]);
    }
    else{
      if( (dDist - dMinY)<=0.05 && (dDist - dMinY)>=-0.05 ){
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)<=0.05 && (dDist - dMaxY)>=-0.05 ){
        ptsMaxY.append(pts[j]);
      }
      else if( (dDist - dMinY)<-0.05 ){
        dMinY = dDist;
        ptsMinY.setLength(0);
        ptsMinY.append(pts[j]);
      }
      else if( (dDist - dMaxY)>0.05 ){
        dMaxY = dDist;
        ptsMaxY.setLength(0);
        ptsMaxY.append(pts[j]);
      }
      else{
      }
    }
  }
}
Point3d ptMinXMinY;
Point3d ptMinXMaxY;

double dMin;
double dMax;
 
int boundSet = FALSE;
for(int i=0;i<ptsMinX.length();i++){
  double dDist = ptsMinX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinXMinY = ptsMinX[i];
    ptMinXMaxY = ptsMinX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinXMinY = ptsMinX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinXMaxY = ptsMinX[i];
    }
    else{
    }
  }
}

Point3d ptMaxXMinY;
Point3d ptMaxXMaxY; 
boundSet = FALSE;
for(int i=0;i<ptsMaxX.length();i++){
  double dDist = ptsMaxX[i].dotProduct(vy);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxXMinY = ptsMaxX[i];
    ptMaxXMaxY = ptsMaxX[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxXMinY = ptsMaxX[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxXMaxY = ptsMaxX[i];
    }
    else{
    }
  }
}

Point3d ptMinYMinX;
Point3d ptMinYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMinY.length();i++){
  double dDist = ptsMinY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMinYMinX = ptsMinY[i];
    ptMinYMaxX = ptsMinY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMinYMinX = ptsMinY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMinYMaxX = ptsMinY[i];
    }
    else{
    }
  }
}

Point3d ptMaxYMinX;
Point3d ptMaxYMaxX;
boundSet = FALSE;
for(int i=0;i<ptsMaxY.length();i++){
  double dDist = ptsMaxY[i].dotProduct(vx);
  if(!boundSet){
    boundSet = TRUE;
    dMin = dDist;
    dMax = dDist;
    ptMaxYMinX = ptsMaxY[i];
    ptMaxYMaxX = ptsMaxY[i];
  }
  else{
    if(dDist<dMin){
      dMin = dDist;
      ptMaxYMinX = ptsMaxY[i];
    }
    else if(dDist>dMax){
      dMax = dDist;
      ptMaxYMaxX = ptsMaxY[i];
    }
    else{
    }
  }
}
// ***
// End of finding points for diagonal dimensioning.
// ***

Point3d ptElCen = (ptMinXMinY + ptMinXMaxY + ptMaxYMinX + ptMaxYMaxX + ptMaxXMaxY + ptMaxXMinY + ptMinYMaxX + ptMinYMinX)/8;
//Select beams with specific beamcode.
//These beams 
Beam arMainDimBm[0];
for(int i=0;i<arBm.length();i++){
  if( arSBeamCode.find( arBm[i].name("beamcode").token(0) ) != -1 ){
    arMainDimBm.append(arBm[i]);
  }
}

Point3d ptInsMs; // insert point calculated in MS
int nDimLine = FALSE;
// direction of dim
Vector3d vDimX, vDimY;
Point3d pntsMs[0]; // define array of points in MS

for(int i=0;i<arMainDimBm.length(); i++){
  double dBmX = vx.dotProduct(arMainDimBm[i].ptCen() - ptElCen);
  double dBmY = vy.dotProduct(arMainDimBm[i].ptCen() - ptElCen);
  
  Point3d ptMin = arMainDimBm[i].ptRef() + arMainDimBm[i].vecX() * arMainDimBm[i].dLMin();
  Point3d ptMax = arMainDimBm[i].ptRef() + arMainDimBm[i].vecX() * arMainDimBm[i].dLMax();

  double dMinY = vy.dotProduct(ptMin - el.ptOrg());
  double dMaxY = vy.dotProduct(ptMax - el.ptOrg());
  double dMinX = vx.dotProduct(ptMin - el.ptOrg());
  double dMaxX = vx.dotProduct(ptMax - el.ptOrg());

  vDimX = arMainDimBm[i].vecX();
  Body bd( arMainDimBm[i].realBody() );
  Point3d ptM = bd.ptCen();
  Point3d arPtBd[] = bd.allVertices();
  if(dMinY > dMaxY){
    vDimX = -vDimX;
    double dTmp = dMinX;
    dMinX = dMaxX;
    dMaxX = dTmp;
  }

  vDimX.normalize();
  if( dMinX < dMaxX ){
    vDimY = vz.crossProduct(vDimX);
  }
  else{
    vDimY = -vz.crossProduct(vDimX);
  }
  vDimY.normalize();

  if(vx.dotProduct(vDimY) < 0){ // left side
    if(dMinX < dMaxX && nAlignment == 0){ // left-top
      nDimLine = TRUE;
      for(int j=0; j<arPtBd.length(); j++){
        double distZ = vz.dotProduct(arPtBd[j] - ptM);
        double distY = vDimY.dotProduct(arPtBd[j] - ptM);
        if(distZ > 0 && distY < 0){
          pntsMs.append(arPtBd[j]);
        }
      }
      ptInsMs = ptMinXMaxY + vDimY*dDimOff;
    }
    else if(dMinX > dMaxX && nAlignment == 1){  // left-bottom
      nDimLine = TRUE;
      for(int j=0; j<arPtBd.length(); j++){
        double distZ = vz.dotProduct(arPtBd[j] - ptM);
        double distY = vDimY.dotProduct(arPtBd[j] - ptM);
        if(distZ > 0 && distY > 0){
          pntsMs.append(arPtBd[j]);
        }
      }
      ptInsMs = ptMinYMinX - vDimY*dDimOff;
    }
  }
  else{ // right side
    if(dMinX < dMaxX && nAlignment == 2){  // right-bottom
      nDimLine = TRUE;
      for(int j=0; j<arPtBd.length(); j++){
        double distZ = vz.dotProduct(arPtBd[j] - ptM);
        double distY = vDimY.dotProduct(arPtBd[j] - ptM);
        if(distZ > 0 && distY > 0){
          pntsMs.append(arPtBd[j]);
        }
      }
      ptInsMs = ptMinYMaxX - vDimY*dDimOff;
    }
    else if(dMinX > dMaxX && nAlignment == 3){  // right-top
      nDimLine = TRUE;
      for(int j=0; j<arPtBd.length(); j++){
        double distZ = vz.dotProduct(arPtBd[j] - ptM);
        double distY = vDimY.dotProduct(arPtBd[j] - ptM);
        if(distZ > 0 && distY < 0){
          pntsMs.append(arPtBd[j]);
        }
      }
      ptInsMs = ptMaxXMaxY + vDimY*dDimOff;
    }
  }

  // if number of pntsMs is 0
  if(pntsMs.length() == 0){
    continue;
  }

  //Create line. Dimpoints are sort along this line.
  Line lnMSSort(pntsMs[0], vDimX*nStartDim);
  //Create dimline
  DimLine lnMs; // dimline in MS (Model Space)
  if(nAlignment == 1 || nAlignment == 3){
    if( vzps.dotProduct(_ZW) < 0 ){
      lnMs = DimLine(ptInsMs, vDimX, vDimY );
    }
    else{
      lnMs = DimLine(ptInsMs, -vDimX, vDimY );
    }
  }
  else{
    if( vzps.dotProduct(_ZW) < 0 ){
      lnMs = DimLine(ptInsMs, -vDimX, vDimY );
    }
    else{
      lnMs = DimLine(ptInsMs, vDimX, vDimY );
    }
  }

Vector3d vDimXps = vDimX; vDimXps.transformBy(ms2ps);
Vector3d vDimYps = vDimY; vDimYps.transformBy(ms2ps);
Point3d p = pntsMs[0];p.transformBy(ms2ps);
vDimXps.vis(p,1);
vDimYps.vis(p,3);

  Point3d ptFirst = pntsMs[0];
  Point3d ptLast = pntsMs[pntsMs.length() - 1];
  Line ln(ptFirst, vDimX);

  // find beams to dim
  for(int j=0; j<arBms.length(); j++){
    if(arBms[j].name("hsbId") == "4110" || arBms[j].name("hsbId") == "4109"){
      continue;
    }
    int nFactor = nSide;
    if( !arBms[j].vecY().isCodirectionalTo(vx) ){
      nFactor = -nFactor;
    }
    if(arBms[j].vecX().isParallelTo(vy)){
      Point3d ptPlane = arBms[j].ptCen() + arBms[j].vecY() * 0.5 * arBms[j].dW() * nFactor;
      Point3d ptIntersect = ln.intersect(Plane(ptPlane, arBms[j].vecY()),0);

      double dMn = abs( arBms[j].vecX().dotProduct(ptIntersect - arBms[j].ptRef() + arBms[j].vecX() * arBms[j].dLMin()) );
      double dMx = abs( arBms[j].vecX().dotProduct(ptIntersect - arBms[j].ptRef() + arBms[j].vecX() * arBms[j].dLMax()) );
      if( dMn < arMainDimBm[i].dW() ||  dMx < arMainDimBm[i].dW() ){
        if( (vDimX.dotProduct(ptFirst - ptIntersect) * vDimX.dotProduct(ptLast - ptIntersect)) < 0 ){
          pntsMs.append(ptIntersect);
        }
      }
    }
  }
  

  //Order points. First point in array is start of cummulative dimensioning.
  pntsMs = lnMSSort.projectPoints(pntsMs);
  pntsMs = lnMSSort.orderPoints(pntsMs);

  //Add dimpoints to dimline and set the layout of the dimline.  
  Dim dim(lnMs,pntsMs,"<>","{(<>)}",nDimStyleDelta,nDimStyleCum); // def in MS
  dim.transformBy(ms2ps); // transfrom the dim from MS to PS
  Vector3d vTmp = vDimY;
  vTmp.transformBy(ms2ps);
//  dim.setReadDirection(vDimY);
  dim.setDeltaOnTop(nDeltaOnTop);
  dp.draw(dim);
  break;
}

if( !nDimLine ){
  Point3d ptText = _Pt0;//el.ptOrg();
  //ptText.transformBy(ms2ps);
  dp.draw(sAlignment, ptText,_XW,_YW,1,1);
}





#End
#BeginThumbnail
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
$H`__V0``
`



#End
