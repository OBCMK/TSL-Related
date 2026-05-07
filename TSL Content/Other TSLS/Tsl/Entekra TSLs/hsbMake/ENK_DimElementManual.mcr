#Version 8
#BeginDescription
Used to manually insert/create a dimensions on Elements. Transfers through to Client display in hsbMake
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 4
#KeyWords 
#BeginContents
/*
Version 2.1 18.07.2021 - Addition of Zone Assignments
Version 2.2 26.08.2021 - Change of dim type & use of catalog
Version 2.3 07.09.2021 - Change of Zone to D
*/

int bIsMetricDwg = U(1, "mm") == 1;
int bIsMeterDwg = U(1, "mm") == .001;
int bIsInchDwg = U(1, "inch") == 1;

String arSYesNo[] = {T("Yes"), T("No")};
int arNZoneIndex[] = {0,1,2,3,4,5,6,7,8,9,10};
PropInt nZnIndex(16,arNZoneIndex,T("Zone Assignment"),0);
nZnIndex.setCategory("ZONE ASSIGNMENT");

String stViewDirections[] = { T("|Outside|"), T("|Inside|")};
PropString psViewDirection(4, stViewDirections, "View Direction");
psViewDirection.setCategory("ZONE ASSIGNMENT");

int bInDebug;
bInDebug = projectSpecial() == "db" ;

//set properties from map
if(_Map.hasMap("mpProps"))
{
	setPropValuesFromMap(_Map.getMap("mpProps"));
	_Map.removeAt("mpProps", 1);
}

if(bInDebug)
{
	Display dp(3);
	PLine plHandle ;
	plHandle.createCircle( _Pt0, _ZW, U(3) ) ;
	dp.draw( plHandle ) ;
	dp.color( 3 ) ;
	plHandle.createCircle( _Pt0, _ZW, U(4) ) ;
	dp.draw( plHandle ) ;
}

String stYN[] = { "Yes", "No"};
String stDimTypeOptions[] = { "Ordinate", "Delta", "Delta + Overall"};
String stDimFormat[] = { "Decimal", "Fractional", "Inches Fractional"};
double dCompareTol = U(.1, "mm");

String stDimOptions[] = { "Horizontal", "Vertical", "Custom"};


//######################################################################################		
//########################## Properties & Insert #############################################

PropString stOrientationOptions(99, stDimOptions, "Type");

String stDimensionTypeName = "Dimension Type";
PropString psDimType(0, stDimTypeOptions, stDimensionTypeName);
psDimType.setCategory("DIMENSION TYPE");
PropString psDimstyle(1, _DimStyles, "Dimstyle");
psDimstyle.setCategory("DIMENSION FORMATTING");
PropString psDimFormat(2, stDimFormat, "Dimension Format");
psDimFormat.setCategory("DIMENSION FORMATTING");

int bDoFractionalFormat = psDimFormat == stDimFormat[1];
int bDoFractionalInches = psDimFormat == stDimFormat[2];
int bDoDecimalFormat = psDimFormat == stDimFormat[0];

double dConversionFactor = 1;
if(bIsMetricDwg && bDoFractionalFormat) dConversionFactor = .039370078;
if(bIsMetricDwg && bDoFractionalInches) dConversionFactor = .039370078;
if (bIsInchDwg && bDoDecimalFormat) dConversionFactor = 25.4;
if (bIsMeterDwg && (bDoFractionalFormat || bDoFractionalInches)) dConversionFactor = 39.370078;

