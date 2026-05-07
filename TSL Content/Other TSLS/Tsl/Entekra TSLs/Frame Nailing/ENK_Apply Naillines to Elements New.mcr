#Version 8
#BeginDescription
Last modified by: Mick Kelly (mick.kelly@entekra.com)
1.32 16/01/2023 Sheets not being nailed should participate in the overall calculation Author: Robert Pol

Date 17.06.2021 Version 1.31 

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 32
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

	/// <version  value="1.29" date="21-01-2021"></version>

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
	/// RP - 1.23 - 13-05-2020 - Add extra staggering for sheetjoint nailing (because of Weinmann tilting)
	/// RP - 1.24 - 20-05-2020 - Support extra lengthoffsets and position from xml
	/// RP - 1.25 - 02-06-2020 - Support multiple toolindex overrides per sheetconfiguration in xml
	/// RP - 1.26 - 10-12-2020 - Change to default beamcodes
	/// RP - 1.27 - 21-01-2021 - Extend nail in topplate to meet min nailspacing requirement
	/// RP - 1.28 - 21-01-2021 - Also do the extension for headers and make sure it is only done at topplate
	/// RP - 1.29 - 21-01-2021 - Make sure naillines from integrated header are not extended
	/// MK - 1.30 - 24-02-2021 - Change to the start and finish point of the nailline so the nail line starts fom the top of the element
	/// MK - 1.31 - 17.06-2021 - Change to property names
	//#Versions
//1.32 16/01/2023 Sheets not being nailed should participate in the overall calculation Author: Robert Pol
	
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
String toolIndexesKey = "ToolIndex[]";
String toolIndexKey = "ToolIndex";
String nailLineColorKey = "NailLineColor";
String filterKey = "Filter";
String edgeTypeKey = "EdgeType";
String offsetKey = "Offset";
String offsetFromKey = "OffsetFrom";
String lengthOffsetTypeKey = "LengthOffsetType";
String lengthOffsetStartKey = "LengthOffsetStart";
String lengthOffsetEndKey = "LengthOffsetEnd";
String staggerKey = "Stagger";
String spacingTypeKey = "SpacingType";
String nameKey = "Name";
String materialKey = "Material";
String nailLineSpecificationKey = "NailLineSpecification";
String offsetFromBeamEndKey = "OffsetFromBeamEnd";
String isSubsequentKey = "IsSubsequent";
String positionKey = "Position";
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

PropString strBeamCodeFilterShearWall (11, "K;T",T("Filter beams with beamcode for shear wall"));strBeamCodeFilterShearWall.setCategory(T("Standard Properties"));
strBeamCodeFilterShearWall.setDescription(T("Use this filter for beams to ignore the shear wall"));
strBeamCodeFilterShearWall.setReadOnly(true);
//Zone1
PropString sNailZone1(0, noYes, T("Do you want to nail Zone 1?")); sNailZone1.setCategory(T("Zone 1"));

PropDouble dSpacingEdge1(0, U(0), T("Edge Nail Spacing")); dSpacingEdge1.setCategory(T("Zone 1"));
PropDouble dSpacingCenter1(1, U(0), T("Field Nail Spacing"));dSpacingCenter1.setCategory(T("Zone 1"));

PropDouble dDistBeamEnd1 (2, U(19.05),T("Distance end beams"));dDistBeamEnd1.setCategory(T("Zone 1"));
dDistBeamEnd1.setDescription("This value is the distance between the end of the nail line to the end of the beam");
dDistBeamEnd1.setReadOnly(true);

