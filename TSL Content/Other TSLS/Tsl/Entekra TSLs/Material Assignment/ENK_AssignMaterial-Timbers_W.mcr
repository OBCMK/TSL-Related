#Version 8
#BeginDescription
 
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <history>
// #Versions
//1.1 08.08.2022 Initial Release MK
/// </history>

U(1,"mm");	
double pointTolerance =U(.1, 0.002);
double vectorTolerance = U(.01, 0.0002);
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

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
	
	///////////////////////////////////////////////////////////////////////////////////////////////////// Read Notched Label XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathLAB= _kPathHsbCompany+"\\Abbund\\ENKLabel.xml";

String sFindLAB=findFile(sPathLAB);

if (sFindLAB=="")
{
	reportNotice("\n ENK Label List does not exist.");
	eraseInstance();
	return;
}

Map mpLAB;
mpLAB.readFromXmlFile(sPathLAB);

String sLAB[0];

if (mpLAB.hasMap("Label[]"))
{
	Map mpLABs=mpLAB.getMap("Label[]");
	for(int i=0; i<mpLABs.length(); i++)
	{
		Map mpLAB=mpLABs.getMap(i);
		if (mpLAB.getString("Label")!="Label List")
			sLAB.append(mpLAB.getString("Label"));
	}
}

if (sLAB.length()==0)
{
	reportNotice("\n ENKLabel.xml not exist.");
	eraseInstance();
	return;
}

}

///////////////////////////////////////////////////////////////////////////////////////////////////// Read Inventory Timber XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String fileName = _kPathHsbCompany + "\\Tsl\\Settings\\InventoryTimber.xml";

//region LoadConfigurations

String inventoryTimberArrayKey = "InventoryTimber[]";
String inventoryTimberKey = "InventoryTimber";
String nameKey = "Name";
String  materialKey = "Material";
String objectTypeKey = "ObjectType";
String  gradeKey = "Grade";
String  informationKey = "Information";


if (findFile(fileName) == "")
{
	int folderExists = makeFolder(_kPathHsbCompany + "\\Tsl\\Settings");
	if (!folderExists)
	{
		reportError(T("|Folder does not exist.|\n") + _kPathHsbCompany + "\\Tsl\\Settings");
		eraseInstance();
		return;
	}
	
	// ***********************************************************
	// Default inventory.
	// ***********************************************************
	Map inventoryTimberMap;
	inventoryTimberMap.setMapKey(inventoryTimberArrayKey);
	
	Map inventoryTimber;
	inventoryTimber.setString(nameKey, "DF No. 1");
	inventoryTimber.setString(objectTypeKey, "Beam");
	inventoryTimber.setString(materialKey, "DF No. 1");
	inventoryTimber.setString(gradeKey, "Grade");
	inventoryTimber.setString(informationKey, "Info");
	inventoryTimberMap.appendMap(inventoryTimberKey, inventoryTimber);

	inventoryTimber.setString(nameKey, "DF No. 2");
	inventoryTimber.setString(objectTypeKey, "Beam");
	inventoryTimber.setString(materialKey, "DF No. 2");
	inventoryTimber.setString(gradeKey, "Grade");
	inventoryTimber.setString(informationKey, "Info");
	inventoryTimberMap.appendMap(inventoryTimberKey, inventoryTimber);
	int writtenSuccessfully = inventoryTimberMap.writeToXmlFile(fileName);
	
	reportMessage(TN("|Default inventory created|: ") + fileName);
}

// Load configurations
String dictionary = "hsbTSL";
String entry = "InventoryTimber";
MapObject inventoryTimberDictionary(dictionary, entry);

if (!inventoryTimberDictionary.bIsValid())
{
	if (findFile(fileName).length()<4)
	{
		reportMessage("\n**********" + scriptName() + "**********\n" + 
			T("|The inventory file|") +"\n" + fileName + "\n" + T("|could not be found.|") + "\n" + T("|The tsl| ") + scriptName() + T(" |will be deleted.|"));
			reportMessage("\n*************************************");
		eraseInstance();
		return;
	}
	
	Map map;
	map.readFromXmlFile(fileName);
	inventoryTimberDictionary.dbCreate(map);
	
	reportMessage("\n**********" + scriptName() + "**********\n" + 
		T("|The inventory file|") +"\n" + fileName + "\n" + T("|is loaded in the drawing.|"));
}


