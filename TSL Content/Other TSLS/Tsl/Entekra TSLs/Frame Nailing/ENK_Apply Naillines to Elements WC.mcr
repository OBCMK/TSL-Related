#Version 8
#BeginDescription
Last modified by: Robert Pol (support.nl@hsbcad.com)
24.06.2019  -  version 1.22
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 23
#KeyWords 
#BeginContents
 // constants //region
	/// <summary Lang=en>
	/// Description
	/// </summary>

	/// <insert>
	/// Specify insert
	/// </insert>

	/// <remark Lang=en>
	/// 
	/// </remark>

	/// <version  value="1.22" date="24-06-2019"></version>

	/// <history>
	/// RP - 1.00 - 10-05-2019 -  Pilot version.
	/// RP - 1.01 - 11-05-2019 -  Add option for left and right (for headers)
	/// RP - 1.02 - 11-05-2019 -  Use map instead of entitycollection for sheets because of strange behaviour...
	/// RP - 1.03 - 13-05-2019 -  Fix for the check on widths and bug on excluding beams in beampack check
	/// RP - 1.04 - 20-05-2019 -  Add option to override configurations and option to override the minimum spacing.
	/// RP - 1.05 - 20-05-2019 -  Extra check for main beam and vecY
	/// RP - 1.06 - 20-05-2019 -  Fix in left/right option
	/// RP - 1.07 - 29-05-2019 -  Make sure headers are nailed correct
	/// RP - 1.08 - 29-05-2019 -  Make sure stagger offsets are correct
	/// RP - 1.09 - 01-06-2019 -  Previous nail not working on left/ right, if a beam is on the edge of an override location, set edgetype to edge
	/// RP - 1.10 - 05-06-2019 -  Do not nail dummies, add min field nailing check, add checkpoint for outline
	/// RP - 1.11 - 14-06-2019 -  Fix minimum naillinelength, lineseg length not working in all cases. Set minimum naillinelength for segments smaller then minimum.
	/// RP - 1.12 - 17-06-2019 -  Fix minimum and maximum sheet thickness xml setup
	/// RP - 1.13 - 18-06-2019 -  Make sure y of beam and nailline are always to the sheet center, expect opposite beamedge
	/// RP - 1.14 - 18-06-2019 - And for right edge...
	/// RP - 1.15 - 19-06-2019 - Add nailtypes
	/// RP - 1.16 - 19-06-2019 - Vecy for the header will always be vy of element. Change minimum length for header bottom/top naillines to 300 mm
	/// RP - 1.17 - 20-06-2019 - Fix duplicated indexes
	/// RP - 1.18 - 20-06-2019 - Do not set shear wall values for the spacing in the _Map
	/// RP - 1.19 - 20-06-2019 - Add filter on beamcode for shear wall
	/// RP - 1.20 - 24-06-2019 - Make sure vec y for shear wall is always pointing to the center of the shear wall area.
	/// RP - 1.21 - 24-06-2019 - Use the negative vy to check the intersecting beams for edge type determination
	/// RP - 1.22 - 24-06-2019 - And do this for the second check as well
	/// </history>
	//endregion

//Units
Unit(1,"mm");
double dEps =U(.1, 0.002);
double vectorTolerance =U(.01, 0.0002);
double shrinkDistanceSheets =U(35);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String executeKey = "ManualInsert";
String sKeyPosNum = "PosNum";
String filterDefinitionTslName = "HSB_G-FilterGenBeams";

String nailConfigurationKey = "NailConfiguration";
String nailLineConfigurationKey = "NailLineConfiguration";
String nailLineConfigurationsKey = "NailLineConfiguration[]";
String beamConfigurationsKey = "BeamConfiguration[]";
String beamConfigurationKey = "BeamConfiguration";
String sheetConfigurationsKey = "SheetConfiguration[]";
String sheetConfigurationKey = "SheetConfiguration";
String edgeSpacingKey = "SpacingEdge";
String centerSpacingKey = "SpacingCenter";
String loadBearingedgeSpacingKey = "LoadBearingSpacingEdge";
String loadBearingcenterSpacingKey = "LoadBearingSpacingCenter";
String MinimumSpacingKey = "MinimumSpacing";
String minimumThicknessKey = "MinimumThickness";
String maximumThicknessKey = "MaximumThickness";
String toolIndexKey = "ToolIndex";
String nailLineColorKey = "NailLineColor";
String filterKey = "Filter";
String edgeTypeKey = "EdgeType";
String offsetKey = "Offset";
String offsetFromKey = "OffsetFrom";
String staggerKey = "Stagger";
String spacingTypeKey = "SpacingType";
String nameKey = "Name";
String materialKey = "Material";
String nailLineSpecificationKey = "NailLineSpecification";
String offsetFromBeamEndKey = "OffsetFromBeamEnd";
String isSubsequentKey = "IsSubsequent";
String centersLessThenMinimumKey = "CentersLessThenMinimum";
String minimumNailLineLengthKey = "MinimumNailLineLength";
String nailTypeKey = "NailType";

//NOTE: Always keep Other Nail Type in the 0 index
String sNailTypeSheet[0];
sNailTypeSheet.append("Other Nail Type");
sNailTypeSheet.append("DuoFast IN plastic coil nail 2.9x50mm smooth shank EGalv ITW312618");
sNailTypeSheet.append("DuoFast IN plastic coil nail 2.7x50mm ring shank EGalv ITW312586");
sNailTypeSheet.append("DuoFast IN plastic coil nail 2.7x65mm ring shank EGalv ITW312602");
sNailTypeSheet.append("DuoFast GN plastic coil nail 2.5x50mm ring shank EGalv ITW395931");
sNailTypeSheet.append("DuoFast GN plastic coil nail 2.5x65mm ring shank EGalv ITW395635");
sNailTypeSheet.append("NKT drywall screw 3.8x35mm EGalv ITW137207");
sNailTypeSheet.append("NKT drywall screw 3.8x45mm EGalv ITW136003");
sNailTypeSheet.append("NKT drywall screw 3.8x55mm EGalv ITW136280");
sNailTypeSheet.append("Haubold staple KG700 45mm ITW574942");
sNailTypeSheet.append("Haubold staple KG700 60mm ITW574946");
sNailTypeSheet.append("Paslode IM200 staple fuel pack S16 50mm ITW921371");
sNailTypeSheet.append("DuoFast staple S50 10mm Stainless ITW391330");
sNailTypeSheet.append("Paslode staple S31 10MM Stainless ITW921574");
sNailTypeSheet.append("8d Common – 0.131 x 2.5”");
sNailTypeSheet.append("10d Common – 0.148 x 3”");
sNailTypeSheet.append("10d x 2.5” – 0.148 x 2.5”");
sNailTypeSheet.append("#8 x 2.5” Quickdrive WSNTL Woodscrews – by Simpsons Strong-tie");

