#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
26.11.2009  -  version 1.7

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates ridge plates on two selected beams. It also creates truss subAssemblies from those two rafters and ridgeplates.
/// </summary>

/// <insert>
/// 1. Select first beam
/// 2. Select second beam
/// 3. Change properties if needed
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.07" date="26.11.2009"></version>

/// <history>
/// AS - 1.00 - 02.03.2005 - Pilot version
/// AS - 1.01 - 21.04.2005 - Update dim: add door dimensioning
/// AS - 1.02 - 23.05.2005 - Update dim: find openings in a different way. (subtract el.profNetto() from el.profBrutto())
/// AS - 1.03 - 27.05.2005 - Filter points when wall has an angled connection with an other wall
/// AS - 1.04 - 20.06.2006 - Add a filter to filter beams based on label
/// AS - 1.05 - 20.09.2006 - Autoscale dimensions --> set to viewport scale
/// AS - 1.06 - 04.11.2009 - Add option to switch between opening outline and beams closest to opening outline. Use el::Opening to find the openings
/// AS - 1.07 - 26.11.2009 - Add option to overrule description
/// </hsitory>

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

String arSMode[] = {
	T("|Outline|"),
	T("|Closest beams|")
};
PropString sMode(4, arSMode, T("|Mode|"));
int nMode = arSMode.find(sMode,0);

PropString sManualDescription(5, "", T("|Manual description|"));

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
//ppOpening2.vis(1);

Opening arOp[] = el.opening();
PLine arPlOp[0];
for( int i=0;i<arOp.length();i++ ){
	Opening op = arOp[i];
	PLine plOp = op.plShape();
	arPlOp.append(plOp);
}

PLine arPlEl[] = ppOpening.allRings();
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

if( nMode == 0 ){// outline
	for(int i=0;i<arPlOp.length();i++){
		Point3d arPt[] = arPlOp[i].vertexPoints(TRUE);
		arPtDim.append(arPt);
	}
}
else if( nMode == 1 ){// closest beams
	//Find closest points.
	for(int i=0;i<arPlOp.length();i++){
		Point3d arPt[] = arPlOp[i].vertexPoints(TRUE);
	
		for(int j=0;j<arPt.length();j++){
			Point3d pt = arPt[j];
		
			int bMinSet = FALSE;
			double dMin;
			Point3d ptMin;
			for(int k=0;k<arBm.length();k++){
				if( arSFBC.find(arBm[k].name("beamcode").token(0)) != -1) 
					continue;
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
String sText = "Opening";
if( sManualDescription != "" )
	sText = sManualDescription;

dp.draw(sText, ptText, vDimX, vHeadUp, -1, 0);

if(_bOnDebug){
	GenBeam arGBm[] = el.genBeam();
	Display dpDebug(-1);
	for(int i=0;i<arGBm.length();i++){
		GenBeam gBm = arGBm[i];
		if(gBm.myZoneIndex() != 0)
			continue;
		dpDebug.color(gBm.color());
		Body bd(gBm.realBody());
		bd.transformBy(ms2ps);
		dpDebug.draw( bd );
	}
}












#End
#BeginThumbnail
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
$`'__V44`
`


#End