Map inventoryTimberMap = inventoryTimberDictionary.map();

if (inventoryTimberMap.length() == 0)
{
	reportWarning(TN("|There is no valid nailLine configuration available.|"));
	eraseInstance();
	return;
}

String inventoryTimberItems[0];
int inventoryTimberItemIndexes[0];
for (int index=0;index<inventoryTimberMap.length();index++) 
{ 
	Map inventoryTimber = inventoryTimberMap.getMap(index); 
	if (inventoryTimber.getString(objectTypeKey).makeUpper() != "TIMBER") continue;
	inventoryTimberItems.append(inventoryTimber.getString(nameKey));
	inventoryTimberItemIndexes.append(index);
}

///////////////////////////////////////////////////////////////////////////////////////////////////// PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

String sBmName[0];
int nBeamType[0];
int nBeamColor[0];
String sBmInfo[0];
String sBmBlock[0];
String sBmBeamCode[0];
String sBmNail[0];
String sBmLabel[0];


sBmName.append(" ");							nBeamType.append(_kPillowBeam);				nBeamColor.append(2);	 	sBmBeamCode.append(""); 			sBmNail.append("NO");
sBmName.append("Bottomplate");				nBeamType.append(_kSFBottomPlate);			nBeamColor.append(32);	 sBmBeamCode.append(""); 			sBmNail.append("Yes");
sBmName.append("Topplate");					nBeamType.append(_kSFTopPlate);				nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Very Topplate");				nBeamType.append(_kSFVeryTopPlate);			nBeamColor.append(32);	sBmBeamCode.append("VTP");		sBmNail.append("Yes");
sBmName.append("Stud");						nBeamType.append(_kStud);						nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Critical Stud");				nBeamType.append(_kPost);						nBeamColor.append(6);		sBmBeamCode.append("Critical");	sBmNail.append("Yes");
sBmName.append("Post");						nBeamType.append(_kStud);						nBeamColor.append(6);		sBmBeamCode.append("Post");		sBmNail.append("Yes");
sBmName.append("King Stud");					nBeamType.append(_kKingStud);				nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Trimmer");					nBeamType.append(_kSFSupportingBeam);		nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Header");					nBeamType.append(_kHeader);					nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Header Cap");				nBeamType.append(_kSFTransom);				nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Header Cripple");				nBeamType.append(_kSFJackOverOpening);		nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Window Sill");				nBeamType.append(_kSill);						nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Sill Cripple");					nBeamType.append(_kSFJackUnderOpening);	nBeamColor.append(32);	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Blocking Front");				nBeamType.append(_kBlocking);				nBeamColor.append(21);	sBmBeamCode.append("TB");		sBmNail.append("No");
sBmName.append("Blocking Back");				nBeamType.append(_kSFBlocking);				nBeamColor.append(171);	sBmBeamCode.append("BB");		sBmNail.append("No");
sBmName.append("Blocking Full Depth");		nBeamType.append(_kCantileverBlock);			nBeamColor.append(171);	sBmBeamCode.append("BLOCKING");sBmNail.append("No");
sBmName.append("Packers");					nBeamType.append(_kExtraBlock);				nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Ledger"); 					nBeamType.append(_kLedger);					nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Angle Fillet"); 				nBeamType.append(_kTRWedge);				nBeamColor.append(7); 	       sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Beam"); 						nBeamType.append(_kBeam);					nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Steel Beam");        			nBeamType.append(_kPanel);                   		nBeamColor.append(1);         sBmBeamCode.append("STEEL BEAM");        sBmNail.append("No");
sBmName.append("Furring"); 					nBeamType.append(_kRisingBeam);				nBeamColor.append(32); 	sBmBeamCode.append("");			sBmNail.append("Yes");
sBmName.append("Real Post"); 					nBeamType.append(_kPanel);					nBeamColor.append(8); 		sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Hardy Frame"); 				nBeamType.append(_kPanel);					nBeamColor.append(9); 		sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Strong Wall"); 				nBeamType.append(_kPanel);					nBeamColor.append(9); 		sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Corbel"); 					nBeamType.append(_kPillowBeam);				nBeamColor.append(5); 		sBmBeamCode.append("");			sBmNail.append("No");
sBmName.append("Arch"); 						nBeamType.append(_kPillowBeam);				nBeamColor.append(5); 		sBmBeamCode.append("");			sBmNail.append("No");

