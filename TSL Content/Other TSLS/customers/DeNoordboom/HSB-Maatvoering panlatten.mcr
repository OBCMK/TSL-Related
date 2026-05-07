#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.02.2010  -  version 1.6




















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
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
* Revised: Anno Sportel 050303
* Change:  First revision
*
* Revised: Anno Sportel 050817
* Change: Change readdirection
*
* Revised: Anno Sportel 051215
* Change: Add property to define a reference zone
*
* Revised: Anno Sportel 060724
* Change: Exclude dummy beams in extreme points calculations
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 30.10.2008
* Version 1.4: Order points with a tollerance 
* date: 15.09.2009
* Version 1.5: Add autoscale
* date: 17.02.2010
* Version 1.6: Add option to overrule description
*
*/

Unit(1,"mm"); // script uses mm
//tollerance
double dTol = U(.5);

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

String arSAlignment[] = {T("Left"), T("Right")};
int arNAlignment[] = {0,1};
PropString sAlignment(3, arSAlignment, T("Alignment"));
int nAlignment = arNAlignment[arSAlignment.find(sAlignment,0)];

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
PropString sDimStyle(4,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right"), T("Left & Right")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(5,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

// filter beams with beamcode
PropString sFilterBC(6,"",T("Filter beams with beamcode"));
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

//Used to set the dimensioning layout.
PropString sDimLayout(7,_DimStyles,"Dimension layout");

int arNZone[] = { -5, -4, -3, -2, -1, 0, 1, 2, 3, 4, 5};
PropInt nReferenceZone(0, arNZone, T("Reference zone"));

PropString sOverruleDescription(8, "", T("Overrule description|"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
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

Display dp(-1);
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

//Calculate extreme points in vx and vy direction.
//Beam arBm[] = el.beam();
GenBeam arGBm[] = el.genBeam();
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;

Point3d arPt[0];
for(int i=0;i<arGBm.length();i++){
  GenBeam gBm = arGBm[i];
  if( gBm.myZoneIndex() != nReferenceZone )continue;
  if( arSFBC.find(gBm.name("beamcode").token(0)) != -1) continue;
  if( ((Beam)gBm).bIsDummy() )continue;

  arPt.append(Body(gBm.realBody()).allVertices());
}
for(int i=0;i<arPt.length();i++){
  Point3d pt = arPt[i];
  double dDistX = vx.dotProduct(pt - el.ptOrg());
  if( !nXSet ){
    nXSet = TRUE;
    dMaxX = dDistX;
    dMinX = dDistX;
  }
  else{
    if( (dDistX - dMaxX) > U(0.1) ){
      dMaxX = dDistX;
    }
    else if( (dMinX - dDistX) > U(0.1) ){
      dMinX = dDistX;
    }
  }
  double dDistY = vy.dotProduct(pt - el.ptOrg());
  if( !nYSet ){
    nYSet = TRUE;
    dMaxY = dDistY;
    dMinY = dDistY;
  }
  else{
    if( (dDistY - dMaxY) > U(0.1) ){
      dMaxY = dDistY;
    }
    else if( (dMinY - dDistY) > U(0.1) ){
      dMinY = dDistY;
    }
  }
}

ptMaxX = el.ptOrg() + vx * dMaxX + vy * dMinY;
ptMinX = el.ptOrg() + vx * dMinX + vy * dMinY;
ptMaxY = el.ptOrg() + vy * dMaxY + vx * dMinX;
ptMinY = el.ptOrg() + vy * dMinY + vx * dMinX;
//extreme points calculated

Point3d ptInsert;
if(nAlignment == 0){
  ptInsert = el.ptOrg() + vy * dMinY + vx * (dMinX - dDimOff);
}
else{
  ptInsert = el.ptOrg() + vy * dMinY + vx * (dMaxX + dDimOff);
}

Point3d arPtDim[0];
arPtDim.append(ptMinY);
arPtDim.append(ptMaxY);

Sheet arSh[] = el.sheet();
Sheet arSh05[0];
for(int i=0;i<arSh.length();i++){
  Sheet sh = arSh[i];
  if( sh.myZoneIndex() == 5 )arSh05.append(sh);
}

Line lnSort(ptInsert, vy*nStartDim);
Vector3d vDimX = vy;
Vector3d vHeadUp = -vx;

arPtDim = lnSort.orderPoints(arPtDim, dTol);
arPtDim = lnSort.projectPoints(arPtDim);

int nNrOfReferencePoints = arPtDim.length();

DimLine dimLine(ptInsert, vDimX, vHeadUp);
arPtDim.append(dimLine.collectDimPoints(arSh05, nSide));
if( arPtDim.length() <= nNrOfReferencePoints )
	return;
Dim dim(dimLine, arPtDim,"<>","{<>}",nDimStyleDelta,nDimStyleCum);
dim.transformBy(ms2ps);
dim.setDeltaOnTop(nDeltaOnTop);
dim.setReadDirection(-_XW + _YW);
dp.draw(dim);

Point3d ptText;
if( nTextSide == -1 ){
  ptText = ptInsert - vy * nTextSide * (dTextOff + dMaxY);
}
else{
  ptText = ptInsert - vy * nTextSide * dTextOff;
}
ptText.transformBy(ms2ps);
String sText = "Panlatten";
if( sOverruleDescription != "" )
	sText = sOverruleDescription;
dp.draw(sText, ptText, vyps, -vxps, -nTextSide, 0);

if(_bOnDebug){
  GenBeam arGBm[] = el.genBeam();
  Display dpDebug(-1);
  for(int i=0;i<arGBm.length();i++){
    GenBeam gBm = arGBm[i];
    if(gBm.myZoneIndex() != 0)continue;
    dpDebug.color(gBm.color());
    Body bd(gBm.realBody());
    bd.transformBy(ms2ps);
    dpDebug.draw( bd );
  }
}







#End
#BeginThumbnail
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
&444`?__9
`






#End
