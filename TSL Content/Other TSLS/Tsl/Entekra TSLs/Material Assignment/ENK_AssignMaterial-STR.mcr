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
//1.1 18/05/2021 Wrong name of mapobject fix Author: Robert Pol
//1.2 18.05.2021 Addtional properties and overright of materials: MK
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

String fileName = _kPathHsbCompany + "\\Tsl\\Settings\\InventorySTR.xml";

//region LoadConfigurations

String InventorySTRArrayKey = "InventorySTR[]";
String InventorySTRKey = "InventorySTR";
String nameKey = "Name";
String  materialKey = "Material";
String objectTypeKey = "ObjectType";
String  STRNameKey = "STRName";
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
	Map InventorySTRMap;
	InventorySTRMap.setMapKey(InventorySTRArrayKey);
	
	Map InventorySTR;
	InventorySTR.setString(nameKey, "DF No. 1");
	InventorySTR.setString(objectTypeKey, "STR");
	InventorySTR.setString(materialKey, "DF No. 1");
	InventorySTR.setString(STRNameKey, "Grade");
	InventorySTR.setString(informationKey, "Info");
	InventorySTRMap.appendMap(InventorySTRKey, InventorySTR);

	InventorySTR.setString(nameKey, "DF No. 2");
	InventorySTR.setString(objectTypeKey, "Beam");
	InventorySTR.setString(materialKey, "DF No. 2");
	InventorySTR.setString(STRNameKey, "Grade");
	InventorySTR.setString(informationKey, "Info");
	InventorySTRMap.appendMap(InventorySTRKey, InventorySTR);
	int writtenSuccessfully = InventorySTRMap.writeToXmlFile(fileName);
	
	reportMessage(TN("|Default inventory created|: ") + fileName);
}

// Load configurations
String dictionary = "hsbTSL";
String entry = "InventorySTR";
MapObject InventorySTRDictionary(dictionary, entry);

if (!InventorySTRDictionary.bIsValid())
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
	InventorySTRDictionary.dbCreate(map);
	
	reportMessage("\n**********" + scriptName() + "**********\n" + 
		T("|The inventory file|") +"\n" + fileName + "\n" + T("|is loaded in the drawing.|"));
}


Map InventorySTRMap = InventorySTRDictionary.map();

if (InventorySTRMap.length() == 0)
{
	reportWarning(TN("|There is no valid nailLine configuration available.|"));
	eraseInstance();
	return;
}

String InventorySTRItems[0];
int InventorySTRItemIndexes[0];
for (int index=0;index<InventorySTRMap.length();index++) 
{ 
	Map InventorySTR = InventorySTRMap.getMap(index); 
	if (InventorySTR.getString(objectTypeKey).makeUpper() != "STR") continue;
	InventorySTRItems.append(InventorySTR.getString(nameKey));
	InventorySTRItemIndexes.append(index);
}




String arYN[]={"Yes","No"};

PropString InventorySTRItem(2, InventorySTRItems, T("|Inventory Item|"));
InventorySTRItem.setCategory("Properties");

String arYNO[]={"No","Yes"};



PropString sBeamSwap(5, arYNO, T("Swapped Material?"));
sBeamSwap.setDescription(T("|Is this material different to what is specified due to the specified timber not being in stock?|"));
sBeamSwap.setCategory("Assignments");
int bsBeamSwap = arYNO.find(sBeamSwap, 0);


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

Map InventorySTRItemMap = InventorySTRMap.getMap(InventorySTRItemIndexes[InventorySTRItems.find(InventorySTRItem)]);
String  name = InventorySTRItemMap.getString(STRNameKey);
String  material = InventorySTRItemMap.getString(materialKey);
String information = InventorySTRItemMap.getString(informationKey);




for (int index=0;index<_Beam.length();index++) 
{ 
	Beam beam = _Beam[index]; 

	//beam.setType(nBeamType[nLocation]);
	beam.setMaterial(material);
	beam.setInformation(information);
	beam.setLabel("CNCX");
	beam.setSubLabel2("WUPX");
	beam.setGrade("");
	beam.setSubLabel("");
	beam.setName(name);
	beam.setType(_kPanel);
	


	if(bsBeamSwap)
		{ 
			beam.setSubLabel("Substituted");
			beam.setColor(3);
		}

	if (material.find("HFX",0)==1 )
		{ 
			beam.setName("HARDY FRAME");
		
			beam.setColor(9);
		}
	if (material.find("SSW",0)==1 )
		{ 
			beam.setName("STRONG WALL");
		
			beam.setColor(9);
		}
	if (material.find("WSW",0)==1 )
		{ 
			beam.setName("STRONG WALL");
		
			beam.setColor(9);
		}
	if (material.find("WSWH",0)==1 )
		{ 
			beam.setName("STRONG WALL");
		
			beam.setColor(9);
		}

	beam.setBeamCode(";;;;;;;;NO");

		
		
		

	
		
	
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
	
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