String sNailTypeFrame[0];
sNailTypeFrame.append("Other Nail Type");
sNailTypeFrame.append("DuoFast plastic strip nail 3.3x90mm screw shank EGalv ITW312250");
sNailTypeFrame.append("Paslode PL tape nail 3.1x90mm screw shank GalvPlus ITW141017");
sNailTypeFrame.append("Paslode PL tape nail fuel pack 3.1x90 smooth shank GalvPlus ITW141008");
	
_ThisInst.setSequenceNumber(50);
// get mapObject for naillinespec
// Load configurations
String dictionary = "hsbTSL";
String entry = "NailLineSpecification";
MapObject nailLineSpecificationDictionary(dictionary, entry);

Map nailLineSpecification = nailLineSpecificationDictionary.map();

if (nailLineSpecification.length() == 0)
{
	reportWarning(TN("|No specification available.|"));
	eraseInstance();
	return;
}

Map sheetConfigurationsMap;
Map beamConfigurationsMap;
Map nailLineConfigurationsMap;

for (int index=0;index<nailLineSpecification.length();index++) 
{ 
	if (nailLineSpecification.keyAt(index) == nailLineConfigurationsKey) 
	{
		nailLineConfigurationsMap.appendMap(nailLineConfigurationsKey, nailLineSpecification.getMap(index));
	}
	else if(nailLineSpecification.keyAt(index) == beamConfigurationsKey)
	{
		beamConfigurationsMap.appendMap(beamConfigurationsKey, nailLineSpecification.getMap(index));	
	}
	else if(nailLineSpecification.keyAt(index) == sheetConfigurationsKey)
	{
		sheetConfigurationsMap.appendMap(sheetConfigurationsKey, nailLineSpecification.getMap(index));	
	}
}

String nailLineConfigurationEntries[0];
nailLineConfigurationEntries.append("");
for (int index=0;index<nailLineConfigurationsMap.length();index++) 
{ 
	Map nailLineConfigurationMap = nailLineConfigurationsMap.getMap(index); 
	nailLineConfigurationEntries.append(nailLineConfigurationMap.getString(nameKey)); 
}

String beamConfigurationEntries[0];
beamConfigurationEntries.append("");
for (int index=0;index<beamConfigurationsMap.length();index++) 
{ 
	if ( ! beamConfigurationsMap.hasMap(index)) continue;
	Map beamConfigurationMap = beamConfigurationsMap.getMap(index); 
	for (int index2=0;index2<beamConfigurationMap.length();index2++) 
	{ 
		if ( ! beamConfigurationMap.hasMap(index2)) continue;
		Map singleBeamConfigMap = beamConfigurationMap.getMap(index2);
		String nameConfig = singleBeamConfigMap.getString(nameKey);
		beamConfigurationEntries.append(nameConfig);  
	}
}

//Props and basics
String noYes[] = {T("No"), T("Yes")};

int nValidZones[]={1,2,3,4,5,6,7,8,9,10};
int nRealZones[]={1,2,3,4,5,-1,-2,-3,-4,-5};
//Next int nInt available=51;
//Next int nString available=59;
//Next int nDouble=53;

//Frame Nailing
PropString sDimLayout(1,_DimStyles,T("Dim Style"));sDimLayout.setCategory(T("Standard Properties"));
PropString sDispRep(2, "", T("Show in Disp Rep"));sDispRep.setCategory(T("Standard Properties"));

int amountOfOverrides = 3;
PropString sBeamConfiguration1(3, beamConfigurationEntries, T("Beamconfiguration 1"));sBeamConfiguration1.setCategory(T("Override 1"));
PropString sNailLineConfiguration1(4, nailLineConfigurationEntries, T("Naillineconfiguartion 1"));sNailLineConfiguration1.setCategory(T("Override 1"));

PropString sBeamConfiguration2(5, beamConfigurationEntries, T("Beamconfiguration 2"));sBeamConfiguration2.setCategory(T("Override 2"));
PropString sNailLineConfiguration2(6, nailLineConfigurationEntries, T("Naillineconfiguartion 2"));sNailLineConfiguration2.setCategory(T("Override 2"));

PropString sBeamConfiguration3(7, beamConfigurationEntries, T("Beamconfiguration 3"));sBeamConfiguration3.setCategory(T("Override 3"));
PropString sNailLineConfiguration3(8, nailLineConfigurationEntries, T("Naillineconfiguartion 3"));sNailLineConfiguration3.setCategory(T("Override 3"));

PropString strBeamCodeFilterShearWall (11, "K",T("Filter beams with beamcode for shear wall"));strBeamCodeFilterShearWall.setCategory(T("Standard Properties"));
strBeamCodeFilterShearWall.setDescription(T("Use this filter for beams to ignore the shear wall"));
//Zone1
PropString sNailZone1(0, noYes, T("Do you want to nail Zone 1?")); sNailZone1.setCategory(T("Zone 1"));

PropDouble dSpacingEdge1(0, U(0), T("Edge Nail Spacing override")); dSpacingEdge1.setCategory(T("Zone 1"));
PropDouble dSpacingCenter1(1, U(0), T("Field Nail Spacing override"));dSpacingCenter1.setCategory(T("Zone 1"));

PropDouble dDistBeamEnd1 (2, U(0),T("Distance end beams override"));dDistBeamEnd1.setCategory(T("Zone 1"));
dDistBeamEnd1.setDescription("This value is the distance between the end of the nail line to the end of the beam");

PropDouble dMinimumSpacing1 (3, U(0),T("Minimum field spacing override"));dMinimumSpacing1.setCategory(T("Zone 1"));
dMinimumSpacing1.setDescription("When the spacing is less then this value a different configuration will be applied");

PropString strNailType1 (9, sNailTypeSheet,T("Nail Model for Zone 1"), 1);strNailType1.setCategory(T("Zone 1"));
strNailType1.setDescription(T("This is the Nail Model that will be export to the Data Base for this zone"));

PropString strCustomNailTypeZone1 (10, "**Other Type**",T("Other Nail Type Zone 1"));strCustomNailTypeZone1.setCategory(T("Zone 1"));
strCustomNailTypeZone1.setDescription(T("Please fill this value if you choose 'Other Nail Type' above"));

double dMinValidArea=U(12);
	
// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);
}

