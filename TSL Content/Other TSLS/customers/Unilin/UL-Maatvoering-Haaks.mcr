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
*  Copyright (C) 2005 by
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
* Revised: Anno Sportel 040303
* Change:  First revision. TSL is based on 'element bemating'
*
*/


Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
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

//Used to define what needs tobe dimensioned
String sArObject[]={T("Element"),T("Zone"),T("TSL")};
PropString sObject(2,sArObject,T("Dimension object"));

// filter beams with beamcode
PropString sFilterBC(3,"I",T("Filter beams with beamcode"));
String sFBC = sFilterBC + ";";
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
  String sTokenBC = sFBC.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sFBC.find(sTokenBC,0);

  arSFBC.append(sTokenBC);
}

// filter GenBeams with label
PropString sFilterLabel(4,"I",T("Filter beams/sheets with label"));
String sFLabel = sFilterLabel + ";";
String arSFLabel[0];
int nIndexLabel = 0; 
int sIndexLabel = 0;
while(sIndexLabel < sFLabel.length()-1){
  String sTokenLabel = sFLabel.token(nIndexLabel);
  nIndexLabel++;
  if(sTokenLabel.length()==0){
    sIndexLabel++;
    continue;
  }
  sIndexLabel = sFilterLabel.find(sTokenLabel,0);

  arSFLabel.append(sTokenLabel);
}

//Used as a reference
String sArReference[] = {T("Origin of element") + " + " + T("Dimension object"),T("Origin of zone") + " + " + T("Dimension object"),T("Dimension object")};
PropString sReference(5,sArReference,T("Reference"));
int nReference = sArReference.find(sReference,0);

//Used to set the dimension line to specific side of the element.
String sArAlignment[] = {T("Vertical"), T("Horizontal")};
PropString sAlignment(6,sArAlignment,T("Alignment"));
int nVerHor = sArAlignment.find(sAlignment,0);

//Used to set the dimension style
String sArDimStyle[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel, Cummalative perpendicular"),
							T("Delta perpendicular, Cummalative parallel")
						};
PropString sDimStyle(7,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right"), T("Left & Right")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(8,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(9,_DimStyles,"Dimension layout",1);

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(1,arZone,T("Zone Dimensioning object"),5); // index 5 is default
PropInt nZoneRef(2,arZone,T("Reference-zone"),5); // index 5 is default
PropInt nDimColor(3,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);

String sArTrueFalse[] = {T("Yes"), T("No")};
int nArTrueFalse[] = {TRUE, FALSE};
PropString sExtLines(10,sArTrueFalse,T("Place extension lines"),1);
int nExtLines = nArTrueFalse[sArTrueFalse.find(sExtLines,1)];

String sArSideParBms[]={T("Upper"),T("Center"),T("Lower")};
double dArSideParBms[]={1, 0.5, 0};
PropString sSideParBms(11,sArSideParBms,T("Dim side of beams parallel to dimline"),2);
double dSideParBms = dArSideParBms[sArSideParBms.find(sSideParBms,2)];

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);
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

TslInst arTsl[] = el.tslInst();
String arSTsl[0];
for(int i = 0;i < arTsl.length(); i++){
  int notFound = TRUE;
  for(int j = 0;j<arSTsl.length();j++){
    if(arSTsl[j] == arTsl[i].scriptName()) notFound = FALSE;
  }
  if(notFound) arSTsl.append(arTsl[i].scriptName());
}
arSTsl.append(T("All"));
PropString sTsl(13,arSTsl,T("Tsl - name"));

if(_bOnInsert){
  showDialogOnce();
  return;
}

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
GenBeam arGBeams[] = el.genBeam(); // collect all 

