#Version 8
#BeginDescription
Draw the grid in model, paper of shopdraw space. The grid is drawn along the beams.




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//
// v1.0: KR 31jan08: Initial version.
// v1.1: KR 12mrt08: correction for reference point when drawn in paperspace and moved with transformBy.
// v1.2: KR 13mrt08: Bugfix in +- convention of grid value.
//

Unit(1,"mm");
double dEps = U(0.1);

String arSNoYes[] = {T("|No|"), T("|Yes|")};

// global properties
String sModelSpace = T("|model space|");
String sPaperSpace = T("|paper space|");
String sShopdrawSpace = T("|shopdraw multipage|");
String sArSpace[] = {sModelSpace , sPaperSpace , sShopdrawSpace };
PropString sSpace(0,sArSpace,T("|Drawing space|"));

String sArDirection[] = { T("|vertical|"), T("|horizontal|") };
PropString sDirection(4,sArDirection,T("|Grid line direction|"));
int kVertical=0, kHorizontal=1;
int nDirection = sArDirection.find(sDirection,0);

PropDouble dScaleGraphics(0, 1, T("|Scale graphics|"));

PropString sDimStyle(6,_DimStyles,T("|Dimstyle|"));
PropInt nDimColor(2,92,T("|Color|"));
if (nDimColor < -1 || nDimColor > 255) nDimColor.set(-1); 

// grid lines
PropString sDisplayGridLines(1, arSNoYes, T("|Display grid lines -----|"),1);
PropString sLineType(5, _LineTypes,T("|Line type|"));

String arSYGridExtends[] = {T("|Use grips|"), T("|Use geometry|")};
PropString sYGridExtends(9, arSYGridExtends, T("|Limit in Y direction|"),1);
int kUseGrip=0, kUseGeometry = 1;
int nYGridExtends = arSYGridExtends.find(sYGridExtends,0);
PropDouble dExtraY(8, U(5), T("|Extend in Y direction|"));

// grid text
PropString sDisplayGridText(2, arSNoYes, T("|Display grid text -----|"),1);
PropDouble dCharSize(1,U(17),T("|Grid text size|"));
PropDouble dSymbolOff(2, U(5), T("|Grid text offset|"));

// grid dimension
PropString sDisplayGridDim(3, arSNoYes, T("|Display dimension -----|"),1);
PropDouble dCharSizeDim(3,U(17),T("|Dimension text size|"));
PropDouble dLOffX(4, 0, T("|Left dimension X offset|"));
PropDouble dROffX(5, 0, T("|Right dimension X offset|"));
PropDouble dLOffY(6, 0, T("|Left dimension Y offset|"));
PropDouble dROffY(7, 0, T("|Right dimension Y offset|"));
PropInt nDecimals (0,2,T("|Precision|"));
String sFormat="%+."+nDecimals+"f";//decimal places


int bShowGridLines = arSNoYes.find(sDisplayGridLines,0);
int bShowGridText = arSNoYes.find(sDisplayGridText,0);
int bShowGridDim = arSNoYes.find(sDisplayGridDim,0);
int bShowNothing = (bShowGridLines==0 && bShowGridText==0 && bShowGridDim==0);

// ---------------------------------------------------------
if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; } // only insert once
	showDialog();
	_Pt0 = getPoint(T("|Select location of grid text|")); // select point
	Point3d ptGrip = getPoint(T("|Select end point of grid lines|")); // select point
	_PtG.append(ptGrip);

	if (sSpace==sModelSpace) {
		int bSelectElement = FALSE;
		if (bSelectElement) {
			Element el = getElement	();
			_Element.append(el);
		}
		else { // select genbeam
			Beam gb = getBeam	();
			_Beam.append(gb);
		}
	}
	else if (sSpace==sPaperSpace){
  		Viewport vp = getViewport(T("|Select the viewport from which the element is taken|")); // select viewport
		_Viewport.append(vp);
	}
	else if (sSpace==sShopdrawSpace){
		Entity ent = getShopDrawView(T("|Select the view entity from which the module is taken|")); // select ShopDrawView
		_Entity.append(ent);
	}

	return;
}

// Display when dragging
setMarbleDiameter(U(4));// set the diameter of the 3 circles, shown during dragging

// check running condition
if (_PtG.length()==0) {
	eraseInstance(); return;
}

