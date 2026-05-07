#Version 8
#BeginDescription
Last modified by: Robert Pol (support.nl@hsbcad.com)
14.11.2020  -  version 1.02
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
/// <summary Lang=en>
/// Place dimensions for sheeting oversail
/// </summary>


/// <version  value="1.02" date="14.01.2021"></version>

/// <history>
/// RP - 1.00 - 12.11.2020 	-	Pilot version
/// RP - 1.01 - 24.11.2020 	-	Add filter/ use allrings of zone and redo check when point is in beamprofile
/// RP - 1.02 - 14.01.2021 	-	Redo shrinking/blowing up of zone 1 profile, profile was sometimes incorrect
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

PropDouble offset(1, U(100), T("Offset"));
offset.setCategory(category);

category = T("|Filter|");

String filterDefinitionTslName = "HSB_G-FilterGenBeams";
String filterDefinitions[] = TslInst().getListOfCatalogNames(filterDefinitionTslName);
filterDefinitions.insertAt(0,"");

PropString filterDefinition(1, filterDefinitions, T("|Filter definition beams|"));
filterDefinition.setDescription(T("|Filter definition for beams.|") + TN("|Use| ") + filterDefinitionTslName + T(" |to define the filters|."));
filterDefinition.setCategory(category);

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

CoordSys csEl = el.coordSys();
Point3d elOrg = csEl.ptOrg();
Vector3d elZ = csEl.vecZ();
Vector3d elY = csEl.vecY();
Vector3d elX = csEl.vecX();
assignToElementGroup(el,false, 5,'D');// assign to element tool sublayer

Entity entitiesToFilter[0];

Beam allBeams[] = el.beam();
for (int index=0;index<allBeams.length();index++) 
{ 
	entitiesToFilter.append(allBeams[index]); 
}

Sheet zone1Sheets[] = el.sheet(1);
for (int index=0;index<zone1Sheets.length();index++) 
{ 
	entitiesToFilter.append(zone1Sheets[index]); 
}

Map filterGenBeamsMap;
filterGenBeamsMap.setEntityArray(entitiesToFilter, false, "GenBeams", "GenBeams", "GenBeam");
int successfullyFiltered = TslInst().callMapIO(filterDefinitionTslName, filterDefinition, filterGenBeamsMap);
if (!successfullyFiltered) {
	reportWarning(T("|Beams could not be filtered!|") + TN("|Make sure that the tsl| ") + filterDefinitionTslName + T(" |is loaded in the drawing|."));
	eraseInstance();
	return;
} 

Entity filteredEntities[] = filterGenBeamsMap.getEntityArray("GenBeams", "GenBeams", "GenBeam");

String triggerRemovePoint = T("|Remove point|");
addRecalcTrigger(_kContext, triggerRemovePoint);

if (_kExecuteKey == triggerRemovePoint)
{
	Point3d point = getPoint();
	Map gripsMap = _Map.getMap("Grip[]");
	
	for (int index=0;index<_PtG.length();index++) 
	{ 
		Point3d gripPoint = _PtG[index]; 
		PLine circle(elZ);
		circle.createCircle(gripPoint, elZ, U(50));
		if (PlaneProfile(circle).pointInProfile(point) != _kPointInProfile) continue;
		
		_PtG.removeAt(index);
		gripsMap.removeAt(index, true);
		_Map.setMap("Grip[]", gripsMap);
		break;
		 
	}
	
}

String triggerAddPoint = T("|Add point|");
addRecalcTrigger(_kContext, triggerAddPoint);

