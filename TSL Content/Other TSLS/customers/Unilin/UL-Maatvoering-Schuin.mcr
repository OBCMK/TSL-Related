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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!%.14IC:'50@H`*`"@`H`*
M`"@`I)B3"F,*`"@:=@%`/R"@04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`1@X-9F@\'(JT[F;T%I@%`!0
M`4`%`!0``\8J6NI$EK=!36NHUKJ%,H*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(L%3M/!%9F@
MY3BA.PFKCZT("@`H`*`"@`I7["OV"G8$@J;68K685104`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`.F0.F]>M9ED`.:!CU/:JB^A+74=5$A0`4`%+<6X4QA0`4`%)"04QA0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`#HVVGGH:F2ZC0R:/8VX=#4E#`>](8\'(K1.Y#5A:+DW"BP6"F
M,*`"@`H`*3$PIC6H4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`2)AT*-6;5BDRNRE&*G\*"A1\O
M6A,E^]M_7]=Q]6B;6"F`4`%`!0`4`%`!2VU$]-0IC"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`#I
MR.M)JX#W7S4W+PPJ"K7*X-!0]3VIQ?0EH=5DA0`4`%`!0`4`%`!2VT$M-`IC
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`'KE`K9R#U%9WN4,GCQ^\7H>M`R(4ADBG(K1.Y#5A:8@
MH`*`"@`H`*`"AB:N%`)A0,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@![_ZI/P_E6:W*81GC8>AZ4V@
M3(9$\M\=CT-(8@.#0M!DE:&84`%`!0`4`%`!0`4GW$^X4QA0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`/?_`%2?A_*LUN4QE:$DA`FCP?O#O6;T**W()4]104.4XIIV$T/JR`H`*`"@
M`H`*`"@`I;"V"F,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`'O_JD_#^59K<IC*T)%!*G(I-7&A9T#KYB
M]J@H@!S2&/4YXJXLEH=5$A0`4`%`"9YP*15M+L!Z&F)]T+0(*2$@IC"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`'O\`ZI/P_E6:W*8RM"0H`?&VTX['^=3)=1HBFC\MLC[IJ2AH-`QX.15I
MW(:L+3$%`"=Z!]/Z_K^D!Z4F..XM,D*`"DQ,*8UJ%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/?_5)^'\JS
M6Y3&5H2%`!0!(N)$*-UK-JQ2*Q!1BIH*'*<&A.PFKCZT("@`H&G83'XT!?L&
M?8TKCY?/\_\`(,\XP:+ARZ7N+3)"EL+;4*8PH`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'O_JD_#^59K<IC*T)
M"@`H`.A!'44FK@/D42IN'45!97!H&/4]JJ+Z$M#JHD*`"@!ON.E(M+H_Z_KL
M.IDMW$S0%A:!!26F@EIH%,84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`/?\`U2?A_*LUN4QE:$A0`4`%`"HVUL]C
MUJ6AH2>,JV]1P>M241"D,D!R*T3N0U86F(*`"@!,^E`[=PQ^=`-BT""AB:N%
M`)A0,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`>_\`JD_#^59K<IC*T)"@`H`*`"@!\9!&QN1VJ&K%(@=#&^#T[4A@
M#@T)V&U<DK0S"@`H`*`W"@`H`*`"D^XGW"F,*`"@`H`*`"@`H`*`$/H*!KNP
MZ?2D-*XM,D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@![_`.J3\/Y5
MFMRF,K0D*`"@`H`*`"@"1@)H\=&%9[%%8<<'J*"ARGM33$T/JR`H`*`"@`H`
M*`"@`I;"V"F,*`"@`H`*`$S0-*X<\&D-6V#W%,2?1AUZTAW2V`=*:%+<6@04
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/?\`U2?A_*LUN4QE:$A0`4`%
M`!0`4`*IVMFDU<:83IN`D7\:@HA!S2&2*<U:=R&A:H04`%`!0`4`%`!0`4D)
M=@IC"@`H`3/I0.W<6@0AZ4F5'<6F2)B@=Q:!!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`/?\`U2?A_*LUN4QE:$A0`4`%`!0`4`%`#XVP=IZ&HDBD
M0RIY;?[)Z4AB`X-`QX.15IW,WH+3`*`"@`H`*`"@`I,3"F-:A0`4`)[=J16F
M_P#7]?J&/2@+WW#J*8MF*.E`/<*!!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`#W_P!4GX?RK-;E,96A(4`%`!0`4`%`!0`=:`)!B2,HW6LVK%%8
M@JQ4]J"ARG%-.PFKCZL@*`"@`H`*`"@`H`!S2>A+T"F4%`!0`G)]J16B%IDA
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/?_5)^'\JS6Y3&
M5H2%`!0`4`%`!0`4`%``#@Y'44FKC3'2IYB!UZBH*(`:!CU/:JB^A+74=5$A
M0`4`%`!0`4`%)B?F%)=F2NS"J+"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`>_\`JD_#^59K<IC*T)"@`H`*`"@`H`*`"@`H`<C;
M3[&IDAH9/'L;<.AJ2A@/>D,>#D5HG<AJPM,04`%`!0`4KBN%%@L%#5P:N%,8
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#W_`-4G
MX?RK-;E,96A(4`%`!0`4`%`!0`4`%`!0`^,AE\MOPJ&K%)D#*48J:0P!P:$[
M`U<DK0@*`"@`I;BW"F,*`"@`I;:B>FH4QA0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`]_]4GX?RK-;E,96A(4`%`!0`4`%`!0`4`%`
M!0`4-7`>Z^='Q]X5GL65_8]10,>I[4XOH2T.J[D-A2MW"W<*8PH`*`"@`H`*
M6V@EIH%,84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`]_
M]4GX?RK-;E,96A(4`%`!0`4`%`!0`4`%`!0`4`*K;3G\Z35QH)X_^6BXQWJ"
MB(>II!>^P\'(JXD6L+5`%`!0`4`%`!0`4`]0I(2"F,*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@![_ZI/P_E6:W*8RM"0H`*`"@`H`*`"@`
MH`*`"@`H`*`'Q-CY3T-1)#W(9$,;^Q[TBD(#@T+09)6AF%`!0`4`%`!0`4`%
M)]Q/N%,84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#W_P!4
MGX?RK-;E,96A(4`%`!0`4`%`!0`4`%`!0`4`%`#D0/G)/%3)E(4?OHL'K4C*
M^"IVMU%`QRG%-.PFA]60%`!0`4`%`!0`4`%+86P4QA0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`]_]4GX?RK-;E,96A(4`%`!0`4`%`!0`4`%
M`!0`4`%`$D/5OPJ);E+8C4D8(IVNA=1TR;U#KU[U)1`#FD,>IS5Q9+0ZJ)"@
M`H`*`"@`H`*`"DA(*8PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M![_ZI/P_E6:W*8RM"0H`*`"@`H`*`"@`H`*`"@`H`*`)(>K?A42W*6Q$.@JE
ML)[CXVVGGH:4EU!$<R;'W#[IJ2AH-`QX.15IW(:L+3$%`!0`4`%`!0`4F)A3
M&M0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@![_ZI/P_E6:W*8RM
M"0H`*`"@`H`*`"@`H`*`"@`H`*`)(>K?A42W*6Q$.@JEL)[BTQ$B8="C5FU8
MI,KLI1MK4%"J<&A.PFKCZT("@`H`*`"@-Q,^W%(JPM,D*6PMM0IC"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`>_\`JD_#^59K<IC*T)"@`H`*`"@`
MH`*`"@`H`*`"@`H`DAZM^%1+<I;$0Z"J6PGN+3$'3D=:35P'R*)8]P'S"HV+
M*X-`QZGM51?0EH=5$A0`4`(.E`WH[!WI#Z?U_6@M,3=PH$%+R$NP4QA0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`]_\`5)^'\JS6Y3&5H2%`!0`4`%`!
M0`4`%`!0`4`%`!0!)#U;\*B6Y2V(AT%4MA/<6F(*`%1MK9[=ZEH:$G3!WKT/
M6I*(A2&2`Y%:)W(:L+3$%`"8]*!W74!0#8&@$[`*`:L+0R6KA0@3"@84`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`]_]4GX?RK-;E,96A(4`%`!0`4`%`!0
M`4`%`!0`4`%`$D/5OPJ);E+8B'052V$]Q:8@H`*`'QGC8>AZ5#129"Z&-\=C
MTI#$!P:$[#:N25H9A0`4`)S[4#T#!]:0[KM_7X!P.]`:L6F2%+S$^X4QA0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#W_U2?A_*LUN4QE:$A0`4`%`!0`4`
M%`!0`4`%`!0`4`20]6_"HEN4MB(=!5+83W%IB"@`H`*`)"!-'@_>'>LWH45A
MQP>HH*'*>U.+$T/JR`H`*`"@!!ZTD5+L`[XZ4`_,6F2%+86P4QA0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`/?_5)^'\JS6Y3&5H2%`!0`4`%`!0`4`%`!0`4
M`%`!0!)#U;\*B6Y2V(AT%4MA/<6F(*`"@`H`4$J<BDU<:"=-P\Q>:@HA!S2&
M2*<U:=R&A:H04`)[T#WT#&?:D5>WF+3("@`H!ZA20D%,84`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`/?_5)^'\JS6Y3&5H2%`!0`4`%`!0`4`%`!0`4`%`!0!)#
MU;\*B6Y2V(AT%4MA/<6F(*`"@`H`*`'QMM..Q_G4R74:(I8_+;('RFI*&@X-
M`QX.:T3N9BT`%`!0`4`%`!0`4F)]PIC"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@![_`.J3\/Y5FMRF,K0D*`"@`H`*`"@`H`*`"@`H`*`"@"2'JWX5$MREL1#H
M*I;">XM,04`%`!0`4`%`$BXD0HW6LVK%(K$%6*GM04.4X--.PFKCZL@*`"@`
MH`*`"@`H`*6PM@IC"@`H`*`"@`H`*`"@`H`*`"@`H`*`'O\`ZI/P_E6:W*8R
MM"0H`*`"@`H`*`"@`H`*`"@`H`*`)(>K?A42W*6Q$.@JEL)[BTQ!0`4`%`!0
M`4``.#D=J35P'RKYL89?O#M4%E<&@8]3VJHOH2T.JB0H`*`"@`H`*`"@`I+L
M)=@IC"@`H`*`"@`H`*`"@`H`*`"@`H`>_P#JD_#^59K<IC*T)"@`H`*`"@`H
M`*`"@`H`*`"@`H`DAZM^%1+<I;$0Z"J6PGN+3$%`!0`4`%`!0`4`*C;6SV/6
MI:&ALZ;6WCH>M24,![TACP<BM$[D-6%IB"@`H`*`"@`H`*!-!0@3N%`PH`*`
M"@`H`*`"@`H`*`"@`H`>_P#JD_#^59K<IC*T)"@`H`*`"@`H`*`"@`H`*`"@
M`H`DAZM^%1+<I;$0Z"J6PGN+3$%`!0`4`%`!0`4`%`#XR"-C<CM4-6*1`ZF-
MRIZ4B@!P:$[":N25H0%`!0`4`%`!0`4`%+;43TU"F,*`"@`H`*`"@`H`*`"@
M`H`*`'O_`*I/P_E6:W*8RM"0H`*`"@`H`*`"@`H`*`"@`H`*`)(>K?A42W*6
MQ$.@JEL)[BTQ!0`4`%`!0`4`%`!0`4`/8":/_:%9[%%?V/44%#U/:G%]"6AU
M62%`!0`4`%`!0`4`*>:A:.R,T[.R$J[%I!0,*`"@`H`*`"@`H`*`"@![_P"J
M3\/Y5FMRF,K0D*`"@`H`*`"@`H`*`"@`H`*`"@"2'JWX5$MREL1#H*I;">XM
M,04`%`!0`4`%`!0`4`%`"J=K9I-7&F$Z9`D7\:@HA!I#)%.16B=R&K"TQ!0`
M4`%`!0`4MQ;A3&%`!0`4`%`!0`4`%`!0`4`%`#W_`-4GX?RK-;E,96A(4`%`
M!0`4`%`!0`4`%`!0`4`%`$D/5OPJ);E+8B'052V$]Q:8@H`*`"@`H`*`"@`H
M`*`"@!\;8.T]#4212(94\M_]D]*0Q`<&A:#)*T,PH`*`"E<5PHL%NX4QA0`4
M`%`!0`4`%`!0`4`%`!0`4`/?_5)^'\JS6Y3&5H2%`!0`4`%`!0`4`%`!0`4`
M%`!0!)#U;\*B6Y2V(AT%4MA/<6F(*`"@`H`*`"@`H`*`"@`H`*`)!B2,HW6L
MVK%%;!4[3U%!0Y3VIIB:'U9`4MQ;A3&%`!0`4`%`!0`4`%`!0`4`%`!0!/L7
M^Z/RK(H-B_W1^5`!L7^Z/RH`-B_W1^5`!L7^Z/RH`-B_W1^5`!L7^Z/RH`-B
M_P!T?E0`;%_NC\J`#8O]T?E0`;%_NC\J`#8O]T?E0`;%_NC\J`#8O]T?E0`;
M%_NC\J`#8O\`='Y4`&Q?[H_*@`V+_='Y4`&Q?[H_*@`V+_='Y4`&Q?[H_*@`
MV+_='Y4`&Q?[H_*@`V+_`'1^5`!L7^Z/RH`-B_W1^5`!L7^Z/RH`-B_W1^5`
M!L7^Z/RH`BGB&W<HQCL*8R%>31U!LDJ_4SMW"F,*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`L5D4%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0!6D0HX(^[30"UH2%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`$/FR?WS^=18L/-D_OG\Z+`'FR?WS^=%@#S9/[Y_.BP!YLG]\_G18`\V3^
M^?SHL`>;)_?/YT6`/-D_OG\Z+`'FR?WS^=%@#S9/[Y_.BP!YLG]\_G18`\V3
M^^?SHL`>;)_?/YT6`/-D_OG\Z+`'FR?WS^=%@#S9/[Y_.BP!YLG]\_G18`\V
M3^^?SHL`>;)_?/YT6`/-D_OG\Z+`'FR?WS^=%@#S9/[Y_.BP!YLG]\_G18`\
MV3^^?SHL`>;)_?/YT6`/-D_OG\Z+`'FR?WS^=%@#S9/[Y_.BP!YLG]\_G18`
M\V3^^?SHL`JNS,`6)%`$M60%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%:H*"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`<GWQ0!/5DA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`F!Z4K(=V&!Z4607
M88'I19!=A@>E%D%V&!Z460788'I19!=A@>E%D%V&!Z460788'I19!=A@>E%D
M%V&!Z460788'I19!=A@>E%D%V&!Z460788'I19!=A@>E%D%V&!Z460788'I1
M9!=A@>E%D%V&!Z460788'I19!=A@>E%D%V&!Z460788'I19!=A@>E%D%V&!Z
M460788'I19!=A@>E%D%V&!Z460788'I19!=A@>E%D*XM,`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
E@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`#_V0*`
`

#End
