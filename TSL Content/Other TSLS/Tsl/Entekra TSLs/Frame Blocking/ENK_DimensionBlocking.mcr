#Version 8
#BeginDescription
#Versions
2.2 06/09/2021 add extra grippoint if not present Author: Robert Pol
2.1 13/07/2021 Move horizontal text Author: Robert Pol

2.0 13/07/2021 Add option to add an extra point and add grip for text Author: Robert Pol


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
/// Place dimensions for blockings in paperspace
/// </summary>


/// <version  value="1.06" date="28.10.2020"></version>

/// <history>
/// RvW - 1.00 - 25.07.2019 	-	Pilot version
/// RvW - 1.01 - 25.07.2019	-	Change the creation of the dimension as a string with _kLength as an argument
/// RvW - 1.02 - 25.07.2019	-	Exclude dimpoints on bottomplate or topplate, and project points to studs if point is closer than 1/8 (4mm) of the stud.
/// RvW - 1.03 - 30.07.2019	-	Only dimension lowest blocking in Y direction if multiple blockings are stacked on eachother.
/// RP    - 1.04 - 14.10.2020	-	Allow to be added in modelspace
/// RP    - 1.05 - 28.10.2020	-	Allow usage of grips
/// RP    - 1.06 - 28.10.2020	-	Allow usage of horizontal grips
/// MK   - 1.07 - 19.01.2021	-	Change to DIM presentatiion
// #Versions
//2.2 06/09/2021 add extra grippoint if not present Author: Robert Pol
//2.1 13/07/2021 Move horizontal text Author: Robert Pol
//2.0 13/07/2021 Add option to add an extra point and add grip for text Author: Robert Pol
/// </history>

U(1,"mm");	
double pointTolerance =U(.1);
double vectorTolerance = U(.01);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String executeKey = "ManualInsert";

category = T("|Style|");
PropString dimensionStyle(0, _DimStyles, T("|Dimension style|"));
dimensionStyle.setCategory(category);

PropInt dimensionColor(0, 1, T("|Dimension color|"));
dimensionColor.setCategory(category);

PropDouble textHeight(0, U(100), T("Text height"));
textHeight.setCategory(category);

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
	PrEntity ssE(T("|Select element(s), press <Enter> to select viewport|"), ElementWallSF());
  	if (ssE.go())
  	{
		_Element.append(ssE.elementSet());
  	}
  	
	if (_Element.length() < 1)
	{
		_Viewport.append(getViewport(T("|Select a viewport|")));
	
		return
	}
	
	for (int e=0;e<_Element.length();e++) 
	{
		// prepare tsl cloning
		TslInst tslNew;
		Vector3d vecXTsl= _XE;
		Vector3d vecYTsl= _YE;
		GenBeam gbsTsl[] = {};
		Entity entsTsl[0];
		entsTsl.append(_Element[e]);
		Point3d ptsTsl[] = {};
		int nProps[]={};
		double dProps[]={};
		String sProps[]={};
		Map mapTsl;	
		String sScriptname = scriptName();
		
		ptsTsl.append(_Element[e].coordSys().ptOrg());
		
		tslNew.dbCreate(scriptName(),vecXTsl, vecYTsl, gbsTsl, entsTsl, ptsTsl, sLastInserted, true, mapTsl, executeKey, "");
	}
				
	eraseInstance();		
	return;
}	
// end on insert	__________________

// validate and declare element variables
Element el = _Element.length() > 0 ?_Element[0] : _Viewport.length() > 0 ? _Viewport[0].element() : Element();
if ( ! el.bIsValid() && _Viewport.length() > 0)
{
	return;
}
else if (! el.bIsValid())
{
	eraseInstance();
	return;
}

CoordSys csEl = el.coordSys();
Point3d elOrg = csEl.ptOrg();
Vector3d elZ = csEl.vecZ();
Vector3d elY = csEl.vecY();
Vector3d elX = csEl.vecX();
assignToElementGroup(el,false, 0,'D');// assign to element tool sublayer

// Create coordsys for the selected vieuwport
CoordSys ms2ps;
CoordSys ps2ms;
double viewportScale = 1;
Vector3d Xvector = elX;
Vector3d Yvector = elY;
Vector3d Zvector = elZ;


