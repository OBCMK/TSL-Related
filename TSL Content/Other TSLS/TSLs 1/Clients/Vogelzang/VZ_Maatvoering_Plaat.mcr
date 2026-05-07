#Version 7
#BeginDescription
#Version 1.01  06.05.2004   Author as@hsb-cad.com
#Place text on the correct side of the dimline
#Version 1.00  06.05.2004   Author as@hsb-cad.com
#Dimension a zone on 4 sides.










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance")+" "+T("dimension line")+" "+T("to element"));
PropDouble dTextOff(1,U(100),T("Distance text"));


//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(0,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];
 
String sArTextSide[]={T("Left"),T("Right")};
int nArTextSide[]={1,-1};
PropString sTextSide(1,sArTextSide,T("Side of dimensioning text"),0);
int nTextSide = nArTextSide[sArTextSide.find(sTextSide,0)];

String sArStartDim[]={T("Left"),T("Right")};
int nArStartDim[]={1,-1};
PropString sStartDim(2,sArStartDim,T("Start")+" "+T("dimensionsing"));
int nStartDim = nArStartDim[sArStartDim.find(sStartDim,0)];

//Used to set the dimension style
String sArDimStyle[] =	{	T("Delta")+" "+T("perpendicular"),
							T("Delta")+" "+T("parallel"),
							T("Cummulative")+" "+T("perpendicular"),
							T("Cummalative")+" "+T("parallel"),
							T("Both")+" "+T("perpendicular"),
							T("Both")+" "+T("parallel"),
							T("Delta")+" "+T("parallel")+", "+T("Cummalative")+" "+T("perpendicular"),
							T("Delta")+" "+T("perpendicular")+", "+T("Cummalative")+" "+T("parallel")
						};
