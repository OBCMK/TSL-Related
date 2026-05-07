#Version 8
#BeginDescription
1.0 31-1-2023 Entekra Mulitwall Manager tsl created.  - Author: Anno Sportel
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// #Versions
// 1.0 31-1-2023 Entekra Mulitwall Manager tsl created.  - Author: Anno Sportel
//

Unit (1, "mm");

String exporterGroupNames[] = ModelMap().exporterGroups();
String exporterMultiwallGroupNames[0];

String selectionModes[] = 
{
	T("|Current Delivery|"),
	T("|Select Bundles|"),
	T("|Select Elements|")
};
PropString selectionMode(5, selectionModes, T("|Selection Mode|"));

for (int i = 0; i < exporterGroupNames.length(); i++)
{
	String exporterGroupName = exporterGroupNames[i];
	if (exporterGroupName.makeUpper().find("MULTI", 0) != -1)
	{
		exporterMultiwallGroupNames.append(exporterGroupNames[i]);
	}
}

PropString sMWExport(0, exporterMultiwallGroupNames, T("|Export Group|"), 0);
sMWExport.setDescription(T("|Select an export group. Only groups containing \"Multi\" are shown.|"));

PropString nameFormat(1, "@(Code)_@(SW)", T("|Name Format|"));
nameFormat.setDescription(T("|The name format for naming the multi elements|.") + "@(Code)_@(SW)" + T(" |will be used when left blank|.") + TN("|Other example for a name format is|: MW_@(Seq)"));

String sNoYes[] = { T("|No|"), T("|Yes|")};
PropString sUpDateExisting(2, sNoYes, T("|Update existing multi elements|"), 1);
sUpDateExisting.setDescription(T("|Defines if existing multi elements are updated and loose all changes done to the multi element.|"));

String sClearMetaDataName=T("|Clear multi element meta data|");	
PropString sClearMetaData(3, sNoYes, sClearMetaDataName);	
sClearMetaData.setDescription(T("|Deletes all existing multi elements and clears the meta data from single elements.|"));

PropString sRecalcExistingTsls(4, sNoYes, T("|Recalc existing multi element tsls|"), 1);
sRecalcExistingTsls.setDescription(T("|Defines if existing multi element tsls recalculated|"));

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);
}


String multiwallRunnerCommand = T("../|Create new set of multi elements|");
addRecalcTrigger(_kContext, multiwallRunnerCommand);