// determine the space type depending on the contents of _Entity[0] and _Viewport[0]
{
	if (_Viewport.length()>0)
		sSpace.set(sPaperSpace);
	else if (_Entity.length()>0 && _Entity[0].bIsKindOf(ShopDrawView()))
		sSpace.set(sShopdrawSpace);
	else
		sSpace.set(sModelSpace);
	sSpace.setReadOnly(TRUE);
}

// for error reporting in debug, a code and a string is kept
int bError = 0; // 0 means FALSE = no error
String strError;

// set of variables that change depending on the type of space
CoordSys ms2ps; // default to identity transformation
GenBeam arGBeam[0]; // array of beams to be shown

int bDuringDesignOfShopdraw = FALSE;

if (sSpace==sShopdrawSpace) 
{
	ShopDrawView sv;
	if (_Entity.length()>0) sv = (ShopDrawView)_Entity[0];
	if (!bError && !sv.bIsValid()) {
		bError = 1;
		strError = "Tsl not attached to ShopDrawView.";
	}
			
	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sv);// find the viewData for my view
	if (!bError && nIndFound<0) {
		bError = 2;
		strError = "No ViewData found.";
		bDuringDesignOfShopdraw = TRUE;
	}

	if (!bError) {
		ViewData vwData = arViewData[nIndFound];
		Entity arEnt[] = vwData.showSetEntities();
		
		// collect all the beams
		for (int i = 0; i < arEnt.length(); i++){
			Entity ent = arEnt[i];
			
			if (arEnt[i].bIsKindOf(GenBeam())) { // take only genbeams
				GenBeam gbX = (GenBeam)arEnt[i];
				arGBeam.append(gbX);
			}
		}
		
		ms2ps = vwData.coordSys(); // transformation to view
	}
}

// if it is a viewport
else if (sSpace==sPaperSpace)
{
	if (!bError && _Viewport.length()==0) {
		bError = 3;
		strError = "No Viewport found.";
	}

	if (!bError) {
		Viewport vp = _Viewport[0];
		Element el = vp.element();	
		arGBeam = el.genBeam();				
		ms2ps = vp.coordSys();
	}
}

else if (sSpace==sModelSpace)
{
	int bDefiningEntityFound = FALSE;

	// use the UCS at time of insertion to orient view
	CoordSys ps2ms(_PtW,_XU,_YU,_ZU);
	ms2ps = ps2ms;
	ms2ps.invert();

	if (!bError && _Element.length()>0) {
		Element el = _Element[0];
		arGBeam = el.genBeam();
		bDefiningEntityFound = TRUE;
	}
	if (!bError && _GenBeam.length()>0) {
		arGBeam = _GenBeam;
		bDefiningEntityFound = TRUE;
	}
	if (!bError && !bDefiningEntityFound ) {
		bError = 4;
		strError = "No element or genbeam found.";
	}
}

if (!bError && arGBeam.length()==0) {
	bError = 6;
	strError = "No beams found.";
}
if (_bOnDebug) reportMessage("Number of genbeams found: "+arGBeam.length());

// determine what grid to show
Grid grid;
CoordSys csGrid;
if (!bError) {
	for (int i = 0; i < arGBeam.length(); i++){
		GenBeam gbX = arGBeam[i];
		grid = gbX.grid(); // take the grid of a beam
		if (grid.bIsValid()) 
			break;
	}
	if (!grid.bIsValid()) {
		bError = 7;
		strError = "No grid found.";
	}
	else {
		csGrid = grid.coordSys();
	}
}


// coordinate system variables
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

// direction of view in MS and PS, is only dependent on ps2ms
Vector3d vViewX = _XW;
Vector3d vViewY = _YW;
if (nDirection==kHorizontal) {
	Vector3d vTemp = vViewX;
	vViewX = vViewY;
	vViewY = -vTemp;
}
Vector3d vViewXPs = vViewX;
Vector3d vViewYPs = vViewY;
vViewX.transformBy(ps2ms);
vViewY.transformBy(ps2ms);

vViewX.normalize();
vViewY.normalize();
vViewXPs.normalize();
vViewYPs.normalize();

//vViewXPs.vis(_Pt0);
//vViewYPs.vis(_Pt0);


