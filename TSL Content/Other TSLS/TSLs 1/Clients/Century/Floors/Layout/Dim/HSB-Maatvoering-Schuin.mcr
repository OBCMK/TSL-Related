#Version 7
#BeginDescription
#-= Version 1.00 -==- as@hsb-cad.com -==- 12-07-2004 =-
#-= First version. =-
#
# 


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
Unit(1,"mm"); // script uses mm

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

//Used to set the dimensioning layout.
String sArDimLayout[] = 	{	"HEIN",
								"HEIN-1OP10",
								"HSB-DIM",
								"hsb-vp_floor",
								"hsb-knieschot",
								"hsb-spouw",
								"hsb-vloer",
								"ISO-25",
								"pva",
								"STANDARD"
							};
PropString sDimLayout(6,sArDimLayout,T("Dimension layout"),0);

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
  if(arBm[i].beamCode() == "HK"){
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
    if(arBms[j].name("hsbId") == "4110"){
      continue;
    }
    int nFactor = nSide;
    if( !arBms[j].vecY().isCodirectionalTo(vx) ){
      nFactor = -nFactor;
    }
    if(arBms[j].vecX().isParallelTo(vy)){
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"W6(PH`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`)P,TP2N-^<<\'V'^?\*!Z
M#@00".AH$%(`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&GY@0.H/Z]:8U
MI_7R$+MT"')Z9Q_C0-)=Q>5PB]AU/:@-]6*"<X88/KZT"MV%I""@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
A`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`



#End
