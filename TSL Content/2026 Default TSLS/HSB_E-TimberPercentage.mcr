#Version 8
#BeginDescription
 This tsl visualizes the outline of zone 0 and calculates the volume of the timbers as a percentage of the total volume
Percentage is added through MapX on the element 
@(ExtendedProperties.TimberPercentage.TimberPercentage)
@(ExtendedProperties.TimberPercentage.TimberPercentageArea)
@(ExtendedProperties.TimberPercentage.TimberPercentageAreaBrutto)
@(ExtendedProperties.TimberPercentage.TimberPercentageAreaWood)
@(ExtendedProperties.TimberPercentage.Name)


#Versions
2.11 13/09/2024 Make sure tsl always deletes itself Author: Robert Pol
Version 2.10 19-6-2024 Change the display of the ShowProfile property. Now also the beam profiles are shown in red, the outer profile is still drawn but now in yellow. Ronald van Wijngaarden
2.9 03/06/2024 Reset previous change because formatting will take first percentage, all old maps remained on the mapx of the element Author: Robert Pol
Version 2.8 8-2-2024 Get existing mapX with ExtendedData from element, when adding the new information to the ExtendedData. Ronald van Wijngaarden
Version 2.7 18-9-2023 Remove Identifier, use existing property profileName as property to check. Ronald van Wijngaarden
Version 2.6 14-9-2023 Make possible to add the tsl to elementgeneration Ronald van Wijngaarden
Version 2.5 14-9-2023 Add identifier to the tsl to give the user the ability to place multiple instances of the tsl on an element. And remove duplicates when the identifier is the same. Ronald van Wijngaarden
2.4 19/07/2023 Retrieve with cs the zoneprofilemap Author: Robert Pol
2.3 25/04/2023 Add coordsys to mapx to support transformations Author: Robert Pol
2.2 13/02/2023 Fix bug in index to subtract pline Author: Robert Pol
2.1 1/24/2023 Add text data to the TSL  EtH
Version 2.1 24.01.2023 Add text data to the TSL 
Version 2.0 10.01.2023 HSB-17068 shadow reverted to slice

1.9 22/12/2022 Add color and lineweight and woodpercentage an brutoarea
1.8 18.11.2022 HSB-17068 polylines are now purged when element construction is deleted
1.7 15/09/2022 Intersect beamprofile with elementoutline, otherwise percentage is wrong
1.6 15/06/2022 Add diminfo map and set to "E" layer
1.5 09/06/2022 Fix bug on wrong PLinemap
1.4 13/04/2022 Option to add multiple planeProfiles

























#End
#Type O
#NumBeamsReq 2
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 11
#KeyWords 
#BeginContents

/// <summary Lang=en>
/// This tsl visualizes the outline of zone 0 and calculates the volume of the timbers as a percentage of the total volume
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>
// #Versions
//2.11 13/09/2024 Make sure tsl always deletes itself Author: Robert Pol
//2.10 19-6-2024 Change the display of the ShowProfile property. Now also the beam profiles are shown in red, the outer profile is still drawn but now in yellow. Ronald van Wijngaarden
//2.9 03/06/2024 Reset previous change because formatting will take first percentage, all old maps remained on the mapx of the element Author: Robert Pol
//2.8 8-2-2024 Get existing mapX with ExtendedData from element, when adding the new information to the ExtendedData. Ronald van Wijngaarden
// 2.7 18-9-2023 Remove Identifier, use existing property profileName as property to check. Ronald van Wijngaarden
// 2.6 14-9-2023 Make possible to add the tsl to elementgeneration Ronald van Wijngaarden
//2.5 14-9-2023 Add identifier to the tsl to give the user the ability to place multiple instances of the tsl on an element. And remove duplicates when the identifier is the same. Ronald van Wijngaarden
//2.4 19/07/2023 Retrieve with cs the zoneprofilemap Author: Robert Pol
//2.3 25/04/2023 Add coordsys to mapx to support transformations Author: Robert Pol
//2.2 13/02/2023 Fix bug in index to subtract pline Author: Robert Pol
// 2.1 1/24/2023 Add text data to the TSL  EtH
// 2.0 10.01.2023 HSB-17068 shadow reverted to slice , Author Thorsten Huck
// 1.9 22/12/2022 Add color and lineweight and woodpercentage an brutoarea Author: Robert Pol
// 1.8 18.11.2022 HSB-17068 polylines are now purged when element construction is deleted , Author Thorsten Huck
//1.7 15/09/2022 Intersect beamprofile with elementoutline, otherwise percentage is wrong Author: Robert Pol
//1.6 15/06/2022 Add diminfo map and set to "E" layer Author: Robert Pol
//1.5 09/06/2022 Fix bug on wrong PLinemap Author: Robert Pol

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
String sDisabled = T("<|Disabled|>");

