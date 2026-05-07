#Version 8
#BeginDescription
Draw the grid in model, paper of shopdraw space. The grid is drawn along the beams.
Last update:2008/7/10 MS














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
//
// v1.0: KR 31jan08: Initial version.
//v1.4 MS 10July08: Take Grid both sides of Post
//v1.4 MS :add offset value(nearest) from Grid to center of Post
//v1.4 MS : add Mortize depth (Top & Bottom)
//v1.4 MS : add offst value from center of Mortize to center of Post 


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
//String sFormat="%+."+nDecimals+"f";//decimal places
String sFormat="%."+nDecimals+"f";//decimal places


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
			Point3d ptKiten = gb.ptRef();//MS
		//	ptKiten .vis(3);
			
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
	CoordSys ps2ms(_PtU,_XU,_YU,_ZU);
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
Vector3d vViewX = _XW; //MStest
Vector3d vViewY = _YW;
//Vector3d vViewZ = _ZW;//06/11_MS add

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
Vector3d vecDirR = vecDir.rotateBy(90, _ZW);

if (!bError) {
	if (vecDir.length()<dEps){
		bError = 10;
		strError = "Segment has length zero.";
	}
	if (_bOnDebug) {
		Vector3d vecDirVis = vecDir; 
		vecDirVis.transformBy(ms2ps);
		vecDirVis.normalize();
	//	vecDirVis.vis(_Pt0,1);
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
		
	if (nDirection ==kVertical){
		
		  Point3d ptTest0 = qdrBeam.pointAt(1,0,0);
	     //ptTest0 .vis();
		pntsMs.append(ptTest0 );
	
			Point3d ptTest = qdrBeam.pointAt(1,0,1);//MS
		//ptTest .vis();
			pntsMs.append(ptTest);
			
		  Point3d ptTest2 = qdrBeam.pointAt(1,0,-1);//MS
       //ptTest2 .vis();
		  pntsMs.append(ptTest2);
}
         else if(nDirection==kHorizontal){
	
		   Point3d ptTest0 = qdrBeam.pointAt(1,0,0);//MS
		//	ptTest0 .vis();
			pntsMs.append(ptTest0 );
			
			Point3d ptTest = qdrBeam.pointAt(1,1,0);//MS
			//ptTest .vis();
			pntsMs.append(ptTest);
			
		  Point3d ptTest2 = qdrBeam.pointAt(1,-1,0);//MS
      //   ptTest2 .vis();
		  pntsMs.append(ptTest2);

}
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
	//	pt1.vis(2);
	//	pt2.vis(1);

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


Point3d ptSegStart = segMsX.ptStart();
Point3d ptSegEnd = segMsX.ptEnd();
Point3d ptSegStartClosest = ptSegStart;
Point3d ptSegEndClosest = ptSegEnd;
Point3d ptSegMid = segMsX.ptMid();
Point3d ptGr, ptGr2;
Point3d ptMostClosest;

if (_bOnDebug) {
	Point3d ptS = ptSegStart;
	ptS.transformBy(ms2ps);
	//ptS.vis(5);
	Point3d ptE = ptSegEnd;
	ptE.transformBy(ms2ps);
	//ptE.vis(5);
	
}
double dIntervalG;//Interval of Grid.(MS)
//double dSizeX() const; // dimension in vecX direction of coordSys//test
double dSizeX = grid.dSizeX();
double dSizeY = grid.dSizeY();
Point3d ptGridEnd ;



// determine grid intersection points with line segment
// find grid intersections
Point3d pntsMs[0];
if (!bError) {
	if(grid.bIsOn(ptSegMid, vecDir,dEps)){ 
	pntsMs = grid.intersectPoints(segMsX,vecDir,dEps);
}
	int bDebugIntersect = FALSE;
	if (bDebugIntersect) {
		Line lnMsX(segMsX.ptStart(),segMsX.ptEnd());
		Point3d pntsMs2[] = grid.intersectPoints(lnMsX,vecDir);
		for (int p=0; p<pntsMs2.length(); p++) {
			Point3d p = pntsMs2[p];
			p.transformBy(ms2ps);
			//p.vis(6);			
	}
	}
	
	
}
//take Grid PosNum both sides of Post(MS) 
Point3d ptSideL, ptSideR;
	if (nDirection ==kVertical){
ptSideR = ptSegMid + dSizeX *vecDir;
ptSideL= ptSegMid - dSizeX *vecDir;
}
	if (nDirection ==kHorizontal){
ptSideR = ptSegMid + dSizeY *vecDir;
ptSideL= ptSegMid - dSizeY*vecDir;
}

LineSeg ln1 (ptSegMid, ptSideR );
LineSeg ln2 (ptSegMid, ptSideL);
ln1 .vis();ln2 .vis(2);
Point3d ptGrSL, ptGrSR;
		if (grid.bIsInside(ptSegMid)&& !grid.bIsOn(ptSegMid,vecDir,dEps)) {

   Point3d ptSideR[] =grid.intersectPoints(ln1, vecDir);
   Point3d ptSideL[] =grid.intersectPoints(ln2, -vecDir);
       if (ptSideR.length()>0){
       ptGrSR= ptSideR[0];
			 pntsMs.append(ptGrSR);
             ptGrSR .vis(1);

          }
        if(ptSideL.length()>0){
             ptGrSL = ptSideL[0];
			 pntsMs.append(ptGrSL);
             ptGrSL.vis(1);
}
}
if (ptSideR.length()>0 && ptSideL.length()>0 ){
		dIntervalG = abs((ptGrSL-ptGrSR).dotProduct(vecDir))/2; //I want to define half of interval.(MS)

}

//}
			if (nDirection ==kVertical){
				ptGridEnd = ptGrSL+dSizeX*vecDir;
	}
			if (nDirection ==kHorizontal){
				ptGridEnd = ptGrSL+dSizeY*vecDir;
	}


// order points, also get rid of duplicates
if (!bError) {
	Vector3d vecOrient = vViewX;			
	Line lnOrder(pt0Ms, vecOrient);
	//pt0Ms.vis(1);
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

Display dp2(nDimColor);
dp2.dimStyle(sDimStyle,dScale);// dimstyle was adjusted for display in paper space, sets textHeight
ptMostClosest = ptGr;

//if (!bError && bShowGridLines && !bLineLengthIsZero) {
//Q_What is "bLineLengthIsZero"? I could not draw grid line, so I deleted it.(MS)
	if (!bError && bShowGridLines ) {

	dp.lineType(sLineType);
		dp2.lineType(sLineType);

	// for each of the points found, draw a grid line
	for (int p=0; p<pntsMs.length(); p++) {
		Point3d ptPs = pntsMs[p];
		ptPs.transformBy(ms2ps);
	if (pntsMs.length()<2){
	//if (abs((ptSegMid - ptPs).dotProduct(vecDir))<0.1){
		Point3d pt1 = ptPs+U(400)*vViewYPs;
		Point3d pt2 = ptPs-U(400)*vViewYPs;
	
		LineSeg seg(pt1,pt2);
	
		dp.draw(seg);
		pt1.transformBy(ms2ps);
		pt2.transformBy(ms2ps);
		ptSegMid.transformBy(ms2ps);

		}
	else {
	}
	}
	}
if (!bError && bShowGridText) {
	dp.textHeight(dCharSize * dScaleGraphics);
	dp2.textHeight(dCharSize * dScaleGraphics);

	double dOffset = dSymbolOff*dScaleGraphics;
	double dFlagY = 1;
	if (vViewYPs.dotProduct(ptSegPs2-ptSegPs1)>0) {
		dOffset = -dOffset;
		dFlagY = -1;
	}
	Point3d ptSegMid;//Mid point of SegMsX(MS)
	Vector3d vecVis;
	double dOffsetTest;
	Point3d ptTest;
	Point3d pt1ex;
	pt1ex.transformBy(ms2ps);
	Point3d pt1;
    pt1.transformBy(ms2ps);

	for (int p=0; p<pntsMs.length(); p++) {
		Point3d ptMs = pntsMs[p];
      ptSegMid = segMsX.ptMid();
      ptSegMid .vis();
		String strPt = grid.coordinate(ptMs, vecDir);
		Point3d ptPs = ptMs; //ptPs.transformBy(ms2ps);
		Line lnPs(ptPs,vViewYPs);
      

    dOffsetTest = (ptPs-ptSegMid).dotProduct(vViewYPs);
    ptTest = ptSegMid +dOffsetTest *vViewYPs;
  	vecVis = ptPs-ptTest;
	vecVis.normalize();
	ptPs.transformBy(ms2ps);

//I want to define different point of "strPt"for Display.
//when pntsMs has only one point, or two points(MS)	
if (pntsMs.length()>1){

		pt1ex = ptTest+U(80)*vecVis+U(120)*vViewYPs;
		ptTest.vis(1);
		pt1ex.transformBy(ms2ps);
		ptTest.transformBy(ms2ps);
        vecVis.transformBy(ms2ps);
		dp.draw(strPt, pt1ex　,vViewXPs,vViewYPs,0, dFlagY);

		}
else {
		pt1 = ptSegMid+U(130)*vViewYPs;
  //     ptSegPs1.vis(1);
		pt1.transformBy(ms2ps);
       ptSegMid.transformBy(ms2ps);
		dp.draw(strPt, pt1　,vViewXPs,vViewYPs,0, dFlagY);

}
  
  
vViewYPs.vis(ptSegPs1);
vViewXPs.vis(ptSegPs1);

}


//show how far center of Post from the nearest Grid(MS)
Point3d ptBmCen;//Center point of Post_Top Face
Point3d ptBmCenB;//Center point of Post_BottomFace 
if (!bError && bShowGridDim) {
	dp.textHeight(dCharSizeDim * dScaleGraphics);
	{ 
		for (int b=0; b<arGBeam.length(); b++) {
		GenBeam gb = arGBeam[b];
		Beam bm = (Beam)gb;
	　ptBmCen = bm .ptCen()+0.5*bm.dL()*_ZW;
	   ptBmCenB = bm .ptCen()-0.5*bm.dL()*_ZW;

		if (bm.bIsValid()){
          double Offset =(ptSegStart -ptBmCen ).length();

		Vector3d vecDim =ptGrSL-ptBmCen;
		Vector3d vecDimR = ptGrSR -ptBmCen;
         Point3d ptDim;
     	String strVal;
//	double dXOffset = -dLOffX;
	//	double dYOffset = dLOffY;
		double dXFlag;

	double dVal = abs((ptGrSL-ptBmCen ).dotProduct(vecDir));
	double dValR = abs((ptGrSR-ptBmCen ).dotProduct(vecDir));

Vector3d vecTestXR = ptGrSR-ptBmCen;
Vector3d vecTestXL = ptGrSL-ptBmCen;
Point3d ptDim1,ptDim2, ptDim3, ptDim4;
	if(dVal > dValR){
		if (pntsMs.length()>1){
		strVal =dValR;strVal.format(sFormat,dValR);
    ptDim =pt1ex -U(100)*vViewYPs-U(130)*vViewXPs;
				 dXFlag = 1;
		ptDim1 = pt1ex-U(45)*vViewYPs;
		ptDim2 = ptDim1- U(280)*vViewXPs;
		ptDim3 = ptDim2 +U(25)*vViewXPs+U(15)*vViewYPs;
		ptDim4 = ptDim2 +U(25)*vViewXPs-U(15)*vViewYPs;
  PLine	 pl(ptDim1, ptDim2, ptDim3);
  PLine   pl2(ptDim2,ptDim4);
     pt1ex.transformBy(ms2ps);
	 dp.draw(pl);dp.draw(pl2);

				
			}
			else {
		strVal =dValR;   strVal.format(sFormat,dValR);
     ptDim =pt1-U(80)*vViewYPs-U(40)*vViewXPs;
				 dXFlag = 1;
			ptDim1 = ptDim+U(50)*vViewYPs-U(30)*vViewYPs;
		ptDim2 = ptDim1- U(180)*vViewXPs;
		ptDim3 = ptDim2 +U(25)*vViewXPs+U(15)*vViewYPs;
		ptDim4 = ptDim2 +U(25)*vViewXPs-U(15)*vViewYPs;
  PLine	 pl(ptDim1, ptDim2, ptDim3);
  PLine   pl2(ptDim2,ptDim4);
     pt1.transformBy(ms2ps);
	 dp.draw(pl);dp.draw(pl2);
			
				
				
	}		
				
   }
	else if (dValR>dVal){
		if (pntsMs.length()>1){
		strVal =dVal;  strVal.format(sFormat,dVal);
		 ptDim =	pt1ex -U(100)*vViewYPs-U(450)*vViewXPs;
				 dXFlag = -1;
		ptDim1 = pt1ex-U(45)*vViewYPs-U(650)*vViewXPs;
		ptDim2 = ptDim1+ U(280)*vViewXPs;
		ptDim3 = ptDim2 -U(25)*vViewXPs+U(15)*vViewYPs;
		ptDim4 = ptDim2 -U(25)*vViewXPs-U(15)*vViewYPs;
  PLine	 pl(ptDim1, ptDim2, ptDim3);
  PLine   pl2(ptDim2,ptDim4);

	       pt1ex.transformBy(ms2ps);

	 dp.draw(pl);dp.draw(pl2);

			}
				else {
		strVal =dVal;   strVal.format(sFormat,dVal);
		 ptDim =	pt1-U(80)*vViewYPs+U(40)*vViewXPs;
				 dXFlag = -1;
				
		ptDim1 = ptDim+U(50)*vViewYPs-U(30)*vViewXPs;
		ptDim2 = ptDim1+ U(180)*vViewXPs;
		ptDim3 = ptDim2 -U(25)*vViewXPs+U(15)*vViewYPs;
		ptDim4 = ptDim2 -U(25)*vViewXPs-U(15)*vViewYPs;
  PLine	 pl(ptDim1, ptDim2, ptDim3);
  PLine   pl2(ptDim2,ptDim4);
       pt1.transformBy(ms2ps);

	 dp.draw(pl);dp.draw(pl2);
					
				}
		
	}	
	

	else if (dVal ==dValR && pntsMs.length()>1){//when center of Post is on Middle point of Gird and Grid(MS)
   strVal.format(sFormat,dIntervalG);
     strVal  = "*"+dIntervalG;

ptDim = ptBmCen+0.5*bm.dD(vViewYPs) *vViewYPs+U(20)*vViewYPs;
ptDim.transformBy(ms2ps);

				 dXFlag = 0;

}
		dp.draw(strVal,ptDim,vViewXPs,vViewYPs,dXFlag ,0);

 }




//show depth of Mortise, how far center of Mortise from center of Post(MS)
AnalysedTool tools[] =  bm.analysedTools(1); 
AnalysedMortise mortises[]= AnalysedMortise().filterToolsOfToolType(tools);
      
int nIndClosest = AnalysedMortise().findClosest(mortises,ptBmCen );
int nIndClosestBtm = AnalysedMortise().findClosest(mortises,ptBmCenB );//for Bottom Mortise

ptBmCen .vis(2);
if (nIndClosest<0) {
       reportMessage("\n"+scriptName() +": No tool found. Instance erased.");
    //   eraseInstance(); // calling eraseInstance will notify that the tool is not consumed.
      return;
}
if (nIndClosestBtm<0) {
       reportMessage("\n"+scriptName() +": No tool found. Instance erased.");
    //   eraseInstance(); // calling eraseInstance will notify that the tool is not consumed.
      return;
}

AnalysedMortise mortise = mortises[nIndClosest];
AnalysedMortise mortiseBtm = mortises[nIndClosestBtm];

Point3d ptArVertices[] = mortise.genBeamQuaderIntersectPoints();
Point3d ptArVerticesBtm[] = mortiseBtm.genBeamQuaderIntersectPoints();

for (int p=0; p<ptArVertices.length(); p++) {
       ptArVertices[p].vis();
}
// retrieve some data from the mortise itself

Quader qdrMortise = mortise.quader();
//qdrMortise.vis(1);

CoordSys csMortise = mortise.coordSys();
//csMortise.vis();

 Point3d ptOnSurface = mortise.ptOnSurface();
//ptOnSurface .vis(1);//Center of Mortise_TopFace

for (int p=0; p<ptArVerticesBtm.length(); p++) {
       ptArVerticesBtm[p].vis();
}
// retrieve some data from the mortise itself

Quader qdrMortiseBtm = mortiseBtm.quader();

CoordSys csMortiseBtm = mortiseBtm.coordSys();

 Point3d ptOnSurfaceBtm = mortiseBtm.ptOnSurface();
//ptOnSurfaceBtm .vis(6);//Center of Mortise_BottomFace 

//About Mortise of Top Face start_________________________________________
Vector3d vMotGap = ptBmCen-ptOnSurface;//from center of Mortise to center of Post
double dValEW = vViewX.dotProduct(vMotGap);
//double dValEW = abs( (ptBmCen-ptOnSurface).dotProduct(vViewXPs));
　　
　     String strDirec;
		Point3d ptVisEW; 
		ptVisEW .transformBy(ms2ps);
	ptBmCen.transformBy(ms2ps);

                 double dUpdepth =mortise.dDepth();
                 String strUpDepth =  dUpdepth ;
		if (nDirection ==kVertical){
			       Point3d ptVisUpDepth =ptBmCen -U(350)*vViewXPs +U(750)*vViewYPs ;
                 dp.draw (strUpDepth, ptVisUpDepth, vViewXPs,vViewYPs,1,0 );
}
		else if (nDirection ==kHorizontal){
                 Point3d ptVisUpDepth =ptBmCen +U(350)*vViewYPs +U(750)*vViewXPs ;
                  dp.draw (strUpDepth, ptVisUpDepth, -vViewYPs,vViewXPs,1,0 );
}
		
		if (dValEW <-0.1){
		if (nDirection ==kVertical){
		strDirec = "East"; 
		ptVisEW = ptBmCen+U(850)*vViewYPs;

		//ptVisEW = ptOnSurface +U(950)*vViewYPs;
		String strValEW; strValEW.format(sFormat,abs(dValEW));
	dp.draw(strDirec +strValEW,ptVisEW ,vViewXPs,vViewYPs,1,0);

	   }
		else if (nDirection ==kHorizontal &&vMotGap .dotProduct(vViewXPs)<0){
		strDirec = "North"; 
				ptVisEW =ptBmCen +U(350)*vViewYPs +U(850)*vViewXPs ;
  		String strValEW; strValEW.format(sFormat,abs(dValEW));
	dp.draw(strDirec +strValEW,ptVisEW ,-vViewYPs,vViewXPs,1,0);

        }
 
	
}
        else if (dValEW >0.1){
	  if (nDirection ==kVertical){
	       strDirec = "West";
			ptVisEW = ptBmCen+U(850)*vViewYPs;
	　　dValEW =abs(dValEW);//No "-"
	String strValEW; strValEW.format(sFormat,dValEW);
	dp.draw(strDirec +strValEW,ptVisEW ,vViewXPs,vViewYPs,1,0);


        }

	else if (nDirection ==kHorizontal){
		strDirec = "South";
				ptVisEW =ptBmCen +U(350)*vViewYPs +U(850)*vViewXPs ;
		　dValEW =abs(dValEW);//No "-"
		String strValEW; strValEW.format(sFormat,dValEW);
	dp.draw(strDirec +strValEW,ptVisEW ,-vViewYPs,vViewXPs,1,0);
        }
　　　　　

}//Mortise of Top Face end


//Mortise of Bottom Face start_____________________________________________________________
Vector3d vMotGapB = ptBmCenB-ptOnSurfaceBtm;
double dValB = vViewX.dotProduct(vMotGapB);

		ptVisEW .transformBy(ms2ps);
	ptBmCenB.transformBy(ms2ps);

        double dBottmMDepth =mortiseBtm.dDepth();
        String strBottmMDepth =dBottmMDepth ;
		if (nDirection ==kVertical){
			       Point3d ptVisBottmDepth = ptBmCenB+U(750)*vViewYPs+U(450)*vViewXPs;
                 dp.draw (strBottmMDepth , ptVisBottmDepth, vViewXPs,vViewYPs,1,0 );
}
		else if (nDirection ==kHorizontal){
                 Point3d ptVisBottmDepth = ptBmCenB-U(450)*vViewYPs+U(750)*vViewXPs;
                  dp.draw (strBottmMDepth , ptVisBottmDepth, -vViewYPs,vViewXPs,1,0 );
}


		if (dValB <-0.1){
		if (nDirection ==kVertical){
		strDirec = "East";
		ptVisEW = ptBmCenB+U(850)*vViewYPs+U(800)*vViewXPs;

		String strValEW; strValEW.format(sFormat,abs(dValB));
	dp.draw(strDirec +strValEW,ptVisEW ,vViewXPs,vViewYPs,1,0);

	   }
		else if (nDirection ==kHorizontal){
		strDirec = "North";
				ptVisEW =ptBmCenB -U(450)*vViewYPs +U(850)*vViewXPs ;
  		String strValEW; strValEW.format(sFormat,abs(dValB));
	dp.draw(strDirec +strValEW,ptVisEW ,-vViewYPs,vViewXPs,1,0);

        }
 	
	
}
        else if (dValB >0.1){
	  if (nDirection ==kVertical){
	       strDirec = "West";
			ptVisEW = ptBmCenB+U(850)*vViewYPs+U(800)*vViewXPs;
	　　dValB =abs(dValB);//No "-"
	String strValEW; strValEW.format(sFormat,dValB);
	dp.draw(strDirec +strValEW,ptVisEW ,vViewXPs,vViewYPs,1,0);


        }
	else if (nDirection ==kHorizontal){
		strDirec = "South";
				ptVisEW =ptBmCenB -U(450)*vViewYPs +U(850)*vViewXPs ;
		　dValEW =abs(dValB);//No"-"
		String strValEW; strValEW.format(sFormat,dValB);
	dp.draw(strDirec +strValEW,ptVisEW ,-vViewYPs,vViewXPs,1,0);

   
        }
}//Mortise of Bottom Face end



}}//arBeam
}//dVal
}

else {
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
