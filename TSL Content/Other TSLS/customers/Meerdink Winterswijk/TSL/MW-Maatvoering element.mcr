#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.01.2009  -  version 1.3

# Used to dimension several objects of an element.



















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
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
*
* Revised: Anno Sportel 050503
* Change: Add perimeter as dimension object.
*
* Revised: Anno Sportel 050824
* Change: Add dimensioning of beam with specific beamcode.
*
* Revised: Anno Sportel 050914
* Change: Update filtering.
*
* Revised: Anno Sportel 051031
* Change: Draw nothing if the number of dimpoints is less then 2
*
* Revised: Anno Sportel 060220
* Change: Filter 0 dims
*
* Revised: Anno Sportel 070413
* Change: Filter on materials added
*
* Revised: Anno Sportel 070712
* Change: 	Beams can also be part of a zone. 
*			Add option to dimension entities based on labels
*
* Revised: Anno Sportel 070718
* Change: 	Add option to dimension entities based on names
*
* Revised: Anno Sportel 070718
* Change: 	Use realbody instead of envelope body for 'Dekdelen' dimension
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 08.12.2008
* version 1.2: 	Change dimensioning of zone 1
* date: 06.01.2009
* version 1.3: 	Add a range property. Dimension only points within that range from he dimension line.
*
*/

//PropString Index = 16

double dEps = U(0.01,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0, U(300),T("Distance dimension line to element"));
PropDouble dTextOff(1, U(100),T("Distance text"));
PropDouble dRange(2, U(0), T("|Range points|"));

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
String sArObject[]={T("Element"),T("Zone"),T("TSL"), T("Omtrek"), T("Beam with beamcode"), T("Label/Name"), T("Dekdelen")};
PropString sObject(3,sArObject,T("Dimension object"));

PropString sDimBeamCode(4, "", T("Dimension beam with beamcode"));
String sDimBC = sDimBeamCode + ";";
String arSDimBC[0];
int nIndexDimBC = 0; 
int sIndexDimBC = 0;
while(sIndexDimBC < sDimBC.length()-1){
  String sTokenBC = sDimBC.token(nIndexDimBC);
  nIndexDimBC++;
  if(sTokenBC.length()==0){
    sIndexDimBC++;
    continue;
  }
  sIndexDimBC = sDimBC.find(sTokenBC,0);

  arSDimBC.append(sTokenBC);
}

PropString sDimLabel(16, "", T("Dimension beam/sheets with label/name"));
String sDimLbl = sDimLabel + ";";
sDimLbl.makeUpper();
String arSDimLbl[0];
int nIndexDimLbl = 0; 
int sIndexDimLbl = 0;
while(sIndexDimLbl < sDimLbl.length()-1){
  String sTokenLbl = sDimLbl.token(nIndexDimLbl);
  nIndexDimLbl++;
  if(sTokenLbl.length()==0){
    sIndexDimLbl++;
    continue;
  }
  sIndexDimLbl = sDimLbl.find(sTokenLbl,0);

  arSDimLbl.append(sTokenLbl);
}

// filter beams with beamcode
PropString sFilterBC(5,"",T("Filter beams with beamcode"));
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
  sTokenBC.trimLeft();
  sTokenBC.trimRight();
  arSFBC.append(sTokenBC);
}



// filter GenBeams with label
PropString sFilterLabel(6,"",T("Filter beams/sheets with label/material"));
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
PropString sReference(7,sArReference,T("Reference"));
int nReference = sArReference.find(sReference,0);

