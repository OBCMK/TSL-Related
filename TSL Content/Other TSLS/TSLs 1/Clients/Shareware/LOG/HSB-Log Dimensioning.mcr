#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.09.2009  -  version 1.8




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Applies dimension lines to log walls
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// Put range to 0 to ignore the range
/// </remark>

/// <version  value="1.08" date="24.09.2009"></version>

/// <history>
/// AS - 1.00 - 25.05.2009 - Pilot version
/// AS - 1.01 - 29.05.2009 - Range added, Overall dimension added
/// AS - 1.02 - 05.06.2009 - Opening added, Reference added
/// AS - 1.03 - 15.06.2009 - Option added to set 2 dimesnion objects
/// AS - 1.04 - 16.06.2009 - Option added to dimension logcourses at specified indexes
/// AS - 1.05 - 10.07.2009 - Add overhang
/// AS - 1.06 - 16.07.2009 - Solve ordering issue on overhang dimension
/// AS - 1.07 - 10.09.2009 - Add offset for extension lines
/// AS - 1.08 - 24.09.2009 - Extension lines also offsetted fro ob=verhnag dimensions
/// </history>

//Dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

//Offset to element
PropDouble dOffsetDimLine(0, U(300), T("|Offset dimension line|"));

//Dimension object
String arSDimensionObject[] = {
	T("|Nothing|"),
	T("|Connecting walls inside|"),
	T("|Connecting walls outside|"),
	T("|Connecting walls in- & outside|"),
	T("|Connecting walls outside - extremes|"),
	T("|Overall|"),
	T("|Opening|"),
	T("|Logcourses|"),
	T("|Overhang|")
};
PropString sDimensionObject01(1, arSDimensionObject, T("|Dimension object 1|"), 1);
PropString sDimensionObject02(2, arSDimensionObject, T("|Dimension object 2|"), 0);

PropString sLogCourseIndex(3, "", T("|Log course index|"));
sLogCourseIndex.setDescription(T("|A list with log course indexes, separated with a ;|"));

//Position
String arSPosition[] = {
	T("|Bottom|"),
	T("|Top|"),
	T("|Left|"),
	T("|Right|")
};
PropString sPosition(4, arSPosition, T("|Position dimension line|"));

//Range
PropDouble dRange(1, U(0), T("|Range|"));
dRange.setDescription(T("|Only dimension points within the specified range are taken|"+TN("|0 means that all points are taken|")));

//Reference
String arSReference[] = {
	T("|Nothing|"),
	T("|Overall|")
};
PropString sReference(5, arSReference, T("|Reference|"));
sReference.setDescription(T("|Use the object selected as reference. Extreme points are added to the dimension line.|"));

PropDouble dOffsetExtensionLines(2, U(100), T("|Offset extension lines|"));

//Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	//Show dialog
	showDialog();
	return;
}

//is there a viewport selected..?
if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//Get the selected viewport
Viewport vp = _Viewport[0];
//Get the element
Element elInVp = vp.element();
//Is it a valid element..?
if( !elInVp.bIsValid() )
	return;

//Resolve properties
int nDimensionObject01 = arSDimensionObject.find(sDimensionObject01, 1);
int nDimensionObject02 = arSDimensionObject.find(sDimensionObject02, 0);
int nPosition = arSPosition.find(sPosition, 0);
int nReference = arSReference.find(sReference, 0);
//;-separated list
String sLCIndex = sLogCourseIndex + ";";
sLCIndex.makeUpper();
//Array with log course indexes
int arNLogCourseIndex[0];
//Token index
int nIndexLCIndex = 0;
//Position in string
int sIndexLCIndex = 0;
//Do until the end of the string is reached
while(sIndexLCIndex < sLCIndex.length()-1){
	String sTokenLCIndex = sLCIndex.token(nIndexLCIndex);
	//Remove leading and trailing spcaes
	sTokenLCIndex.trimLeft();
	sTokenLCIndex.trimRight();
	
	//Increase index for token
	nIndexLCIndex++;
	if(sTokenLCIndex.length()==0){
		sIndexLCIndex++;
		continue;
	}
	//Update postion in string
	sIndexLCIndex = sLCIndex.find(sTokenLCIndex,0);
	
	//Store index
	int nTokenLCIndex = sTokenLCIndex.atoi();
	if( sTokenLCIndex != "0" && nTokenLCIndex == 0 )
		continue;
	//Store log course index
	arNLogCourseIndex.append(nTokenLCIndex);
}

