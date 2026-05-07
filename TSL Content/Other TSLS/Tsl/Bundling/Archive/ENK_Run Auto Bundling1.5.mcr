#Version 8
#BeginDescription
This tsl runs the auto-bundler per group of elements. Grouping is done on floorgroup and element subtype.


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <history>
// #Versions
//1.4 04/05/2021 Fix typo in the name of component Author: Robert Pol
//1.3 03/05/2021 Some subtypes need to be grouped Author: Robert Pol
/// </history>

/// <summary Lang=en>
/// Run the auto-bundler for each group of elements. Elements are grouped by floorgroup and element subtype.
/// </summary>

/// <insert>
/// Specify insert
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.02" date="24-07-2019"></version>

/// <history>
/// AS - 1.00 - 23-07-2019 -  Pilot version.
/// AS - 1.01 - 24-07-2019 -  Set correct bundle type. Show dialog on insert. Do not show dialog if executed with the execute key being a valid catalog entry.
/// AS - 1.02 - 24-07-2019 -  Set the catalog for the auto bundle tsls.
/// RP - 1.03 - 04-05-2021 -  Some subtypes need to be grouped
/// RP - 1.04 - 04-05-2021 -  Fix typo in the name of component 
/// MK - 1.05 - 05 - 05 - 2021 - Addition of floor and roof beams and changes to the name shown on the bundle
/// </history>

String autoBundleScriptname = "ENK_Bundle_Auto";

String beamSubTypes[] =
{
	"Beams",
	"Post",
	"Floor Beams",
	"Roof Beams"
};
String manufacturingSubtypes[] = 
{
	"Manufactured Elements_Components",
	"Manufactured Component",
	"Manufactured Element"
};
String outsourcedSubtypes[] = 
{
	"Outsourced Elements_Components",
	"Outsourced Manufactured Component",
	"Outsourced Manufactured Element"
};

String autoBundleCatalogNames[]=TslInst().getListOfCatalogNames(autoBundleScriptname);
if(autoBundleCatalogNames.length()==0)
{
	autoBundleCatalogNames.append(T("|_Default|"));
}

PropString autoBundleSettings(0,autoBundleCatalogNames, T("|Auto Bundle settings|"));
PropDouble distanceBetweenAutoBundlers(0, U(10000, 400), T("|Distance beween auto bundlers|"));

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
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
	
	// show the dialog if no catalog in use
	if( _kExecuteKey == "" || catalogNames.find(_kExecuteKey) == -1 )
	{
		if( _kExecuteKey != "" )
		{
			reportMessage("\n"+scriptName() + TN("|Catalog key| ") + _kExecuteKey + T(" |not found|!"));
		}
		showDialog();
	}
	else
	{
		setPropValuesFromCatalog(_kExecuteKey);
	}
	
	PrEntity elementSelectionSet(T("|Select element to bundle|"), Element());
	if (elementSelectionSet.go() == _kOk)
	{
		Element selectedElements[] = elementSelectionSet.elementSet();
		Point3d autoBundlerInsertionPoint = getPoint(T("|Select a position for the first auto bundler|"));
		
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[0];
		Entity lstEnts[0];
		Point3d lstPoints[] = { autoBundlerInsertionPoint};
		
		String elementSortKeys[0];
		
		for (int e = 0; e < selectedElements.length(); e++)
		{
			Element el = selectedElements[e];
			Group elementGroup = el.elementGroup();
			String subType = beamSubTypes.find(el.subType()) != -1 ? beamSubTypes[0] :
			manufacturingSubtypes.find(el.subType()) != -1 ? manufacturingSubtypes[0] :
			outsourcedSubtypes.find(el.subType()) != -1 ? outsourcedSubtypes[0] :
			el.subType();
			String sortKey = elementGroup.namePart(0) + "_" + elementGroup.namePart(1) + "_" + subType;
			elementSortKeys.append(sortKey);
		}
		for (int s1 = 1; s1 < elementSortKeys.length(); s1++)
		{
			int s11 = s1;
			for (int s2 = s1 - 1; s2 >= 0; s2--)
			{
				if ( elementSortKeys[s11] < elementSortKeys[s2] )
				{
					elementSortKeys.swap(s2, s11);
					selectedElements.swap(s2, s11);
					s11 = s2;
				}
			}
		}
		
		Element elementsToBundle[0];
		String previousSortKey = "";
		for (int e = 0; e < selectedElements.length(); e++)
		{
			Element el = selectedElements[e];
			String sortKey = elementSortKeys[e];
			
			if ((previousSortKey != "" && sortKey != previousSortKey) || e == selectedElements.length() - 1)
			{
				if (sortKey == previousSortKey || e == selectedElements.length() - 1)
				{
					elementsToBundle.append(el);
				}
				Map autoBundlerMap;
				autoBundlerMap.setString("BundleType", previousSortKey);
				TslInst autoBundler;
				autoBundler.dbCreate(autoBundleScriptname, _XW, _YW, lstBeams, elementsToBundle, lstPoints, autoBundleSettings, true, autoBundlerMap, "", "" );
				elementsToBundle.setLength(0);
				
				autoBundlerInsertionPoint += _XW * distanceBetweenAutoBundlers;
				lstPoints[0] = autoBundlerInsertionPoint;
			}
			
			elementsToBundle.append(el);
			previousSortKey = sortKey;
		}
	}
	
	eraseInstance();
	return;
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
      <str nm="COMMENT" vl="Fix typo in the name of component" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="5/4/2021 3:33:15 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Some subtypes need to be grouped" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="5/3/2021 12:51:32 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End