#Version 8
#BeginDescription
This tsl dimensions elements referenced to a vertical (blue) or horizontal (red) line.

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
/// Place dimensions for elements referenced to a set line
/// </summary>

/// <history>
/// Rvw - 1.00 - 08.03.2021	-	Pilot version
/// Rvw - 1.01 - 09.03.2021	-	Improve placement of the dimensions
/// Rvw - 1.02 - 22.03.2021	-	Add custom actions, (remove point) and (add point). Add check for elements in line, do not place multiple dimensions in line.
/// Rvw - 1.03 - 17.05.2021 -	Draw the correct string regarding the length.
/// MK -  1.04 - 20.05.2021 - 	addition of showInDispRep
/// Rvw - 1.05 - 31.05.2021	-	Add option to offset the dimension to the left or right in the elX direction. Set midpoint of element to zone0 midpoint.
/// Rvw - 1.06 - 01.06.2021 -	Assign this instance to the elementFloorGroup.
/// Rvw - 1.07 - 28.06.2021 -	Add option to give a identifier description, and change the setting of the textheight.
/// MK - 1.08 - 19.07.2021 -	Adjust height of identifier label.
/// </history>


U(1,"mm");
double pointTolerance =U(.1);
double vectorTolerance = U(.001);
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String sLeftRight[] = { T("|Left|"), T("|Right|")};
String executeKey = "ManualInsert";
String sDirection[] = { T("|Horizontal|"), T("|Vertical|")};

category = T("|Style|");
PropString dimensionStyle(0, _DimStyles, T("|Dimension style|"));
dimensionStyle.setCategory(category);

PropDouble textOffset(1, U(0), T("Offset dimension to the left or right in element X direction"));
textOffset.setCategory(category);

PropDouble textHeight(0, U(100), T("Text height"));
textHeight.setCategory(category);

PropString lineStyle(1, _LineTypes, T("|Line style|"));
lineStyle.setCategory(category);

PropString lineIdentifier (4, "", T("|Identifier for dimension|"));
lineIdentifier.setCategory(category);

PropString identifierSide (5, sLeftRight, T("|Side for identifier|"));
identifierSide.setCategory(category);

category = T("|Direction|");
PropString referenceDirection (2, sDirection, T("|Reference line direction|"), 0);
referenceDirection.setDescription(T("|Choose the direction for the reference line|"));
referenceDirection.setCategory(category);

category = T("|Filter|");
PropString elementFilter (3, "", T("|Elements to filter|"));
elementFilter.setDescription(T("|Exclude elements from dimensioning|"));
elementFilter.setCategory(category);


// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
}
// bOnInsert
if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
				
// silent/dialog
	String sKey = _kExecuteKey;
	sKey.makeUpper();

	if (sKey.length()>0)
	{
		String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
		for(int i=0;i<sEntries.length();i++)
		{
			sEntries[i] = sEntries[i].makeUpper();	
		}
		
		if (sEntries.find(sKey)>-1)
		{
			setPropValuesFromCatalog(sKey);
			setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
		}
		else
		{
			setPropValuesFromCatalog(sKey);
			setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
		}
	}	
	else	
	{
		showDialog();
		setCatalogFromPropValues(sLastInserted); // use because lastinserted was not set (should not be needed)
	}
	
	// prompt for elements
	PrEntity ssE(T("|Select element(s)|"), Element());
  	if (ssE.go())
  	{
		_Element.append(ssE.elementSet());
  	}
	
  	// prompt for referenceline point
  	_Pt0 = getPoint(T("|Select a point for the reference line|"));
				
	return;
}	
// end on insert	__________________


if (_Element.length() < 1)
{
	eraseInstance();
	return;
}

int horizontalReferenceLine = referenceDirection == T("|Horizontal|");
int iColor;
horizontalReferenceLine ? (iColor = 1) : (iColor = 5);
int iIdentifierSide = identifierSide == T("|Left|");

Point3d allPoints[0];
Vector3d vecDirection;
Vector3d vecToMoveDimPoint;	
Element elementsAligned[0];
String elementsToFilter[] = elementFilter.tokenize(',');

horizontalReferenceLine ? (vecDirection = _XW) : (vecDirection = _YW);
horizontalReferenceLine ? (vecToMoveDimPoint = _YW) : (vecToMoveDimPoint = _XW);