//Transformations
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Display dp(-1);
dp.dimStyle(sDimStyle, ps2ms.scale());

//CoordSys world
CoordSys csWorld(_PtW, _XW, _YW, _ZW);

//Cast it into a log
ElementLog elLog = (ElementLog)elInVp;
//Is it a valid element..?
if( !elLog.bIsValid() )
	return;

//Get the floorgroup
Group grp = elLog.elementGroup();
Group grpFloor(grp.namePart(0)+"\\"+grp.namePart(1));

//CoordSys
CoordSys csLog = elLog.coordSys();
Point3d ptLog = csLog.ptOrg();
Vector3d vxLog = csLog.vecX();
Vector3d vyLog = csLog.vecY();
Vector3d vzLog = csLog.vecZ();

//Lines to order
Line lnX(ptLog, vxLog);
Line lnY(ptLog, vyLog);

//Extreme points outline
PLine plLog = elLog.plOutlineWall();
Point3d arPtOutline[] = plLog.vertexPoints(TRUE);
Point3d arPtOutlineX[] = lnX.orderPoints(arPtOutline);
Point3d ptStartLog = arPtOutlineX[0];
Point3d ptEndLog = arPtOutlineX[arPtOutlineX.length() -1];
ptStartLog.vis(1);
ptEndLog.vis(3);

//Opening
Opening arOp[] = elLog.opening();


//Find extreme points log courses
//All beams
Beam arBm[] = elLog.beam();
//All points 
Point3d arPtBm[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.bIsDummy() )
		continue;
	
	Body bdBm = bm.envelopeBody(FALSE, TRUE);
	arPtBm.append(bdBm.allVertices());	
}
//Order points
Point3d arPtBmX[] = lnX.orderPoints(arPtBm);
Point3d arPtBmY[] = lnY.orderPoints(arPtBm);
//Extremes
//Midpoints
Point3d ptLeft = arPtBmX[0];
Point3d ptRight = arPtBmX[arPtBmX.length() - 1];
Point3d ptBottom = arPtBmY[0];
Point3d ptTop = arPtBmY[arPtBmY.length() - 1];
//visualisation
Point3d ptTopMs = ptTop; ptTopMs.transformBy(ms2ps);ptTopMs.vis(1);
//Corners
Point3d ptBottomLeft = ptBottom + vxLog * vxLog.dotProduct(ptLeft - ptBottom);
Point3d ptBottomRight = ptBottom + vxLog * vxLog.dotProduct(ptRight - ptBottom);
Point3d ptTopRight = ptTop + vxLog * vxLog.dotProduct(ptRight - ptTop);
Point3d ptTopLeft = ptTop + vxLog * vxLog.dotProduct(ptLeft - ptTop);

PLine plLogOutline = elLog.plEnvelope();
PLine plLogOutlineMs = plLogOutline;
plLogOutlineMs.transformBy(ms2ps);
plLogOutlineMs.vis(5);

//Outline of this log
PlaneProfile ppLog(csWorld);
ppLog.joinRing(plLog, _kAdd);
ppLog.vis();