PropDouble pdTextHeight(0, 0, "Text Height Override");
pdTextHeight.setCategory("DIMENSION FORMATTING");
PropDouble pdTextPadding(1, U(1), "Text Height Padding");
pdTextPadding.setCategory("DIMENSION FORMATTING");
PropDouble pdTextOffset(2, U(8, "mm"), T("|Text Offset|"));
pdTextOffset.setCategory("DIMENSION FORMATTING");
PropInt piLineColor (0, 7, "Line Color");
piLineColor.setCategory("DIMENSION FORMATTING");
PropInt piTextColor (1, 4, "Text Color");
piTextColor.setCategory("DIMENSION FORMATTING");
PropInt piPrecision( 2, 1, "Dimension Value Precision" );
piPrecision.setCategory("DIMENSION FORMATTING");
if (piPrecision < 0) piPrecision.set(0);
if (piPrecision > 5) piPrecision.set(5);
int iPrecisionFactor = pow(10, piPrecision);//__piPrecision is the number of decimal places, this int will be used when rounding

PropString psLimitExtensionLines(3, stYN, "Limit Extention Lines");
psLimitExtensionLines.setCategory("DIMENSION FORMATTING");
int bLimitExtensionLines = psLimitExtensionLines == stYN[0];
PropDouble pdExtensionLineOffset(3, U(1), "Extension Line Offset");
pdExtensionLineOffset.setCategory("DIMENSION FORMATTING");


Display dpLines(piLineColor);
Display dpText(piTextColor);
dpText.dimStyle(psDimstyle);
dpLines.showInDxa(true);
dpText.showInDxa(true);

double dTextH = dpText.textHeightForStyle("YqY", psDimstyle);
if(pdTextHeight > 0)
{
	dpText.textHeight(pdTextHeight);
	dTextH = pdTextHeight;
}

int bDoOrdinateDimensions = psDimType == stDimTypeOptions[0];
int bDoDeltaDimensions = psDimType != stDimTypeOptions[0];
int bDoOverallDimension = psDimType == stDimTypeOptions[2];
int bViewFromInside = psViewDirection == stViewDirections[1];

if (_bOnInsert || _bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)

{
	
	if (_kExecuteKey=="")
	showDialog();
	bViewFromInside = psViewDirection == stViewDirections[1];
	
	_Element.append(getElement());
	Element el = _Element0;
	
	Plane pnElFace(el.ptOrg(), el.vecZ());
	
	//String stOrientationOptions = "Dimension Orientation: [" + "/" + T("|Horizontal|") + "/" + T("|Vertical|") + "/" + T("|Custom|") + "]";
	String stOrientation = stOrientationOptions;
	Vector3d vDimDir = el.vecX();
	
	
	if(stOrientation == "Custom")
	{ 
		_PtG.append( getPoint("Select Dimline Base Reference"));
		PrPoint prp("Select Dimline Direction", _PtG[0]);
		if (prp.go() == _kOk) _PtG.append(prp.value());
		vDimDir = _PtG[1] - _PtG[0];		
	}
	else
	{ 
		_PtG.append(_PtW);
		_PtG.append(_PtW);
	}
	
	if (stOrientation == "Horizontal" && bViewFromInside) vDimDir = - el.vecX();
	if (stOrientation == "Vertical") vDimDir = el.vecY();
	
	_Map.setString("stOrientationOption", stOrientation);
	_Map.setVector3d("vLastDimDir", vDimDir);
	
	Vector3d vZ = el.vecZ();
	Vector3d vToViewer = vZ;
	if (psViewDirection == stViewDirections[1]) 
	{
		vToViewer = - vZ;
	}
	
	Vector3d vDimPerp = vToViewer.crossProduct(vDimDir);
	PrPoint prpLocation("Select "+ stOrientation+" Dimline Location");
	if (prpLocation.go() == _kOk) 
	{
		_PtG.append(prpLocation.value());
	}
	
	if(_PtG.length() < 3)//__something went wrong during insertion
	{ 
		eraseInstance();
		return;
	}
	
	//__Also place grip for Overall dimension
	_PtG.append(_PtG[2] + vDimPerp * dTextH * 2);

	int iSafe;
	Point3d ptLast;
	PrPoint prp("Select points to dimension");
	while(iSafe++ < 100)
	{
		if(prp.go() == _kOk)
		{ 
			ptLast = prp.value();
			_PtG.append(ptLast);
			prp = PrPoint("Select points to dimension", ptLast);				
		}
		else
		{ 
			break;
		}
	}

	return;
}