if (_bOnInsert) 
{
	if (insertCycleCount() > 1) 
	{
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" || catalogNames.find(_kExecuteKey) == -1 )
	{
		showDialog();
	}
	setCatalogFromPropValues(T("|_LastInserted|"));
	
	PrEntity ssElements(T("|Select elements|"), Element());
	if (ssElements.go()) 
	{
		Element selectedElements[] = ssElements.elementSet();
		
		String strScriptName = scriptName();
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("ManualInserted", true);

		for (int e=0;e<selectedElements.length();e++) 
		{
			Element selectedElement = selectedElements[e];
			if (!selectedElement.bIsValid())
				continue;
			
			lstEntities[0] = selectedElement;

			TslInst tslNew;
			tslNew.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}		
	}
	
	eraseInstance();
	return;
}

if (_Element.length() == 0) 
{
	reportWarning(T("|Invalid or no element selected.|"));
	eraseInstance();
	return;
}

int manualInserted = false;
if (_Map.hasInt("ManualInserted")) 
{
	manualInserted = _Map.getInt("ManualInserted");
	_Map.removeAt("ManualInserted", true);
}

// set properties from catalog
if (_bOnDbCreated && manualInserted)
{
	setPropValuesFromCatalog(T("|_LastInserted|"));
}

if( _Element.length() == 0 )
{
	reportMessage(TN("|Invalid selection|!"));
	eraseInstance();
	return;
}

Element el = (Element) _Element[0];
if (!el.bIsValid())
{
	eraseInstance();
	return;
}
// remove existing naillines
TslInst tslAll[] = el.tslInstAttached();

for (int i = 0; i < tslAll.length(); i++)
{
	if ( tslAll[i].scriptName() == scriptName() && tslAll[i].handle() != _ThisInst.handle() )
	{
		tslAll[i].dbErase();
	}
}
NailLine nlOld[] = el.nailLine();
for (int n = 0; n < nlOld.length(); n++)
{
	NailLine nl = nlOld[n];
	//if (nl.color()==nZoneIndex[z])
	nl.dbErase();
}

int nailZone1 = sNailZone1 == noYes[1];

int nZoneIndex[0];
double propSpacingsCenter[0];
double propSpacingsEdge[0];
double propEndOffsets[0];
double propMinimumSpacings[0];
String propNailTypes[0];

if (nailZone1)
{
	nZoneIndex.append(1);
	propSpacingsEdge.append(dSpacingEdge1);
	propSpacingsCenter.append(dSpacingCenter1);
	propEndOffsets.append(dDistBeamEnd1);
	propMinimumSpacings.append(dMinimumSpacing1);
	propNailTypes.append(strNailType1 != sNailTypeSheet[0] ? strNailType1 : strCustomNailTypeZone1);
}

CoordSys csEl =el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
_Pt0 = csEl.ptOrg();

Plane plnZ(el.ptOrg(), vz);

int nZone[0];

Beam bmAllTemp[] = el.beam();
Beam bmAll[0];

for (int i = 0; i < bmAllTemp.length(); i++)
{
	if (bmAllTemp[i].myZoneIndex() == 0 && ! bmAllTemp[i].bIsDummy())
	{
		bmAll.append(bmAllTemp[i]);
	}
}

int nBeamTypeToAnalize[0];
int nNailOption[0];
nBeamTypeToAnalize.append(_kKingStud);				nNailOption.append(true);
nBeamTypeToAnalize.append(_kSFSupportingBeam);	nNailOption.append(true);
nBeamTypeToAnalize.append(_kDummyBeam);			nNailOption.append(false);

//Recreate the BeamCodeString needed to nail these beamtypes
for (int i = 0; i < bmAll.length(); i++)
{
	Beam bm = bmAll[i];
	int nBeamType = bmAll[i].type();
	
	String sBeamCode = bm.beamCode();
	String sNewBeamCode;
	for (int i = 0; i < 13; i++)
	{
		String sToken;
		sToken = sBeamCode.token(i);
		sToken.trimLeft();
		sToken.trimRight();
		if (sToken != "")
		{
			sNewBeamCode += sToken;
		}
		else
		{
			if (i == 1)
			{
				String sValue = bm.material();
				sValue.trimLeft();
				sValue.trimRight();
				sValue.makeUpper();
				sNewBeamCode += sValue;
			}
			if (i == 8)
			{
				int nLoc = nBeamTypeToAnalize.find(nBeamType ,- 1);
				if (nLoc != -1)
				{
					if (nNailOption[nLoc])
						sNewBeamCode += "YES";
					else
						sNewBeamCode += "NO";
				}
				else
				{
					sNewBeamCode += "YES";
				}
				
			}
			if (i == 9)
			{
				String sValue = bm.grade();
				sValue.trimLeft();
				sValue.trimRight();
				sValue.makeUpper();
				sNewBeamCode += sValue;
			}
			if (i == 10)
			{
				String sValue = bm.information();
				sValue.trimLeft();
				sValue.trimRight();
				sValue.makeUpper();
				sNewBeamCode += sValue;
			}
			if (i == 11)
			{
				String sValue = bm.name();
				sValue.trimLeft();
				sValue.trimRight();
				sValue.makeUpper();
				sNewBeamCode += sValue;
			}
		}
		sNewBeamCode += ";";
	}
	bm.setBeamCode(sNewBeamCode);
}

Entity beamsToFilterShearWall[0];
Entity beamEntities[] = el.elementGroup().collectEntities(false, (Beam()), _kModelSpace, false);	
Map filterGenBeamsMap;
filterGenBeamsMap.setEntityArray(beamEntities, false, "GenBeams", "GenBeams", "GenBeam");
filterGenBeamsMap.setString("BeamCode[]", strBeamCodeFilterShearWall);
filterGenBeamsMap.setInt("Exclude", false);
TslInst().callMapIO("HSB_G-FilterGenBeams", "", filterGenBeamsMap);
beamsToFilterShearWall.append(filterGenBeamsMap.getEntityArray("GenBeams", "GenBeams", "GenBeam"));

Beam arBm[] = NailLine().removeGenBeamsWithNoNailingBeamCode(bmAll);

PlaneProfile ppOverwriteNailing[0];
double dOverwriteField[0];
double dOverwritePerimeter[0];
int nOverwriteZone[0];

for (int i = 0; i < tslAll.length(); i++)
{
	if ( ! tslAll[i].bIsValid()) continue;
	Map mapTSL = tslAll[i].map();
	if (mapTSL.hasMap("NailingOverwrite"))
	{
		Map mpThisInstance = mapTSL.getMap("NailingOverwrite");
		Point3d ptStart = mpThisInstance.getPoint3d("Start");
		ptStart.transformBy(-vy * U(10000, 400));
		Point3d ptEnd = mpThisInstance.getPoint3d("End");
		ptEnd.transformBy(vy * U(10000, 400));
		LineSeg lsThisSection(ptStart, ptEnd);
		
		PLine plnThisSection(vz);
		plnThisSection.createRectangle(lsThisSection, vx, vy);
		
		PlaneProfile ppThisOverwrite(plnZ);
		ppThisOverwrite.joinRing(plnThisSection, false);
		
		ppOverwriteNailing.append(ppThisOverwrite);
		dOverwriteField.append(mpThisInstance.getDouble("Intermediate"));
		dOverwritePerimeter.append(mpThisInstance.getDouble("Perimeter"));
		nOverwriteZone.append(mpThisInstance.getInt("Zone"));
		setDependencyOnEntity(tslAll[i]);
		_Entity.append(tslAll[i]);
	}
}

//loop Zones
Map mpNailInfo;
int nExpZone[0];
double dExpCenter[0];
double dExpEdge[0];
Point3d allStartPoints[0];
Point3d allEndPoints[0];

String beamOverrides[0];
String naillineOverrides[0];

for (int index=0;index<amountOfOverrides;index++) 
{ 
	String beamOverride;
	String naillineOverride;
	if (index == 0)
	{
		beamOverride = sBeamConfiguration1; 
		naillineOverride = sNailLineConfiguration1;
	}
	else if (index == 1)
	{
		beamOverride = sBeamConfiguration2; 
		naillineOverride = sNailLineConfiguration2;		
	}
	else if (index == 2)
	{
		beamOverride = sBeamConfiguration3; 
		naillineOverride = sNailLineConfiguration3;			
	}
	if (beamOverride == "" || naillineOverride == "") continue;
	
	beamOverrides.append(beamOverride);
	naillineOverrides.append(naillineOverride); 
}


for (int z = 0; z < nZoneIndex.length(); z++)
{
	int nOverwriteLocations[0];
	for (int o = 0; o < nOverwriteZone.length(); o++)
	{
		if (nOverwriteZone[o] == nZoneIndex[z])
		{
			nOverwriteLocations.append(o);
		}
	}
	
	int nThisCurrectZone = nZoneIndex[z];
	
	ElemZone elzone = el.zone(nZoneIndex[z]);
	PlaneProfile zoneProfile = el.profNetto(nZoneIndex[z]);
	CoordSys cs = elzone.coordSys();
	Plane zonePlane(cs.ptOrg(), cs.vecZ());
	
	GenBeam arSh[] = el.genBeam(nZoneIndex[z]);
	arSh = NailLine().removeGenBeamsWithNoNailingBeamCode(arSh);

	if (arSh.length() <= 0) continue;
	
	Beam bmContactThisSide[0];
	
	for (int j = 0; j < arBm.length(); j++)
	{
		PlaneProfile ppThisBeam = arBm[j].envelopeBody().extractContactFaceInPlane(zonePlane, U(2, 0.05));//
		if (ppThisBeam.area() > U(1, 0.03) * U(1, 0.03))
		{
			bmContactThisSide.append(arBm[j]);
		}
	}
	Beam beamsToProcess[0];
	beamsToProcess.append(bmContactThisSide);
	EntityCollection arBeamPacks[0]; 
	Map beamPackmaps;
	//Packs calculated
	
	for (int index=0;index<beamConfigurationsMap.length();index++) 
	{ 
		Map beamConfiguration = beamConfigurationsMap.getMap(index); 
		String filter = beamConfiguration.getString(filterKey); 
		
		Entity elementGenBeamEntities[0];
		for (int e=0;e<beamsToProcess.length();e++) 
		{ 
			Entity beamEntity = (Entity)beamsToProcess[e]; 
			elementGenBeamEntities.append(beamEntity); 
		}

		Map filterGenBeamsMap;
		filterGenBeamsMap.setEntityArray(elementGenBeamEntities, false, "GenBeams", "GenBeams", "GenBeam");
		int successfullyFiltered = TslInst().callMapIO(filterDefinitionTslName, filter, filterGenBeamsMap);
		if ( ! successfullyFiltered)
		{
			reportWarning(T("|GenBeams could not be filtered!|") + TN("|Make sure that the tsl| ") + filterDefinitionTslName + T(" |is loaded in the drawing|."));
			eraseInstance();
			return;
		}
		
		Entity filteredGenBeamEntities[] = filterGenBeamsMap.getEntityArray("GenBeams", "GenBeams", "GenBeam");
		
		if (filteredGenBeamEntities.length() < 1) continue;
			
		Beam beamsToCreatePacks[0];
		//Create the pack from the filter
		for (int b = 0; b < filteredGenBeamEntities.length(); b++)
		{
			Beam beam = (Beam)filteredGenBeamEntities[b];
			beamsToProcess.removeAt(beamsToProcess.find(beam));
			beamsToCreatePacks.append(beam);
		}
		Beam usedBeams[0];
		for (int i = 0; i < arSh.length(); i++)
		{
			Sheet sh = (Sheet)arSh[i];
			
			PlaneProfile ppThisSheet(cs);
			ppThisSheet = sh.profShape();
			ppThisSheet.shrink(dEps);
			String arStrDiffer[0];
			Beam beamsForThisSheet[0];

			for (int bp=0;bp<beamsToCreatePacks.length();bp++) 
			{ 
				Beam bmToCheck = beamsToCreatePacks[bp]; 
				if (usedBeams.find(bmToCheck) != -1) continue;
				PlaneProfile ppThisBeam = bmToCheck.envelopeBody().extractContactFaceInPlane(zonePlane, U(2, 0.05));//extractContactFaceInPlane(zonePlane, U(2, 0.05));
				ppThisBeam.shrink(dEps);
				
				if (!ppThisBeam.intersectWith(ppThisSheet)) continue;
//				Vector3d vxBm = bmToCheck.vecX();
//				if (vxBm.dotProduct(vx + vy) < 0)
//				{
//					vxBm = - vxBm;
//				}
//				arStrDiffer.append(vxBm);
				beamsForThisSheet.append(bmToCheck);
				usedBeams.append(bmToCheck);
				
			}
			
			if (beamsForThisSheet.length() < 1) continue;
			EntityCollection thisConfigBeamPacks[] = Beam().composeBeamPacks(beamsForThisSheet,arStrDiffer);
			arBeamPacks.append(thisConfigBeamPacks);
			for (int p = 0; p < thisConfigBeamPacks.length(); p++)
			{
				beamPackmaps.appendMap(beamConfigurationsKey ,beamConfiguration);	
			}
			
		}
		
	}
	
	// create sheetpack for each beampack
	Map arSheetPack;
	PlaneProfile sheetPackProfiles[0];
	for (int p = 0; p < arBeamPacks.length(); p++)
	{
		EntityCollection beamPack = arBeamPacks[p];
		Beam beamsInPack[] = beamPack.beam();
		Map sheetCollectionThisBeamPack;
		Entity sheetsInThisBeamPack[0];
		PlaneProfile sheetPackProfile(cs);
		for (int b = 0; b < beamsInPack.length(); b++)
		{
			Beam beamInPack = beamsInPack[b];
			PlaneProfile ppThisBeam = beamInPack.envelopeBody().extractContactFaceInPlane(zonePlane, U(2, 0.05));//extractContactFaceInPlane(zonePlane, U(2, 0.05));
			ppThisBeam.shrink(dEps);
			for (int i = 0; i < arSh.length(); i++)
			{
				Sheet sh = (Sheet)arSh[i];
				PlaneProfile ppThisSheet = sh.profShape();
				if (sheetsInThisBeamPack.find(sh) != -1 || ! ppThisSheet.intersectWith(ppThisBeam)) continue;
				
				PlaneProfile ppNewThisSheet = sh.profShape();
				ppNewThisSheet.shrink(-U(5, 0.19));
				sheetPackProfile.unionWith(ppNewThisSheet);
				sheetCollectionThisBeamPack.appendEntity("Sheet", sh);
			}
		}
		sheetPackProfile.shrink(U(5, 0.19));
		sheetPackProfiles.append(sheetPackProfile);
		arSheetPack.appendMap("SheetPack", sheetCollectionThisBeamPack);
	}
	
	// create beampack per sheetpack
	Map beamPacksPerSheetPack;
	for (int i = 0; i < sheetPackProfiles.length(); i++)
	{
		PlaneProfile sheetPackProfile = sheetPackProfiles[i];
		sheetPackProfile.shrink(dEps);
		Map beamPackPerSheetPack;
		Entity beamsForThisPack[0];
		for (int bc=0;bc<bmContactThisSide.length();bc++) 
		{ 
			Beam beamContact = bmContactThisSide[bc]; 
			PlaneProfile ppThisBeam = beamContact.envelopeBody().extractContactFaceInPlane(zonePlane, U(2, 0.05));//extractContactFaceInPlane(zonePlane, U(2, 0.05));
			
			if (!ppThisBeam.intersectWith(sheetPackProfile)) continue;
			
			beamPackPerSheetPack.appendEntity("Beam", beamContact);
		}
		beamPacksPerSheetPack.appendMap("BeamPack", beamPackPerSheetPack);
	}
		
	// determine main beam and edgestypes, vectors etc
	Beam mainBeams[0];
	Vector3d vecYs[0];
	Vector3d vecXs[0];
	double beamWidths[0];
	int edgeTypes[0];
	for (int p = 0; p < arBeamPacks.length(); p++)
	{
		EntityCollection beamPack = arBeamPacks[p];
		Beam beamsInPack[] = beamPack.beam();
		PlaneProfile sheetPackProfile = sheetPackProfiles[p];
		for (int b = 0; b < beamsInPack.length(); b++)
		{
			Beam beamInPack = beamsInPack[b];
			Vector3d vxBm = beamInPack.vecX();
			if (vxBm.dotProduct(vx + vy) < 0)
			{
				vxBm = - vxBm;
			}
			Vector3d vyBm = vxBm.crossProduct(cs.vecZ());
			vyBm.normalize();
			double dBmWidth = beamInPack.dD(vyBm);
			Point3d ptCen = beamInPack.ptCen();
			Point3d ptLeft = ptCen - vyBm * beamInPack.dD(vyBm) * 0.4;
			Point3d ptRight = ptCen + vyBm * beamInPack.dD(vyBm) * 0.4;
			Point3d ptCenSheets = sheetPackProfile.extentInDir(vyBm).ptMid();
			
			int isMainBeam = false;
			int mainBeamSet = false;
			int offsetSet = false;
			int edgeType; // if not a joint or edge it is center(0)
			
			if (beamsInPack.length() == 1)
			{
				isMainBeam = true;
				mainBeamSet = true;
			}	
			
			for (int r = 0; r < nOverwriteLocations.length(); r++)
			{
				PlaneProfile overrideArea = ppOverwriteNailing[r];
				if (overrideArea.pointInProfile(ptCen) != _kPointInProfile) continue;
				PlaneProfile shrinkedOverrideArea = overrideArea;
				shrinkedOverrideArea.shrink(dBmWidth);
				shrinkedOverrideArea.vis(r);
				if (shrinkedOverrideArea.pointInProfile(ptCen) == _kPointInProfile) continue;
				
				edgeType = 1; // 0= center 1=edge 2=joint
				isMainBeam = true;
				mainBeamSet = true;
				offsetSet = true;
				ptCenSheets = overrideArea.extentInDir(vyBm).ptMid();
				break;
			}
			
			vyBm.vis(ptCen);
			
			// make sure vyBm is always pointing to the center of the shear wall area/ sheet center
			if (vyBm.dotProduct(ptCenSheets - ptLeft) < 0 && vyBm.dotProduct(ptCenSheets - ptRight) < 0 && abs(vyBm.dotProduct(vx)) > vectorTolerance)
			{
				vyBm *= -1;
			}
			else if (vyBm.dotProduct(vx + vy) < 0 && vyBm.dotProduct(ptCenSheets - ptLeft) < 0 && vyBm.dotProduct(ptCenSheets - ptRight) < 0)
			{
				vyBm *= -1;
			}
			
			// determine if edge
			Beam copyOfBeamsPerSheetPack[0];
			Map beamPackThisSheet = beamPacksPerSheetPack.getMap(p);
			for (int mbp=0;mbp<beamPackThisSheet.length();mbp++) 
			{ 
				Entity ent = beamPackThisSheet.getEntity(mbp); 
				Beam bm = (Beam)ent;
				copyOfBeamsPerSheetPack.append(bm);
			}
			
			copyOfBeamsPerSheetPack.removeAt(copyOfBeamsPerSheetPack.find(beamInPack));
			Beam intersectingBeams[] = Beam().filterBeamsHalfLineIntersectSort(copyOfBeamsPerSheetPack, ptCen, - vyBm);	
			if (intersectingBeams.length() == 0)
			{
				edgeType = 1; // 0= center 1=edge 2=joint
				isMainBeam = true;
				mainBeamSet = true;
				offsetSet = true;
			}
			
			if ( ! offsetSet)
			{
				// determine if joint
				Map sheetPack = arSheetPack.getMap(p);
				for (int i = 0; i < sheetPack.length(); i++)
				{
					Entity ent = sheetPack.getEntity(i);
					Sheet sh = (Sheet)ent;
					
					PlaneProfile ppThisSheet = sh.profShape();
					
					ppThisSheet.shrink(dEps);
					PlaneProfile ppThisBeam = beamInPack.envelopeBody().extractContactFaceInPlane(zonePlane, U(2, 0.05));//extractContactFaceInPlane(zonePlane, U(2, 0.05));
					PlaneProfile copyPpThisBeam = ppThisBeam;
					
					if (!copyPpThisBeam.intersectWith(ppThisSheet)) continue;
					
					ppThisSheet.shrink(dBmWidth);
					ppThisBeam.intersectWith(ppThisSheet);
					
					if (ppThisBeam.intersectWith(ppThisSheet)) continue;
					
					edgeType = 2; //0 = center 1 = edge 2 = joint
					isMainBeam = true;
					mainBeamSet = true;
					offsetSet = true;
					break;
				}
			}
			Beam copyOfBeamsInPack[0];
			copyOfBeamsInPack.append(beamsInPack);
			copyOfBeamsInPack.removeAt(copyOfBeamsInPack.find(beamInPack));
			Beam intersectingBeamsBeamPack[] = Beam().filterBeamsHalfLineIntersectSort(copyOfBeamsInPack, ptCen, - vyBm);
			if (intersectingBeamsBeamPack.length() == 0)
			{
				isMainBeam = true;
				mainBeamSet = true;	
			}
			
			if (!mainBeamSet && b  == beamsInPack.length() -1)
			{
				isMainBeam = true;
			}
			
			if ( ! isMainBeam) continue;
			
			vecXs.append(vxBm);
			vecYs.append(vyBm);
			
			edgeTypes.append(edgeType);
			mainBeams.append(beamInPack);
			beamWidths.append(dBmWidth);
			
			break;
		}
	}
	
	for (int p = 0; p < arBeamPacks.length(); p++)
	{
		EntityCollection beamPack = arBeamPacks[p];
		Beam beamsInPack[] = beamPack.beam();
		
		for (int b = 0; b < beamsInPack.length(); b++)
		{
			Beam beamInPack = beamsInPack[b];
			
			PlaneProfile ppThisBeam = beamInPack.envelopeBody().extractContactFaceInPlane(zonePlane, U(2, 0.05));//extractContactFaceInPlane(zonePlane, U(2, 0.05));
			Map sheetPack = arSheetPack.getMap(p);
			//Sheet sheetsInPack[] = sheetPack.sheet();
			for (int s = 0; s < sheetPack.length(); s++)
			{
				Entity ent = sheetPack.getEntity(s);
				Sheet sh = (Sheet)ent;
				PlaneProfile ppNoValidArea(zonePlane);
				PlaneProfile ppSh = sh.profShape();
				PlaneProfile shrinkedPPSheet = ppSh;
				shrinkedPPSheet.shrink(dEps);
				ppSh.shrink(dEps);
				Point3d sheetCenter = sh.ptCen();
				
				if (!ppSh.intersectWith(ppThisBeam)) continue;
				
				ppSh.shrink(-dEps);
				double edgeNailingSpacing;
				double fieldNailingSpacing;
				double MinimumSpacing;
				double offsetFromBeamEnd;
				double minimumNailLineLength;
				String nailType;
				int toolIndex;
				
				int nHasOverwrite = false;
				int nOverwriteIndex = - 1;
				
				for (int r = 0; r < nOverwriteLocations.length(); r++)
				{
					PlaneProfile ppCopyOfThisValidArea = ppSh;
					
					if (!ppCopyOfThisValidArea.intersectWith(ppOverwriteNailing[r])) continue;
					
					nHasOverwrite = true;
					nOverwriteIndex = nOverwriteLocations[r];
					break;
				}
				
				for (int index = 0; index < sheetConfigurationsMap.length(); index++)
				{
					if ( ! sheetConfigurationsMap.hasMap(index)) continue;
					Map sheetConfiguration = sheetConfigurationsMap.getMap(index);
					
					String filter = sheetConfiguration.getString(filterKey);
					
					Entity sheetEntities[0];
					sheetEntities.append((Entity)sh);
					
					Map filterGenBeamsMap;
					filterGenBeamsMap.setEntityArray(sheetEntities, false, "GenBeams", "GenBeams", "GenBeam");
					int successfullyFiltered = TslInst().callMapIO(filterDefinitionTslName, filter, filterGenBeamsMap);
					if ( ! successfullyFiltered)
					{
						reportWarning(T("|GenBeams could not be filtered!|") + TN("|Make sure that the tsl| ") + filterDefinitionTslName + T(" |is loaded in the drawing|."));
						eraseInstance();
						return;
					}
					
					Entity filteredSheetEntities[] = filterGenBeamsMap.getEntityArray("GenBeams", "GenBeams", "GenBeam");
					
					if (filteredSheetEntities.length() < 1) continue;
									
					for (int sc = 0; sc < sheetConfiguration.length(); sc++)
					{
						if ( ! sheetConfiguration.hasMap(sc)) continue;
						Map sheetConfig = sheetConfiguration.getMap(sc);
						double minimumThickness = sheetConfig.getDouble(minimumThicknessKey);
						double maximumThickness = sheetConfig.getDouble(maximumThicknessKey);
						double sheetThickness = sh.dH();
						if (maximumThickness > 0)
						{
							if (sheetThickness < minimumThickness || sheetThickness > maximumThickness) continue;
						}
						
						if (beamsToFilterShearWall.find(beamInPack) != -1)
						{
							nHasOverwrite = false;
						}
						edgeNailingSpacing = sheetConfig.getDouble(edgeSpacingKey);
						if (propSpacingsEdge[z] > 0)
						{
							edgeNailingSpacing = propSpacingsEdge[z];
						}
						mpNailInfo.setDouble("dPerimeter" + nZoneIndex[z], edgeNailingSpacing);
						
						if (nHasOverwrite)
						{
							edgeNailingSpacing = dOverwritePerimeter[nOverwriteIndex];
						}
						
						fieldNailingSpacing = sheetConfig.getDouble(centerSpacingKey);
						if (propSpacingsCenter[z] > 0)
						{
							fieldNailingSpacing = propSpacingsCenter[z];
						}
						mpNailInfo.setDouble("dIntermediate" + nZoneIndex[z], fieldNailingSpacing);
						
						if (nHasOverwrite)
						{
							fieldNailingSpacing = dOverwriteField[nOverwriteIndex];
						}
						
						MinimumSpacing = sheetConfig.getDouble(MinimumSpacingKey);
						if (propMinimumSpacings[z] > 0)
						{
							MinimumSpacing = propMinimumSpacings[z];
						}
						
						offsetFromBeamEnd = sheetConfig.getDouble(offsetFromBeamEndKey);
						if (propEndOffsets[z] > 0)
						{
							offsetFromBeamEnd = propEndOffsets[z];
						}
						
						nailType = sheetConfig.getString(nailTypeKey).length() > 0 ? sheetConfig.getString(nailTypeKey) : T("|No Type|");
						if (propNailTypes[z].length() > 0)
						{
							nailType = propNailTypes[z];
						}
						mpNailInfo.setString("sNailType" + nZoneIndex[z], nailType);
						
						toolIndex = sheetConfig.getInt(toolIndexKey);
						minimumNailLineLength = sheetConfig.getDouble(minimumNailLineLengthKey);
						
						mpNailInfo.setInt("nZone" + nZoneIndex[z], nZoneIndex[z]);
						break;
					}
				}
				
				int nBeamType = beamInPack.type();
				String beamCodeTest = beamInPack.beamCode();
				Vector3d vxBm = vecXs[p];
				Vector3d vyBm = vecYs[p];
				if (vyBm.dotProduct(shrinkedPPSheet.extentInDir(vxBm).ptMid() - ppSh.extentInDir(vxBm).ptMid()) < 0)
				{
					vyBm *= -1;
				}
				if (nBeamType == _kHeader)
				{
					vyBm = vy;
				}
				
				double dBmWidth = beamWidths[p];
				int edgeType = edgeTypes[p];
				if (nHasOverwrite && edgeType == 1)
				{
					vyBm = vecYs[p];	
				}
				int isSubsequent = beamInPack != mainBeams[p];
				int centersLessThenMinimum = (fieldNailingSpacing < MinimumSpacing || edgeNailingSpacing < MinimumSpacing);
				Map beamConfigurationMap = beamPackmaps.getMap(p);
				double thisBeamWidth = beamInPack.dD(vyBm);
				Point3d beamCenter = beamInPack.ptCen();
				Point3d beamEdgePoint = beamCenter + vyBm * thisBeamWidth * 0.5;
				Point3d beamOppositeEdgePoint = beamCenter - vyBm * thisBeamWidth * 0.5;
				Point3d sheetEdgePoint = ppSh.extentInDir(vyBm).ptStart();
				vyBm.vis(sheetEdgePoint);
				
				beamEdgePoint = beamCenter - vyBm * thisBeamWidth * 0.5;
				beamOppositeEdgePoint = beamCenter + vyBm * thisBeamWidth * 0.5;


				String nailConfiguration = "Default";
				
				for (int mp = 0; mp < beamConfigurationMap.length(); mp++)
				{
					if ( ! beamConfigurationMap.hasMap(mp)) continue;
					Map map = beamConfigurationMap.getMap(mp);
					double minimumThickness = map.getDouble(minimumThicknessKey);
					double maximumThickness = map.getDouble(maximumThicknessKey);
														
					if (maximumThickness > 0)
					{
						if (dBmWidth < minimumThickness || dBmWidth > maximumThickness) continue;
					}
					
					int mappedEdgeType = map.getInt(edgeTypeKey);
					
					if (mappedEdgeType != edgeType) continue;
					
					int mappedIsSubsequent = map.getInt(isSubsequentKey);
					
					if (mappedIsSubsequent != isSubsequent) continue;
					
					int mappedCentersLessThenMinimum = map.getInt(centersLessThenMinimumKey);
					
					if (mappedCentersLessThenMinimum != centersLessThenMinimum) continue;
					
					nailConfiguration = map.getString(nailLineConfigurationKey);
					
					String configName = map.getString(nameKey);
					if (beamOverrides.find(configName) != -1)
					{
						nailConfiguration = naillineOverrides[beamOverrides.find(configName)];
					}
					
					break;
					
				}
				
				PlaneProfile lineSegProfiles[0];
				PlaneProfile pp;
				lineSegProfiles.append(pp);
				for (int nc = 0; nc < nailLineConfigurationsMap.length(); nc++)
				{
					if ( ! nailLineConfigurationsMap.hasMap(nc)) continue;
					Map nailLineConfigurationMap = nailLineConfigurationsMap.getMap(nc);
					String name = nailLineConfigurationMap.getString(nameKey);
					
					if (name != nailConfiguration) continue;
					
					Point3d previousNailPoint;
					Vector3d previousVectorX;
					Vector3d previousVectorY;
					double previousOffset;
					int staggerIndex = - 1;
					for (int c = 0; c < nailLineConfigurationMap.length(); c++)
					{
						if ( ! nailLineConfigurationMap.hasMap(c)) continue;
						Map nailConfigMap = nailLineConfigurationMap.getMap(c);
						int nailLineColor = nailConfigMap.getInt(nailLineColorKey);
						int offsetFrom = nailConfigMap.getInt(offsetFromKey); //0 = beamedge 1 = center 2 = previous 3 = opposite beamedge 4 = sheetedge 5 = combined center 6 = right 7 = left
						int spacingType = nailConfigMap.getInt(spacingTypeKey); //0 = field 1 = edge
						int stagger = nailConfigMap.getInt(staggerKey);
						int toolIndexBeam = toolIndex;
						if (nailConfigMap.getInt(toolIndexKey) > 0)
						{
							toolIndexBeam = nailConfigMap.getInt(toolIndexKey);
						}
						double offset = nailConfigMap.getDouble(offsetKey);
						
						double spacing = fieldNailingSpacing;
						
						if (spacingType == 1)
						{
							spacing = edgeNailingSpacing;
						}
						
						int staggerNailline = false;
						if (stagger > 0)
						{
							staggerNailline = true;
							if (staggerIndex == stagger)
							{
								staggerNailline = 2;
							}
						}
						staggerIndex = stagger;
						
						Vector3d vxNailLine = vxBm;
						Vector3d vyNailLine = vyBm;
						
						
						Point3d nailLinePoint;
						if (offsetFrom == 0) //beamedge
						{
							nailLinePoint = beamEdgePoint;
						}
						else if (offsetFrom == 1) //beamcenter
						{
							nailLinePoint = beamCenter;
						}
						else if (offsetFrom == 2) //previous nail
						{
							nailLinePoint = previousNailPoint;
							vxNailLine = previousVectorX;
							vyNailLine = previousVectorY;
						}
						else if (offsetFrom == 3) //opposite beamedge
						{
							nailLinePoint = beamOppositeEdgePoint;
							vyNailLine *= -1;
						}
						else if (offsetFrom == 4) //sheetedge
						{
							nailLinePoint = sheetEdgePoint;
						}
						else if (offsetFrom == 5) // combined center
						{
							nailLinePoint = ppSh.extentInDir(vyBm).ptMid();
						}
						else if (offsetFrom == 6) // right
						{
							vxNailLine = vxBm.crossProduct(cs.vecZ());
							vyNailLine = -vxBm;
							LineSeg extremes = ppSh.extentInDir(vxNailLine);
							nailLinePoint = extremes.ptEnd();
							
						}
						else if (offsetFrom == 7) // left
						{
							vxNailLine = vxBm.crossProduct(cs.vecZ());
							vyNailLine = vxBm;
							LineSeg extremes = ppSh.extentInDir(vxNailLine);
							nailLinePoint = extremes.ptStart();

						}
						
						LineSeg minMaxNailLine = ppSh.extentInDir(vxNailLine);
						Point3d startNailLine = minMaxNailLine.ptStart();
						Point3d endNailLine = minMaxNailLine.ptEnd();
//						shrinkedPPSheet.extentInDir(vxNailLine).ptMid().vis(4);

						nailLinePoint += vyNailLine * offset;


						// determine sheet edge by shrinking it with the naillineoffset
						PlaneProfile shrinkedPPSheetThisBeam = shrinkedPPSheet;
						previousOffset += abs(offset);
						
						if (offsetFrom == 2)
						{
							shrinkedPPSheetThisBeam.shrink(abs(previousOffset) - dEps);
							previousOffset = 0;
							
						}
						else
						{
							shrinkedPPSheetThisBeam.shrink(abs(offset) - dEps);
						}
						

						startNailLine += vyNailLine * vyNailLine.dotProduct(nailLinePoint - startNailLine);
						endNailLine += vyNailLine * vyNailLine.dotProduct(nailLinePoint - endNailLine);
						LineSeg segmentToSplit(startNailLine, endNailLine);

						// do not add nails when the header nails are not on the sheet edge, exept when it has the lengtgh of more then 600 mm
						Point3d testIfOnSheetEdge = nailLinePoint + vxNailLine * vxNailLine.dotProduct(ppSh.extentInDir(vyBm).ptMid() - nailLinePoint);
						testIfOnSheetEdge.vis();
						shrinkedPPSheetThisBeam.vis(1);
//						int test = shrinkedPPSheetThisBeam.pointInProfile(testIfOnSheetEdge);
						if (nBeamType == _kHeader && shrinkedPPSheetThisBeam.pointInProfile(testIfOnSheetEdge) == _kPointInProfile && segmentToSplit.length() < U(300))
						{
							previousOffset = 0;
							continue;
						}
						previousNailPoint = nailLinePoint;
						previousVectorX = vxNailLine;
						previousVectorY = vyNailLine;
						LineSeg insideSegments[] = ppSh.splitSegments(segmentToSplit, true);
//						ppSh.vis(3);
//						segmentToSplit.vis(1);
						for (int ls = 0; ls < insideSegments.length(); ls++)
						{
							LineSeg lineSeg = insideSegments[ls];
							
							Point3d startThisNailLine = lineSeg.ptStart();
							Point3d endThisNailLine = lineSeg.ptEnd();
							if (abs(vxNailLine.dotProduct(startThisNailLine - endThisNailLine)) < 2 * minimumNailLineLength + dEps) continue;
							startThisNailLine += vxNailLine * offsetFromBeamEnd;
							endThisNailLine -= vxNailLine * offsetFromBeamEnd;
							startNailLine.vis(1);
							endNailLine.vis(2);
							vxNailLine.vis(startNailLine);
							int spacingMultiplier = 1;
							if (staggerNailline > 0)
							{
								spacingMultiplier = 2;

								if (staggerNailline > 1)
								{
									Point3d midPoint = (startThisNailLine + endThisNailLine) / 2;
									if (abs(vxNailLine.dotProduct(midPoint - startThisNailLine)) > spacing)
									{
										startThisNailLine += vxNailLine * spacing;
									}
									if (abs(vxNailLine.dotProduct(midPoint - endThisNailLine)) > spacing)
									{
										endThisNailLine -= vxNailLine * spacing;
									}
									else
									{
										startThisNailLine = midPoint - vxNailLine * 0.5 * minimumNailLineLength;
										endThisNailLine = midPoint + vxNailLine * 0.5 * minimumNailLineLength;	
									}
								}
							}
							
							if (allStartPoints.find(startThisNailLine) != -1 && allEndPoints.find(endThisNailLine) != -1) continue;

							LineSeg nailLineSeg(startThisNailLine, endThisNailLine);
							Vector3d nailLineVector(endThisNailLine - startThisNailLine);
							double LinesegLength = nailLineVector.length();

							if (LinesegLength < minimumNailLineLength + dEps)
							{
								Point3d midPoint = (endThisNailLine + startThisNailLine) / 2;
								startThisNailLine = midPoint - vxNailLine * 0.5 * minimumNailLineLength;
								endThisNailLine = midPoint + vxNailLine * 0.5 * minimumNailLineLength;
							}
								
							// add the nailing line to the database
							ElemNail enl(nZoneIndex[z], startThisNailLine, endThisNailLine, spacing * spacingMultiplier, toolIndexBeam);
							NailLine nl; nl.dbCreate(el, enl);
							nl.setColor(nailLineColor); //set color of Nailing line
							allStartPoints.append(startThisNailLine);
							allEndPoints.append(endThisNailLine);
							PlaneProfile rectangle;
							LineSeg rectangleSegment(startThisNailLine + vyNailLine * U(0.1) - vxNailLine * U(0.1), endThisNailLine - vyNailLine * U(0.1) + vxNailLine * U(0.1));
							rectangle.createRectangle(rectangleSegment, vxNailLine, vyNailLine);
							ppSh.subtractProfile(rectangle);
							
						}
						
					}
					
				}	
			}
		}
	}
}		//End Loop for Nail Multiple Zones

if (mpNailInfo.length()>1)
{
	_Map.setMap("NailingInfo", mpNailInfo);
}

Point3d ptDraw = _Pt0;
Display dspl (-1);
dspl.dimStyle(sDimLayout);

if (sDispRep!="")
	dspl.showInDispRep(sDispRep);

PLine pl1(_XW);
PLine pl2(_YW);
PLine pl3(_ZW);
pl1.addVertex(ptDraw+_ZW*U(1,0.03));
pl1.addVertex(ptDraw-_ZW*U(1,0.03));
pl2.addVertex(ptDraw-_XW*U(1,0.03));
pl2.addVertex(ptDraw+_XW*U(1,0.03));
pl3.addVertex(ptDraw-_YW*U(1,0.03));
pl3.addVertex(ptDraw+_YW*U(1,0.03));

dspl.draw(pl1);
dspl.draw(pl2);
dspl.draw(pl3);

assignToElementGroup(_Element[0], TRUE, 0, 'E');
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
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End