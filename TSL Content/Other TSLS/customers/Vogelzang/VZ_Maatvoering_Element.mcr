#Version 7
#BeginDescription
#Version 1.24  08.11.2005   Author as@hsb-cad.com
#Dimension grippoints of tsl's also
#Version 1.23  09.03.2005   Author as@hsb-cad.com
#Filter double points
#Version 1.22  27.05.2004   Author as@hsb-cad.com
#Update zone 5 bemating
#Version 1.21  13.05.2004   Author as@hsb-cad.com
#Insert filter for beamcodes
#Version 1.20  13.05.2004   Author as@hsb-cad.com
#Dimension extreme vertices of beams and sheets if bm/sh.vecX is parallel to vDimX (if object == zone)
#Version 1.19  10.05.2004   Author as@hsb-cad.com
#Update translatable strings
#Version 1.18  07.05.2004   Author as@hsb-cad.com
#Dimension extreme vertices of beam in bm.vecX direction
#Version 1.17  07.05.2004   Author as@hsb-cad.com
#Update reference-zone dimensioning
#Version 1.16  28.04.2004   Author as@hsb-cad.com
#Update text for tsl dimensioning
#Version 1.15  28.04.2004   Author as@hsb-cad.com
#Place correct text (TSL dimensioning)
#Version 1.14  28.04.2004   Author as@hsb-cad.com
#Add a property for what tsl to dimension
#Version 1.13  28.04.2004   Author as@hsb-cad.com
#Add dimensioning of TSL's
#Version 1.12  27.04.2004   Author as@hsb-cad.com
#Project dimpoints to the edge of the element
#Version 1.11  27.04.2004   Author as@hsb-cad.com
#Update sorting of points
#Version 1.10  20.04.2004   Author as@hsb-cad.com
#Make sloped dimensioning a separate TSL.
#Version 1.09  29.03.2004   Author as@hsb-cad.com
#Make tsl independent of representation of element in viewport
#Version 1.08  05.03.2004   Author as@hsb-cad.com
#Correct textside right in combination with vertical alignment
#Version 1.07  05.03.2004   Author as@hsb-cad.com
#Add prop: switch text: left right
#Version 1.06  05.03.2004   Author as@hsb-cad.com
#Add text offset. property
#Version 1.05  05.03.2004   Author as@hsb-cad.com
#Update bemating element
#Version 1.04  04.03.2004   Author as@hsb-cad.com
#Correct dim. outline on sloped elements.
#Version 1.03  04.03.2004   Author as@hsb-cad.com
#Update gootklos en overstek filteren uit bemating
#Version 1.02  04.03.2004   Author as@hsb-cad.com
#Workaround for wrong ptOrg
#Version 1.01  03.03.2004   Author as@hsb-cad.com
#Gootklossen, overstekklossen en overstekeindregel niet bematen
#Version 1.00  26.02.2004   Author as@hsb-cad.com













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 24
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

double dEps = U(0.5);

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
String sFilter = sFilterBC + ";";
String arSFilter[0];
int index = 0; 
int strIndex = 0;
while(strIndex < sFilter.length()-1){
  String sToken = sFilter.token(index);
  index++;
  if(sToken.length()==0){
    strIndex++;
    continue;
  }
  strIndex = sFilter.find(sToken,0);

  arSFilter.append(sToken);
}

//Used as a reference
String sArReference[] = {T("Origin of element") + " + " + T("Dimension object"),T("Origin of zone") + " + " + T("Dimension object"),T("Dimension object")};
PropString sReference(5,sArReference,T("Reference"));
int nReference = sArReference.find(sReference,0);

//Used to set the dimension line to specific side of the element.
String sArAlignment[] = {T("Vertical left"),T("Vertical right"), T("Horizontal bottom"), T("Horizontal top")};
PropString sAlignment(6,sArAlignment,T("Alignment"));
int nAlignment = sArAlignment.find(sAlignment,0);

