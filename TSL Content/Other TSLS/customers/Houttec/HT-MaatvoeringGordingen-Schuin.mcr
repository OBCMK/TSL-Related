#Version 8
#BeginDescription
#-= Version 1.00 -==- as@hsb-cad.com -==- 12-07-2004 =-
#-= First version. =-
#-= Version 1.01 -==- as@hsb-cad.com -==- 29-10-2004 =-
# -= Filter on beamCode "KLOS".
# 
#-= Version 1.02 -==- as@hsb-cad.com -==- 19-04-2005 =-
# -= Filter on beamCode "X".
#-= Version 1.03 -==- as@hsb-cad.com -==- 03-05-2005 =-
# -= Adjust dimstyle to vp-scale.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

String sDimStylePrefix  = "Houttec-";

String arSBmCodeFilter[] = {
  "KLOS",
  "X"
};

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance")+" "+T("dimension line")+" "+T("to element"));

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

//do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

//check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

String sScale = 1/vp.dScale();
String sDimLayout = sDimStylePrefix + sScale;

//set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
//dimstyle was adjusted for display in paper space, sets textHeight
Display dp(nDimColor);
dp.dimStyle(sDimLayout);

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
  //if(! (arBms[i].vecX().isPerpendicularTo(vx) || arBms[i].vecX().isPerpendicularTo(vy)) ){
    arBd.append(arBms[i].realBody());// collect diagonal beams.
  //}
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
  if(arBm[i].name("beamCode").token(0) == "HK"){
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
  if(dBmX < 0){ // left side
    if(dMinX < dMaxX && nAlignment == 0){ // left-top
      nDimLine = TRUE;
      vDimY = vz.crossProduct(vDimX);
      vDimY.normalize();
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
      vDimY = -vz.crossProduct(vDimX);
      vDimY.normalize();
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
      vDimY = vz.crossProduct(vDimX);  
      vDimY.normalize();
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
      vDimY = -vz.crossProduct(vDimX);  
      vDimY.normalize();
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
     lnMs = DimLine(ptInsMs, -vDimX, vDimY );
  }
  else{
    lnMs = DimLine(ptInsMs, vDimX, vDimY );
  }

  Point3d ptFirst = pntsMs[0];
  Point3d ptLast = pntsMs[pntsMs.length() - 1];
  Line ln(ptFirst, vDimX);

  // find beams to dim
  for(int j=0; j<arBms.length(); j++){
    if(arBms[j].name("hsbId") == "4110" || arSBmCodeFilter.find(arBms[j].name("beamcode").token(0)) != -1 ){
      continue;
    }
    int nFactor = nSide;
    if( !arBms[j].vecY().isCodirectionalTo(vx) ){
      nFactor = -nFactor;
    }
    if(arBms[j].vecX().isParallelTo(vx)){
      Point3d ptPlane = arBms[j].ptCen() + arBms[j].vecY() * 0.5 * arBms[j].dW() * nFactor;
      Point3d ptIntersect = ln.intersect(Plane(ptPlane, arBms[j].vecY()),0);
      if( (vDimX.dotProduct(ptFirst - ptIntersect) * vDimX.dotProduct(ptLast - ptIntersect)) < 0 ){
        pntsMs.append(ptIntersect);
      }
    }
  }
  

  //Order points. First point in array is start of cummulative dimensioning.
  pntsMs = lnMSSort.orderPoints(pntsMs);

  //Add dimpoints to dimline and set the layout of the dimline.  
  Dim dim(lnMs,pntsMs,"<>","{<>}",nDimStyleDelta,nDimStyleCum); // def in MS
  dim.transformBy(ms2ps); // transfrom the dim from MS to PS
  Vector3d vTmp = vDimY;
  vTmp.transformBy(ms2ps);
  //dim.setReadDirection(vDimY);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P`SSCO2*MI<.G6@-'L+3)"@
M`H`B=<'@<5+12$4[3FI&6U(E3KS_`"-(!RMGZCK0(6@`H`*`(I5P=PZ'K5)@
MQE62%`$D/5OPJ);E+8C/WC]35+83"F(5/]8M3+8:'2_?_"B(,95""@`H`*`"
M@`H`*`"@`H`*`"@`'WA]12>PT23=5_&ICN-[$=62%`!0`4`%`!0`4`%`!0`4
M`%`!0`4#3L)U'-`/1Z"T""@`H`0@$8-`$)&#@U!9)%)L;VI`63V=<GU'J*0#
M@<C(H$%`!0`4`0,NTX_*M$[B8E,1)#U;\*B6Y2V(S]X_4U2V$PIB%3_6+4RV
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
L6S_KJA:9(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``_]F*
`





#End
