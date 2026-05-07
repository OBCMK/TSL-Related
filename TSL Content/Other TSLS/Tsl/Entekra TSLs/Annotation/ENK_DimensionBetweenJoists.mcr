#Version 8
#BeginDescription



Version 1.5 5-12-2022 Add overall panel dimension. And option to show at top/bottom yes/no Ronald van Wijngaarden
Version 1.7 5-12-2022 Redo overall dimension. Take the existing linesegs to analyse. Ronald van Wijngaarden

Version 1.6 5-12-2022 Make the extensionlines shorter by defining the end and startpoint for the top and bottom separately. Ronald van Wijngaarden


Version 1.8 6-12-2022 Create new segment from the verticalBeams only to dimension. Ronald van Wijngaarden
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
/// Place dimensions for sheeting oversail
/// </summary>


/// <version  value="1.03" date="14.01.2021"></version>

/// <history>
/// RP - 1.00 - 24.11.2020 	-	Pilot version
/// RP - 1.01 - 03.12.2020 	-	Add dimension for each each of the plenvelope
/// RP - 1.02 - 14.01.2021 	-	Add grips and make sure beams outside outline are also dimensioned
/// RP - 1.03 - 14.01.2021 	-	Make sure grip is projected to outline
/// MK - 1.04 - 07.09.2021 	-	Zone10
/// </history>

//#Versions
//1.8 6-12-2022 Create new segment from the verticalBeams only to dimension. Ronald van Wijngaarden
//1.7 5-12-2022 Redo overall dimension. Take the existing linesegs to analyse. Ronald van Wijngaarden
//1.6 5-12-2022 Make the extensionlines shorter by defining the end and startPointBottom for the top and bottom separately. Ronald van Wijngaarden
//1.5 5-12-2022 Add overall panel dimension. And option to show at top/bottom yes/no Ronald van Wijngaarden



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

PropDouble offset(1, U(100), T("Offset"));
offset.setCategory(category);

category = T("|Filter|");
String filterDefinitionTslName = "HSB_G-FilterGenBeams";
String filterDefinitions[] = TslInst().getListOfCatalogNames(filterDefinitionTslName);
filterDefinitions.insertAt(0,"");

PropString filterDefinition(1, filterDefinitions, T("|Filter definition beams|"));
filterDefinition.setDescription(T("|Filter definition for beams.|") + TN("|Use| ") + filterDefinitionTslName + T(" |to define the filters|."));
filterDefinition.setCategory(category);

category = T("|Overall panel dimension|");
PropString showDimensionBottom (2, sNoYes, T("|Show at bottom|"));
showDimensionBottom.setDescription(T("|Show the overall dimension at the bottom of the panel|"));
showDimensionBottom.setCategory(category);

PropDouble bottomDimensionOffset (3, U(228.6), T("|Offset for the dimensionline at the bottom|"));
bottomDimensionOffset.setDescription(T("|Give in the offset for the dimensionline at the bottom of the element, offsetting towards the inside of the element|"));
bottomDimensionOffset.setCategory(category);

PropString showDimensionTop (3, sNoYes, T("|Show at top|"));
showDimensionTop.setDescription(T("|Show the overall dimension at the top of the panel|"));
showDimensionTop.setCategory(category);

PropDouble topDimensionOffset (2, U(228.6), T("|Offset for the dimensionline at the top|"));
topDimensionOffset.setDescription(T("|Give in the offset for the dimensionline at the top of the element, offsetting towards the inside of the element|"));
topDimensionOffset.setCategory(category);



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
	PrEntity ssE(T("|Select element(s), press <Enter> to select viewport|"), Element());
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

_ThisInst.setAllowGripAtPt0(false);

CoordSys csEl = el.coordSys();
Point3d elOrg = csEl.ptOrg();
Vector3d elZ = csEl.vecZ();
Vector3d elY = csEl.vecY();
Vector3d elX = csEl.vecX();
csEl.vis(1);
assignToElementGroup(el, false, 10, 'D');//assign to element tool sublayer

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
	ps2ms = ms2ps;
	ps2ms.invert();
	viewportScale = ps2ms.scale();
	Xvector = _XW;
	Yvector = _YW;
	Zvector = _ZW;
}

Entity entitiesToFilter[0];

Beam beams[] = el.beam();
for (int index = 0; index < beams.length(); index++)
{
	entitiesToFilter.append(beams[index]);
}