Beam arBm[] = el.beam(); // collect all beams
Sheet arShs4[] = el.sheet(4);
Sheet arShs5[] = el.sheet(5);
Sheet arShs6[] = el.sheet(-1);
if(_bOnDebug){
  for(int i=0;i<arBm.length();i++){
    if(arBm[i].bIsDummy()) continue;
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs4.length();i++){
    Body bdSh4 = arShs4[i].realBody();
    bdSh4.transformBy(ms2ps);
    dp.color(6);
//    dp.draw(bdSh4);
  }
  for(int i=0;i<arShs5.length();i++){
    Body bdSh5 = arShs5[i].realBody();
    bdSh5.transformBy(ms2ps);
    dp.color(3);
//    dp.draw(bdSh5);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(5);
//    dp.draw(bdSh6);
  }
  dp.color(1);
}   

// ***
// Start finding the points for diagonal dimensioning.
// ***
Beam arBms[] = el.beam();
Body arBd[0];
for(int i=0;i<arBms.length();i++){
  if(arBm[i].bIsDummy()) continue;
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

int nAlignment;
int nStartDim;

if( TRUE ){
  double dEps = U(0.5);
  if( Vector3d(ptMinYMinX - ptMinYMaxX).length() > U(100) ){
    if(		(Vector3d(ptMinXMaxY - ptMaxYMinX).length() < dEps) ||
				(Vector3d(ptMinXMinY - ptMinYMinX).length() < dEps) ){
      //Bottom-left
      if(nVerHor == 0){ //vertical left
        nAlignment = 0;
        nStartDim = 1;
      }
      else{ //horizontal bottom
        nAlignment = 2;
        nStartDim = 1;        
      }
//      reportNotice("BL");
    }
    else if(	(Vector3d(ptMaxYMaxX - ptMaxXMaxY).length() < dEps) ||
				(Vector3d(ptMinXMaxY - ptMaxXMinY).length() < dEps) ){
      //Bottom-right
      if(nVerHor == 0){ //vertical right
        nAlignment = 1;
        nStartDim = 1;
      }
      else{ //horizontal bottom
        nAlignment = 2;
        nStartDim = -1;        
      }
//      reportNotice("BR");
    }
    else{
      //Bottom-left
      if(nVerHor == 0){ //vertical left
        nAlignment = 0;
        nStartDim = 1;
      }
      else{ //horizontal bottom
        nAlignment = 2;
        nStartDim = 1;        
      }
//      reportNotice("BL");      
    }
  }
  else{
    if(		(Vector3d(ptMinXMaxY - ptMaxYMinX).length() < dEps) ||
				(Vector3d(ptMinXMinY - ptMinYMinX).length() < dEps) ){
      //Top-left
      if(nVerHor == 0){ //vertical left
        nAlignment = 0;
        nStartDim = -1;
      }
      else{ //horizontal top
        nAlignment = 3;
        nStartDim = 1;        
      }
//      reportNotice("TL");      
    }
    else if(	(Vector3d(ptMaxYMaxX - ptMaxXMaxY).length() < dEps) ||  
				(Vector3d(ptMinXMaxY - ptMaxXMinY).length() < dEps) ){
      //Top-right
      if(nVerHor == 0){ //vertical right
        nAlignment = 1;
        nStartDim = -1;
      }
      else{ //horizontal top
        nAlignment = 3;
        nStartDim = -1;        
      }
//      reportNotice("TR");     
    }
    else{
      //Top-left
      if(nVerHor == 0){ //vertical left
        nAlignment = 0;
        nStartDim = -1;
      }
      else{ //horizontal top
        nAlignment = 3;
        nStartDim = 1;        
      }
//      reportNotice("TL");
    }
  }
}


// direction of dim 
Vector3d  vDimX, vDimY;
if (nAlignment == 0) { vDimX = _YW; vDimY = -_XW;}
else if (nAlignment == 1) { vDimX = _YW; vDimY = -_XW;}
else if (nAlignment == 2) { vDimX = _XW; vDimY = _YW;}
else if (nAlignment == 3) { vDimX = _XW; vDimY = _YW;}
else  { vDimX = _XW; vDimY = _YW;}
//draw description

Point3d ptTemp1 = ptMaxXMinY - vy*vy.dotProduct(ptMaxXMinY-ptMinYMaxX);
Point3d ptTemp2 = ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX);
double dElemLength = (ptTemp1-ptTemp2).length();
Point3d ptTemp3 = ptMaxYMinX - vx*vx.dotProduct(ptMaxYMinX - ptMinXMaxY);
Point3d ptTemp4 = ptMinYMinX - vx*vx.dotProduct(ptMinYMinX - ptMinXMinY);
double dElemHeight = (ptTemp3-ptTemp4).length();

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
Point3d ptStrt = ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX);
Point3d pElZero =	ptStrt + vx *( dxOff[nAlignment] + dxTextOff[nAlignment] )+ vy *( dyOff[nAlignment] + dyTextOff[nAlignment] );