Display lineDisplay(iColor);
lineDisplay.lineType(lineStyle);
lineDisplay.showInDispRep("Snap Lines Walls");

// Recalculate triggers
String sTriggerRecalculateDimPoints = T("|Recalculate points|");
addRecalcTrigger(_kContext, sTriggerRecalculateDimPoints);
String sTriggerAddPoint = T("|Add point|");
addRecalcTrigger(_kContext, sTriggerAddPoint);
String sTriggerRemovePoint = T("|Remove point|");
addRecalcTrigger(_kContext, sTriggerRemovePoint);

if(_Element.length() > 0)
{
	_ThisInst.assignToElementFloorGroup(_Element[0]);
}

//Get all outerpoints to define referenceline length
for (int r = 0; r < _Element.length(); r++)
{
	Element element = _Element[r];
	Point3d elPoints[] = element.plOutlineWall().vertexPoints(true);
	allPoints.append(elPoints);
	
	//Find elements aligned with line
	if (abs(abs(element.vecX().dotProduct(vecDirection)) - 1) < vectorTolerance)
	{
		elementsAligned.append(element);
	}
}//next r

Line referencePline(_Pt0, vecDirection);
Point3d projectedPoints[] = referencePline.projectPoints(allPoints);
Point3d orderedPoints[] = referencePline.orderPoints(projectedPoints);
double lineOvershoot = U(500);
LineSeg refLine (orderedPoints[0] - vecDirection * lineOvershoot, orderedPoints[orderedPoints.length() - 1] + vecDirection * lineOvershoot);
String sIdentifier = lineIdentifier;

if (_bOnDbCreated || _kNameLastChangedProp == "_Pt0" || _kNameLastChangedProp == "Reference line direction" || _kExecuteKey == "Recalculate points" || _kNameLastChangedProp == "Elements to filter")
{
	_PtG.setLength(0);
	
	//Get dimension points
	for (int r = 0; r < elementsAligned.length(); r++)
	{
		Element elementAligned = elementsAligned[r];
		String elementAlignedCode = elementAligned.code();
		if (elementsToFilter.find(elementAlignedCode) != -1) continue;
		
		PlaneProfile ppZone0 = elementAligned.plOutlineWall();
		Point3d elementCenterPoint = ppZone0.ptMid();
		elementCenterPoint.vis();
		
		Point3d elementDimPoint;
		Vector3d vecToMove = vecToMoveDimPoint.dotProduct(elementCenterPoint - _Pt0) > 0 ? vecToMoveDimPoint * - 1 : vecToMoveDimPoint;
		double elementThickness = elementAligned.zone(0).dH();
		
		reportMessage(T("|Thickness:|" + elementThickness));
		elementCenterPoint.vis();
		
		if(textOffset != 0)
		{
			elementCenterPoint += elementAligned.vecX() * textOffset;			
		}
		elementDimPoint = elementCenterPoint + vecToMove * (elementThickness / 2);		
		
		//Check if there is already p, if so skip current point.
		int skipPoint = false;
		for (int p=0;p<_PtG.length();p++)
		{ 
			Point3d pointToCheck = _PtG[p]; 
			if((vecToMoveDimPoint.dotProduct(pointToCheck-elementDimPoint) > -pointTolerance) && (vecToMoveDimPoint.dotProduct(pointToCheck-elementDimPoint) < pointTolerance))
			{
				skipPoint = true;
				reportMessage(T("|skipPoint|"));
			}
		}//next p
		
		if (skipPoint) continue;
		
		_PtG.append(elementDimPoint);
	}//next r
}

if (_kExecuteKey == sTriggerAddPoint)
{
	// prompt for point input to add
	Point3d newPoint;
	PrPoint ssP(TN("|Select point|")); 
	if (ssP.go() == _kOk)
	 {
	 	newPoint = (ssP.value());
		_PtG.append(newPoint);
	 }	
}
if(_kExecuteKey == sTriggerRemovePoint)
{
	// prompt for point to delete
	Point3d deletePoint;
	PrPoint ssP(TN("|Select point to delete, click the tip of the arrow|")); 
	if (ssP.go() == _kOk)
	 { 
	 	deletePoint = (ssP.value());
	 }	
	for (int p=0;p<_PtG.length();p++)
	{ 
		PLine pCircleDrill;
		pCircleDrill.createCircle(_PtG[p], _ZW, U(150));
		PlaneProfile ppDrill (pCircleDrill);
		int nPointInProf = ppDrill.pointInProfile(deletePoint);
		if (nPointInProf == 0)
		{
			_PtG.removeAt(p);
		}
	}
}