// project _PtG[0] onto plane of _Pt0 and vViewPS
if (!bError) {
	Vector3d vViewZPs = vViewXPs.crossProduct(vViewYPs);
	vViewZPs.normalize();
	_PtG[0] -= vViewZPs.dotProduct(_PtG[0]-_Pt0)*vViewZPs;
}
Point3d pt0Ms = _Pt0; // _Pt0 is in fact a point in paperspace 
pt0Ms.transformBy(ps2ms);
Point3d ptG0Ms = _PtG[0]; // _PtG[0] is in fact a point in paperspace 
ptG0Ms.transformBy(ps2ms);

// determine the direction perpendicular to the gridlines shown
Vector3d vecDir = vViewX;
vecDir.normalize();
if (!bError) {
	if (vecDir.length()<dEps){
		bError = 10;
		strError = "Segment has length zero.";
	}
	if (_bOnDebug) {
		Vector3d vecDirVis = vecDir; 
		vecDirVis.transformBy(ms2ps);
		vecDirVis.normalize();
		vecDirVis.vis(_Pt0,1);
	}
}


// check if the alignment of the grid with the view
if (!bError) 
{
	if (csGrid.vecZ().isParallelTo(vecDir)) {
		// there are no gridline intersections along a vertical line
		bError = 8;
		strError = "Intersection direction is perpendicular to grid plane.";
	}
	else if ((!csGrid.vecX().isPerpendicularTo(vViewY))&&(!csGrid.vecY().isPerpendicularTo(vViewY))) {
		// in order for the shown lines, which run along vViewY to be correct, they must be
		// projected on the grid lines. This will be the case if this direction vViewY is
		// either perpendicular to grid.vecX or grid.vecY.
		bError = 8;
		strError = "The grid lines to be shown are not along the grid.";
	}
}
// ---

// determine line segment for which to calculate the grid intersection lines
LineSeg segMsX;
LineSeg segMsY; // extends in Y direction
if (!bError) 
{
	// collect extreme points of genbeam
	Point3d pntsMs[0];
	for (int b=0; b<arGBeam.length(); b++) {
		GenBeam gb = arGBeam[b];
		Beam bm = (Beam)gb;
		if (bm.bIsValid()) {
			Quader qdrBeam = bm.quader(TRUE);
			pntsMs.append(qdrBeam.pointAt(1,1,1));
			pntsMs.append(qdrBeam.pointAt(1,-1,1));
			pntsMs.append(qdrBeam.pointAt(1,1,-1));
			pntsMs.append(qdrBeam.pointAt(1,-1,-1));
			pntsMs.append(qdrBeam.pointAt(-1,1,1));
			pntsMs.append(qdrBeam.pointAt(-1,-1,1));
			pntsMs.append(qdrBeam.pointAt(-1,1,-1));
			pntsMs.append(qdrBeam.pointAt(-1,-1,-1));
		}
		
	}
			
	// project points vViewX line
	Line lnViewX(pt0Ms, vViewX);
	// lnViewX.vis();
	pntsMs = lnViewX.orderPoints(pntsMs,U(0.001));
	
	// take only min max, then replace the array of points with just the first and last one
	if (pntsMs.length()>2) {
		Point3d pt1 = pntsMs[0];
		Point3d pt2 = pntsMs[pntsMs.length()-1];
		segMsX = LineSeg(pt1,pt2);
		
		if (_bOnDebug) {
			LineSeg segVis = segMsX;
			segVis.transformBy(ms2ps);
			segVis.vis(3);
		}
	}
	else {
		bError = 9;
		strError = "No segment points found to bound grid.";
	}
	
	// if the grid extends are dependent on geometry, then determine also segY 
	if (nYGridExtends==kUseGeometry) {
		Line lnViewY(pt0Ms, vViewY);
		pntsMs = lnViewY.orderPoints(pntsMs);
		
	}
	if (pntsMs.length()>2) {
		Point3d pt1 = pntsMs[0];
		Point3d pt2 = pntsMs[pntsMs.length()-1];
		segMsY = LineSeg(pt1,pt2);
		
		if (_bOnDebug) {
			LineSeg segVisY = segMsY;
			segVisY.transformBy(ms2ps);
			segVisY.vis(3);
		}
	}
}

// since the points were ordered in the vViewX direction,
// the ptSegStart is in the -vViewX direction, and the ptSegEnd in the +vViewX direction
Point3d ptSegStart = segMsX.ptStart();
Point3d ptSegEnd = segMsX.ptEnd();
Point3d ptSegStartClosest = ptSegStart;
Point3d ptSegEndClosest = ptSegEnd;