Point3d pel0 = pElZero;
pel0.transformBy(ms2ps);

//Start description of dimline
String sDescText = sObject;
if (sObject == sArObject[0]) sDescText = T("Element");
if (sObject == sArObject[1]) sDescText = el.zone(nZone).material();
if (sObject == sArObject[2]) sDescText = T("Tsl") + " - " + sTsl;
if (nZone == 0 && sObject == sArObject[1]) sDescText = T("Beams");



if (vxps.isCodirectionalTo(vx)) {
  if (nAlignment < 2){
    dp.draw(sDescText,pel0 + dElemHeight * vyps,_YW,-_XW,-1*nTextSide,0);//vertical
  }
  else if (nAlignment < 4){
    dp.draw(sDescText,pel0 + dElemLength * vxps,_XW,_YW,-1*nTextSide,0);//horizontal
  }
}
else{
  if (nAlignment < 2){
    dp.draw(sDescText,pel0 + dElemHeight * vyps,_YW,-_XW,-1*nTextSide,0);//vertical
  }
  else if (nAlignment < 4){
    dp.draw(sDescText,pel0 + dElemLength * vxps,_XW,_YW,-1*nTextSide,0);//horizontal
  }
  else{
    dp.draw(sDescText,pel0 - U(200) * vxps,_XW,_YW,-1*nTextSide,0);
  }
}

DimLine lnPs; // dimline in PS (Paper Space)
lnPs = DimLine(pel0, vDimX, vDimY );
DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)

// End description dimline
Point3d pntsMs[0]; // define array of points in MS

//set reference to origin of element
if (nReference == 0){
	pntsMs.append(ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX)); // append origin of element as reference point
}
//set reference to origin of zone
if (nReference == 1) {
  GenBeam gh[0];
  for (int i = 0; i < arGBeams.length(); i++) {	
    if(arGBeams[i].bIsDummy()) continue;
    if (arGBeams[i].myZoneIndex() == nZoneRef) gh.append(arGBeams[i]);
  }
  Point3d pBodies[0];
  for (int i = 0; i < gh.length(); i++) {
    Body bd0 = gh[i].realBody();
    Point3d pBd0[] = bd0.allVertices();
    pBodies.append(pBd0);
  }
  Line lnBodies (pel0, vDimX);
  lnBodies.transformBy(ps2ms);
  pBodies = lnBodies.orderPoints(pBodies);
  if (pBodies.length() == 0) pBodies.append(el.ptOrg());
  pntsMs.append(pBodies[0]);	
  pntsMs.append(pBodies[pBodies.length() - 1]);
}