//########################## End Properties & Insert ###############################################
//######################################################################################	



//region  Construct basic Geometry
//################################################################
//################################################################

   
if(_Element.length() == 0)
{
	eraseInstance();
	return;
}

Element el = _Element0;
if(! el.bIsValid())
{ 
	eraseInstance();
	return;
}

int nZoneIndex = nZnIndex;
if( nZoneIndex > 5 )
	nZoneIndex = 5 - nZoneIndex;

assignToElementGroup(el, true, nZoneIndex, 'D');
//assignToElementGroup(el);

int bIsHorizontal, bIsVertical, bIsCustomOrientation;
String stOrientation = _Map.getString("stOrientationOption");
if (stOrientation == "Horizontal") bIsHorizontal = true;
if (stOrientation == "Vertical") bIsVertical = true;
if (stOrientation == "Custom") bIsCustomOrientation = true;

Point3d ptElOrg = el.ptOrg();
Vector3d vZ = el.vecZ();
Vector3d vX = el.vecX();
Vector3d vY = el.vecY();
Vector3d vToViewer = vZ;
Vector3d vRight = vX;

PLine plElEnvelope = el.plEnvelope();
Point3d ptsEnvelope[] = plElEnvelope.vertexPoints(true);
Plane pnElFace(ptElOrg, vZ); 

if (bViewFromInside) 
{
	pnElFace.transformBy(-vZ * el.dBeamWidth());
	vRight = -vX;
	vToViewer = - vZ;
}

Point3d ptElCen;
ptElCen.setToAverage(ptsEnvelope);
ptElCen = pnElFace.closestPointTo(ptElCen);


//__enforce grip locations
_Pt0 = _PtW;
Point3d ptsAllProjected[0];
for (int i = 4; i < _PtG.length(); i++) 
{
	_PtG[i] = pnElFace.closestPointTo(_PtG[i]);
	ptsAllProjected.append(_PtG[i]);
}

Point3d& ptDimBaseReference = _PtG[0];
Point3d& ptDimDirReference 	= _PtG[1];
Point3d& ptDimline = _PtG[2];
Point3d& ptOverallDimLocation = _PtG[3];

Vector3d vDimlineDirection = vRight; //__default horizontal orientation

if(bIsVertical)
{ 
	vDimlineDirection = vY;
}

if(bIsCustomOrientation)
{ 
	vDimlineDirection = ptDimDirReference - ptDimBaseReference;
	if(vDimlineDirection.length() < _st_dTol)
	{ 
		Vector3d vLastDimDir = _Map.getVector3d("vLastDimDir");
	}
}
else
{
	ptDimBaseReference = _PtW;//__park these two groups @ world origina when they're not needed
	ptDimDirReference = _PtW;
}

vDimlineDirection.normalize();
Line lnDimline(ptDimline, vDimlineDirection);
Point3d ptDimBaseMid; 
ptDimBaseMid.setToAverage(ptsAllProjected);

Vector3d vDimPerp = vToViewer.crossProduct(vDimlineDirection);//__this is good in most cases, but fails for Vertical
if(bIsVertical)
{ 
	Vector3d vSideCheck = ptDimBaseMid - ptElCen;
	vDimPerp = vSideCheck.dotProduct(vRight) > 0 ? vRight : - vRight;
}
vDimPerp.normalize();


Line lnDimMidPerp(ptDimBaseMid, vDimPerp);
Line lnDimBaseline(ptDimBaseReference, vDimlineDirection);//__this is valid in Custom orientation
vDimlineDirection.vis(ptDimline, 4);

ptDimline = lnDimMidPerp.closestPointTo(ptDimline);
Vector3d vDirCheck = ptDimline - ptDimBaseMid;
if (vDirCheck.dotProduct(vDimPerp) < 0) vDimPerp = - vDimPerp;