//Used to set the dimension line to specific side of the element.
String sArAlignment[] = {T("Vertical left"),T("Vertical right"), T("Horizontal bottom"), T("Horizontal top")};
PropString sAlignment(8,sArAlignment,T("Alignment"));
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
PropString sDimStyle(9,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right"), T("Left & Right")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(10,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(11,_DimStyles,"Dimension layout",1);

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(1,arZone,T("Zone Dimensioning object"),5); // index 5 is default
PropInt nZoneRef(2,arZone,T("Reference-zone"),5); // index 5 is default
PropInt nDimColor(3,1,T("Color"));
if (nDimColor < 0 || nDimColor > 255) nDimColor.set(0);

String sArTrueFalse[] = {T("Yes"), T("No")};
int nArTrueFalse[] = {TRUE, FALSE};
PropString sExtLines(12,sArTrueFalse,T("Place extension lines"),1);
int nExtLines = nArTrueFalse[sArTrueFalse.find(sExtLines,1)];

String sArSideParBms[]={T("Upper"),T("Center"),T("Lower")};
double dArSideParBms[]={1, 0.5, 0};
PropString sSideParBms(13,sArSideParBms,T("Dim side of beams parallel to dimline"),2);
double dSideParBms = dArSideParBms[sArSideParBms.find(sSideParBms,2)];

PropString sDescription(14, "", T("Overrule description"));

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
PropString sTsl(15,arSTsl,T("Tsl - name"));

if(_bOnInsert){
  showDialogOnce();
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));
Display dp(nDimColor);
dp.dimStyle(sDimLayout, ps2ms.scale()); // dimstyle was adjusted for display in paper space, sets textHeight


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
GenBeam arGBeamsTmp[] = el.genBeam(); // collect all 
GenBeam arGBeams[0];
for(int i=0;i<arGBeamsTmp.length();i++){
	if( arGBeamsTmp[i].bIsDummy() )continue;
	if( 	(arSFBC.find(arGBeamsTmp[i].name("beamcode").token(0)) == -1) && 
			(arSFLabel.find(arGBeamsTmp[i].label()) == -1) && 
			(arSFLabel.find(arGBeamsTmp[i].hsbId()) == -1) && 
			(arSFLabel.find(arGBeamsTmp[i].material()) == -1))
	{
		arGBeams.append(arGBeamsTmp[i]);
	}
}

// ***
// Start finding the points for diagonal dimensioning.
// ***
Beam arBmsTmp[] = el.beam();
Beam arBms[0];
for(int i=0;i<arBmsTmp.length();i++){
	if( arBmsTmp[i].bIsDummy() )continue;
	if( arBmsTmp[i].myZoneIndex() != 0 )continue;
	if( 	(arSFBC.find(arBmsTmp[i].name("beamcode").token(0)) == -1) && 
			(arSFLabel.find(arBmsTmp[i].label()) == -1) && 
			(arSFLabel.find(arBmsTmp[i].hsbId()) == -1) && 
			(arSFLabel.find(arBmsTmp[i].material()) == -1))
	{
		arBms.append(arBmsTmp[i]);
	}
}