if (_kExecuteKey == triggerAddPoint)
{
	Point3d point = getPoint();
	Map gripsMap = _Map.getMap("Grip[]");
	
	String material;
	
	PlaneProfile zone1Profile(csEl);
	for (int b=0;b<filteredEntities.length();b++) 
	{ 
		Sheet sheet = (Sheet)filteredEntities[b];
		if ( ! sheet.bIsValid()) continue;
		if (abs(sheet.vecZ().dotProduct(elZ)) < 1 - vectorTolerance) continue;
		PlaneProfile sheetProfile(sheet.plEnvelope());
		sheetProfile.shrink(U(2));
		zone1Profile.unionWith(sheetProfile);
		material = sheet.material();
	}
	zone1Profile.shrink(-U(7));
	zone1Profile.shrink(U(5));
	zone1Profile.vis();
	
	
	PLine allRings[] = zone1Profile.allRings();
	if (allRings.length() < 1) 
	{
		reportMessage(TN("|No outline found|"));
//		eraseInstance();
		return;
	}
	for (int index = 0; index < allRings.length(); index++)
	{
		PLine outline = allRings[index];
		// Perform the cleanup on this ring.
		Map ioMap;
		ioMap.setPLine("PLine", outline);
		ioMap.setInt("CloseResult", true);
		TslInst().callMapIO("HSB_G-CleanupPolyLine", ioMap);
		outline = ioMap.getPLine("PLine");
		point = PlaneProfile(outline).closestPointTo(point);
		
		Point3d zone1Vertices[] = outline.vertexPoints(false);
		
		for (int index = 0; index < zone1Vertices.length() - 1; index++)
		{
			Point3d thisPoint = zone1Vertices[index];
			thisPoint.vis();
			Point3d nextPoint = zone1Vertices[index + 1];
			nextPoint.vis();
			PLine pline(thisPoint, nextPoint);
			if ( ! pline.isOn(point)) continue;
			Point3d edgeMidPoint = (thisPoint + nextPoint) / 2;
			Vector3d edgeVector(nextPoint - thisPoint);
			edgeVector.normalize();
			Vector3d edgeNormal = edgeVector.crossProduct(elZ);
			if (zone1Profile.pointInProfile(edgeMidPoint + edgeNormal * offset) == _kPointInProfile)
			{
				edgeNormal *= -1;
			}
			
			_PtG.append(point);
			Map gripMap;
			gripMap.setVector3d("Normal", edgeNormal);
			gripMap.setVector3d("EdgeVector", edgeVector);
			gripMap.setString("Material", material);
			gripsMap.appendMap("Grip", gripMap);
			_Map.setMap("Grip[]", gripsMap);
			break;
		}
	}
}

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

String triggerResetGrips = T("|Reset Grips|");
addRecalcTrigger(_kContext, triggerResetGrips );

if (_bOnDbCreated || _kExecuteKey == triggerResetGrips)
{
	Map gripsMap = Map();
	_PtG.setLength(0);
	
	String material;
	
	PlaneProfile zone1Profile(csEl);
	for (int b=0;b<filteredEntities.length();b++) 
	{ 
		Sheet sheet = (Sheet)filteredEntities[b];
		if ( ! sheet.bIsValid()) continue;
		if (abs(sheet.vecZ().dotProduct(elZ)) < 1 - vectorTolerance) continue;
		PlaneProfile sheetProfile(sheet.plEnvelope());
		sheetProfile.shrink(U(2));
		zone1Profile.unionWith(sheetProfile);
		material = sheet.material();
	}
	zone1Profile.shrink(-U(7));
	zone1Profile.shrink(U(5));
	zone1Profile.vis();
	
	PLine allRings[] = zone1Profile.allRings();
	if (allRings.length() < 1) 
	{
		reportMessage(TN("|No outline found|"));
//		eraseInstance();
		return;
	}
	for (int index = 0; index < allRings.length(); index++)
	{
		PLine outline = allRings[index];
		// Perform the cleanup on this ring.
		Map ioMap;
		ioMap.setPLine("PLine", outline);
		ioMap.setInt("CloseResult", true);
		TslInst().callMapIO("HSB_G-CleanupPolyLine", ioMap);
		outline = ioMap.getPLine("PLine");
		
		Point3d zone1Vertices[] = outline.vertexPoints(false);
		
		for (int index = 0; index < zone1Vertices.length() - 1; index++)
		{
			Point3d thisPoint = zone1Vertices[index];
			thisPoint.vis();
			Point3d nextPoint = zone1Vertices[index + 1];
			nextPoint.vis();
			Point3d edgeMidPoint = (thisPoint + nextPoint) / 2;
			Vector3d edgeVector(nextPoint - thisPoint);
			edgeVector.normalize();
			Vector3d edgeNormal = edgeVector.crossProduct(elZ);
			if (zone1Profile.pointInProfile(edgeMidPoint + edgeNormal * offset) == _kPointInProfile)
			{
				edgeNormal *= -1;
			}
			
			_PtG.append(edgeMidPoint);
			Map gripMap;
			gripMap.setVector3d("Normal", edgeNormal);
			gripMap.setVector3d("EdgeVector", edgeVector);
			gripMap.setString("Material", material);
			gripsMap.appendMap("Grip", gripMap);
			
		}
	}
	
	
	_Map.setMap("Grip[]", gripsMap);
}