sBmBlock.append("");
sBmBlock.append("Shower Blocking");
sBmBlock.append("Bath Blocking");
sBmBlock.append("Towel Rail Blocking");
sBmBlock.append("Toilet Roll Blocking");
sBmBlock.append("Stair Flat Blocking");
sBmBlock.append("Stair Sloped Blocking");
sBmBlock.append("Handrail Blocking");
sBmBlock.append("Roof Backing Blocking");
sBmBlock.append("Stapping Blocking");
sBmBlock.append("Drop Soffit Blocking");

sBmLabel.append("");
sBmLabel.append("Manufactured Component");



/////////////////////////////////////////////////////////////////////////////////

String arYN[]={"Yes","No"};

PropString sBeamUse(0, sBmName, T("Beam Use"));
sBeamUse.setCategory("Properties");

PropString sBeamName(1, "", T("Beam Name"));
sBeamName.setCategory("Properties");

PropString inventoryTimberItem(2, inventoryTimberItems, T("|Inventory Item|"));
inventoryTimberItem.setCategory("Properties");

String arYNO[]={"No","Yes"};

PropString sBeamLabel(3, arYNO, T("Send to Machine center?"));
sBeamLabel.setDescription(T("|By setting a label type within this option, you will be adding the Machined value to the Label field which sends the timber to the BeamTeq saw.|"));
sBeamLabel.setCategory("Assignments");
int bsBeamLabel = arYNO.find(sBeamLabel, 0);



PropString sBeamOutsource(4, arYNO, T("Outsourced SubComponent?"));
sBeamOutsource.setDescription(T("|Only select this option is the timber is part of a element being produced inhouse but the piece is required from an external source?|"));
sBeamOutsource.setCategory("Assignments");
int bsBeamOutsource = arYNO.find(sBeamOutsource, 0);

PropString sBeamSwap(5, arYNO, T("Swapped Material?"));
sBeamSwap.setDescription(T("|Is this material different to what is specified due to the specified timber not being in stock?|"));
sBeamSwap.setCategory("Assignments");
int bsBeamSwap = arYNO.find(sBeamSwap, 0);



PropString sBeamSubLabel2Block(6, sBmBlock, T("Blocking Subtype"));
sBeamSubLabel2Block.setDescription(T("|By setting a blocking type within this option, you will be adding the subtype to the sublabel2 field|"));
sBeamSubLabel2Block.setCategory("Blocking Related");

PropString sBeamStockX(7, arYNO, T("StockX Material?"));
sBeamStockX.setDescription(T("|Assign these pieces as StockX. These piece will be cut on the pack cutter|"));
sBeamStockX.setCategory("Production");
int bsBeamStockX = arYNO.find(sBeamStockX, 0);

PropString sBeamCNCX(8, arYNO, T("Exclude from CNC SAWs?"));
sBeamCNCX.setDescription(T("|Assign these pieces as CNCX. These piece will be excluded from the CNC Saw|"));
sBeamCNCX.setCategory("Production");
int bsBeamCNCX = arYNO.find(sBeamCNCX, 0);

PropString sWUPX(9, arYNO, T("Exclude from WUP CNC?"));
sWUPX.setDescription(T("|Assign these pieces from the WUP CNc File|"));
sWUPX.setCategory("Production");
int bsWUPCNCX = arYNO.find(sWUPX, 0);

_ThisInst.setSequenceNumber(0);
//region mapIO: support property dialog input via map on element creation
int bHasPropertyMap = _Map.hasMap("PROPSTRING[]") && _Map.hasMap("PROPDOUBLE[]");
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
	PrEntity ssE(T("|Select timbers(s)|"), Beam());
  	if (ssE.go())
  	{
		_Beam.append(ssE.beamSet());
  	}
	
	return;
}	
// end on insert	__________________