if(! bIsCustomOrientation)
{ 	
	ptsAllProjected = lnDimMidPerp.orderPoints(ptsAllProjected);
	lnDimBaseline = Line(ptsAllProjected.last(), vDimlineDirection);
}


//################################################################
//################################################################
//   End Construct basic Geometry
//endregion 

//region Context Commands

// Worried about performance with this section enabled
//##########################################################################################	
//########################## Context Commands  #############################################


//########################## End Context Commands  ###############################################
//######################################################################################

//endregion

//######################################################################################		
//########################## Draw dims #############################################	

Vector3d vText = vDimPerp;
int iTextFlag = 1;

if (vText.dotProduct(vRight) < 0) 
{
	vText *= -1;
	iTextFlag = - 1;
}
Vector3d vTextPerp = vToViewer.crossProduct(vText);

double dTextSpace = dTextH + pdTextPadding;

vText.vis(ptElCen, 3);
vTextPerp.vis(ptElCen, 4);



Point3d ptsToDim[0];
for (int i=4;i<_PtG.length();i++) 
{ 
	ptsToDim.append(_PtG[i]); 
	 
}

double dFilterTolerance = U(.1, "mm");

//__save a copy in original position
Point3d ptsToDimInPlace[0];
ptsToDimInPlace = ptsToDim;


//__project points to one side and order, will also remove duplicates
ptsToDim = lnDimBaseline.projectPoints(ptsToDim);
ptsToDim = lnDimBaseline.orderPoints(ptsToDim);


Line lnDimText = lnDimline;
lnDimText.transformBy(vDimPerp * pdTextOffset);
Line lnDimExtensionEnds = lnDimBaseline;
lnDimExtensionEnds.transformBy(vDimPerp * pdExtensionLineOffset);
lnDimText.vis(7);
vDimPerp.vis(ptDimline, 4);

//__Map structure is identical, but content is different depending on Delta or Ordinate dimensions
Map mpDimClusters;
//__For Ordinate dimensions, ptDim is on dimline, perpendicular to dimension point source
if(bDoOrdinateDimensions)
{
	Point3d ptDimRef = ptsToDim[0];
			
	//__Start with base cluster of one point each

	for(int n=0;n<ptsToDim.length();n++)
	{
		Point3d ptDim = ptsToDim[n];
		double dDimension = (ptDim - ptDimRef).length() * dConversionFactor;
		dDimension = round(dDimension*iPrecisionFactor)/iPrecisionFactor;
		Map mpDimCluster, mpDimPoint;
		
		mpDimPoint.setPoint3d("ptDim", ptDim);
		mpDimPoint.setDouble("dDim", dDimension);
		mpDimCluster.appendMap("mpDimPoint", mpDimPoint);
		mpDimClusters.appendMap("mpDimCluster", mpDimCluster);

	}
}