Map filterGenBeamsMap;
filterGenBeamsMap.setEntityArray(entitiesToFilter, false, "GenBeams", "GenBeams", "GenBeam");
int successfullyFiltered = TslInst().callMapIO(filterDefinitionTslName, filterDefinition, filterGenBeamsMap);
if ( ! successfullyFiltered) {
	reportWarning(T("|Beams could not be filtered!|") + TN("|Make sure that the tsl| ") + filterDefinitionTslName + T(" |is loaded in the drawing|."));
	eraseInstance();
	return;
}

Entity filteredEntities[] = filterGenBeamsMap.getEntityArray("GenBeams", "GenBeams", "GenBeam");
Plane plane(el.zone(1).coordSys().ptOrg(), elZ);
//plane.vis();
PlaneProfile beamProfile(csEl);
PlaneProfile beamProfileVertical(csEl);
for (int index=0;index<filteredEntities.length();index++) 
{ 
	Beam beam = (Beam)filteredEntities[index]; 
	Body beamBody = beam.envelopeBody();

	PlaneProfile planeProfileBeam = beamBody.extractContactFaceInPlane(plane, U(30));
	planeProfileBeam.vis(5);
	planeProfileBeam.shrink(U(2));
	beamProfile.unionWith(planeProfileBeam);
	if(abs(abs(beam.vecX().dotProduct(elY)) -1) < vectorTolerance)
	{
		beamProfileVertical.unionWith(planeProfileBeam);
	}
}

beamProfile.shrink(- U(7));
beamProfile.shrink(U(5));

beamProfileVertical.shrink(- U(7));
beamProfileVertical.shrink(U(5));

beamProfile.vis(1);
PLine outline = el.plEnvelope();
PlaneProfile elementProfile(outline);
Point3d outlineVerteces[] = outline.vertexPoints(false);

String triggerResetGrips = T("|Reset Grips|");
addRecalcTrigger(_kContext, triggerResetGrips );

if (_bOnDbCreated || _kExecuteKey == triggerResetGrips)
{
	Map gripsMap = Map();
	_PtG.setLength(0);
	for (int index = 0; index < outlineVerteces.length() - 1; index++)
	{
		Point3d outlineVertece = outlineVerteces[index];
		Point3d nextOutlineVertex = outlineVerteces[index + 1];
		Point3d midPoint = (outlineVertece + nextOutlineVertex) / 2;
		
		Vector3d edgeVector(nextOutlineVertex - outlineVertece);
		edgeVector.normalize();
		if (abs(edgeVector.dotProduct(elX)) < 1 - vectorTolerance) continue;
		//	edgeVector.vis(midPoint, 2);
		Vector3d edgeNormal = edgeVector.crossProduct(elZ);
		if (elementProfile.pointInProfile(midPoint + edgeNormal * U(250)) != _kPointInProfile)
		{
			edgeNormal *= -1;
		}
		//	edgeNormal.vis(midPoint, 3);
		_PtG.append(midPoint);
		Map gripMap;
		gripMap.setVector3d("Normal", edgeNormal);
		gripMap.setVector3d("EdgeVector", edgeVector);
		gripsMap.appendMap("Grip", gripMap);
	}
	
	_Map.setMap("Grip[]", gripsMap);
}



 Map gripsMap = _Map.getMap("Grip[]");