// validate and declare element variables
if (_Beam.length()<1)
{
	eraseInstance();
	return;	
}

Map inventoryTimberItemMap = inventoryTimberMap.getMap(inventoryTimberItemIndexes[inventoryTimberItems.find(inventoryTimberItem)]);
String  name = inventoryTimberItemMap.getString(nameKey);
String  material = inventoryTimberItemMap.getString(materialKey);
String grade = inventoryTimberItemMap.getString(gradeKey);
String information = inventoryTimberItemMap.getString(informationKey);
String sName=sBeamName;
String ssublabel2 = sBeamSubLabel2Block;
String sLabel = sBeamLabel;

sName.trimLeft();
sName.trimRight();

for (int index=0;index<_Beam.length();index++) 
{ 
	Beam beam = _Beam[index]; 
	int nLocation = sBmName.find(sBeamUse, - 1);
	beam.setType(nBeamType[nLocation]);
	beam.setMaterial(material);
	beam.setGrade(grade);
	beam.setInformation(information);



	
	if (bsBeamOutsource)
		{ 
			beam.setSubLabel("Outsourced");
			beam.setColor(1);
		}
		else 
		{ 
			beam.setSubLabel("Production");

		}
	if(bsBeamSwap)
		{ 
			beam.setSubLabel("Substituted");
			beam.setColor(3);
		}
	if (bsBeamLabel)
		{ 
			beam.setLabel("Machined");
		}
		else 
		{ 
			beam.setLabel("");
		}
	if (sName == "")
		{
			beam.setName(sBmName[nLocation]);
		}
		else
		{
			beam.setName(sName);
		}
	if (sBeamUse == "Corbel")
		{ 
			beam.setLabel("Machined");
		}
		
	if (sBeamUse == "Angle Fillet")
		{ 
			beam.setLabel("Machined");
			beam.setSubLabel2("WUPX");

		}
		
	if (sBeamUse=="Furring")
		{ 
			beam.setLabel("Machined");
			beam.setInformation("EWP");
			
		}
		
	if (sBeamUse=="Packers")
		{ 
			beam.setLabel("Machined");
			beam.setInformation("EWP");
			
		}
		
	if (sBeamUse=="Steel Beam")
		{ 
			beam.setSubLabel("Outsourced");
			beam.setColor(1);
		}
	if (bsBeamStockX)
		{ 
			beam.setLabel("StockX");
			beam.setColor(1);
		}
		
	if (bsBeamCNCX)
		{ 
			beam.setLabel("CNCX");
			beam.setColor(1);
		}
		
	if (bsWUPCNCX)
		{ 
			beam.setSubLabel2("WUPX");
			beam.setColor(1);
		}
		else
		{
			beam.setSubLabel2("");
		}
	if (sBeamUse=="Hardy Frame")
		{ 
			beam.setName("HARDY FRAME");
			beam.setInformation("EWP");
			beam.setColor(9);
		}
	if (sBeamUse=="Strong Wall")
		{ 
			beam.setName("STRONG WALL");
			beam.setInformation("EWP");
			beam.setColor(9);
		}
		
		
		
		
		String sBeamCode = beam.beamCode();
		String sNewBeamCode;
		for (int i = 0; i < 13; i++)
		{
			String sToken;
			sToken = sBeamCode.token(i);
			sToken.trimLeft();
			sToken.trimRight();
			if (i == 0)
			{
				sNewBeamCode += sBmBeamCode[nLocation];
			}

			else
			{
				if (i == 1)
				{
					String sValue = beam.material();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
				if (i == 8)
				{
					sNewBeamCode += sBmNail[nLocation];
				}
				if (i == 9)
				{
					String sValue = beam.grade();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
				if (i == 10)
				{
					String sValue = beam.information();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
				if (i == 11)
				{
					String sValue = beam.name();
					sValue.trimLeft();
					sValue.trimRight();
					sValue.makeUpper();
					sNewBeamCode += sValue;
				}
			}
			sNewBeamCode += ";";
		}
		beam.setBeamCode(sNewBeamCode);
		
	
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
	
}




eraseInstance();
return;


#End
#BeginThumbnail

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End