if (_bOnDebug) {
	Point3d ptS = ptSegStart;
	ptS.transformBy(ms2ps);
	ptS.vis(5);
	Point3d ptE = ptSegEnd;
	ptE.transformBy(ms2ps);
	ptE.vis(5);
}
	
// determine grid intersection points with line segment
// find grid intersections
Point3d pntsMs[0];
if (!bError) {
	pntsMs = grid.intersectPoints(segMsX,vecDir,dEps);
	
	int bDebugIntersect = TRUE;
	if (bDebugIntersect) {
		Line lnMsX(segMsX.ptStart(),segMsX.ptEnd());
		Point3d pntsMs2[] = grid.intersectPoints(lnMsX,vecDir);
		for (int p=0; p<pntsMs2.length(); p++) {
			Point3d p = pntsMs2[p];
			p.transformBy(ms2ps);
			p.vis(6);			
		}
	}
	
	{
		Point3d ptSeg = ptSegStart;
		Point3d ptGr, ptGr2;
		if (grid.bIsInside(ptSeg) && !grid.bIsOn(ptSeg,vecDir,dEps)) {
			if (grid.hasClosestPointTo(ptSeg,vecDir,ptGr, ptGr2)) {
				if (pntsMs.length()<=1) // if only one grid line present, make sure to add a second point
					pntsMs.append(ptGr2);
				pntsMs.append(ptGr);
				ptSegStartClosest = ptGr;
			}
		}
	}
	{
		Point3d ptSeg = ptSegEnd;
		Point3d ptGr, ptGr2;
		if (grid.bIsInside(ptSeg) && !grid.bIsOn(ptSeg,vecDir,dEps)) {
			if (grid.hasClosestPointTo(ptSeg,vecDir,ptGr, ptGr2)) {
				if (pntsMs.length()<=1) // if only one grid line present, make sure to add a second point
					pntsMs.append(ptGr2);
				pntsMs.append(ptGr);
				ptSegEndClosest = ptGr;
			}
		}
	}
	if (pntsMs.length()==0) {
		bError = 11;
		strError = "No grid intersection points found.";
	}
	int bDebugShopPoints = FALSE;
	if (bDebugShopPoints) {
		for (int p=0; p<pntsMs.length(); p++) {
			Point3d pt = pntsMs[p];
			pt.transformBy(ms2ps);
			pt.vis(4);
		}
	}

}

// order points, also get rid of duplicates
if (!bError) {
	Vector3d vecOrient = vViewX;			
	Line lnOrder(pt0Ms, vecOrient);
	pntsMs = lnOrder.orderPoints(pntsMs, dEps);
}

// Dimension read direction in PS
Vector3d vViewReadPS = -_XW + _YW;
if (sSpace==sModelSpace) {
	vViewReadPS = -_XU + _YU;
} 

// dimstyle scale need to be set correct according to the space
double dScale = ps2ms.scale();

Point3d ptSegPs1 = _Pt0;
Point3d ptSegPs2 = _PtG[0];
if (!bError && nYGridExtends==kUseGeometry) { // use extends of segY, but orient in direction of _PtG0
	Vector3d vecUp = _PtG[0]-_Pt0;
	LineSeg segPsY = segMsY; segPsY.transformBy(ms2ps);
	Vector3d vecSeg = segPsY.ptEnd()-segPsY.ptStart();
	if (vecUp.dotProduct(vecSeg)>0) { // oposite direction
		ptSegPs1 = segPsY.ptStart();
		ptSegPs2 = segPsY.ptEnd();
	}
	else {
		ptSegPs1 = segPsY.ptEnd();
		ptSegPs2 = segPsY.ptStart();
	}
}

// extend the lines in Y direction
if (!bError) {
	// also project the ptSegPs2 on the line
	Line lnPs(ptSegPs1,vViewYPs);
	ptSegPs2 = lnPs.closestPointTo(ptSegPs2);
	Vector3d vecUp = ptSegPs2 - ptSegPs1;
	vecUp.normalize();
	double dd = dExtraY ;
	ptSegPs2 +=	dScaleGraphics * dExtraY * vecUp;
	ptSegPs1 -= dScaleGraphics * dExtraY * vecUp;
}

int bLineLengthIsZero = TRUE;
if (!bError) {
	// direction of the lines is vViewYPs
	if (abs(vViewYPs.dotProduct(ptSegPs2-ptSegPs1))>dEps) {
		bLineLengthIsZero = FALSE;
	}
}

