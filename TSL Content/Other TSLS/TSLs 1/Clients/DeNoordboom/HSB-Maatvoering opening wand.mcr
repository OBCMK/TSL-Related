#Version 8
#BeginDescription
AS: Use Opening::plShape
























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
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
* Revised: Anno Sportel 050302 (v1.0)
* Change:  First revision
*
* Revised: Anno Sportel 050421 (v1.1)
* Change: Update dim: add door dimensioning
*
* Revised: Anno Sportel 050523 (v1.2)
* Change: Update dim: find openings in a different way. (subtract el.profNetto() from el.profBrutto());
*
* Revised: Anno Sportel 050527 (v1.3)
* Change: Filter points when wall has an angled connection with an other wall.
*
* Revised: Anno Sportel 060620 (v1.4)
* Change: Add a filter to filter beams based on label.
*
* Revised: Anno Sportel 060920 (v1.5)
* Change: Autoscale dimensions --> set to viewport scale
*
* Revised: Anno Sportel 26.05.2009 (v1.6)
* Change: Use Opening::plShape
*
*/


Unit(1,"mm"); // script uses mm

double dEps = U(0.1);

PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dTextOff(1,U(100),T("Distance text"));

String arSDirection[] = {T("Horizontal"), T("Vertical")};
int arNDirection[] = {0,1};
PropString sDirection(0,arSDirection,T("Direction"));
int nDirection = arNDirection[arSDirection.find(sDirection,0)];

// filter beams with beamcode
PropString sFilterBC(1,"",T("Filter beams with beamcode"));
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
PropString sFilterLabel(2,"",T("Filter beams/sheets with label"));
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


//Used to set the dimensioning layout.
PropString sDimLayout(3,_DimStyles,"Dimension layout");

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

double dScale = ps2ms.scale();

Display dp(-1);
dp.dimStyle(sDimLayout, dScale); // dimstyle was adjusted for display in paper space, sets textHeight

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

//Array of dimpoints.
Point3d arPtDim[0];
//Fill array

PlaneProfile ppOpening = el.profBrutto(0);
ppOpening.subtractProfile( el.profNetto(0) );

PlaneProfile ppOpening2 = ppOpening;
//ppOpening2.transformBy(500*el.vecZ());
ppOpening2.transformBy(ms2ps);
ppOpening2.vis(1);

//PLine arPlEl[] = ppOpening.allRings();


Opening arOp[] = el.opening();
PLine arPlEl[0];
for( int i=0;i<arOp.length();i++ )
	arPlEl.append(arOp[i].plShape());
	
if(arPlEl.length() == 0)return;

//Array of beams
Beam arBmTmp[] = el.beam();
Beam arBm[0];
for(int i=0;i<arBmTmp.length();i++){
	if( arBmTmp[i].bIsDummy() )continue;
	if( arSFBC.find(arBmTmp[i].name("beamcode").token(0)) != -1 )continue;
	if( arSFLabel.find(arBmTmp[i].label()) != -1 )continue;
	
	arBm.append(arBmTmp[i]);
}

//Find closest points.
for(int i=0;i<arPlEl.length();i++){
  Point3d arPt[] = arPlEl[i].vertexPoints(TRUE);

  for(int j=0;j<arPt.length();j++){
    Point3d pt = arPt[j];

    int bMinSet = FALSE;
    double dMin;
    Point3d ptMin;
    for(int k=0;k<arBm.length();k++){
      if( arSFBC.find(arBm[k].name("beamcode").token(0)) != -1) continue;
      Point3d arPtBm[] = arBm[k].realBody().allVertices();
      for(int l=0;l<arPtBm.length();l++){
        Point3d ptBm = arPtBm[l];
        double dDist = (pt - ptBm).length();
  
        if( !bMinSet ){
          bMinSet = TRUE;
          ptMin = ptBm;
          dMin = dDist;
        }
        else{
          if( (dMin - dDist) > dEps ){
            ptMin = ptBm;
            dMin = dDist;
          }
        }
      }
    }
    pt.transformBy(-el.zone(0).dH() * el.vecZ());
    for(int k=0;k<arBm.length();k++){
      Point3d arPtBm[] = arBm[k].realBody().allVertices();
	for(int l=0;l<arPtBm.length();l++){
        Point3d ptBm = arPtBm[l];
        double dDist = (pt - ptBm).length();
        if( (dMin - dDist) > dEps ){
          ptMin = ptBm;
          dMin = dDist;
        }
      }
    }
Point3d p = ptMin;p.transformBy(ms2ps);p.vis(3);
    arPtDim.append(ptMin);
  }
}

//Calculate extreme points in vx and vy direction.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;

Point3d arPt[0];
for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
  if( arSFBC.find(bm.name("beamcode").token(0)) != -1) continue;
  arPt.append(Body(bm.realBody()).allVertices());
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

Line lnSort;
Vector3d vDimX;
Vector3d vHeadUp;
Point3d ptInsertMS;
if(nDirection == 0){//horizontal
  //Line to order points
  ptInsertMS = ptMinY - vy * dDimOff;
  lnSort = Line(ptInsertMS, vx);
  vDimX = vx;
  vHeadUp = vy;
}
else{
  //Line to order points
  ptInsertMS = ptMinX - vx * dDimOff;
  lnSort = Line(ptInsertMS, vy);
  vDimX = vy;
  vHeadUp = -vx;
}

if(arPtDim.length() == 0) return;
//Add extreme points
if(nDirection == 0){//horizontal
  arPtDim.append(ptMinX);
  arPtDim.append(ptMaxX);
}
else{
  arPtDim.append(ptMinY);
  arPtDim.append(ptMaxY);
}

//Order points and filter out same points
arPtDim = lnSort.orderPoints(arPtDim);
arPtDim = lnSort.projectPoints(arPtDim);
Point3d arPtDimTmp[0];
for(int i=0; i<(arPtDim.length() - 1);i++){
  if(i==0){
    arPtDimTmp.append(arPtDim[i]);
  }
  double dBetweenPoints = (arPtDim[i+1] - arPtDim[i]).length();
  if( dBetweenPoints > dEps ){
    arPtDimTmp.append(arPtDim[i+1]);
  }
}
arPtDim = arPtDimTmp;
if(arPtDim.length() == 2)return;

//Create dimline.
DimLine dimLine(ptInsertMS, vDimX, vHeadUp);
Dim dim(dimLine, arPtDim, "<>","<>",_kDimDelta);
dim.transformBy(ms2ps);
dp.draw(dim);

Point3d ptText = ptInsertMS - vDimX * dTextOff;
ptText.transformBy(ms2ps);
vDimX.transformBy(ms2ps);
vHeadUp.transformBy(ms2ps);
dp.draw("Opening", ptText, vDimX, vHeadUp, -1, 0);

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
!V0``
`











#End