for (int index = 0; index < _PtG.length(); index++) 
{ 
	Point3d point = _PtG[index]; 
	point = elementProfile.closestPointTo(point);
	Map gripPointMap = gripsMap.getMap(index);
	Vector3d edgeVector = gripPointMap.getVector3d("EdgeVector");
	Vector3d edgeNormal = gripPointMap.getVector3d("Normal");

	PlaneProfile segmentProfile(csEl);
	LineSeg outlineLineSeg(point - edgeVector * U(5000), point + edgeVector * U(5000) + edgeNormal * U(500));
	segmentProfile.createRectangle(outlineLineSeg, edgeVector, edgeNormal);
	if (! segmentProfile.intersectWith(beamProfile)) continue
	segmentProfile.vis(3);
	
	PlaneProfile segmentProfileVerticalBeams(csEl);
	LineSeg outlineLineSeg2(point - edgeVector * U(5000), point + edgeVector * U(5000) + edgeNormal * U(500));
	segmentProfileVerticalBeams.createRectangle(outlineLineSeg2, edgeVector, edgeNormal);
	if (! segmentProfileVerticalBeams.intersectWith(beamProfileVertical)) continue
	segmentProfileVerticalBeams.vis();
	
	//Points for the segmentProfile
	Point3d startPointBottom = segmentProfile.extentInDir(edgeNormal).ptStart();
	startPointBottom += edgeNormal * edgeNormal.dotProduct(_PtG[index] - startPointBottom);
	startPointBottom += edgeNormal * offset;
	Point3d endPointBottom = segmentProfile.extentInDir(edgeNormal).ptEnd();
	endPointBottom += edgeNormal * edgeNormal.dotProduct(startPointBottom - endPointBottom);
	
	//Points for the segmentProfileVerticalbeams
	Point3d startPointBottomVertical = segmentProfileVerticalBeams.extentInDir(edgeNormal).ptStart();
	startPointBottomVertical += edgeNormal * edgeNormal.dotProduct(_PtG[index] - startPointBottomVertical);
	startPointBottomVertical += edgeNormal * offset;
	Point3d endPointBottomVertical = segmentProfileVerticalBeams.extentInDir(edgeNormal).ptEnd();
	endPointBottomVertical += edgeNormal * edgeNormal.dotProduct(startPointBottomVertical - endPointBottomVertical);
	
	Display dimensionDiplay(dimensionColor);
	dimensionDiplay.dimStyle(dimensionStyle);
	dimensionDiplay.textHeight(textHeight);
	dimensionDiplay.showInDxa(true);
	
	//OverallDimensionTop
	if (showDimensionTop == "Yes" && elY.dotProduct(startPointBottom - el.segmentMinMax().ptMid()) > 0) //Dimension is above the elementMid
	{	
		Point3d topStartPoint = startPointBottomVertical - elY * topDimensionOffset;
		Point3d topEndPoint = endPointBottomVertical - elY * topDimensionOffset;
		
		Point3d dimPoints[] = { topStartPoint, topEndPoint };
		DimLine segment(topStartPoint, elX, elY);
		Dim dim (segment, dimPoints, "<>", " <> ", _kDimDelta, _kDimNone);
		dim.transformBy(ms2ps);
		
		dimensionDiplay.draw(dim);
	}
	
	//OverallDimensionBottom
	if (showDimensionBottom == "Yes" && elY.dotProduct(startPointBottom - el.segmentMinMax().ptMid()) < 0) //Dimension is below the elementMid
	{	
		Point3d bottomStartPoint = startPointBottomVertical + elY * bottomDimensionOffset;
		Point3d bottomEndPoint = endPointBottomVertical + elY * bottomDimensionOffset;
		
		Point3d dimPoints[] = { bottomStartPoint, bottomEndPoint };
		DimLine segment(bottomStartPoint, elX, elY);
		Dim dim (segment, dimPoints, "<>", " <> ", _kDimDelta, _kDimNone);
		dim.transformBy(ms2ps);
		
		dimensionDiplay.draw(dim);
	}
		
	LineSeg splittedSegments[] = beamProfile.splitSegments(LineSeg(startPointBottom, endPointBottom), false);
	
	// dimline between joists
	for (int index=0;index<splittedSegments.length();index++) 
	{ 
		LineSeg splittedSegment = splittedSegments[index]; 
		if (splittedSegment.length() < pointTolerance) continue;
		Point3d dimPoints[] = {splittedSegment.ptStart(), splittedSegment.ptEnd() };
		DimLine segment(splittedSegment.ptStart(), elX, elY);
		Dim dim (segment, dimPoints, "<>",  "<>", _kDimDelta, _kDimNone);
		dim.transformBy(ms2ps);
		
		dimensionDiplay.draw(dim);	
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
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Create new segment from the verticalBeams only to dimension." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="8" />
      <str nm="DATE" vl="12/6/2022 11:01:36 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Redo overall dimension. Take the existing linesegs to analyse." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="7" />
      <str nm="DATE" vl="12/5/2022 4:15:32 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Make the extensionlines shorter by defining the end and startpoint for the top and bottom separately." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="6" />
      <str nm="DATE" vl="12/5/2022 2:48:59 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add overall panel dimension. And option to show at top/bottom yes/no" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="12/5/2022 11:57:17 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End