#Version 8
#BeginDescription
version1.0 1-11-2021 Initial version
Version1.1 13-12-2021 Improve placement of area and leader using multiple geometry maps. , Author Ronald van Wijngaarden

Version 1.2 10-1-2022 Create seperate catalogue selection for area and leader. 

Version 1.3 10-1-2022 Make selection of Pline valid by defining the ptMid of the PlaneProfile.

Version 1.4 24-1-2022 Set element ptorg to use on _bOnInsert
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <history>
// #Versions
//1.4 24-1-2022 Set element ptorg to use on _bOnInsert
//1.3 10-1-2022 Make selection of Pline valid by defining the ptMid of the PlaneProfile.
//1.2 10-1-2022 Create seperate catalogue selection for area and leader. 
//1.1 13-12-2021 Improve placement of area and leader using multiple geometry maps. , Author Ronald van Wijngaarden

/// </history>

U(1,"mm");
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sLastInserted =T("|_LastInserted|");
String category = T("|General|");

String commentDisplayScriptName = "hsb_CommentDisplay";

String modelMapKey = "ModelMap";
String commentsMapKey = "Hsb_Comment";
String commentsKey = "Comment[]";
String commentKey = "Comment";
String commentIdKey = "Id";
String commentLinesKey = "Comment[]";
String commentLineKey = "Comment";
String tagsKey = "Tags";
String tagKey = "Tag";
String geometryKey = "Geometry";
String geometryTypeKey = "GeometryType";
String locationKey = "Location";
String startPointKey = "StartPoint";
String endPointKey = "EndPoint";
String areaKey = "Location";
String textOriginKey = "TextOrigin";
String textOrientationKey = "TextOrientation";
String textUpDirectionKey = "TextUpDirection";
String horizontalTextAlignmentKey = "HorizontalTextAlignment";
String verticalTextAlignmentKey = "VerticalTextAlignment";
String visualisationKey = "Visualisation";
String loadFromCatalogKey = "LoadFromCatalogue";
String showEditCommentsAfterAddModeKey = "ShowEditCommentsAfterAddMode";
String leaderKey = "Leader";

String textOrientations[] = 
{
	T("|Default|"),
	T("|Horizontal|"),
	T("|Vertical|"),
	T("|Perpendicular|")
};

// Set properties if inserted with an execute key
String catalogNames[] = TslInst().getListOfCatalogNames(scriptName());
if( _bOnDbCreated && catalogNames.find(_kExecuteKey) != -1 ) 
{
	setPropValuesFromCatalog(_kExecuteKey);	
}

String strAssemblyPath = _kPathHsbInstall + "\\Utilities\\CadUtilities\\hsbCommentManagement\\hsbCommentManagement.dll";
String strType = "hsbSoft.Cad.UI.CommentManager";
String addCommentFunction = "AddComment";

String getCommandCatalogEntries = "GetCommentCatalogueEntries";
Map mapIn;
Map mapOut;
mapOut = callDotNetFunction2(strAssemblyPath, strType, getCommandCatalogEntries, mapIn);

String commentCatalogs[0];
for (int index=0;index<mapOut.length();index++) 
{ 
	String entry = mapOut.getString(index); 
	 commentCatalogs.append(entry);
}


//region Properties
PropString commentCatalogArea(0, commentCatalogs, T("|Area comment catalog|"));
commentCatalogArea.setCategory(category);

PropString commentCatalogLeader(1, commentCatalogs, T("|Leader comment catalog|"));
commentCatalogLeader.setCategory(category);

PropString textOrientationProp(2, textOrientations, T("|Text orientation|"));
textOrientationProp.setDescription(T("|Sets the text direction of the comment.|") + T("|Default text direction for a point and an area is the entity X, for a line its the line direction.|"));
textOrientationProp.setCategory(category);
//End Properties//endregion 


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

String outline = "area";
String leader = "leader";	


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
	PrEntity ssE(T("|Select element|"), Element());
  	if (ssE.go())
  	{
		_Element.append(ssE.elementSet());
  	}
	
	PLine area(_Element[0].vecZ());
	PLine diagonal (_Element[0].vecZ());	
	PrEntity areaSelectionSet(T("|Select a poly line, right click to select two points as a diagonal|"), EntPLine());
	
	if (areaSelectionSet.go() == _kOk)
	{
		Entity selectedAreas[] = areaSelectionSet.set();
		if (selectedAreas.length() > 0)
		{
			area = ((EntPLine)selectedAreas[0]).getPLine();
		}
		else
		{
			reportMessage(TN("|Invalid area/Pline selected.|"));
			eraseInstance();
			return;
		}
	}
	else
	{
		Point3d startPoint = getPoint(T("|Select start of diagonal|"));
		Point3d endPoint;
		PrPoint endPointSelection(TN("|Select end of diagonal|"), startPoint);		
		if (endPointSelection.go() == _kOk)
		{
			endPoint = endPointSelection.value();
		}
		endPoint = Plane(startPoint, _Element[0].vecZ()).closestPointTo(endPoint);
		diagonal.addVertex(startPoint);
		diagonal.addVertex(endPoint);
		area.createRectangle(LineSeg(startPoint, endPoint), _Element[0].vecX(), _Element[0].vecY());	
	}
	_Map.setPLine(outline, area);

	//Set PLine for leader
	Plane elZplane (_Element[0].ptOrg(), _Element[0].vecZ());
	PlaneProfile ppArea(elZplane);
	ppArea.joinRing(area, false);
	Point3d endPointLeader = getPoint(T("|Select text position|"));
	
	PLine leaderLine(ppArea.ptMid(), endPointLeader);