//__For Delta dimensions, ptDim is on dimline, 1/2 between each pair of source points
if(bDoDeltaDimensions)
{
	Point3d ptPreviousDimPoint = ptsToDim[0];
	Point3d ptDB = ptPreviousDimPoint;
	ptDB.vis(1);
	vDimPerp.vis(ptDB, 3);
	Point3d ptOnDimline = lnDimline.closestPointTo(ptPreviousDimPoint);
	Point3d ptLeaderEndPoint = lnDimExtensionEnds.closestPointTo(ptPreviousDimPoint);
	
	//__might as well draw delta graphics in this loop
	if(! bLimitExtensionLines)
	{ 
		Line lnExtension (ptOnDimline, - vDimPerp);
		Point3d ptsLine[] = lnExtension.filterClosePoints(ptsToDim, dFilterTolerance);
		ptsLine = lnExtension.orderPoints(ptsLine);
		if (ptsLine.length() > 0) 
		{
			ptLeaderEndPoint = ptsLine[0] + vDimPerp*pdExtensionLineOffset ;
			ptLeaderEndPoint.vis(7);
		}
	}
	PLine lsExtension(ptLeaderEndPoint,  ptOnDimline + vDimPerp * dTextSpace/2);
	dpLines.draw(lsExtension);
	
	Vector3d vTickDir = vDimlineDirection - vDimPerp; vTickDir.normalize();
	vTickDir *= dTextH/4;
	PLine lsTick(ptOnDimline + vTickDir, ptOnDimline - vTickDir);
	dpLines.draw(lsTick);
			
	
	for(int n=1;n<ptsToDim.length();n++)
	{ 
		Point3d ptDim = ptsToDim[n];
		ptOnDimline = lnDimline.closestPointTo(ptDim);
		Point3d ptLeaderEnd = ptDim + vDimPerp * pdExtensionLineOffset;
		
		if(! bLimitExtensionLines)
		{ 
			Line lnExtension (ptOnDimline, - vDimPerp);
			Point3d ptsLine[] = lnExtension.filterClosePoints(ptsToDim, dFilterTolerance);
			ptsLine = lnExtension.orderPoints(ptsLine);				
			if (ptsLine.length() > 0) 
			{
				ptLeaderEnd = ptsLine[0] + vDimPerp * pdExtensionLineOffset;
			}
			//ptLeaderEnd.vis(7);
		}
		
		
		double dDimension = (ptDim - ptPreviousDimPoint).length() * dConversionFactor;
		//dDimension = round(dDimension*iPrecisionFactor)/iPrecisionFactor;
		if(dDimension == 0) continue;//__can happen with some geometry and precision factors
		Point3d ptDimText = lnDimText.closestPointTo((ptPreviousDimPoint + ptDim)/2);//lnDimline.closestPointTo(ptPreviousDimPoint) + (ptOnDimline - ptPreviousDimPoint)/2;
		Map mpDimCluster, mpDimPoint;
		
		mpDimPoint.setPoint3d("ptDim", ptDimText);
		mpDimPoint.setDouble("dDim", dDimension);
		mpDimCluster.appendMap("mpDimPoint", mpDimPoint);
		mpDimClusters.appendMap("mpDimCluster", mpDimCluster);
		
		//__draw dimlines and extensions
		PLine lsDimline (ptOnDimline, lnDimline.closestPointTo(ptPreviousDimPoint));
		dpLines.draw(lsDimline);
		PLine lsExtension(ptLeaderEnd, ptOnDimline + vDimPerp * dTextH/2);
		dpLines.draw(lsExtension);
		PLine lsTick(ptOnDimline + vTickDir, ptOnDimline - vTickDir);
		dpLines.draw(lsTick);
		
		//__reset dimension reference for next loop
		ptPreviousDimPoint = ptDim;
	}
}		