if (_Viewport.length() > 0)
{
	ms2ps = _Viewport[0].coordSys();	
	ps2ms =  ms2ps;
	ps2ms.invert();
	viewportScale = ps2ms.scale();
	Xvector = _XW;
	Yvector = _YW;
	Zvector = _ZW;	
}

Beam allBeams[] = el.beam();
Beam blockings[0];

double dimLineLength = U(100);
double arrowWidth = U(15);
double arrowLength = U(50);

double offsetBeyondArrowDimensionLine = U(0);
double arrowOffset = U(-75);

double offsetBelowElement = U(250);

Display dimensionDiplay(dimensionColor);
dimensionDiplay.dimStyle(dimensionStyle);
dimensionDiplay.textHeight(textHeight);
dimensionDiplay.showInDxa(true);

PlaneProfile platesProfile(csEl);
PlaneProfile blockingsProfile(csEl);
// Check which beams match the blocking types 
for (int b=0;b<allBeams.length();b++) 
{ 
	Beam beamToCheck = allBeams[b];
	if (beamToCheck.type() == _kSFTopPlate || beamToCheck.type() == _kSFBottomPlate)
	{
		PlaneProfile plateProfile = beamToCheck.envelopeBody().shadowProfile(Plane(elOrg, elZ));
		plateProfile.shrink(-U(2));
		platesProfile.unionWith(plateProfile);
	}
	if ((beamToCheck.type() != _kSFBlocking && beamToCheck.type() != _kCantileverBlock && beamToCheck.type() != _kBlocking) || beamToCheck.bIsDummy()) continue;
	
	PlaneProfile blockingProfile = beamToCheck.realBody().shadowProfile(Plane(elOrg, elZ));
	blockingProfile.shrink(-U(2));
	blockingsProfile.unionWith(blockingProfile);
	blockings.append(beamToCheck);
}
blockingsProfile.shrink(U(4));
blockingsProfile.vis(1);
platesProfile.vis();

String triggerResetGrips = T("|Reset Grips|");
addRecalcTrigger(_kContext, triggerResetGrips );