// some default painter definitions are expected. If not existant they will be created automatically
String sPainters[] = PainterDefinition().getAllEntryNames();
sPainters = sPainters.sorted();
sPainters.insertAt(0, sDisabled);
//End Painters//endregion 

category = T("|Filter|");
String sPainterName=T("|Beam Painter Filter|");	
PropString sPainter(nStringIndex++,sPainters, sPainterName);	
sPainter.setDescription(T("|Defines the Painter definition to filter beams|"));
sPainter.setCategory(category);	

String sProfileName=T("|Profile name(s)|");	
PropString sProfile(nStringIndex++,T("|PLINE|"), sProfileName);	
sProfile.setDescription(T("|Specify the name of the profile to be used, if empty the zone0 profile will be used, use a ; as delimeter for multiple profiles|"));
sProfile.setCategory(category);	

category = T("|Style|");
String sDimensionStyleName=T("|Dimension Style|");	
PropString sDimensionStyle(nStringIndex++, _DimStyles, sDimensionStyleName);	
sDimensionStyle.setDescription(T("|Defines the dimstyle for the text of the percentage|"));
sDimensionStyle.setCategory(category);	

String sShowPlaneProfileName =T("|Show Profile|");	
PropString sShowPlaneProfile(nStringIndex++, sNoYes, sShowPlaneProfileName);	
sShowPlaneProfile.setDescription(T("|Defines whether to show or hide the profile for the calculation|"));
sShowPlaneProfile.setCategory(category);	

String sPLineColor =T("|Pline color|");	
PropInt iColor(0, -1, sPLineColor);
iColor.setCategory(category);	

String arSZoneLayer[] = {
	"Tooling",
	"Information",
	"Zone",
	"Element"
};
char arChZoneCharacter[] = {
	'T',
	'I',
	'Z',
	'E'
};

String sTextLayerName =T("|Text Layer|");	
PropString sTextLayer(nStringIndex++, arSZoneLayer, sTextLayerName);
sTextLayer.setCategory(category);

String sBodyLayerName =T("|Body Layer|");	
PropString sBodyLayer(nStringIndex++, arSZoneLayer, sBodyLayerName);
sBodyLayer.setCategory(category);

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
}

//region mapIO: support property dialog input via map on element creation
int bHasPropertyMap = _Map.hasMap("PROPSTRING[]");
if (_bOnMapIO)
{ 
	if (bHasPropertyMap)
		setPropValuesFromMap(_Map);	
	showDialog();
	_Map = mapWithPropValues();
	return;
}
if (_bOnElementDeleted)
{
	// HSB-17068
	for (int i=_Entity.length()-1; i>=0 ; i--) 
		if (_Entity[i].bIsKindOf(EntPLine()))
			_Entity[i].dbErase();
	_Map.removeAt("PlaneProfile[]", true);
	eraseInstance();
	return;
}
else if (_bOnElementConstructed && bHasPropertyMap)
{ 
	setPropValuesFromMap(_Map);
	_Map = Map();
}	
	