PropDouble dMinimumSpacing1 (3, U(0),T("Min Spacing for Staggered Nailing"));dMinimumSpacing1.setCategory(T("Zone 1"));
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
Point3d wallTop = el.segmentMinMax().ptEnd();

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
	GenBeam sheetsNoNail[] = NailLine().removeGenBeamsWithNoNailingBeamCode(arSh);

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
	int positions[0];
	for (int p = 0; p < arBeamPacks.length(); p++)
	{
		EntityCollection beamPack = arBeamPacks[p];
		Beam beamsInPack[] = beamPack.beam();
		PlaneProfile sheetPackProfile = sheetPackProfiles[p];
		for (int b = 0; b < beamsInPack.length(); b++)
		{
			Beam beamInPack = beamsInPack[b];
			Vector3d vxBm = beamInPack.vecX();
			if (vxBm.dotProduct(vx - vy) < 0)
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
//				shrinkedOverrideArea.vis(r);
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
				String sheetConfigName;
				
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
						sheetConfigName = sheetConfig.getString(nameKey);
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

				// determine position 
				int position =
				vyBm.dotProduct(vx) > 1 - vectorTolerance ?  1 :
				vyBm.dotProduct(-vx) > 1 - vectorTolerance ? 2 :
				vyBm.dotProduct(vy) > 1 - vectorTolerance ? 3 :
				vyBm.dotProduct(-vy) > 1 - vectorTolerance ? 4 :
				0;

				int centersLessThenMinimum = (fieldNailingSpacing < MinimumSpacing || edgeNailingSpacing < MinimumSpacing);
				Map beamConfigurationMap = beamPackmaps.getMap(p);
				double thisBeamWidth = beamInPack.dD(vyBm);
				Point3d beamCenter = beamInPack.ptCen();
				Point3d beamEdgePoint = beamCenter + vyBm * thisBeamWidth * 0.5;
				Point3d beamOppositeEdgePoint = beamCenter - vyBm * thisBeamWidth * 0.5;
				Point3d sheetEdgePoint = ppSh.extentInDir(vyBm).ptStart();
//				vyBm.vis(sheetEdgePoint);
				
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
					
					int mappedPosition = map.getInt(positionKey);
					
					if (mappedPosition != position && mappedPosition != 0) continue;
					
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
						
						if (nailConfigMap.hasMap(toolIndexesKey))
						{
							Map toolIndexMap = nailConfigMap.getMap(toolIndexesKey);
							for (int t=0;t<toolIndexMap.length();t++) 
							{ 
								Map toolIndexSubMap = toolIndexMap.getMap(t);
								String sheetConfigToolIndex = toolIndexSubMap.getString(sheetConfigurationKey);
								if (sheetConfigToolIndex == sheetConfigName)
								{
									toolIndexBeam = toolIndexSubMap.getInt(toolIndexKey);
									break;
								}
							}
							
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
//						testIfOnSheetEdge.vis();
//						shrinkedPPSheetThisBeam.vis(1);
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
							if (spacing < U(75, 3) && vxNailLine.dotProduct(vy) < -1 + vectorTolerance && vy.dotProduct(wallTop - startThisNailLine) < U(100, 4.5) && vy.dotProduct(wallTop - startThisNailLine) > U(50, 2.5)) // extend into topplate when spacing is less then 3 inch
							{
								startThisNailLine -= vxNailLine * offsetFromBeamEnd;		
							}
							else 
							{
								startThisNailLine += vxNailLine * offsetFromBeamEnd;	
							}
							if (spacing < U(75, 3) && vxNailLine.dotProduct(vy) > 1 - vectorTolerance && vy.dotProduct(wallTop - endThisNailLine) < U(100, 4.5) && vy.dotProduct(wallTop - endThisNailLine) > U(50, 2.5)) // extend into topplate when spacing is less then 3 inch
							{
								endThisNailLine += vxNailLine * offsetFromBeamEnd;		
							}
							else 
							{
								endThisNailLine -= vxNailLine * offsetFromBeamEnd;	
							}
//							startNailLine.vis(1);
//							endNailLine.vis(2);
//							vxNailLine.vis(startNailLine);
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
							
							// lengthoffsets
							int lengthOffsetType = nailConfigMap.getInt(lengthOffsetTypeKey);
							double lengthOffsetStart = lengthOffsetType == 0 ? nailConfigMap.getDouble(lengthOffsetStartKey) : nailConfigMap.getDouble(lengthOffsetStartKey) * spacing * spacingMultiplier;
							double lengthOffsetEnd =  lengthOffsetType == 0 ? nailConfigMap.getDouble(lengthOffsetEndKey) : nailConfigMap.getDouble(lengthOffsetEndKey) * spacing * spacingMultiplier;
							startThisNailLine += vxNailLine * lengthOffsetStart;
							endThisNailLine -= vxNailLine * lengthOffsetEnd;
							
							// add the nailing line to the database
							ElemNail enl(nZoneIndex[z], startThisNailLine, endThisNailLine, spacing * spacingMultiplier, toolIndexBeam);
							NailLine nl; nl.dbCreate(el, enl);
							nl.setColor(nailLineColor); //set color of Nailing line
							GenBeam sheetsBeingNailedWithNoNailCode[] = nl.filterGenBeamsBeingNailed(sheetsNoNail, zonePlane, U(2, 0.05));
							if (sheetsBeingNailedWithNoNailCode.length() < 1)
							{
								nl.dbErase();
								continue;
							}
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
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
M9?\`QJC_`(3;5O\`GWT3_P`$=E_\:HY2?K53R^Y?Y!)=Z%Y$833[SS26+@SJ
M,>@SMY_(=>]5?M>C_P#0-NO_``*7_P"(JU_PFNK?\^VB?^".R_\`C5'_``FF
MJG_EWT3_`,$=E_\`&J%$J6+FWLON7^15-YH__0.NO_`I?_B*GM[O1?.0R:=<
M^6'&[_20?E_[Y'\Q3_\`A-=6_P"?;1/_``1V7_QJC_A-=5_Y]M$_\$=E_P#&
MJ.4%BYIWLON7^1%)<Z*';9IUXR9X)NE!(^FRH6NM)*$)I]RKXX+7((!^FRK?
M_":ZK_S[Z)_X([+_`.-4?\)KJW_/OHG_`(([+_XU1RB>*F^B^Y?Y#[(_\6]U
MH]/^)K8<?]LKJN;ZG-;VH^*-3U'3FT^7["EJTJS,EM806^YU#!23&BDX#MU]
M36$N1T.*U@FW9[>1R,CHHHJ!A1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`?
"_]E1
`
















































































































#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="0.00155" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Sheets not being nailed should participate in the overall calculation" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="32" />
      <str nm="DATE" vl="1/16/2023 2:45:35 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Make sure naillines from integrated header are not extended" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="29" />
      <str nm="DATE" vl="1/21/2021 3:52:58 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Also do the extension for headers and make sure it is only done at topplate" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="28" />
      <str nm="DATE" vl="1/21/2021 1:51:40 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Extend nail in topplate to meet min nailspacing requirement" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="27" />
      <str nm="DATE" vl="1/21/2021 10:29:29 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End