if (_bOnInsert || _kExecuteKey == multiwallRunnerCommand)
{
	if (insertCycleCount() > 1)
	{
		eraseInstance();
		return;
	}
	
	// show the dialog if no catalog in use
	if ( _kExecuteKey == "" || catalogNames.find(_kExecuteKey) == -1 )
	{
		if ( _kExecuteKey != "" )
		{
			reportMessage("\n" + scriptName() + TN("|Catalog key| ") + _kExecuteKey + T(" |not found|!"));
		}
		showDialog();
	}
	else
	{
		setPropValuesFromCatalog(_kExecuteKey);
	}
	
	if (_bOnInsert)
	{
		_Pt0 = getPoint("|Select a position to display multi element information.|");
	}
	
	Map multiwallRuns = _Map.getMap("MultiwallRun[]");
	
	//Delete existing multi element data.
	if (sNoYes.find(sClearMetaData))
	{
		Entity allElements[] = Group().collectEntities(true, Element(), _kModel);
		for (int e = 0; e < allElements.length(); e++)
		{
			Element el = (Element) allElements[e];
			
			if (el.bIsValid())
			{
				Map mp = el.subMapX("hsb_Multiwall");
				if (mp.length() > 0)
				{
					el.removeSubMapX("hsb_Multiwall");
				}
			}
		}
		
		multiwallRuns = Map();
	}
	
	Element singleElements[0];
	for (int r = 0; r < multiwallRuns.length(); r++)
	{
		if ( ! multiwallRuns.hasMap(r) || multiwallRuns.keyAt(r) != "MultiwallRun") continue;
		Map multiwallRun = multiwallRuns.getMap(r);
		Entity singleElementsFromThisRun[] = multiwallRun.getEntityArray("SingleElements", "Element", "Element");
		for (int e = 0; e < singleElementsFromThisRun.length(); e++)
		{
			singleElements.append((Element)singleElementsFromThisRun[e]);
		}
	}
	
	String errorMessages[0];
	
	Map mwRun;
	String selectionType;
	String selectionName;
	Element elementsToMultiwall[0];
	String summary;
	if (selectionMode == selectionModes[0]) //Current Delivery
	{
		Map projectMapX = subMapXProject("Delivery[]");
		Map projectMapXDelivery = subMapXProject("Hsb_Delivery");
		String currentDelivery = projectMapXDelivery.getString("DELIVERY").makeUpper();
		String deliveryName = currentDelivery;
		
		for (int r = 0; r < multiwallRuns.length(); r++)
		{
			Map multiwallRun = multiwallRuns.getMap(r);
			if (multiwallRun.getString("DeliveryName") == deliveryName)
			{
				// Clear existing mw data
				Entity elementsFromPreviousRun[] = multiwallRun.getEntityArray("SingleElements", "Element", "Element");
				for (int e = 0; e < elementsFromPreviousRun.length(); e++)
				{
					Element el = (Element) elementsFromPreviousRun[e];
					if (el.bIsValid())
					{
						Map mp = el.subMapX("hsb_Multiwall");
						if (mp.length() > 0)
						{
							el.removeSubMapX("hsb_Multiwall");
						}
					}
				}
				
				multiwallRuns.removeAt(r, true);
				break;
			}
		}
		
		for (int i = 0; i < projectMapX.length(); i++)
		{
			Map thisMap = projectMapX.getMap(i);
			String mapDeliveryName = thisMap.getString("DeliveryName").makeUpper();
			String mapDeliveryDescription = thisMap.getString("DeliveryDescription");
			
			if (currentDelivery != mapDeliveryName) continue;
			for (int e = 0; e < thisMap.length(); e++)
			{
				if (thisMap.keyAt(e) != "ELEMENT") continue;
				Map elementMap = thisMap.getMap(e);
				int quantity = elementMap.getMap("Quantity").getInt("Quantity");
				
				Map entityMap = elementMap.getMap("Entity[]");
				
				Entity elementEntity = entityMap.getEntity(0);
				Element element = (Element)elementEntity;
				if ( ! element.bIsValid()) continue;
				
				if (singleElements.find(element) != -1)
				{
					errorMessages.append(TN("|Element| '") + element.number() + T("' |is already part of an existing multiwall|."));
				}
				
				element.setQuantity(quantity);
				elementsToMultiwall.append(element);
			}
		}
		
		selectionType =  "Delivery";
		selectionName = deliveryName;
	}
	else if (selectionMode == selectionModes[1]) //Select Bundles
	{
		String bundleNumbers;
		
		PrEntity ssE(T("|Select one or more Bundles|"), TslInst());
		if ( ssE.go() )
		{
			Entity selectedBundles[] = ssE.set();
			for (int b = 0; b < selectedBundles.length(); b++)
			{
				TslInst bundle = (TslInst)selectedBundles[b];
				//			reportNotice("\n" + bundle.scriptName() + "\n" + bundle.subMapXKeys());
				if ( ! bundle.bIsValid() || bundle.subMapXKeys().find("Hsb_StackingParent") == -1) continue;
				//			reportNotice("\nFind stacked items");
				
				bundleNumbers += (" #" + bundle.map().getInt("mpStackMaster\\iCount"));
				Entity stackedItems[] = bundle.entity();
				for (int i = 0; i < stackedItems.length(); i++)
				{
					TslInst stackedItem = (TslInst)stackedItems[i];
					if ( ! stackedItem.bIsValid()) continue;
					//				reportNotice("\nStacked item found");
					Entity stackedElements[] = stackedItem.entity();
					for (int e = 0; e < stackedElements.length(); e++)
					{
						Element stackedElement = (Element)stackedElements[e];
						if ( ! stackedElement.bIsValid() || stackedElement.subMapXKeys().find("Hsb_StackingChild") == -1) continue;
						elementsToMultiwall.append(stackedElement);
					}
				}
			}
		}
		
		selectionType =  "Bundles";
		selectionName = bundleNumbers.trimLeft();
	}
	else
	{
		String elementNumbers;
		PrEntity elementSelectionSet(T("|Select elements to multiwall|"), Element());
		if (elementSelectionSet.go() == _kOk)
		{
			Element selectedElements[] = elementSelectionSet.elementSet();
			for (int e = 0; e < selectedElements.length(); e++)
			{
				Element selectedElement = selectedElements[e];
				elementNumbers += ( "#" + selectedElement.number());
			}
			elementsToMultiwall.append(selectedElements);
		}
		
		selectionType =  "Elements";
		selectionName = elementNumbers.trimLeft();
	}
	
	if (errorMessages.length() > 0)
	{
		reportNotice("\n\n" + scriptName() + "\n-----------------------------------------------------------------------------------------");
		reportNotice(TN("Errors creating multiwalls: "));
		for (int m = 0; m < errorMessages.length(); m++)
		{
			reportNotice("\t" + errorMessages[m]);
		}
		reportNotice("\n-----------------------------------------------------------------------------------------");
	}
	else if (elementsToMultiwall.length() > 0)
	{
		mwRun.setString("SelectionMode", selectionType);
		mwRun.setString("Name", selectionName);
		String created = String().formatTime("%d-%m-%Y, %H:%M:%S");
		mwRun.setString("Created", created);
		mwRun.setString("Summary", selectionType + " '" + selectionName + "', multi-walled at: '" + created);
		mwRun.setEntityArray(elementsToMultiwall, true, "SingleElements", "Element", "Element");
		multiwallRuns.appendMap("MultiwallRun", mwRun);
		_Map.setMap("MultiwallRun[]", multiwallRuns);
		
		String sversion = hsbOEVersion();
		
		String strAssemblyPath = _kPathHsbInstall + "\\NetAC\\MultiElementTools.dll";
		String sFind = findFile(strAssemblyPath);
		Map mapIn;
		
		Entity ents[0];
		
		String sNumber[0];
		
		//Collect all the entities that need to be send to the ModelMap
		for (int i = 0; i < elementsToMultiwall.length(); i++)//
		{
			Element el = elementsToMultiwall[i];
			if ( ! el.bIsValid()) continue;
			
			ents.append(el);
			
			Group gpThisEl = el.elementGroup();
			Entity entThisEl[] = gpThisEl.collectEntities(true, Entity(), _kModel);
			ents.append(entThisEl);
		}
		
		// set some export flags
		ModelMapComposeSettings mmOutFlags;
		mmOutFlags.addSolidInfo(TRUE); //default FALSE
		mmOutFlags.addAnalysedToolInfo(TRUE); //default FALSE
		mmOutFlags.addElemToolInfo(TRUE); //default FALSE
		mmOutFlags.addConstructionToolInfo(TRUE); //default FALSE
		mmOutFlags.addHardwareInfo(TRUE); //default FALSE
		mmOutFlags.addRoofplanesAboveWallsAndRoofSectionsForRoofs(TRUE); //default FALSE
		mmOutFlags.addCollectionDefinitions(TRUE); //default FALSE
		
		ModelMap mmOut;
		mmOut.setEntities(ents);
		mmOut.dbComposeMap(mmOutFlags);
		
		mapIn.appendMap("Model", mmOut.map());
		mapIn.setString("ExportGroup", sMWExport);
		mapIn.setInt("RemoveExistingMWMetadata", false); 			//MultiElementTools defaults this to true.
		mapIn.setInt("RenameMW", false); 							//MultiElementTools defaults this to true.
		
		String mwNameFormat = nameFormat;
		if (mwNameFormat == "") mwNameFormat = "@(Code)_@(SW)";
		mapIn.setString("MWNameFormat", mwNameFormat); 		//MultiElementTools defaults this to @(Code)_@(SW).
		mapIn.setInt("Debug", 1);
		
		mapIn.writeToDxxFile("C:\\Temp\\MultiwallOutup.dxx");
		
		Map mapOut;
		if (sFind != "")
		{
			//String strAssemblyPath = _kPathHsbInstall + "\\Content\\UK\\TSL\\DLLs\\MaterialTable\\hsbMaterialTable.dll";
			String strType = "hsbSoft.Cad.Model.TslMultiElementTools";
			String strFunction = "ComposeMultiwallsToMetadata";
			
			mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
			
			mapOut .writeToDxxFile("C:\\Temp\\MultiwallBackFromDll.dxx");
		}
		
		if ( mapOut.length() <= 0 ) //!mapOut.hasString("Result") ||
		{
			reportNotice("No valid dll or path not found");
		}
		
		Map mpModel = mapOut.getMap("Model\\Model");
		Map mpTemp = mapOut.getMap("Model");
		
		ModelMap mm;
		mm.setMap(mpTemp);
		
		// set some import flags
		ModelMapInterpretSettings mmFlags;
		mmFlags.resolveEntitiesByHandle(FALSE); //default FALSE
		mmFlags.resolveElementsByNumber(TRUE); //default FALSE
		mmFlags.setBeamTypeNameAndColorFromHsbId(FALSE); //default FALSE
		
		mm.dbInterpretMap(mmFlags);
		
		Group gr; //default constructor, or empty groupname means complete drawing
		int bAlsoInSubGroups = TRUE;
		Entity arEnt[] = gr.collectEntities( bAlsoInSubGroups, TslInst(), _kModelSpace);
		
		String drawMultiElementTsls[] = {
			"ENK_DRAWMULTIELEMENT",
			"ENK_CREATEMULTIELEMENTS"
		};
		
		if (sNoYes.find(sRecalcExistingTsls))
		{
			for (int i = 0; i < arEnt.length(); i++) {
				TslInst tsl = (TslInst) arEnt[i];
				
				if ( ! tsl.bIsValid())
					continue;
				
				if (drawMultiElementTsls.find(tsl.scriptName().makeUpper()) != -1 )
				{
					if (sNoYes.find(sUpDateExisting))
						tsl.recalcNow(T("../|Refresh all Multielements|"));
					else
						tsl.recalcNow("update Multielements");
				}
			}
		}
	}
}

double textHeight = U(150);

Display dp(-1);
dp.textHeight(textHeight);
double rowHeight = 2 * textHeight;
Point3d rowPosition = _Pt0 - _YW * rowHeight;

Map multiwallRuns = _Map.getMap("MultiwallRun[]");
for (int r = 0; r < multiwallRuns.length();r++)
{
	if ( ! multiwallRuns.hasMap(r) || multiwallRuns.keyAt(r) != "MultiwallRun") continue;
	Map multiwallRun = multiwallRuns.getMap(r);
	
	String selectionMode = multiwallRun.getString("SelectionMode");
	String name = multiwallRun.getString("Name");
	String created = multiwallRun.getString("Created");
	String summary = multiwallRun.getString("Summary");
	
	dp.draw(summary, rowPosition, _XW, _YW, 1, 0);
	rowPosition -= _YW * rowHeight;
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
      <lst nm="BreakPoints">
        <int nm="BreakPoint" vl="288" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Entekra Mulitwall Manager tsl created. " />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="1/31/2023 7:33:11 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End