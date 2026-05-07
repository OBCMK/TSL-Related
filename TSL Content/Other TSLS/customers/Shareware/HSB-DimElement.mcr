#Version 7
#BeginDescription
# Used to dimension several objects of an element.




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
* Revised: Anno Sportel 040303
* Change:  First revision
*
* Revised: Anno Sportel 040304
* Change: Correct dim. outline on sloped elements. - Update gootklos en overstek filteren uit bemating
*		     Workaround for wrong ptOrg
* 
* Revised: Anno Sportel 040305
* Change: Correct textside right in combination with vertical alignment - Add prop: switch text: left right
*		     Add text offset. property - Update bemating element
*
* Revised: Anno Sportel 040310
* Change: Add some dimension styles
*
* Revised: Anno Sportel 040317
* Change: Update diagonal dimensioning - PtOrg is in the lower left corner --> update TSL
*		     Add prop to define start of cumm. dimensioning
*
* Revised: Anno Sportel 040318
* Change: Update element dimensioning
*
* Revised: Anno Sportel 040329
* Change: Make tsl independent of representation of element in viewport
*
* Revised: Anno Sportel 040420
* Change: Make sloped dimensioning a separate TSL.
*
* Revised: Anno Sportel 040427
* Change: Project dimpoints to the edge of the element - Update sorting of points
*
* Revised: Anno Sportel 040428
* Change: Update text for tsl dimensioning - Place correct text (TSL dimensioning)
*		     Add a property for what tsl to dimension - Add dimensioning of TSL's
*
* Revised: Anno Sportel 040507
* Change: Update reference-zone dimensioning
*
* Revised: Anno Sportel 040510
* Change: Update translatable strings
*
* Revised: Anno Sportel 040513
* Change: Add beamcode filter
*		     Dimension extreme vertices of beams and sheets if bm/sh.vecX is parallel to vDimX (if object == zone)
*
* Revised: Anno Sportel 040526
* Change: Add point on the right side of the element as well (reference zone) 
*		     Add toggle for extension lines - Update sheet dimensioning
*
* Revised: Anno Sportel 040607
* Change: Dim shortest or longest side of beams on the edge of the element.
*
* Revised: Anno Sportel 040701
* Change: Add filter on label. Dim gripppoints of TSL's also.
*
* Revised: Anno Sportel 040903
* Change: Check beamcode in a different way.
*
* Revised: Anno Sportel 050125
* Change: Its possible to select all dimstyles available in the drawing.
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

String sArStartDim[]={T("Left"),T("Right")};
int nArStartDim[]={1,-1};
PropString sStartDim(2,sArStartDim,T("Start dimensionsing"));
int nStartDim = nArStartDim[sArStartDim.find(sStartDim,0)];

//Used to define what needs tobe dimensioned
String sArObject[]={T("Element"),T("Zone"),T("TSL")};
PropString sObject(3,sArObject,T("Dimension object"));

// filter beams with beamcode
PropString sFilterBC(4,"I",T("Filter beams with beamcode"));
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
PropString sFilterLabel(5,"I",T("Filter beams/sheets with label"));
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
PropString sReference(6,sArReference,T("Reference"));
int nReference = sArReference.find(sReference,0);

//Used to set the dimension line to specific side of the element.
String sArAlignment[] = {T("Vertical left"),T("Vertical right"), T("Horizontal bottom"), T("Horizontal top")};
PropString sAlignment(7,sArAlignment,T("Alignment"));
int nAlignment = sArAlignment.find(sAlignment,0);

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
PropString sDimStyle(8,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right"), T("Left & Right")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(9,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(10,_DimStyles,"Dimension layout",1);

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(1,arZone,T("Zone Dimensioning object"),5); // index 5 is default
PropInt nZoneRef(2,arZone,T("Reference-zone"),5); // index 5 is default
PropInt nDimColor(3,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);

String sArTrueFalse[] = {T("Yes"), T("No")};
int nArTrueFalse[] = {TRUE, FALSE};
PropString sExtLines(11,sArTrueFalse,T("Place extension lines"),1);
int nExtLines = nArTrueFalse[sArTrueFalse.find(sExtLines,1)];

String sArSideParBms[]={T("Upper"),T("Center"),T("Lower")};
double dArSideParBms[]={1, 0.5, 0};
PropString sSideParBms(12,sArSideParBms,T("Dim side of beams parallel to dimline"),2);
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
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
:%%%`!1110`4444`%%%%`!1110`4444`?_]D`
`
#End