//Used to set the dimension style
String sArDimStyle[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel ,  Cummalative perpendicular"),
							T("Delta perpendicular ,  Cummalative parallel")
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
String sArDimLayout[] = {"bema layout","hsbLayout","hsbKnieschot","layout","Assembly2","hsbcad"};
PropString sDimLayout(9,sArDimLayout,"Dimension layout",0);

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(1,arZone,T("Zone Dimensioning object"),5); // index 5 is default
PropInt nZoneRef(2,arZone,T("Reference-zone"),5); // index 5 is default
PropInt nDimColor(3,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);

String sArTrueFalse[] = {T("Yes"), T("No")};
int nArTrueFalse[] = {TRUE, FALSE};
PropString sExtLines(10,sArTrueFalse,T("Place extension lines"),1);
int nExtLines = nArTrueFalse[sArTrueFalse.find(sExtLines,1)];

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
PropString sTsl(11,arSTsl,T("Tsl - name"));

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
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs4.length();i++){
    Body bdSh4 = arShs4[i].realBody();
    bdSh4.transformBy(ms2ps);
    dp.color(40);
    dp.draw(bdSh4);
  }
  for(int i=0;i<arShs5.length();i++){
    Body bdSh5 = arShs5[i].realBody();
    bdSh5.transformBy(ms2ps);
    dp.color(52);
    dp.draw(bdSh5);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(96);
    dp.draw(bdSh6);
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
Point3d pElZero =	ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX) + vx *( dxOff[nAlignment] + dxTextOff[nAlignment] )+ vy *( dyOff[nAlignment] + dyTextOff[nAlignment] );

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
      int nAppend = TRUE;
      for(int j=0;j<arSFilter.length();j++){ //Skip beams with specific beamcodes (set in OPM)
        if(arBeams[i].beamCode()==arSFilter[j]){
         // j = arSFilter.length();
          nAppend = FALSE;
          continue;
        }
      }
      if(	arBeams[i].name("hsbId")!="4109" &&
		arBeams[i].name("hsbId")!="4112" &&
		nAppend){
        arBmsFilter.append(arBeams[i]);
      }
    }
    for(int i=0;i<arBmsFilter.length();i++){
      if( (nAlignment == 0 || nAlignment ==1) && (arBmsFilter[i].vecX().isParallelTo(vy)) ){
        Body bd(arBmsFilter[i].realBody());
        pntsMs.append(bd.extremeVertices(arBmsFilter[i].vecX()));
      }
      else if( (nAlignment ==2 || nAlignment ==3) && (arBmsFilter[i].vecX().isParallelTo(vx)) ){
        Body bd(arBmsFilter[i].realBody());
        pntsMs.append(bd.extremeVertices(arBmsFilter[i].vecX()));
      }
      else{
        //Diagonal beam
      }
    }
    pntsMs.append(lnMs.collectDimPoints(arBmsFilter,nSide));
  }
  else { // take the sheeting from a zone
    Sheet arSheets[] = el.sheet(nZone); // collect all sheet from the correct zone element 
    for(int i=0;i<arSheets.length();i++){
      if( (nAlignment == 0 || nAlignment ==1) && (arSheets[i].vecY().isParallelTo(vy)) ){
        Body bd(arSheets[i].realBody());
        pntsMs.append(bd.extremeVertices(arSheets[i].vecY()));
      }
      else if( (nAlignment ==2 || nAlignment ==3) && (arSheets[i].vecY().isParallelTo(vx)) ){
        Body bd(arSheets[i].realBody());
        pntsMs.append(bd.extremeVertices(arSheets[i].vecY()));
      }
      else{
        //Diagonal sheet
      }
    }
    pntsMs.append(lnMs.collectDimPoints(arSheets,nSide));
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

//filter double points
Point3d arPtDim[0];
for(int i=0; i<(pntsMs.length() - 1);i++){
  Point3d ptThis = pntsMs[i];
  Point3d ptNext = pntsMs[i+1];
  if(i==0){
    arPtDim.append(ptThis);
  }
  double dBetweenPoints = (ptNext - ptThis).length();
  if( dBetweenPoints > dEps ){
    arPtDim.append(ptNext);
  }
}

Dim dim(lnMs,arPtDim,"<>","{<>}",nDimStyleDelta,nDimStyleCum); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dim.setReadDirection(-_XW + _YW);
dim.setDeltaOnTop(nDeltaOnTop);
if(arPtDim.length()>1){
  dp.draw(dim);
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
M#3][\*SEN/H*O?ZTX`Q:L04`%`!0`4`%`!0`4`%`!0`4`%`#)?\`5/\`[IH`
M:G^I'TK#H5U&5H9!0`4`%`!0`4`%`!0`4`%`!0`4`%`$B?=J>I:V(EZ?B:<=
MA2W%IDA0`4`%`!0!8JRPH`*`"@`H`*`"@`H`*`&G[WX5G+<?05>_UIP!BU8@
MH`*`"@`H`*`"@`H`*`"@`H`*`&2_ZI_]TT`-3_4CZ5AT*ZC*T,@H`*`"@`H`
M*`"@`H`*`"@`H`*`"@"1/NU/4M;$2]/Q-..PI;BTR0H`*`"@`H`L5984`%`!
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
<`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V10`
`












#End