//End mapIO: support property dialog input via map on element creation//endregion 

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

for (int m=0;m<_Map.length();m++)
{
	if (_Map.keyAt(m) != "DimInfo") continue;
	_Map.removeAt(m, true);
	m--;
}
// validate and declare element variables
if (_Element.length()<1)
{
	reportMessage(TN("|Element reference not found.|"));
	eraseInstance();
	return;	
}

Element element = _Element[0];
CoordSys cs = element.coordSys();
Vector3d vecX = cs.vecX();
Vector3d vecY = cs.vecY();
Vector3d vecZ = cs.vecZ();
Point3d ptOrg = cs.ptOrg();
assignToElementGroup(element,false, 0,'E');



double elementHeight = element.dBeamWidth();
Beam allBeams[] = element.beam();
Entity allBeamEntities[0];
for (int index = 0; index < allBeams.length(); index++)
{
	Beam beam = allBeams[index];
	allBeamEntities.append(beam);
}

PainterDefinition pd(sPainter);
if (pd.bIsValid())
{
	allBeamEntities = pd.filterAcceptedEntities(allBeamEntities);
}
	
Map profilesMap = _Map.getMap("PlaneProfile[]");


if (_kExecuteKey == executeKey || _bOnElementConstructed)
{
	TslInst arTsl[] = element.tslInst();
	for ( int t = 0; t < arTsl.length(); t++) {
		TslInst tsl = arTsl[t];
		
		if (tsl.scriptName() == _ThisInst.scriptName() && tsl.handle() != _ThisInst.handle())
		{
			tsl.recalcNow(T("|Delete|"));
		}
	}
	
	_Pt0 = element.zone(-1).coordSys().ptOrg();
	String zoneProfilesToAdd[] = sProfile.tokenize(";");
	Map zoneProfiles = element.subMapX("ZoneArea[]", cs);
	for (int p = 0; p < zoneProfiles.length(); p++)
	{
		Map zoneProfile = zoneProfiles.getMap(p);
		for (int m = 0; m < zoneProfile.length(); m++)
		{
			Map plineMap = zoneProfile.getMap(m);
			if (zoneProfilesToAdd.find(plineMap.getString("NAME")) == -1) continue;
			
			PLine allRings[0];
			int areOpening[0];

			for (int z=0;z<plineMap.length();z++)
			{
				if (plineMap.hasPLine(z))
				{
					allRings.append(plineMap.getPLine(z));
					areOpening.append(false);
				}
				else if (plineMap.hasMap(z))
				{
					Map openingMap = plineMap.getMap(z);
					for (int o = 0; o < openingMap.length(); o++)
					{
						if (openingMap.hasPLine(o))
						{
							allRings.append(openingMap.getPLine(o));
							areOpening.append(true);
						}
					}
				}
			}
			
			Map profileMap;
			profileMap.setString("Name", plineMap.getString("NAME"));

			
			for (int index = 0; index < allRings.length(); index++)
			{
				Map mapRing;
				PLine ring = allRings[index];
				EntPLine entPline;
				entPline.dbCreate(ring);
				entPline.setColor(iColor);
				_Entity.append(entPline);
				entPline.assignToElementGroup(element, false, 0, 'T');
				mapRing.setEntity("Ring", entPline);
				int isOpening = areOpening[index];
				mapRing.setInt("IsOpening", isOpening);
				profileMap.appendMap("Ring", mapRing);
			}
			
			profilesMap.appendMap("PlaneProfile", profileMap);
		}
		
	}
	
	if (profilesMap.length() < 1)
	{
		PlaneProfile elementZone0 = element.profNetto(0);
		if (elementZone0.area() < pointTolerance)
		{
			elementZone0 = PlaneProfile(element.plEnvelope());
		}
		Map profileMap;
		profileMap.setString("Name", "Zone0");
		PlaneProfile contour = elementZone0;
		PLine allRings[] = contour.allRings();
		int areOpening[] = contour.ringIsOpening();
		for (int index = 0; index < allRings.length(); index++)
		{
			Map mapRing;
			PLine ring = allRings[index];
			EntPLine entPline;
			entPline.dbCreate(ring);
			_Entity.append(entPline);
			entPline.assignToElementGroup(element, false, 0, 'T');
			mapRing.setEntity("Ring", entPline);
			int isOpening = areOpening[index];
			mapRing.setInt("IsOpening", isOpening);
			profileMap.appendMap("Ring", mapRing);
		}
		profilesMap.appendMap("PlaneProfile", profileMap);
	}

	_Map.setMap("PlaneProfile[]", profilesMap);
}

