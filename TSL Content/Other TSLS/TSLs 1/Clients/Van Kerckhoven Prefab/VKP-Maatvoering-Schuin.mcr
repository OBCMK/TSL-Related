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
								"hsb-knie",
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!:`"@`H`*`'I_JG_'^59O<
MI#5;:<_G5-"0EQ'_`!K^-241`YI#'J>U7%DM#JHD*`"@`H`*`"@`H`*2$@IC
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@!Z?ZI_Q_E6;W*0RM"1\;?PGH>E0T4B&1/+?V/2D,0&D,>#D5
MHG<AJPM,04`%`!0`4`%`!28GW"F,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'I_JG_'^59O<I#*T)"@"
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
.QTIC')UIQW%(?5D`_]DU
`

#End