//Find the roofplanes for this element
Entity arEntRfPlane[] = Group().collectEntities(TRUE, ERoofPlane(), _kModelSpace);
ERoofPlane arRfPlane[0];
PlaneProfile arPpRfPlane[0];
for( int i=0;i<arEntRfPlane.length();i++ ){
	Entity ent = arEntRfPlane[i];
	ERoofPlane eRfPlane = (ERoofPlane)ent;
	//CoordSys
	CoordSys csRfPlane = eRfPlane.coordSys();
	Point3d ptRfPlane = csRfPlane.ptOrg();

	//Ignore floors - planes
	if( vyLog.dotProduct(ptRfPlane - ptLog) < U(10) )
		continue;
	
	//shape of the roofplane
	PLine plRfPlane = eRfPlane.plEnvelope();//.plWallBoundary();
	plRfPlane.vis();
	plRfPlane.projectPointsToPlane(Plane(ptLog, vyLog), vyLog);
	PlaneProfile ppRfPlane(csWorld);
	ppRfPlane.joinRing(plRfPlane, _kAdd);
	ppRfPlane.vis(i);
	
	//Has it intersection with this log
	PlaneProfile ppRfPlaneAux = ppRfPlane;
	int bHasIntersection = ppRfPlaneAux.intersectWith(ppLog);
	if( bHasIntersection ){
		arRfPlane.append(eRfPlane);
		arPpRfPlane.append(ppRfPlane);
	}
}

//Find intersection walls
Entity arEntLog[] = grpFloor.collectEntities(TRUE, ElementLog(), _kModelSpace);
//Store extremes and corresponding log
ElementLog arElLog[0];
Point3d arPtOutside[0];
Point3d arPtInside[0];
for( int i=0;i<arEntLog.length();i++ ){
	Entity ent = arEntLog[i];
	if( ent.handle() == elLog.handle() )
		continue;
	
	ElementLog el = (ElementLog)ent;
	
	PLine pl = el.plOutlineWall();
	PlaneProfile ppEl(csWorld);
	ppEl.joinRing(pl, _kAdd);
	
	int bHasIntersection = ppEl.intersectWith(ppLog);
	if( bHasIntersection ){
		//get the vertexpoints of the intersecting area
		Point3d arPtEl[] = ppEl.getGripVertexPoints();
		arPtEl = lnX.projectPoints(arPtEl);
		arPtEl = lnX.orderPoints(arPtEl);
		if( arPtEl.length() < 2 )
			continue;
		
		//Extreme points
		Point3d ptMinStart = arPtEl[0];
		Point3d ptMaxStart = arPtEl[arPtEl.length() - 1];
		Point3d ptMinEnd = ptMinStart;
		Point3d ptMaxEnd = ptMaxStart;
		for( int j=0;j<arRfPlane.length();j++ ){
			ERoofPlane rfPlane = arRfPlane[j];
			PlaneProfile ppRfPlane = arPpRfPlane[j];
			ppRfPlane.shrink(-U(5));
			//CoordSys
			CoordSys csRfPlane = rfPlane.coordSys();
			Point3d ptRfPlane = csRfPlane.ptOrg();
			Vector3d vzRfPlane = csRfPlane.vecZ();
			csRfPlane.vis();
			//Ignore floors - planes
			if( vyLog.dotProduct(ptRfPlane - ptLog) < U(10) )
				continue;			
			//Plane
			Plane pnRfPlane(ptRfPlane, vzRfPlane);
			//Intersections
			Line lnMin(ptMinEnd, vyLog);
			Line lnMax(ptMaxEnd, vyLog);
			Point3d ptMin = lnMin.intersect(pnRfPlane, 0);
			Point3d ptMax = lnMax.intersect(pnRfPlane, 0);
			//Set the end point
			if( ppRfPlane.pointInProfile(ptMin) != _kPointOutsideProfile )
				ptMinEnd = ptMin;
			if( ppRfPlane.pointInProfile(ptMax) != _kPointOutsideProfile )
				ptMaxEnd = ptMax;
		}
		
		//Lefthand side
		if( abs(vxLog.dotProduct(ptMinStart - ptStartLog)) < abs(vxLog.dotProduct(ptMinStart - ptEndLog)) ){
			arPtOutside.append(ptMinStart);Point3d p=ptStartLog;p.transformBy(ms2ps);p.vis(1);
			arPtOutside.append(ptMinEnd);
			arPtInside.append(ptMaxStart);
			arPtInside.append(ptMaxEnd);
		}
		else{//Righthand side
			arPtOutside.append(ptMaxStart);
			arPtOutside.append(ptMaxEnd);
			arPtInside.append(ptMinStart);
			arPtInside.append(ptMinEnd);
		}
		
		//Add the log
		arElLog.append(el);
	}
}
arPtOutside = lnX.orderPoints(arPtOutside);
arPtInside = lnX.orderPoints(arPtInside);