addRecalcTrigger(_kContext, T("|Delete|") );
if (_kExecuteKey == T("|Delete|"))
{
	for (int index = 0; index < profilesMap.length(); index++)
	{
		Map profileMap = profilesMap.getMap(index);
		for (int index = 0; index < profileMap.length(); index++)
		{
			Map mapRing = profileMap.getMap(index);
			Entity entPline = mapRing.getEntity("Ring");
			if ( ! entPline.bIsValid()) continue;
			_Entity.removeAt(_Entity.find(entPline));
			entPline.dbErase();
		}
	}
	
	Map map = element.subMapX("ExtendedProperties", cs)	;

	for(int p; p<map.length(); p++)
	{
		if(map.keyAt(p) != "TimberPercentage") continue;
		Map timberPercentageMap = map.getMap(p);
		String pLineName = timberPercentageMap.getString("Name");
		if (pLineName != sProfileName) continue;
		map.removeAt(p, true);
		break;
	}
	
	if (map.length() > 0)
	{
		element.setSubMapX("ExtendedProperties", map, cs);
	}
	else
	{
		element.removeSubMapX("ExtendedProperties");
	}
	
	for (int index = 0; index < allBeamEntities.length(); index++)
	{
		Beam beam = (Beam)allBeamEntities[index];
		Map map = beam.subMapX("ExtendedProperties")	;
		map.removeAt("TimberPercentage", true);
		if (map.length() > 0)
		{
			beam.setSubMapX("ExtendedProperties", map);
		}
		else
		{
			beam.removeSubMapX("ExtendedProperties");
		}
	}
	eraseInstance();
	return;
}

addRecalcTrigger(_kContext, T("|Add PLine|") );
if (_kExecuteKey == T("|Add PLine|"))
{
	Map profileMap;
	profileMap.setString("Name", getString(T("Specify the name for the profile")));
	Map mapRing;
	EntPLine entPline = getEntPLine();
	_Entity.append(entPline);
	entPline.assignToElementGroup(element,false, 0,'T');
	mapRing.setEntity("Ring", entPline);
	mapRing.setInt("IsOpening", false);
	profileMap.appendMap("Ring", mapRing);
	profilesMap.appendMap("PlaneProfile", profileMap);
	_Map.setMap("PlaneProfile[]", profilesMap);
}

addRecalcTrigger(_kContext, T("|Subtract PLine|") );
if (_kExecuteKey == T("|Subtract PLine|"))
{
	
	EntPLine originalPline = getEntPLine(T("|Select PLine to subtract from|"));
	EntPLine entPlineToSubtract = getEntPLine(T("|Select PLine to use as subtract|"));
	_Entity.append(entPlineToSubtract);
	entPlineToSubtract.assignToElementGroup(element,false, 0,'T');
	int indexToRemove = - 1;
	Map newProfilesMap = profilesMap;
	for (int index = 0; index < profilesMap.length(); index++)
	{
		Map profileMap = profilesMap.getMap(index);
		for (int index1 = 0; index1 < profileMap.length(); index1++)
		{
			Map mapRing = profileMap.getMap(index1);
			Entity entPline = mapRing.getEntity("Ring");
			if ( ! entPline.bIsValid()) continue;
			if (originalPline != entPline) continue;
			mapRing.setEntity("Ring", entPlineToSubtract);
			mapRing.setInt("IsOpening", true);
			profileMap.appendMap("Ring", mapRing);
			
			newProfilesMap.appendMap("PlaneProfile", profileMap);
			indexToRemove = index;
			break;
		}
	}
	
	newProfilesMap.moveLastTo(indexToRemove);
	newProfilesMap.removeAt(newProfilesMap.length() -1, true);
	_Map.setMap("PlaneProfile[]", newProfilesMap);
	
	profilesMap = newProfilesMap;
}