//__moving to clusters moves text points, keep checking until no interference Found
int iHaveClashes = true;
int iSafe;
while(iHaveClashes)
{
	if(iSafe++ > 1000) 
	{
		reportMessage("\niSafe exceeded 1,000");
		break;
	}
	
	Map mpCheckedDimClusters;
	iHaveClashes = false; //__reset this after every run of clustering
	
	Map mpLastDimCluster = mpDimClusters.getMap(0);//__this is the initial or previous group we're checking against
				
	for(int n=1; n<mpDimClusters.length(); n++)
	{
		Map mpDimCluster = mpDimClusters.getMap(n);
		//Point3d ptsCheck[] = mpDimClusters.getPoint3dArray(n);
		int iPointCount = mpDimCluster.length();
		Point3d ptCheckStart = mpDimCluster.getMap(0).getPoint3d("ptDim");
		Point3d ptCheckEnd = mpDimCluster.getMap(iPointCount-1).getPoint3d("ptDim");
		Point3d ptCheckMid = ptCheckStart + (ptCheckEnd - ptCheckStart)/2;
		
		//__Stored points are actual dimpoint positions, text locations have to be calculated from these sources
		Point3d ptCheckTextStart = ptCheckMid - vDimlineDirection * (dTextSpace * iPointCount)/2;
		
		int iLastPointCount = mpLastDimCluster.length();
		Point3d ptLastEnd = mpLastDimCluster.getMap(iLastPointCount-1).getPoint3d("ptDim");					
		Point3d ptLastStart = mpLastDimCluster.getMap(0).getPoint3d("ptDim");
		Point3d ptLastMid = ptLastStart + (ptLastEnd - ptLastStart)/2;
		
		//__Stored points are actual dimpoint positions, text locations have to be calculated from these sources
		Point3d ptLastTextEnd = ptLastMid + vDimlineDirection * (dTextSpace * iLastPointCount)/2;

		double dDistCheck = (ptCheckTextStart - ptLastTextEnd).dotProduct(vDimlineDirection); 

		if (dDistCheck >= 0)//__mpDimCluster is a separate group
		{
			//__Last Dim Cluster has been determined to not overlap, record it
			mpCheckedDimClusters.appendMap("mpDimCluster", mpLastDimCluster);
			
			//__reset cluster to test on next loop, if there is one 
			mpLastDimCluster = mpDimCluster;
			
			//__Will also need to save last cluster if no more looping to do
			if(n == mpDimClusters.length()-1) mpCheckedDimClusters.appendMap("mpDimCluster", mpDimCluster);
			
			//__done dealing with case of current cluster does not overlap
			continue;
		}
		
		//__there is interference/overlap, so we aren't done
		iHaveClashes = true;
		
		//__current check group is too close, assimilate it ;-]
		for(int s=0; s<mpDimCluster.length(); s++)
		{
			mpLastDimCluster.appendMap("mpDimPoint", mpDimCluster.getMap(s));
		}

		//__save any data on last run
		if(n == mpDimClusters.length() -1 )
		{
			mpCheckedDimClusters.appendMap("mpDimCluster", mpLastDimCluster);
		}
	}
	//__set newly grouped clusters to be active set, but not on last run when mpCheckedDimClusters is empty
	if(mpCheckedDimClusters.length() > 0) mpDimClusters = mpCheckedDimClusters;				
}
				
lnDimExtensionEnds.vis(8);