Point3d arPtDim[0];
if( nDimensionObject01 == 1 || nDimensionObject02 == 1 ){//Intersecting walls; inside
	arPtDim.append(arPtInside);
}
if( nDimensionObject01 == 2 || nDimensionObject02 == 2 ){//Intersecting walls; outside
	arPtDim.append(arPtOutside);
}
if( nDimensionObject01 == 3 || nDimensionObject02 == 3 ){//Intersecting walls; in- & outside
	arPtDim.append(arPtInside);
	arPtDim.append(arPtOutside);
}
if( nDimensionObject01 == 4 || nDimensionObject02 == 4 ){//Intersecting walls; outside - extremes
	if( arPtOutside.length() > 0 ){
		arPtDim.append(arPtOutside[0]);
		arPtDim.append(arPtOutside[arPtOutside.length() - 1]);
	}
}
if( nDimensionObject01 == 5 || nDimensionObject02 == 5 || nReference == 1 ){//Overall
	arPtDim.append(ptBottomLeft);
	arPtDim.append(ptTopRight);
}
if( nDimensionObject01 == 6 || nDimensionObject02 == 6 ){//Opening
	for( int i=0;i<arOp.length();i++ ){
		PLine plOp = arOp[i].plShape();
		arPtDim.append(plOp.vertexPoints(TRUE));
	}
}
if( nDimensionObject01 == 7 || nDimensionObject02 == 7 ){//Log courses
	LogCourse arLogCourse[] = elLog.logCourses();
	LogCourse arLogCourseToDim[0];
	for( int i=0;i<arLogCourse.length();i++ ){
		LogCourse logCourse = arLogCourse[i];
		if( arNLogCourseIndex.find(i) != -1 ){
			arLogCourseToDim.append(logCourse);
		}
	}
	
	for( int i=0;i<arLogCourseToDim.length();i++ ){
		LogCourse logCourse = arLogCourseToDim[i];
		Beam arBm[] = logCourse.beam();
		for( int j=0;j<arBm.length();j++ ){
			Beam bm = arBm[j];
			Body bdBm = bm.realBody();
			Point3d arPtBm[] = bdBm.allVertices();
			
			//Order the points
			if( nPosition<2 )
				arPtBm = lnX.orderPoints(arPtBm);
			else
				arPtBm = lnY.orderPoints(arPtBm);
			
			//Dimension the extremes
			if( arPtBm.length()<2 )
				continue;
			arPtDim.append(arPtBm[0]);
			arPtDim.append(arPtBm[arPtBm.length() - 1]);	
		}
	}		
}
if( nDimensionObject01 == 8 || nDimensionObject02 == 8 ){//Overhang
	LogCourse arLogCourse[] = elLog.logCourses();
	LogCourse arLogCourseToDim[0];
	Point3d ptLeft;
	Point3d ptRight;
	for( int i=0;i<arLogCourse.length();i++ ){
		LogCourse logCourse = arLogCourse[i];
		
		Beam arBm[] = logCourse.beam();
		Point3d arPtLogCourse[0];
		for( int j=0;j<arBm.length();j++ ){
			Beam bm = arBm[j];
			arPtLogCourse.append(bm.envelopeBody().allVertices());
		}
		//Order points
		Point3d arPtLogCourseY[] = lnY.orderPoints(arPtLogCourse);
		Line lnLogCourse(arPtLogCourseY[arPtLogCourseY.length() - 1], vxLog);
		arPtLogCourse = lnLogCourse.projectPoints(arPtLogCourse);
		arPtLogCourse = lnLogCourse.orderPoints(arPtLogCourse);
		
		Point3d ptLeftLogCourse = arPtLogCourse[0];
		Point3d ptRightLogCourse = arPtLogCourse[arPtLogCourse.length() - 1];
		
		if( i==0 ){
			ptLeft = ptLeftLogCourse;
			Point3d ptL = ptLeft;ptL.transformBy(ms2ps);ptL.vis(3);
			ptRight = ptRightLogCourse;
			Point3d ptR = ptRight;ptR.transformBy(ms2ps);ptR.vis(3);
		}
		else{
			if( vxLog.dotProduct(ptLeft - ptLeftLogCourse) > U(1) ){
				//Create a dimline				
				Point3d arPtToDim[] = {ptLeftLogCourse, ptLeft};
				Line lnLogCourseMin(arPtLogCourseY[0] - vyLog * dOffsetExtensionLines, vxLog);
				arPtToDim = lnLogCourseMin.projectPoints(arPtToDim);
				
				DimLine dimLine(arPtToDim[0] - vyLog * dOffsetDimLine, vxLog, vyLog);
				Dim dim(dimLine, arPtToDim, "<>", "<>", _kDimPar, _kDimNone);
				dim.setDeltaOnTop(FALSE);
				dim.transformBy(ms2ps);
				dp.draw(dim);

				//Update point on the left for next dimline
				ptLeft = ptLeftLogCourse;
			}
			if( vxLog.dotProduct(ptRightLogCourse - ptRight) > U(1) ){
				//Create a dimline
				Point3d arPtToDim[] = {ptRightLogCourse, ptRight};
				Line lnLogCourseMin(arPtLogCourseY[0] - vyLog * dOffsetExtensionLines, vxLog);
				arPtToDim = lnLogCourseMin.projectPoints(arPtToDim);
				
				DimLine dimLine(arPtToDim[0] - vyLog * dOffsetDimLine, vxLog, vyLog);
				Dim dim(dimLine, arPtToDim, "<>", "<>", _kDimPar, _kDimNone);
				dim.setDeltaOnTop(FALSE);
				dim.transformBy(ms2ps);
				dp.draw(dim);
				
				//Update point on the right for next dimline
				ptRight = ptRightLogCourse;
			}
		}
	}
	return;
}
//Position & direction dimline
Point3d ptDimLine;
Vector3d vxDimLine;
Vector3d vyDimLine;
Vector3d vOffset;
if( nPosition == 0 ){//Bottom
	ptDimLine = ptBottomLeft;
	vxDimLine = vxLog;
	vyDimLine = vyLog;
	//Offset
	vOffset = -vyLog;
}
else if( nPosition == 1 ){//Top
	ptDimLine = ptTopLeft;
	vxDimLine = vxLog;
	vyDimLine = vyLog;
	//Offset
	vOffset = vyLog;
}
else if( nPosition == 2 ){//Left
	ptDimLine = ptBottomLeft;
	vxDimLine = vyLog;
	vyDimLine = -vxLog;
	//Offset
	vOffset = -vxLog;
}
else if( nPosition == 3 ){//Right
	ptDimLine = ptBottomRight;
	vxDimLine = vyLog;
	vyDimLine = -vxLog;
	//Offset
	vOffset = vxLog;
}

//Check if dimpoints are in the range specified
if( dRange > 0 ){
	Point3d arPtDimTmp[0];
	for( int i=0;i<arPtDim.length();i++ ){
		Point3d ptThisDim = arPtDim[i];
		if( abs(vyDimLine.dotProduct(ptDimLine - ptThisDim)) < dRange )
			arPtDimTmp.append(ptThisDim);
	}
	arPtDim = arPtDimTmp;
}
	
//Order dimension points
Line lnDimX(ptDimLine + vOffset * dOffsetExtensionLines, vxDimLine);
arPtDim = lnDimX.projectPoints(arPtDim);
arPtDim = lnDimX.orderPoints(arPtDim);
if( arPtDim.length() < 2 )
	return;

//Create dimension line and dim
DimLine dimLine(ptDimLine + vOffset * dOffsetDimLine, vxDimLine, vyDimLine);
Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
dim.setReadDirection(-vxLog+vyLog);
//Transform the dimension line
dim.transformBy(ms2ps);
//Draw the dimension line
dp.draw(dim);





#End
#BeginThumbnail





#End