PropString sDimStyle(3,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning layout.
String sArDimLayout[] = {"bema layout","hsbLayout","layout","Assembly2","hsbcad"};
PropString sDimLayout(4,sArDimLayout,"Dimension layout",0);

int arZone[]={1,2,3,4,5,6,7,8,9,10};
PropInt nZn(1,arZone,T("Zone Dimensioning object"));
// Convert zones from -5 - 5 to 0 - 10.
int nZone;
if (nZn>5)nZone = -nZn+5;

PropInt nDimColor(2,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select") + " " +T("a")+" "+ T("viewport.")); // select viewport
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

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(nDimColor);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight


//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(ms2ps);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(ms2ps);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(ms2ps);
vzTemp.normalize();
if( _XW.isParallelTo(vxTemp) ){
  vx = csEl.vecX();
  if( !_XW.isCodirectionalTo(vxTemp) ){
    vx = -csEl.vecX();
  }
  if( _YW.isParallelTo(vyTemp) ){
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecY();
  }
}
else if( _XW.isParallelTo(vyTemp) ){
  vx = csEl.vecY();
  if( !_XW.isCodirectionalTo(vyTemp) ){
    vx = -csEl.vecY();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecX();
  }
}
else if( _XW.isParallelTo(vzTemp) ){
  vx = csEl.vecZ();
  if( !_XW.isCodirectionalTo(vzTemp) ){
    vx = -csEl.vecZ();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecY();
  }
  else{
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecX();
  }
}
else{
  reportNotice("Error!\nVectors not aligned.");
  return;
}
//Vectors are set.


Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

int nZoneIndex = vp.activeZoneIndex();

Sheet arShs[] = el.sheet(nZone);
if(_bOnDebug){
  for(int i=0;i<arShs.length();i++){
    Body bdSh = arShs[i].realBody();
    bdSh.transformBy(ms2ps);
    dp.color(arShs[i].color());
    dp.draw(bdSh);
  }
  dp.color(1);
}   

Body arBd[0];
for(int i=0;i<arShs.length();i++){
    arBd.append(arShs[i].realBody());// create body's and put them in an array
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


Point3d ptOrgZn = ElemZone(el.zone(nZone)).ptOrg();

Point3d pntsL[0];
Point3d pntsB[0];
Point3d pntsR[0];
Point3d pntsT[0];

for(int i=0;i<arBd.length();i++){
  // Create a planeProfile of body (representing sheet) 
  PlaneProfile pProf = arBd[i].extractContactFaceInPlane(Plane(el.ptOrg(),vz),U(1000));
  PLine plPProf[] = pProf.allRings();
  Point3d pts[0];
  for(int j = 0; j<plPProf.length();j++){
    //Place points of polyline in a new array of points.
    Point3d pts[0];
    // Array of points contains the first point twice.
    pts.append(plPProf[j].vertexPoints(FALSE));
    
    for(int k=0;k<(pts.length()-1);k++){
      //Length of array of points must be at least 4
      if(pts.length() < 4) continue;

      Vector3d vLine = pts[k] - pts[k+1];
      vLine.normalize();
      Vector3d vPerp = vz.crossProduct(vLine);
      vPerp.normalize();
      
      double dVpX = vx.dotProduct(vPerp);
      double dLineX = vx.dotProduct(vLine);

      if(dVpX > 0.95 && dVpX < 1.05){
        //Right
        pntsR.append(pts[k]);
        pntsR.append(pts[k + 1]);
      }
      else if(dVpX < -0.95 && dVpX > -1.05){
        //Left
        pntsL.append(pts[k]);
        pntsL.append(pts[k + 1]);        
      }
      else if(dVpX > -0.05 && dVpX < 0.05){
        if( vLine.isCodirectionalTo(vxps) ){
          //Top
          pntsT.append(pts[k]);
          pntsT.append(pts[k + 1]);
        }
        else{
          //Bottom
          pntsB.append(pts[k]);
          pntsB.append(pts[k + 1]);
        }
      }
      else if(dVpX > 0 && dVpX < 1){
        if(dLineX > 0){
          //Richt - Top
          pntsR.append(pts[k]);
          pntsR.append(pts[k + 1]);

          pntsT.append(pts[k]);
          pntsT.append(pts[k + 1]);
        }
        else{
          //Right - Bottom
          pntsR.append(pts[k]);
          pntsR.append(pts[k + 1]);

          pntsB.append(pts[k]);
          pntsB.append(pts[k + 1]);
        }
      }
      else if(dVpX < 0 && dVpX > -1){
        if(dLineX > 0){
          //Left - Top
          pntsL.append(pts[k]);
          pntsL.append(pts[k + 1]);

          pntsT.append(pts[k]);
          pntsT.append(pts[k + 1]);
        }
        else{
          //Left - Bottom
          pntsR.append(pts[k]);
          pntsR.append(pts[k + 1]);

          pntsB.append(pts[k]);
          pntsB.append(pts[k + 1]);
        }
      }
    }
  }
}


Point3d ptTemp1 = ptMaxXMinY - vy*vy.dotProduct(ptMaxXMinY-ptMinYMaxX);
Point3d ptTemp2 = ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX);
double dElemLength = (ptTemp1-ptTemp2).length();
Point3d ptTemp3 = ptMaxYMinX - vx*vx.dotProduct(ptMaxYMinX - ptMinXMaxY);
Point3d ptTemp4 = ptMinYMinX - vx*vx.dotProduct(ptMinYMinX - ptMinXMinY);
double dElemHeight = (ptTemp3-ptTemp4).length();

for(int nAlignment = 0;nAlignment<4;nAlignment++){
  // direction of dim 
  Vector3d  vDimX, vDimY;
  if (nAlignment == 0) {
    vDimX = _YW;
    vDimY = -_XW;
    nTextSide =  -1 * nTextSide;
  }
  else if (nAlignment == 1) {
    vDimX = _YW;
    vDimY = -_XW;
  }
  else if (nAlignment == 2) {
    vDimX = _XW;
    vDimY = _YW;
  }
  else if (nAlignment == 3) {
    vDimX = _XW;
    vDimY = _YW;
    nTextSide = -1 * nTextSide;
  }
  else  { vDimX = _XW; vDimY = _YW;}
  //draw description

  double dxOff[] = {  -dDimOff,(dDimOff + dElemLength),0,0};
  double dyOff[] = { 0, 0, -dDimOff,dElemHeight+dDimOff};
  double dxTextOff[0];
  double dyTextOff[0];
  if(nTextSide == 1){
    dxTextOff.append(0);
    dxTextOff.append(0);
    dxTextOff.append( -(dElemLength + dTextOff) );
    dxTextOff.append( -(dElemLength + dTextOff) );

    dyTextOff.append( -(dElemHeight + dTextOff) );
    dyTextOff.append( -(dElemHeight + dTextOff) );
    dyTextOff.append(0);
    dyTextOff.append(0);
  }
  else if(nTextSide == -1){
    dxTextOff.append(0);
    dxTextOff.append(0);
    dxTextOff.append( dTextOff );
    dxTextOff.append( dTextOff );

    dyTextOff.append( dTextOff );
    dyTextOff.append( dTextOff );
    dyTextOff.append(0);
    dyTextOff.append(0);
  }



  Point3d pElZero =	ptMinXMinY -
						vy*vy.dotProduct(ptMinXMinY-ptMinYMinX) +
						vx *( dxOff[nAlignment] + dxTextOff[nAlignment] )+
						vy *( dyOff[nAlignment] + dyTextOff[nAlignment] );

  Point3d pel0 = pElZero;
  pel0.transformBy(ms2ps);

  //Start description of dimline
  String sDescText = el.zone(nZone).material();

  if (vxps.isCodirectionalTo(vx)) {
    if (nAlignment == 0){
      dp.draw(sDescText,pel0 + dElemHeight * vyps,_YW,-_XW,-1*nTextSide,0);//vertical left
    }
    else if (nAlignment == 1){
      dp.draw(sDescText,pel0 + dElemHeight * vyps,_YW,-_XW,-1*nTextSide,0);//vertical right
    }
    else if (nAlignment == 2){
      dp.draw(sDescText,pel0 + dElemLength * vxps,_XW,_YW,-1*nTextSide,0);//horizontal bottom
    }
    else if (nAlignment == 3){
      dp.draw(sDescText,pel0 + dElemLength * vxps,_XW,_YW,-1*nTextSide,0);//horizontal top
    }
  }

  DimLine lnPs; // dimline in PS (Paper Space)
  lnPs = DimLine(pel0, vDimX, vDimY );
  DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)

  // End description dimline
  Point3d pntsMs[0]; // define array of points in MS
  if(nAlignment == 0) pntsMs.append(pntsL);
  if(nAlignment == 1) pntsMs.append(pntsR);
  if(nAlignment == 2) pntsMs.append(pntsB);
  if(nAlignment == 3) pntsMs.append(pntsT);

  //Offset to element. Different for each alignment 
  double dxProj[] = {  -dDimOff,dDimOff,0,0};
  double dyProj[] = { 0, 0, -dDimOff,dDimOff};
  //Define line for projection of points.
  Point3d ptProjectMs = pElZero - vx * dxProj[nAlignment] - vy * dyProj[nAlignment];
  Point3d ptProjectPs = ptProjectMs;
  ptProjectPs.transformBy(ms2ps);
  Line lnPSProject (ptProjectPs,vDimX*nStartDim);
  Line lnMSProject = lnPSProject;
  lnMSProject.transformBy(ps2ms);

  //Define line for sorting
  Line lnPSSort (pel0,vDimX*nStartDim);
  Line lnMSSort = lnPSSort;
  lnMSSort.transformBy(ps2ms);

  //Project points on one line.
  //Order points. First point in array is start of cummulative dimensioning.
  pntsMs = lnMSProject.projectPoints(pntsMs);
  pntsMs = lnMSSort.orderPoints(pntsMs);
  Dim dim(lnMs,pntsMs,"<>","{<>}",nDimStyleDelta,nDimStyleCum); // def in MS
  dim.transformBy(ms2ps); // transfrom the dim from MS to PS
  dim.setReadDirection(-_XW + _YW);
  dim.setDeltaOnTop(nDeltaOnTop);
  dp.draw(dim); 

  //Restore textSide.
  if(nAlignment == 0 || nAlignment == 3) nTextSide = -1 * nTextSide;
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`(>J_6@:%H$%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`"'JOUH&A:!!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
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
0R0H`*`"@`H`0]5^M`T#_V22F
`


#End