if (sObject==sArObject[0]) {//Element
  if(nAlignment < 2){//Vertical left or right
    pntsMs.append(ptMinYMinX);
    pntsMs.append(ptMaxYMinX);		
  }
  else if(nAlignment < 4){//Horizontal bottom or top
    pntsMs.append(ptMinXMinY);
    pntsMs.append(ptMaxXMinY);
  }
  else{
  }
}
else if (sObject==sArObject[1]) { //zoneindex 
  if (nZone==0) { // we only take the beams
    Beam arBeams[] = el.beam(); // collect all beams
    Beam arBmsFilter[0];
    for(int i=0;i<arBeams.length();i++){
      if(arBeams[i].bIsDummy()) continue;
      int nAppend = TRUE;
      for(int j=0;j<arSFBC.length();j++){ //Skip beams with specific beamcodes (set in OPM)
        if( (arBeams[i].name("beamcode").token(0)==arSFBC[j]) || (arBeams[i].name("hsbId")==arSFBC[j]) ){
          nAppend = FALSE;
          break;
        }
      }
      for(int j=0;j<arSFLabel.length();j++){ //Skip beams with specific labels (set in OPM)
        if( arBeams[i].label()==arSFLabel[j] ){
          nAppend = FALSE;
          break;
        }
      }
      if(nAppend) arBmsFilter.append(arBeams[i]);
    }
    for(int i=0;i<arBmsFilter.length();i++){
      if( (nAlignment == 0 || nAlignment ==1) && (arBmsFilter[i].vecX().isParallelTo(vy)) ){
        Body bd(arBmsFilter[i].realBody());
//        pntsMs.append(bd.extremeVertices(arBmsFilter[i].vecX()));

       

        Point3d ptPlane = arBmsFilter[i].ptCen() -0.5 * vx * arBmsFilter[i].dW();
        PlaneProfile pProf = bd.extractContactFaceInPlane(Plane(ptPlane,vx),U(10));
        PLine pLine[] = pProf.allRings();
        Point3d pntsPLine[0];
        for(int j=0;j<pLine.length();j++){
          pntsPLine.append(pLine[j].vertexPoints(TRUE));
        }
        
        //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
        String sCutPAngle = arBmsFilter[i].strCutPC() + ">";
        //filter the angle out of sCutPAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sPAngle = sCutPAngle.token(0,">");
        //Convert angle to double
        double dPAngle = sPAngle.atof();

        //get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).
        String sCutNAngle = arBmsFilter[i].strCutNC() + ">";
        //filter the angle out of sCutNAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sNAngle = sCutNAngle.token(0,">");
        //Convert angle to double
        double dNAngle = sNAngle.atof();

        for(int j=0;j<pntsPLine.length();j++){
          double dDist = abs(vz.dotProduct(pntsPLine[j] - ptStrt));
          if(dDist < U(0.1)){
            if( vy.dotProduct(pntsPLine[j] - arBmsFilter[i].ptCen()) > 0 ){
              pntsMs.append(pntsPLine[j] +arBmsFilter[i].vecX() * dSideParBms * arBmsFilter[i].dW()* tan(dPAngle));
            }
            else{
              pntsMs.append(pntsPLine[j] +arBmsFilter[i].vecX() * dSideParBms * arBmsFilter[i].dW() * tan(dNAngle));
            }
          }
        }



      }
      else if( (nAlignment ==2 || nAlignment ==3) && (arBmsFilter[i].vecX().isParallelTo(vx)) ){
        Body bd(arBmsFilter[i].realBody());

        Point3d ptPlane = arBmsFilter[i].ptCen() -0.5 * vy * arBmsFilter[i].dW();
        PlaneProfile pProf = bd.extractContactFaceInPlane(Plane(ptPlane,vy),U(10));
        PLine pLine[] = pProf.allRings();
        Point3d pntsPLine[0];
        for(int j=0;j<pLine.length();j++){
          pntsPLine.append(pLine[j].vertexPoints(TRUE));
        }
        
        //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
        String sCutPAngle = arBmsFilter[i].strCutPC() + ">";
        //filter the angle out of sCutPAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sPAngle = sCutPAngle.token(0,">");
        //Convert angle to double
        double dPAngle = sPAngle.atof();

        //get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).
        String sCutNAngle = arBmsFilter[i].strCutNC() + ">";
        //filter the angle out of sCutNAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sNAngle = sCutNAngle.token(0,">");
        //Convert angle to double
        double dNAngle = sNAngle.atof();

        for(int j=0;j<pntsPLine.length();j++){
          double dDist = abs(vz.dotProduct(pntsPLine[j] - ptStrt));
          if(dDist < U(0.1)){
            if( vy.dotProduct(pntsPLine[j] - arBmsFilter[i].ptCen()) > 0 ){
              pntsMs.append(pntsPLine[j] +arBmsFilter[i].vecX() * dSideParBms * arBmsFilter[i].dW()* tan(dPAngle));
            }
            else{
              pntsMs.append(pntsPLine[j] +arBmsFilter[i].vecX() * dSideParBms * arBmsFilter[i].dW() * tan(dNAngle));
            }
          }
        }
      }
      else{
        //Diagonal beam
      }
    }
    pntsMs.append(lnMs.collectDimPoints(arBmsFilter,nSide));
  }
  else { // take the sheeting from a zone
    Sheet arSheets[] = el.sheet(nZone); // collect all sheet from the correct zone element
    Sheet arShsFilter[0];
    for(int i=0;i<arSheets.length();i++){
      int nAppend = TRUE;
      for(int j=0;j<arSFLabel.length();j++){ //Skip sheets with specific labels (set in OPM)
        if( arSheets[i].label()==arSFLabel[j] ){
          nAppend = FALSE;
          break;
        }
      }
      if(nAppend) arShsFilter.append(arSheets[i]);
    }
//    for(int i=0;i<arShsFilter.length();i++){
//      if( (nAlignment == 0 || nAlignment ==1) && (arShsFilter[i].vecX().isParallelTo(vy)) ){
//        Body bd(arShsFilter[i].realBody());
//        pntsMs.append(bd.extremeVertices(arShsFilter[i].vecY()));
//      }
//      else if( (nAlignment ==2 || nAlignment ==3) && (arShsFilter[i].vecX().isParallelTo(vx)) ){
//        Body bd(arShsFilter[i].realBody());
//        pntsMs.append(bd.extremeVertices(arShsFilter[i].vecY()));
//      }
//      else{
//        //Diagonal sheet
//      }
//    }
    pntsMs.append(lnMs.collectDimPoints(arShsFilter,nSide));
  }
}
else if (sObject==sArObject[2]) {//TSL
  Point3d pt(0,0,0);
  for(int i = 0; i < arTsl.length(); i++){
    if(sTsl == arSTsl[arSTsl.length() - 1]){
      pntsMs.append(arTsl[i].ptOrg());
      int p = 0;
      while( Vector3d(arTsl[i].gripPoint(p) - pt).length() > 0 ){
        pntsMs.append(arTsl[i].gripPoint(p));
        p++;
      }
    }
    else if(arTsl[i].scriptName() == sTsl){
      pntsMs.append(arTsl[i].ptOrg());
      int p = 0;
      while( Vector3d(arTsl[i].gripPoint(p) - pt).length() > 0 ){
        pntsMs.append(arTsl[i].gripPoint(p));
        p++;
      }
    }
  }
}

for(int i=0;i<pntsMs.length();i++){
Point3d pt = pntsMs[i];
pt.transformBy(ms2ps);
pt.vis(i);
}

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
if(!nExtLines){
  pntsMs = lnMSProject.projectPoints(pntsMs);
}
pntsMs = lnMSSort.orderPoints(pntsMs);
Dim dim(lnMs,pntsMs,"<>","{<>}",nDimStyleDelta,nDimStyleCum); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dim.setReadDirection(-_XW + _YW);
dim.setDeltaOnTop(nDeltaOnTop);
dp.draw(dim); 


















#End
#BeginThumbnail

#End