if (_bOnDbCreated || _kExecuteKey == triggerResetGrips)
{
	Map gripsMap = Map();
	_PtG.setLength(0);
	Beam usedBlockings[0];
	for (int b = 0; b < blockings.length(); b++)
	{
		Beam blocking = (Beam)blockings[b];
		if (usedBlockings.find(blocking) != -1) continue;
		Vector3d blockingX = blocking.vecX();
		Vector3d blockingY = elZ.crossProduct(blockingX);
		if(blockingY.dotProduct(elY) < 0)
		{
			blockingY *= -1;
		}
		PlaneProfile blockingProfile = blocking.envelopeBody().shadowProfile(Plane(elOrg, elZ));
		PlaneProfile blockingProfileCheck = blockingProfile;
		if (blockingProfileCheck.intersectWith(platesProfile) && abs(blockingX.dotProduct(elX)) > 1 - vectorTolerance) continue;
		Point3d bottomPointBlocking = blocking.ptCen() - blockingY * blocking.dD(blockingY) * 0.5;
		bottomPointBlocking.vis(3);
		if (blockingsProfile.pointInProfile(bottomPointBlocking) == _kPointInProfile) continue; // blocking on top of each other
		blockingProfile.shrink(-U(50));
		
		Point3d blockingGroupVertices[0];
		
		Beam positiveIntersectingBlocking[] = Beam().filterBeamsHalfLineIntersectSort(blockings, blocking.ptCen(), blockingX);
		Beam negativeIntersectingBlocking[] = Beam().filterBeamsHalfLineIntersectSort(blockings, blocking.ptCen(), - blockingX);
		
		Map gripMap;
		
		for (int index = 0; index < positiveIntersectingBlocking.length(); index++)
		{
			Beam positiveBlocking = positiveIntersectingBlocking[index];
			PlaneProfile positiveBlockingProfile = positiveBlocking.envelopeBody().shadowProfile(Plane(elOrg, elZ));
			positiveBlockingProfile.shrink(-U(100));
			PlaneProfile positiveBlockingProfileToCheck = positiveBlockingProfile;
			
			if ( ! positiveBlockingProfileToCheck.intersectWith(blockingProfile)) break;
			blockingProfile.unionWith(positiveBlockingProfile);
			usedBlockings.append(positiveBlocking);
			blockingGroupVertices.append(positiveBlocking.realBody().allVertices());
		}
		
		for (int index = 0; index < negativeIntersectingBlocking.length(); index++)
		{
			Beam negativeBlocking = negativeIntersectingBlocking[index];
			PlaneProfile negativeBlockingProfile = negativeBlocking.envelopeBody().shadowProfile(Plane(elOrg, elZ));
			negativeBlockingProfile.shrink(-U(100));
			PlaneProfile negativeBlockingProfileToCheck = negativeBlockingProfile;
			
			if ( ! negativeBlockingProfileToCheck.intersectWith(blockingProfile)) break;
			blockingProfile.unionWith(negativeBlockingProfile);
			usedBlockings.append(negativeBlocking);
			blockingGroupVertices.append(negativeBlocking.realBody().allVertices());
		}
		
		blockingGroupVertices = Plane(blocking.ptCen() - blockingY * 0.5 * blocking.dD(blockingY), blockingY).filterClosePoints(blockingGroupVertices, pointTolerance);		
		blockingGroupVertices = Line(blocking.ptCen() - blockingY * 0.5 * blocking.dD(blockingY), blockingX).orderPoints(blockingGroupVertices);
		
		if (blockingGroupVertices.length() < 1) continue;
		
		Point3d blockingGroupVerticeBottomLeft = blockingGroupVertices[0]; 
		Point3d textGripPoint = blockingGroupVerticeBottomLeft - elX * arrowOffset - elY * arrowLength;
		if (platesProfile.pointInProfile(blockingGroupVerticeBottomLeft) == _kPointInProfile) 
		{
			gripMap.setInt("Alignment", 1);
			textGripPoint = blockingGroupVerticeBottomLeft - elY * arrowOffset - elX * arrowLength;
		}
		_PtG.append(blockingGroupVerticeBottomLeft);
		_PtG.append(textGripPoint);
		gripsMap.appendMap("Grip", gripMap);
		
		if (abs(blockingX.dotProduct(elX)) > 1 - vectorTolerance) continue;
		
		Point3d blockingGroupVerticeTopRight = blockingGroupVertices[blockingGroupVertices.length() -1]; 
		if (platesProfile.pointInProfile(blockingGroupVerticeTopRight) == _kPointInProfile) 
		{
			gripMap.setInt("Alignment", 1);
			textGripPoint = blockingGroupVerticeTopRight - elY * arrowOffset - elX * arrowLength;
		}
		else
		{
			gripMap.setInt("Alignment", 0);
			textGripPoint = blockingGroupVerticeTopRight - elX * arrowOffset - elY * arrowLength;
		}
		_PtG.append(blockingGroupVerticeTopRight);
		_PtG.append(textGripPoint);
		gripsMap.appendMap("Grip", gripMap);
		
	}
	_Map.setMap("Grip[]", gripsMap);
}
Map gripsMap = _Map.getMap("Grip[]");

// update from older version
if (_PtG.length() < gripsMap.length() * 2)
{
	Point3d newPTG[0];
	for (int index = 0; index < gripsMap.length(); index++)
	{
		Map gripPointMap = gripsMap.getMap(index);
		int alignment = gripPointMap.getInt("Alignment");
		Point3d point = _PtG[index];
		newPTG.append(point);
		point.vis(index);
		Point3d textGripPoint = point - elX * arrowOffset - elY * arrowLength;
		if (alignment == 1) 
		{
			textGripPoint = point - elY * arrowOffset - elX * arrowLength;
		}
		newPTG.append(textGripPoint);	
		
	}
	
	_PtG = newPTG;
}

String triggerAddHorizontalPoint = T("|Add Horizontal Point|");
addRecalcTrigger(_kContext, triggerAddHorizontalPoint );

if (_kExecuteKey == triggerAddHorizontalPoint)
{
	Map gripsMap = _Map.getMap("Grip[]");
	Map gripMap;
	Point3d newPoint = getPoint();
	_PtG.append(newPoint);
	Point3d textGripPoint = newPoint - elY * arrowOffset - elX * arrowLength;
	_PtG.append(textGripPoint);
	gripMap.setInt("Alignment", 1);
	gripsMap.appendMap("Grip", gripMap);
	_Map.setMap("Grip[]", gripsMap);
}

String triggerAddVerticalPoint = T("|Add Vertical Point|");
addRecalcTrigger(_kContext, triggerAddVerticalPoint );