for (int p = 0; p < _PtG.length(); p++)
{
	Point3d dimPoint = _PtG[p];
	int flagX = 1;
	int flagY = 1;
	double distance;
	double moveDistanceY;
	double moveDistanceX;	
	Vector3d vectorX = _XW;
	Vector3d vectorY = _YW;
	
	//Arrow point
	Point3d pt;
	
	if (horizontalReferenceLine)
	{	
		if(_YW.dotProduct(_Pt0 - dimPoint) < 0)
		{
			pt = dimPoint - vectorY * U(100);		
			moveDistanceY = U(0);
			moveDistanceX = U(50);
			flagY = - 1;
		}
		else
		{
		 	pt = dimPoint + vectorY * U(100);
			vectorY *= -1;
			moveDistanceY = U(50);
			moveDistanceX = U(50);			
		}

		distance = abs(_YW.dotProduct(_Pt0 - dimPoint));
	}
	else
	{
		if(_XW.dotProduct(_Pt0 - dimPoint) < 0)
		{
			pt = dimPoint - vectorX * U(100);
			moveDistanceY = U(50);
			flagX = -1;
		}
		else
		 {
			vectorX *= -1;			
		 	pt = dimPoint - vectorX * U(100);
			moveDistanceY = U(50);	
			flagX = 1;	 	
		 }
		
		distance = abs(_XW.dotProduct(_Pt0 - dimPoint));
	}
	
	// create an arrow pline
	PLine plArrow;
	{
		Vector3d vecX = horizontalReferenceLine ? vectorY : vectorX;
		Vector3d vecY= horizontalReferenceLine? vectorX : vectorY;
		double dArrowSize = U(200);				
		plArrow=PLine(pt+vecX*.5*dArrowSize,pt+vecX*.25*dArrowSize+vecY*.1*dArrowSize,pt+vecX*.3*dArrowSize+vecY*.02*dArrowSize,pt-vecX*.3*dArrowSize+vecY*.02*dArrowSize);
		plArrow.addVertex(pt-vecX*.3*dArrowSize-vecY*.02*dArrowSize);
		plArrow.addVertex(pt+vecX*.3*dArrowSize-vecY*.02*dArrowSize);
		plArrow.addVertex(pt+vecX*.25*dArrowSize-vecY*.1*dArrowSize);
		plArrow.close();//plArrow.vis(2);		
	}
	
	Display dp(iColor);
	dp.showInDxa(true);
	dp.draw(plArrow);
	dp.textHeight(textHeight);
	dp.showInDispRep("Snap Lines Walls");
	int orientation = _kDeviceX;
	
	String sDistance = String().formatUnit(distance, _kLength) + " " + "(" + sIdentifier + ")";	
	dp.draw(sDistance, pt + _YW * moveDistanceY + _XW * moveDistanceX, _XW, _YW, flagX, flagY, orientation);	
}//next p

Point3d pIdentifier = orderedPoints[0] - vecDirection * lineOvershoot + _YW * 5;	

if(!iIdentifierSide)
{
	pIdentifier = orderedPoints[orderedPoints.length() - 1] + vecDirection * lineOvershoot + _YW * 5;	
}
lineDisplay.textHeight(textHeight*1.5);
lineDisplay.draw(sIdentifier, pIdentifier, _XW, _YW, 1, 1, _kDeviceX);
lineDisplay.draw(refLine);

return;
#End
#BeginThumbnail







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
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add option to give a identifier description, and change the setting of the textheight." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="7" />
      <str nm="DATE" vl="6/28/2021 12:58:03 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Assign this instance to the elementFloorGroup." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="6" />
      <str nm="DATE" vl="6/1/2021 8:09:40 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add option to offset the dimension to the left or right in the elX direction. Set midpoint of element to zone0 midpoint." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="5/31/2021 11:49:34 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="5/31/2021 11:48:56 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Draw the correct string regarding the length." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="5/17/2021 3:55:34 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add custom actions, (remove point) and (add point). Add check for elements in line, do not place multiple dimensions in line." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="3/22/2021 2:50:02 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Improve placement of the dimensions" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="3/9/2021 11:09:56 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Pilot version" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="3/8/2021 11:34:08 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End