Map extendedPropertiesMap;
Display displayBeamProfile(iColor);		 	

for (int p = 0; p < profilesMap.length(); p++)
{
	Map dimInfoMap;
	Point3d elementCenter = element.zone(-1).coordSys().ptOrg() + vecZ * 0.5 * element.dBeamWidth();
	PlaneProfile elementOutline(CoordSys(elementCenter, vecX, vecY, vecZ ));
	PlaneProfile elementOutlineBruto(CoordSys(elementCenter, vecX, vecY, vecZ ));
	
	Plane plane(elementCenter, vecZ);
	
	Map profileMap = profilesMap.getMap(p);
	String profileName = profileMap.getString("Name");
	dimInfoMap.setString("SubType", profileName);
	
	for (int index = 0; index < profileMap.length(); index++)
	{
		Map map = profileMap.getMap(index);
		Entity entPline = map.getEntity("Ring");
		setDependencyOnEntity(entPline);
		EntPLine pline = (EntPLine)entPline;
		if ( ! pline.bIsValid()) continue;
		pline.setColor(iColor);
		PLine ring = pline.getPLine();
		int isOpening = map.getInt("IsOpening");
		
		elementOutline.joinRing(ring, isOpening);
		if (!isOpening)
		{
			elementOutlineBruto.joinRing(ring, isOpening);
		}
	}
	
	double elementArea = elementOutline.area();
	if (elementArea < pointTolerance)
	{
		continue;
	}
	
	// create plane on center of beams
	Point3d beamPoints[0];
	Beam intersectingBeams[0];
	for (int index = 0; index < allBeamEntities.length(); index++)
	{
		Beam beam = (Beam)allBeamEntities[index];
		Body beamBody = beam.realBody();
		//PlaneProfile beamProfile = beamBody.shadowProfile(plane); //HSB-17068
		PlaneProfile beamProfile = beamBody.getSlice(plane);
		beamProfile.shrink(pointTolerance);
		if ( ! beamProfile.intersectWith(elementOutline)) continue;
		intersectingBeams.append(beam);
		beamPoints.append(beam.realBody().allVertices());
	}
	
	beamPoints = Line(ptOrg, vecZ).orderPoints(beamPoints);
	if (beamPoints.length() < 2) continue;
	Point3d centerPoint = (beamPoints[0] + beamPoints[beamPoints.length() - 1]) / 2;
	centerPoint.vis();
	elementOutline.vis();
	elementOutline.transformBy(vecZ * vecZ.dotProduct(centerPoint - elementCenter));
	dimInfoMap.setPoint3dArray("Points", elementOutline.getGripVertexPoints());
	plane.transformBy(vecZ * vecZ.dotProduct(centerPoint - elementCenter));
	plane.vis(p);
	double beamArea;
	for (int index = 0; index < intersectingBeams.length(); index++)
	{
		Beam beam = intersectingBeams[index];
		Body beamBody = beam.realBody();
		PlaneProfile beamProfile = beamBody.getSlice(plane);
		beamProfile.intersectWith(elementOutline);
		Map map = beam.subMapX("ExtendedProperties");
		map.setDouble("TimberPercentageArea", beamProfile.area()/1000000);
		beam.setSubMapX("ExtendedProperties", map);
		beamArea += beamProfile.area();
		
		if (sShowPlaneProfile == T("|Yes|"))
		 { 
		 	displayBeamProfile.draw(beamProfile);
			beamProfile.vis(1);		 	
		 }		 
	}
	
	if (beamArea < pointTolerance)
	{
		continue;
	}
	double percentage = beamArea / elementArea * 100;
	
	String stringPercentage;
	stringPercentage.formatUnit(percentage, 2, 2);
	Display displayText(p);
	displayText.dimStyle(sDimensionStyle);
	displayText.elemZone(element, 0, arChZoneCharacter[arSZoneLayer.find(sTextLayer, 0)]);
	displayText.draw(stringPercentage, elementOutline.ptMid(), vecX, vecY, 0, 0);
	
	if (sShowPlaneProfile == T("|Yes|"))
	{
		displayBeamProfile.color(2);
		displayBeamProfile.elemZone(element, 0, arChZoneCharacter[arSZoneLayer.find(sBodyLayer, 0)]);
		displayBeamProfile.draw(elementOutline);
	}
	Map timberPercentageMap;
	timberPercentageMap.setDouble("TimberPercentage", percentage);
	timberPercentageMap.setDouble("TimberPercentageArea", elementArea/1000000);
	timberPercentageMap.setDouble("TimberPercentageAreaBrutto", elementOutlineBruto.area()/1000000);
	timberPercentageMap.setDouble("TimberPercentageAreaWood", beamArea/1000000);
	timberPercentageMap.setString("Name", profileName);
	extendedPropertiesMap.appendMap("TimberPercentage", timberPercentageMap);
	
	_Map.appendMap("DimInfo", dimInfoMap);
	
}