Display dp(nDimColor);
dp.dimStyle(sDimStyle,dScale);// dimstyle was adjusted for display in paper space, sets textHeight

if (!bError && bShowGridLines && !bLineLengthIsZero) {
	dp.lineType(sLineType);
	// for each of the points found, draw a grid line
	for (int p=0; p<pntsMs.length(); p++) {
		Point3d ptPs = pntsMs[p];
		ptPs.transformBy(ms2ps);
		Line lnPs(ptPs,vViewYPs);
		Point3d pt1 = lnPs.closestPointTo(ptSegPs1);
		Point3d pt2 = lnPs.closestPointTo(ptSegPs2);
		LineSeg seg(pt1,pt2);
		dp.draw(seg);
		
	}
}

if (!bError && bShowGridText) {
	dp.textHeight(dCharSize * dScaleGraphics);
	
	double dOffset = dSymbolOff*dScaleGraphics;
	double dFlagY = 1;
	if (vViewYPs.dotProduct(ptSegPs2-ptSegPs1)>0) {
		dOffset = -dOffset;
		dFlagY = -1;
	}
	
	for (int p=0; p<pntsMs.length(); p++) {
		Point3d ptMs = pntsMs[p];
		String strPt = grid.coordinate(ptMs, vecDir);
		Point3d ptPs = ptMs; ptPs.transformBy(ms2ps);
		Line lnPs(ptPs,vViewYPs);
		Point3d pt1 = lnPs.closestPointTo(ptSegPs1);
		dp.draw(strPt,pt1 + dOffset*vViewYPs,vViewXPs,vViewYPs,0,dFlagY);
	}

}

if (!bError && bShowGridDim) {
	dp.textHeight(dCharSizeDim * dScaleGraphics);
	{ // start = left
		Vector3d vecDim = ptSegStartClosest - ptSegStart; // convention is + if beam is longer than grid
		Point3d ptDim = ptSegStartClosest;
		double dXOffset = -dLOffX;
		double dYOffset = dLOffY;
		double dXFlag = -1;
		
		Vector3d vecShowOffsetPS = dXOffset*dScaleGraphics*vViewXPs;
		vecShowOffsetPS += dYOffset*dScaleGraphics*vViewYPs;
		double dVal = vViewX.dotProduct(vecDim);
		String strVal; strVal.format(sFormat,dVal);
		ptDim.transformBy(ms2ps);
		
		ptDim += vecShowOffsetPS + vViewYPs.dotProduct(0.5*ptSegPs2 + 0.5* ptSegPs1 - ptDim)*vViewYPs;
		dp.draw(strVal,ptDim,vViewXPs,vViewYPs,dXFlag,0);
	}
	{ // end = right
		Vector3d vecDim = ptSegEnd - ptSegEndClosest; // convention is + if beam is longer than grid
		Point3d ptDim = ptSegEndClosest;
		double dXOffset = +dROffX;
		double dYOffset = dROffY;
		double dXFlag = 1;
		
		Vector3d vecShowOffsetPS = dXOffset*dScaleGraphics*vViewXPs;
		vecShowOffsetPS += dYOffset*dScaleGraphics*vViewYPs;
		double dVal = vViewX.dotProduct(vecDim);
		String strVal; strVal.format(sFormat,dVal);
		ptDim.transformBy(ms2ps);
		
		ptDim += vecShowOffsetPS + vViewYPs.dotProduct(0.5*ptSegPs2 + 0.5* ptSegPs1 - ptDim)*vViewYPs;
		dp.draw(strVal,ptDim,vViewXPs,vViewYPs,dXFlag,0);
	}
	
}

if (bError || bShowNothing) { // show a dot anyway, so we can still select
	LineSeg seg(_Pt0,_Pt0+dEps*_XW+dEps*_YW);
	dp.draw(seg);
}

if (bError && (_bOnDebug||bDuringDesignOfShopdraw)) { // show error code and meaning only in debug
	dp.textHeight(dCharSize * dScaleGraphics);
	Vector3d vX = _XW, vY = _YW;
	dp.draw(scriptName() + " has error code: "+ bError, _Pt0, vX, vY, 1,1);
	dp.draw(strError, _Pt0, vX, vY, 1,-3);	
}





#End
#BeginThumbnail




#End