//	Point for start, is pline splitseg on planeprofile, on false? keep only outerpart. get first line in array.
	_Map.setPLine(leader, leaderLine);
}	
// end on insert	__________________


// validate and declare element variables
if (_Element.length()<1)
{
	eraseInstance();
	return;	
}

int textOrientation = textOrientations.find(textOrientationProp, 0);

Element el = _Element[0];
CoordSys selectedElementCoordSys = el.coordSys();
Vector3d selectedElementX = selectedElementCoordSys.vecX();
Vector3d selectedElementY = selectedElementCoordSys.vecY();
Vector3d selectedElementZ = selectedElementCoordSys.vecZ();

Vector3d geometryX = selectedElementX;
Vector3d geometryZ = selectedElementZ;
Vector3d geometryY = geometryZ.crossProduct(geometryX);
geometryY.normalize();

//Set text position from selected point.
Point3d textPosition = _Map.getPLine(leader).ptEnd();
Vector3d textDirection = geometryX;

String commentsCatalogs[0];
commentsCatalogs.append(commentCatalogArea);
commentsCatalogs.append(commentCatalogLeader);

//Rotate text
if (textOrientation == 1)
{
	textDirection = selectedElementX;
}
else if (textOrientation == 2)
{
	textDirection = selectedElementY;
}
else if (textOrientation == 3)
{
	textDirection = geometryY;
}
Vector3d textUpDirection = selectedElementZ.crossProduct(textDirection);


_Pt0 = _Element[0].ptOrg();

if (commentCatalogs.find(commentCatalogArea) < 0)
{
	reportMessage(TN("|Catalog not found|"));
	eraseInstance();
	return;
}

Map geometryMaps[0];
Map geometryMapOutline;
Map geometryMapLeader;

//Set geometry map for outline/area
geometryMapOutline.setInt(geometryTypeKey, 2);
PLine areaOutline = _Map.getPLine(outline);
geometryMapOutline.setPLine(areaKey, areaOutline);
geometryMaps.append(geometryMapOutline);

//Set geometry map for leader
geometryMapLeader.setInt(geometryTypeKey, 3);
PLine leaderLine = _Map.getPLine(leader);
geometryMapLeader.setPLine(leaderKey, leaderLine);
geometryMaps.append(geometryMapLeader);


//Add another category selection. And make that index the same, so it can be pickdup in the following for loop:



//if(_bOnDbCreated || _bOnDebug)
//{
	//loop over geometry maps and create comment for outline and leader.
	for (int index=0;index<geometryMaps.length();index++) 
	{ 
		Map geometryMap = geometryMaps[index];
		
		ModelMapComposeSettings modelmapFlags;
		
		// compose ModelMap
		ModelMap modelMap;
		
		Entity entities[0];
		entities.append(el);
		
		modelMap.setEntities(entities);
		modelMap.dbComposeMap(modelmapFlags);
		
		Map inputMap;
		inputMap.setMap(modelMapKey, modelMap.map());
		
		// Comment ID
		inputMap.setString(commentIdKey, createNewGuid());
		// Comment Geometry
		inputMap.setMap(geometryKey, geometryMap);
		
		// Comment Tags		
		inputMap.setString(loadFromCatalogKey, commentsCatalogs[index]);
		inputMap.setInt(showEditCommentsAfterAddModeKey, false);
		
		// Direction and alignment
		inputMap.setPoint3d(textOriginKey, textPosition);
		inputMap.setVector3d(textOrientationKey, textDirection);
		inputMap.setVector3d(textUpDirectionKey, textUpDirection);
		
		//Visualisation
		inputMap.setInt(visualisationKey, 1);
		
		Map outPutMap;
		outPutMap = callDotNetFunction2(strAssemblyPath, strType, addCommentFunction, inputMap);
		
		if (outPutMap.hasMap(modelMapKey))
		{
			// set some import flags
			ModelMapInterpretSettings modelmapImportFlags;
			modelmapImportFlags.resolveEntitiesByHandle(true); //default FALSE
			
			// interpret ModelMap
			modelMap.setMap(outPutMap.getMap(modelMapKey));
			modelMap.dbInterpretMap(modelmapImportFlags);
		}
		
		String strScriptName = "hsb_CommentDisplay";
		Vector3d vecUcsX(1, 0, 0);
		Vector3d vecUcsY(0, 1, 0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		
		lstEntities[0] = el;
		
		Map comments = outPutMap.getMap(commentsKey);
		for (int c = 0; c < comments.length(); c++)
		{
			Map comment = comments.getMap(c);
			mapTsl.setString(commentIdKey, comment.getString(commentIdKey));
			
			TslInst tslNew;
			tslNew.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}			
//}

eraseInstance();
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
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="Set element ptorg to use on _bOnInsert" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="1/24/2022 1:54:50 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Make selection of Pline valid by defining the ptMid of the PlaneProfile." />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="1/10/2022 12:50:42 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Create seperate catalogue selection for area and leader. " />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="1/10/2022 12:07:53 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Improve placement of area and leader using multiple geometry maps." />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="12/13/2021 5:36:21 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Initial version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="11/1/2021 1:16:45 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End