//__ loop through clusters and draw dimensions
for(int n=0; n<mpDimClusters.length(); n++)
{
	Map mpDimCluster = mpDimClusters.getMap(n);
	int iPointCount = mpDimCluster.length();					
	double dClusterSpace = iPointCount * dTextSpace;
	
	Point3d ptClusterStart = mpDimCluster.getMap(0).getPoint3d("ptDim");					
	Point3d ptClusterEnd = mpDimCluster.getMap(iPointCount-1).getPoint3d("ptDim");

	Point3d ptClusterMid = ptClusterStart + (ptClusterEnd - ptClusterStart)/2;
	Point3d ptTextStart = lnDimText.closestPointTo(ptClusterMid) -vDimlineDirection * (dClusterSpace - dTextSpace)/2;

	for (int s=0; s<iPointCount; s++)
	{
		Map mpDimPoint = mpDimCluster.getMap(s);
		Point3d ptDim = mpDimPoint.getPoint3d("ptDim");
		Point3d ptOnDimline = lnDimline.closestPointTo(ptDim);
		Point3d ptLeaderEnd = lnDimExtensionEnds.closestPointTo(ptDim);
		double dDimension = mpDimPoint.getDouble("dDim");			
		double dDimensionRounded =  round(dDimension*iPrecisionFactor)/iPrecisionFactor;
		
		if (! bLimitExtensionLines && bDoOrdinateDimensions)
		{
			Line ln( ptDim, -vDimPerp ) ;
			Point3d ptsLine[] = ln.filterClosePoints( ptsToDimInPlace, dFilterTolerance) ;
			//Point3d ptsLine[] = ln.filterClosePoints( ptsToDim, dFilterTolerance) ;
			ptsLine = ln.orderPoints( ptsLine) ;
			if ( ptsLine.length() > 0 ) ptLeaderEnd = ptsLine[0] + vDimPerp * pdExtensionLineOffset;		 	
		}			
		
		Point3d ptLeaderAngle = ptOnDimline;
		Point3d ptText = ptTextStart + vDimlineDirection * s * dTextSpace;

		String stDimension = dDimensionRounded ;
		if (bDoFractionalFormat) stDimension = String().formatUnit(dDimension, 4, piPrecision);					
		if (bDoFractionalInches) 
		{
			stDimension = String().formatUnit(dDimension, 5, piPrecision);	
			stDimension += "\"";
		}
		
								
		if(bDoOrdinateDimensions)
		{			
			PLine plLeader(vToViewer);
			plLeader.addVertex(ptLeaderEnd);	
			plLeader.addVertex(ptLeaderAngle);				
			plLeader.addVertex(ptText);
			dpLines.showInDxa(true);
			dpLines.draw(plLeader);				
		}
		
		dpText.draw(stDimension, ptText, vText, vTextPerp, iTextFlag, 0);
	}
	
}
Point3d ptStartRef = ptsToDim[0];
Point3d ptEndRef = ptsToDim[ptsToDim.length() - 1];
if(bDoOverallDimension)
{ 
	
	double dOverallDim = (ptEndRef - ptStartRef).length() * dConversionFactor;
	double dOverallOffset = (ptOverallDimLocation - ptDimline).length();
	double dExtend = pdTextOffset / 4;
	
	Point3d ptDimlineStartInt = ptStartRef + vDimPerp * dOverallOffset;
	PLine lsStart(ptStartRef,  ptDimlineStartInt + vDimPerp * dExtend);
	Point3d ptDimlineEndInt = ptEndRef + vDimPerp * dOverallOffset;
	PLine lsEnd(ptEndRef, ptDimlineEndInt +vDimPerp * dExtend);
	PLine lsDimline (ptDimlineStartInt - vDimlineDirection * dExtend, ptDimlineEndInt + vDimlineDirection * dExtend);
	dpLines.showInDxa(true);
	dpLines.draw(lsStart);
	dpLines.draw(lsEnd);
	dpLines.draw(lsDimline);
	
	Vector3d vTickDir = vDimlineDirection - vDimPerp; vTickDir.normalize();
	vTickDir *= dTextH/4;
	PLine lsTick(ptDimlineEndInt + vTickDir, ptDimlineEndInt - vTickDir);
	dpLines.draw(lsTick);
	lsTick = PLine(ptDimlineStartInt + vTickDir, ptDimlineStartInt - vTickDir);
	dpLines.draw(lsTick);
	
	//double dDimension = abs((ptStartRef - ptEndRef).dotProduct(vDimlineDirection));
	double dDimensionRounded =  round(dOverallDim*iPrecisionFactor)/iPrecisionFactor;
	String stDimension = dDimensionRounded ;
	if (bDoFractionalFormat) stDimension = String().formatUnit(dOverallDim, 4, piPrecision);					
	if (bDoFractionalInches) 
	{
		stDimension = String().formatUnit(dOverallDim, 5, piPrecision);	
		stDimension += "\"";
	}
	

	Point3d ptText = ptOverallDimLocation + vDimPerp * dTextH * .6;
	dpText.showInDxa(true);
	dpText.draw(stDimension,ptText, vText, vTextPerp, iTextFlag, 0);
}

_Map.setVector3d("vLastDimDir", vDimlineDirection);


if(bInDebug)
{ 
	Display dp(1);
	for (int i=0;i<_PtG.length();i++) 
	{ 
		Point3d pt = _PtG[i]; 
		dp.showInDxa(true);
		dp.draw(i, pt, vDimlineDirection, vDimPerp, 1.2, 1.2);
	}
	
}

//########################## End Draw dims ###############################################
//######################################################################################	
			




#End
#BeginThumbnail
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
!V0``








#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End