Display dimensionDiplay(dimensionColor);
dimensionDiplay.dimStyle(dimensionStyle);
dimensionDiplay.textHeight(textHeight);
dimensionDiplay.showInDxa(true);

 Map gripsMap = _Map.getMap("Grip[]");
for (int index=0;index<_PtG.length();index++) 
{ 
	Point3d point = _PtG[index]; 
	Map gripPointMap = gripsMap.getMap(index);
	Vector3d edgeVector = gripPointMap.getVector3d("EdgeVector");
	
	if (edgeVector.dotProduct(elY) < - vectorTolerance || edgeVector.dotProduct(elX) < - vectorTolerance)
	{
		edgeVector *= -1;
	}
	Vector3d normal = edgeVector.crossProduct(elZ);
	
	PlaneProfile allBeamsProfile(csEl);
	for (int b=0;b<filteredEntities.length();b++) 
	{ 
		Beam beam = (Beam)filteredEntities[b];
		if ( ! beam.bIsValid()) continue;
		Point3d startBeam = beam.ptCen() - beam.vecX() * 0.5 * beam.solidLength();
		Point3d endBeam = beam.ptCen() + beam.vecX() * 0.5 * beam.solidLength();
		if (abs(edgeVector.dotProduct(beam.vecX())) < 1 - vectorTolerance) continue;
		if (edgeVector.dotProduct(startBeam - point) * edgeVector.dotProduct(endBeam - point) > 0) continue;
		PlaneProfile beamProfile = beam.envelopeBody().extractContactFaceInPlane(Plane(elOrg, elZ), U(10));
		beamProfile.shrink(U(2));
		allBeamsProfile.unionWith(beamProfile);
	
	}
	allBeamsProfile.shrink(-U(7));
	allBeamsProfile.shrink(U(5));
	allBeamsProfile.vis(1);
	if (allBeamsProfile.allRings().length() < 1)
	{
		reportMessage(TN("|No beam profile found|"));
		continue;
	}
	Point3d closestPoint = allBeamsProfile.closestPointTo(point);
	if (allBeamsProfile.pointInProfile(point) == _kPointInProfile)
	{
		closestPoint = allBeamsProfile.extentInDir(gripPointMap.getVector3d("Normal")).ptEnd();
	}
	double sheetOffset = gripPointMap.getVector3d("Normal").dotProduct(point - closestPoint);
	
	Point3d textPoint = point;
	textPoint += gripPointMap.getVector3d("Normal") * offset;
	
	String displayText = gripPointMap.getString("Material");
	
	if (sheetOffset > pointTolerance)
	{
		displayText += T(" |Oversail|");
		displayText += " " + String().formatUnit(sheetOffset, dimensionStyle);	
	}
	else if (sheetOffset < - pointTolerance)
	{
		displayText += T(" |Shy|");
		displayText += " " + String().formatUnit(sheetOffset, dimensionStyle);	
	}
	else 
	{
		displayText += T(" |Flush|");
	}
	
	
	textPoint.transformBy(ms2ps);
	edgeVector.transformBy(ms2ps);
	normal.transformBy(ms2ps);
	dimensionDiplay.draw(displayText, textPoint, edgeVector, -normal, 0, 0);	
	 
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
  <lst nm="VersionHistory[]" />
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End