if (_kExecuteKey == triggerAddVerticalPoint)
{
	Map gripsMap = _Map.getMap("Grip[]");
	Map gripMap;
	Point3d newPoint = getPoint();
	_PtG.append(newPoint);
	Point3d textGripPoint = newPoint - elX * arrowOffset - elY * arrowLength;
	_PtG.append(textGripPoint);
	gripMap.setInt("Alignment", 0);
	gripsMap.appendMap("Grip", gripMap);
	_Map.setMap("Grip[]", gripsMap);
}

gripsMap = _Map.getMap("Grip[]");
for (int index=0;index<gripsMap.length();index++) 
{ 
	Point3d point = _PtG[index * 2]; 
	point.vis(index);
	Point3d textGripPoint = _PtG[index * 2 + 1];
	textGripPoint.vis(index);'
	Map gripPointMap = gripsMap.getMap(index);
	int alignment = gripPointMap.getInt("Alignment");
	
	if (alignment == 0) // vertical
	{
		PlaneProfile arrowProfileY(csEl);
		PLine arrowOutlineY(elZ);
		arrowOutlineY.addVertex(point - elX * (arrowOffset + arrowWidth) - elY * arrowLength);
		arrowOutlineY.addVertex(point - elX * arrowOffset);
		arrowOutlineY.addVertex(point + elX * (arrowWidth - arrowOffset) - elY * arrowLength);
		arrowOutlineY.close();
		arrowProfileY.joinRing(arrowOutlineY, _kAdd);
		
		Point3d dimensionTextPoint = textGripPoint;
		
		PLine toText(point - elX * (arrowOffset) - elY * arrowLength, dimensionTextPoint);
		
		PLine dimensionLineY(elZ);
		dimensionLineY.addVertex(point - elX * offsetBeyondArrowDimensionLine);
		dimensionLineY.addVertex(point + elX * (dimLineLength - offsetBeyondArrowDimensionLine));
		
		
		arrowProfileY.transformBy(ms2ps);
		dimensionDiplay.draw(arrowProfileY, _kDrawFilled, 50);
		
		dimensionLineY.transformBy(ms2ps);
		toText.transformBy(ms2ps);
		dimensionDiplay.draw(toText);
		dimensionDiplay.draw(dimensionLineY);
		
		dimensionTextPoint.transformBy(ms2ps);		
		
		double dimensionY = elY.dotProduct(point - elOrg);
		String dimLength = String().formatUnit(dimensionY, _kLength);
		
		dimensionDiplay.draw(dimLength, dimensionTextPoint, Xvector, Yvector, 0, - 1.5);
	}
	else // horizontal
	{
		PlaneProfile arrowProfileX(csEl);
		PLine arrowOutlineX(elZ);
		arrowOutlineX.addVertex(point - elY * (arrowOffset  + arrowWidth) - elX * arrowLength);
		arrowOutlineX.addVertex(point - elY * arrowOffset);
		arrowOutlineX.addVertex(point + elY * (arrowWidth - arrowOffset) - elX * arrowLength);
		arrowOutlineX.close();
		arrowProfileX.joinRing(arrowOutlineX, _kAdd);
		
		Point3d dimensionTextPoint = textGripPoint;
		
		PLine toText(point - elY * (arrowOffset) - elX * arrowLength, dimensionTextPoint);
		
		PLine dimensionLineX(elZ);
		dimensionLineX.addVertex(point - elY * offsetBeyondArrowDimensionLine);
		dimensionLineX.addVertex(point + elY * (dimLineLength - offsetBeyondArrowDimensionLine));
		
		arrowProfileX.transformBy(ms2ps);
		dimensionDiplay.draw(arrowProfileX, _kDrawFilled, 50);
		
		dimensionLineX.transformBy(ms2ps);
		toText.transformBy(ms2ps);
		dimensionDiplay.draw(toText);
		dimensionDiplay.draw(dimensionLineX);
		
		dimensionTextPoint.transformBy(ms2ps);
				
		double dimensionX = elX.dotProduct(point - elOrg);
		String dimLength = String().formatUnit(dimensionX, _kLength);
	
		dimensionDiplay.draw(dimLength, dimensionTextPoint, Xvector, Yvector, -1, 0);
	}
	 
}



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
    <lst nm="Version">
      <str nm="Comment" vl="add extra grippoint if not present" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="9/6/2021 1:15:51 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Move horizontal text" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="7/13/2021 4:37:50 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add option to add an extra point and add grip for text" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="7/13/2021 1:42:46 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End