element.setSubMapX("ExtendedProperties", extendedPropertiesMap, cs);



#End
#BeginThumbnail
























#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="Make sure tsl always deletes itself" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="11" />
      <str nm="Date" vl="9/13/2024 1:30:58 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Change the display of the ShowProfile property. Now also the beam profiles are shown in red, the outer profile is still drawn but now in yellow." />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="10" />
      <str nm="Date" vl="6/19/2024 1:37:47 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Reset previous change because formatting will take first percentage, all old maps remained on the mapx of the element" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="6/3/2024 10:33:15 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Get existing mapX with ExtendedData from element, when adding the new information to the ExtendedData." />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="2/8/2024 9:42:05 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Remove Identifier, use existing property profileName as property to check." />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="9/18/2023 11:38:28 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Make possible to add the tsl to elementgeneration" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="9/14/2023 6:02:06 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add identifier to the tsl to give the user the ability to place multiple instances of the tsl on an element. And remove duplicates when the identifier is the same." />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="9/14/2023 2:05:41 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Retrieve with cs the zoneprofilemap" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="7/19/2023 11:59:19 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add coordsys to mapx to support transformations" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="4/25/2023 11:28:15 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Fix bug in index to subtract pline" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="2/13/2023 1:08:51 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add text data to the TSL " />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="1/24/2023 10:32:54 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-17068 shadow reverted to slice" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="1/10/2023 2:52:01 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add color and lineweight and woodpercentage an brutoarea" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="9" />
      <str nm="Date" vl="12/22/2022 1:48:11 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="HSB-17068 polylines are now purged when element construction is deleted" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="8" />
      <str nm="Date" vl="11/18/2022 8:43:48 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Intersect beamprofile with elementoutline, otherwise percentage is wrong" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="9/15/2022 3:08:32 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add diminfo map and set to &quot;E&quot; layer" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="6/15/2022 9:53:19 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Fix bug on wrong PLinemap" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="6/9/2022 10:02:39 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Option to add multiple planeProfiles" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="4/13/2022 2:52:46 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add custom name for timberpercentage profile" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="2/14/2022 10:51:54 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add volume to extended props of beam and element/ add char" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="12/9/2021 11:09:53 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End