if(_bOnDebug){
  Sheet arShs4[] = el.sheet(4);
  Sheet arShs5[] = el.sheet(5);
  Sheet arShs6[] = el.sheet(-1);
  for(int i=0;i<arBms.length();i++){
    Body bd = arBms[i].realBody();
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
Point3d ptStrt = ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX);
Point3d pElZero =	ptStrt + vx *( dxOff[nAlignment] + dxTextOff[nAlignment] )+ vy *( dyOff[nAlignment] + dyTextOff[nAlignment] );

Point3d pel0 = pElZero;
pel0.transformBy(ms2ps);

//Start description of dimline
String sDescText = sObject;
if (sObject == sArObject[0]) sDescText = T("Element");
if (sObject == sArObject[1]) sDescText = el.zone(nZone).material();
if (sObject == sArObject[2]) sDescText = T("Tsl") + " - " + sTsl;
if (sObject == sArObject[4]) sDescText = sDimBeamCode;
if (nZone == 0 && sObject == sArObject[1]) sDescText = T("Beams");

if(sDescription != "") sDescText = sDescription;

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
Point3d arPtReference[0];
//set reference to origin of element
if (nReference == 0){
	arPtReference.append(ptMinXMinY - vy*vy.dotProduct(ptMinXMinY-ptMinYMinX)); // append origin of element as reference point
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
  arPtReference.append(pBodies[0]);	
  arPtReference.append(pBodies[pBodies.length() - 1]);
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
    for(int i=0;i<arBms.length();i++){
      Beam bm = arBms[i];
      if( (nAlignment == 0 || nAlignment ==1) && (bm.vecX().isParallelTo(vy)) ){
        Body bd(bm.realBody());

        Point3d ptPlane = bm.ptCen() -0.5 * vx * bm.dW();
        PlaneProfile pProf = bd.extractContactFaceInPlane(Plane(ptPlane,vx),U(10));
        PLine pLine[] = pProf.allRings();
        Point3d pntsPLine[0];
        
        //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
        String sCutPAngle = bm.strCutPC() + ">";
        //filter the angle out of sCutPAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sPAngle = sCutPAngle.token(0,">");
        //Convert angle to double
        double dPAngle = sPAngle.atof();

        //get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).
        String sCutNAngle = bm.strCutNC() + ">";
        //filter the angle out of sCutNAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sNAngle = sCutNAngle.token(0,">");
        //Convert angle to double
        double dNAngle = sNAngle.atof();

        for(int j=0;j<pntsPLine.length();j++){
          double dDist = abs(vz.dotProduct(pntsPLine[j] - ptStrt));
          if(dDist < U(0.1)){
            if( vy.dotProduct(pntsPLine[j] - bm.ptCen()) > 0 ){
              pntsMs.append(pntsPLine[j] +bm.vecX() * dSideParBms * bm.dW()* tan(dPAngle));
            }
            else{
              pntsMs.append(pntsPLine[j] +bm.vecX() * dSideParBms * bm.dW() * tan(dNAngle));
            }
          }
        }



      }
      else if( (nAlignment ==2 || nAlignment ==3) && (bm.vecX().isParallelTo(vx)) ){
        Body bd(bm.realBody());

        Point3d ptPlane = bm.ptCen() -0.5 * vy * bm.dW();
        PlaneProfile pProf = bd.extractContactFaceInPlane(Plane(ptPlane,vy),U(10));
        PLine pLine[] = pProf.allRings();
        Point3d pntsPLine[0];
        for(int j=0;j<pLine.length();j++){
//          pntsPLine.append(pLine[j].vertexPoints(TRUE));
        }
        
        //get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
        String sCutPAngle = bm.strCutPC() + ">";
        //filter the angle out of sCutPAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sPAngle = sCutPAngle.token(0,">");
        //Convert angle to double
        double dPAngle = sPAngle.atof();

        //get the angle of the beam on the negative side of the beam Add a ">" sign to it (this is the token).
        String sCutNAngle = bm.strCutNC() + ">";
        //filter the angle out of sCutNAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
        String sNAngle = sCutNAngle.token(0,">");
        //Convert angle to double
        double dNAngle = sNAngle.atof();

        for(int j=0;j<pntsPLine.length();j++){
          double dDist = abs(vz.dotProduct(pntsPLine[j] - ptStrt));
          if(dDist < U(0.1)){
            if( vy.dotProduct(pntsPLine[j] - bm.ptCen()) > 0 ){
              pntsMs.append(pntsPLine[j] +bm.vecX() * dSideParBms * bm.dW()* tan(dPAngle));
            }
            else{
              pntsMs.append(pntsPLine[j] +bm.vecX() * dSideParBms * bm.dW() * tan(dNAngle));
            }
          }
        }
      }
      else{
        //Diagonal beam
      }
    }
    pntsMs.append(lnMs.collectDimPoints(arBms,nSide));
  }
  else { // take the sheeting from a zone
    GenBeam arGBmZn[0];
    for( int i=0;i<arGBeams.length();i++ ){
      GenBeam gBm = arGBeams[i];
      if( gBm.myZoneIndex() == nZone ){
          arGBmZn.append(gBm);
      }
    }
    pntsMs.append(lnMs.collectDimPoints(arGBmZn,nSide));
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
else if (sObject==sArObject[3]) {//Omtrek
  PlaneProfile ppEl = el.profBrutto(nZone);
  PLine arPlEl[] = ppEl.allRings();
  int arNRingIsOpening[] = ppEl.ringIsOpening();

  for(int i=0;i<arPlEl.length();i++){
	if( !arNRingIsOpening[i] ){
		pntsMs.append(arPlEl[i].vertexPoints(TRUE));
	}
  }
}
else if (sObject==sArObject[4]) {//Beam with beamcode
  //Take all beams not only filtered
  GenBeam arGBmAll[] = el.genBeam();
  for(int i=0;i<arGBmAll.length();i++){
    GenBeam gBm = arGBmAll[i];
    if( arSDimBC.find(gBm.name("beamcode").token(0)) != -1 ){
      pntsMs.append( gBm.envelopeBody().allVertices() );
    }
  }
}
else if (sObject==sArObject[5]) {//Beam with beamcode
  GenBeam arGBmZn[0];
  //Take all beams not only filtered
  GenBeam arGBmAll[] = el.genBeam();
  for(int i=0;i<arGBmAll.length();i++){
    GenBeam gBm = arGBmAll[i];
    String sLabel = gBm.label();
    sLabel.makeUpper();
    String sName = gBm.name();
    sName.makeUpper();
    sName.trimLeft();
    sName.trimRight();
    if( arSDimLbl.find(sLabel) != -1 || arSDimLbl.find(sName) != -1 ){
      arGBmZn.append(gBm);
    }
  }
  pntsMs.append( lnMs.collectDimPoints(arGBmZn,nSide) );
}
else if (sObject==sArObject[6]) {//Dekdelen
//	PlaneProfile ppZn;
//	for( int i=0;i<arGBeams.length();i++ ){
//		GenBeam gBm = arGBeams[i];
//		
//		if( gBm.myZoneIndex() == 1 ){
//			//valid; = dekdeel
//			
//			ppZn.unionWith(Body(gBm.realBody()).shadowProfile(Plane(gBm.ptCen(), el.vecZ())));
//		}
//	}
//	
//	ppZn.shrink(U(-1));
//	ppZn.shrink(U(1));
//	ppZn.vis();
//	if( _bOnDebug ){
//		PlaneProfile ppZn2 = ppZn;
//		ppZn2.transformBy(ms2ps);
//		dp.draw(ppZn2);
//	}
	
	PlaneProfile ppZn = el.profBrutto(1);
		
	PLine arPl[] =ppZn.allRings();
	int arRingIsOpening[] = ppZn.ringIsOpening();
	for( int i=0;i<arPl.length();i++ ){
		PLine pl = arPl[i];
		int bRingIsOpening = arRingIsOpening[i];
		
		if( bRingIsOpening )continue;
		
		Point3d arPtPl[] = pl.vertexPoints(TRUE);

		pntsMs.append(arPtPl);

//		Line lnOrder(pel0,vDimX);
//		arPtPl = lnOrder.orderPoints(arPtPl);
//		if( arPtPl.length() > 1 ){
//			pntsMs.append(arPtPl[0]);
//			pntsMs.append(arPtPl[arPtPl.length() - 1]);
//		}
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

//only dimension points with a specified range
if( dRange > 0 ){
	Point3d arPtTmp[0];
	for( int i=0;i<pntsMs.length();i++ ){
		Point3d pt = pntsMs[i];
		if( abs(vDimY.dotProduct(ptProjectMs - pt)) < dRange ){
			arPtTmp.append(pt);
		}
	}
	pntsMs = arPtTmp;
}
pntsMs.append(arPtReference);

//Project points on one line.
//Order points. First point in array is start of cummulative dimensioning.
if(!nExtLines){
  pntsMs = lnMSProject.projectPoints(pntsMs);
}
pntsMs = lnMSSort.orderPoints(pntsMs);

Point3d arPtDimLine[0];
for(int i=0; i<(pntsMs.length() - 1);i++){
	Point3d ptThis = pntsMs[i];
	Point3d ptNext = pntsMs[i+1];
	if(i==0){
		arPtDimLine.append(ptThis);
	}
	double dBetweenPoints = (ptNext - ptThis).length();
	if( dBetweenPoints > dEps ){
		arPtDimLine.append(ptNext);
	}
}
pntsMs = arPtDimLine;


if( pntsMs.length() < 2 ){
	return;
}

Dim dim(lnMs,pntsMs,"<>","{<>}",nDimStyleDelta,nDimStyleCum); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dim.setReadDirection(-_XW + _YW);
dim.setDeltaOnTop(nDeltaOnTop);
dp.draw(dim); 

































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
M"`-F!)\#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`E`"T`%`!0`4`%`!0`4`%`!0`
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
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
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
M4`%`!0`4`%`!0`4`%`!0`4`%`"T`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`E`";A[_E0+F0;A[_E1
M8.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5
M%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E1
M8.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5
M%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E1
M8.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5
M%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E1
M8.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5
M%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E1
M8.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5
M%@YD&X>_Y46#F0;A[_E18.9!N'O^5%@YD&X>_P"5%@YD&X>_Y46#F0!@?_U4
M!="T#%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`2@`H`*`"@`H`*`"@`H`*`"@`H`*`#(]10`9'
MJ*`#(]10`9'J*`#(]10`9'J*`#(]10`9'J*`#(]10`9'J*`#(]10`9'J*`#(
M]10`9'J*`#(]10`9'J*`#(]10`9'J*`#(]10`9'J*`#(]10`9'J*`#(]10`9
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
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!D?W?Q/\`,T(;'T""
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`9']W\3_,T(;'T""@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`9']W\3_,T(;%/6LV]0#-'-9`&
M:.;4!:L0M,`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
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
?`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`#_V0*`
`






#End
