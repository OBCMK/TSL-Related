#Version 8
#BeginDescription
Last modified by: Robert Pol (support.nl@hsbcad.com)
20.04.2021 - version 1.03

1.4 26/07/2021 Add dimension info Author: Robert Pol

Version1.5 9-8-2021 Add description properties. And add change for the BOM done by Robert , Author Ronald van Wijngaarden

Version1.6 11-8-2021 Make topview text and frontview text independently adjustable. Make the offset properties only active in the insert, because the _PtG can be moved after insert. , Author Ronald van Wijngaarden

Version1.7 11-8-2021 Change offset for ruler line , Author Ronald van Wijngaarden
#End
#Type O
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Distributes anchors for wall elements. Is created by the tsl ENK_G-AchorDistribution
/// </summary>


/// <remark Lang=en>
/// 
/// </remark>

/// </history>
double pointTolerance = U(.1, "mm");
String sNoYes[] = {T("|No|"),T("|Yes|")};
String sAlign[] = { T("|Front|"), T("|Center|"), T("|Back|")};
String category = T("|Hardware|");

String sBlockName=T("|BlockName|");	
PropString pBlockName(0, _BlockNames, sBlockName);	
pBlockName.setDescription(T("|Defines the BlockName|"));
pBlockName.setCategory(category);

String hardwareCatalogs[] = HardWrComp().getListOfCatalogNames();
PropString hardWareSubComponentCatalog (4, hardwareCatalogs, T("|Hardware catalog|"));
hardWareSubComponentCatalog.setCategory(category);

PropString hardWareComment (5, "", T("|Hardware comment|"));
hardWareComment.setCategory(category);

category = T("|Geometry|");
String sFlipX=T("|Flip X|");	
PropString pFlipX(1, sNoYes, sFlipX);	
pFlipX.setDescription(T("|Flip in X direction|"));
pFlipX.setCategory(category);

PropDouble rotateX(0, 0, T("|Rotate X|"));
rotateX.setFormat(_kAngle);
rotateX.setDescription(T("|Rotation over X- axis|"));
rotateX.setCategory(category);

String sFlipY=T("|Flip Y|");	
PropString pFlipY(2, sNoYes, sFlipY);	
pFlipY.setDescription(T("|Flip in Y direction|"));
pFlipY.setCategory(category);

String sFlipZ=T("|Flip Z|");	
PropString pFlipZ(3, sNoYes, sFlipZ);	
pFlipZ.setDescription(T("|Flip in Z direction|"));
pFlipZ.setCategory(category);

PropDouble rotateZ(1, 0, T("|Rotate Z|"));
rotateZ.setFormat(_kAngle);
rotateZ.setDescription(T("|Rotation over Z- axis|"));
rotateZ.setCategory(category);

category = T("|Display|");
PropInt color (0, -1, T("|Color|"));
color.setCategory(category);

PropDouble textHeight (2, U(100), T("|Text height|"));
textHeight.setCategory(category);

category = T("|Text frontview|");
PropDouble rotateFrontview (3, U(90), T("|Rotate frontview text|"));
rotateFrontview.setFormat(_kAngle);
rotateFrontview.setCategory(category);

PropString alignTextFrontview (7, sAlign, T("|Align frontview text|"), 0);
alignTextFrontview.setCategory(category);

PropDouble offsetTextFrontviewHorizontal (5, U(0), T("|Offset frontview text horizontally|"));
offsetTextFrontviewHorizontal.setCategory(category);

PropDouble offsetTextFrontviewVertical (7, U(0), T("|Offset frontview text vertically|"));
offsetTextFrontviewVertical.setCategory(category);

PropString showLeaderTextFrontview (9, sNoYes, T("|Show leader frontview text|"), 0);
showLeaderTextFrontview.setCategory(category);

category = T("|Text topview|");
PropDouble rotateTopview (4, U(0), T("|Rotate topview text|"));
rotateTopview.setFormat(_kAngle);
rotateTopview.setCategory(category);

PropString alignTextTopview (8, sAlign, T("|Align topview text|"), 0);
alignTextTopview.setCategory(category);

PropDouble offsetTextTopviewHorizontal (8, U(0), T("|Offset topview text horizontally|"));
offsetTextTopviewHorizontal.setCategory(category);

PropDouble offsetTextTopviewVertical (6, U(0), T("|Offset topview text vertically|"));
offsetTextTopviewVertical.setCategory(category);

PropString showLeaderTextTopview (10, sNoYes, T("|Show leader topview text|"), 0);
showLeaderTextTopview.setCategory(category);

PropString dimStyle (6, _DimStyles, T("|Dimension Style|"));
dimStyle.setCategory(category);

Block block (pBlockName);
Display dp(-1);
dp.color(color);
dp.dimStyle(dimStyle);
dp.textHeight(textHeight);

Display dpFrontView(1);
dpFrontView.dimStyle(dimStyle);
dpFrontView.textHeight(textHeight);

Display dpTopView(2);
dpTopView.dimStyle(dimStyle);
dpTopView.textHeight(textHeight);

String strJigAction1 = "strJigAction1";
if (_bOnJig && _kExecuteKey==strJigAction1) 
{
	Point3d ptBase = _Map.getPoint3d("_PtBase"); //set by second argument in PrPoint	
	Point3d ptJig = _Map.getPoint3d("_PtJig"); //running point
	
	Vector3d vecX = ptJig - ptBase;
	vecX.normalize();
	Vector3d vecZ = _ZE;
	Vector3d vecY  = vecX.crossProduct(vecZ);
	
	Display dpJ(-1);
	int flipX = pFlipX == T("Yes") ? - 1 : 1;
	int flipY = pFlipY == T("Yes") ? - 1 : 1;
	int flipZ = pFlipZ == T("Yes") ? - 1 : 1;
	
	Vector3d rotatedX = vecX.rotateBy(rotateZ, vecZ);
	Vector3d rotatedZ = vecZ.rotateBy(rotateX, rotatedX);
	Vector3d rotatedY = rotatedZ.crossProduct(rotatedX);
	
	dpJ.draw(block, ptBase, rotatedX * flipX, rotatedY * flipY, rotatedZ * flipZ);
	
	return;
}

// bOnInsert
if (_bOnInsert)
{
	if (insertCycleCount() == 1)
	{
		// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();
		
		if (sKey.length() > 0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for (int i = 0; i < sEntries.length(); i++)
				sEntries[i] = sEntries[i].makeUpper();
			if (sEntries.find(sKey) >- 1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(T("|_LastInserted|"));
		}
		else
			showDialog();
		
		setCatalogFromPropValues(T("|_LastInserted|"));
		
		_Element.append(getElement());
	}
	
	setPropValuesFromCatalog(T("|_LastInserted|"));
	_Pt0 = getPoint();
	Point3d ptLast = _Pt0;
	
	PrPoint ssP2(T("|Select rotation point|"), ptLast); //second argument will set _PtBase in map
	Map mapArgs;
	mapArgs.setPoint3d("ptBase", _Pt0); //add all the info you need for Jigging
	int nGoJig = - 1;
	while (nGoJig != _kOk && nGoJig != _kNone)
	{
		nGoJig = ssP2.goJig(strJigAction1, mapArgs);
		
		if (nGoJig == _kOk)
		{
			ptLast = ssP2.value(); //retrieve the selected point
			
		}
		else if (nGoJig == _kCancel)
		{
			eraseInstance(); //do not insert this instance
			return;
		}
	}	
	
	_Map.setPoint3d("RotationPoint", ptLast);
	_Map.setVector3d("VecZ", _ZE);

	return;
}
// end on insert	__________________

if(_Element.length() >0)
{
	_ThisInst.assignToElementGroup(_Element[0], true, 0, 'i');
}

if (_Map.hasPoint3d("RotationPoint"))
{
	_XE = _Map.getPoint3d("RotationPoint") - _Pt0;
	_XE.normalize();
	_ZE = _Map.getVector3d("VecZ");
	_YE = _XE.crossProduct(_ZE);
}

// Hardware//
// collect existing hardware
HardWrComp hwcs[] = _ThisInst.hardWrComps();

for (int i=hwcs.length()-1; i>=0 ; i--) 
{
	hwcs.removeAt(i);	
}

int flipX = pFlipX == T("Yes")? -1 : 1;
int flipY = pFlipY == T("Yes")? -1 : 1;
int flipZ = pFlipZ == T("Yes")? -1 : 1;
int showLeaderFrontview = showLeaderTextFrontview == T("|Yes|") ? 1 : 0;
int showLeaderTopview = showLeaderTextTopview == T("|Yes|") ? 1 : 0;

int textFrontview = 0;
if(alignTextFrontview != "Center") 
{
	textFrontview = alignTextFrontview == "Front" ? 1 : -1;
}
int textTopview = 0;
if(alignTextTopview != "Center") 
{
	textTopview = alignTextTopview == "Front" ? 1 : -1;
}

dp.showInDxa(true);
dpFrontView.showInDxa(true);
dpTopView.showInDxa(true);

Vector3d rotatedX = _XE.rotateBy(rotateZ, _ZE);
Vector3d rotatedZ = _ZE.rotateBy(rotateX, rotatedX);
Vector3d rotatedY = rotatedZ.crossProduct(rotatedX);

dp.draw(block, _Pt0, rotatedX * flipX, rotatedY * flipY, rotatedZ * flipZ);

Vector3d frontVye = _YE.rotateBy(rotateFrontview, _XE);
Vector3d frontVxe = _XE;
Vector3d frontVze = frontVye.crossProduct(_XE);

Vector3d topVye = _YE.rotateBy(rotateTopview, _ZE);
Vector3d topVxe = topVye.crossProduct(_ZE);
Vector3d topVze = _ZE;

if (_PtG.length() < 2)
{
	_PtG.append(_Pt0 - _ZE * (textHeight > 0 ? textHeight : dp.textHeightForStyle("hsbcad", dimStyle)) * 1.5 - frontVze * offsetTextFrontviewHorizontal - frontVye * offsetTextFrontviewVertical);
	_PtG.append(_Pt0 - _ZE * (textHeight > 0 ? textHeight : dp.textHeightForStyle("hsbcad", dimStyle)) * 1.5 - frontVxe * offsetTextTopviewVertical - frontVze * offsetTextTopviewHorizontal);
}

String displaytext = hardWareComment == "" ? pBlockName : pBlockName + "-" + hardWareComment;
Point3d textPointFront;
Point3d textPointTop;

//Get block dimensions
LineSeg blockExtends = block.getExtents();
Point3d ptStart = blockExtends.ptStart();
Point3d ptEnd = blockExtends.ptEnd();

double distanceYW = _ZW.dotProduct(ptEnd - ptStart);

if (_PtG.length() > 0)
{
	textPointFront = _PtG[0];
	dpFrontView.draw(displaytext, textPointFront, -frontVye, frontVze, textFrontview, 0, _kModel);
	dpFrontView.addViewDirection(frontVxe);
	dpFrontView.addViewDirection(-frontVxe);
	
	textPointTop = _PtG[1];
	dpTopView.draw(pBlockName, textPointTop, -topVye, topVxe, textTopview, 0, _kModel);
	dpTopView.addViewDirection(topVze);
	dpTopView.addViewDirection(-topVze);
	
	//Hardware comment in top view is on the second text line
	if(hardWareComment != "")
	{
		textPointTop -= -_XE *(textHeight > 0 ? textHeight : dp.textHeightForStyle("hsbcad", dimStyle)) * 1.5;	
		dpTopView.draw(hardWareComment, textPointTop, -topVye, topVxe, textTopview, 0, _kModel);
	}
}

if(showLeaderFrontview)
{
	LineSeg leaderTextFrontview (textPointFront - _ZW * U(20), _Pt0 + _ZW * distanceYW);
	dpFrontView.draw(leaderTextFrontview);	
}
if (showLeaderTopview)
{	
//	LineSeg leaderTextTopview (textPointTop + frontVxe * U(20), _Pt0);
	LineSeg leaderTextTopview (textPointTop, _Pt0);
	dpTopView.draw(leaderTextTopview);
}

// apppend component to the list of components
hwcs.append(HardWrComp().getHardWrCompsFromCatalog(pBlockName));

Map tslBoms;
for (int index=0;index<hwcs.length();index++) 
{ 
	HardWrComp hardwareComponent = hwcs[index]; 
	Map tslBom;
	tslBom.setString("Name", hardwareComponent.name());
	tslBom.setString("Type", hardwareComponent.model());
	tslBom.setString("Manufacturer", hardwareComponent.manufacturer());
	tslBom.setString("Fixings", hardWareSubComponentCatalog);
	tslBoms.appendMap("TSLBOM", tslBom);
}

hwcs.append(HardWrComp().getHardWrCompsFromCatalog(hardWareSubComponentCatalog));

String hsbDimensionInfoName = "Hsb_DimensionInfo";
String dimensionInfosName = "DimRequest[]";
String dimensionInfoName = "DimRequest";
String dimensionNameName = "Stereotype";
String dimensionPointsName = "Node[]";

Map dimensionInfoMap;
Map dimensionInfosMap;

TslInst blockEntities[] = block.tslInst();
for (int index=0;index<blockEntities.length();index++) 
{ 
	TslInst tsl = blockEntities[index]; 
	if (!tsl.bIsValid()) continue;
	if (tsl.scriptName() != "ENK_DimensionRequest") continue;
	Map dimensionRequestMap;
	
	Point3d dimensionPoint = tsl.ptOrg();
	dimensionPoint.transformBy(CoordSys(_Pt0, rotatedX * flipX, rotatedY * flipY, rotatedZ * flipZ));
	
	dimensionPoint.vis(3);
	String dimensionName = tsl.propString(0);
	Point3d dimensionPoints[] = {dimensionPoint};
	dimensionRequestMap.setPoint3dArray(dimensionPointsName, dimensionPoints);
	dimensionRequestMap.setString(dimensionNameName, dimensionName);
	dimensionInfosMap.appendMap(dimensionInfoName, dimensionRequestMap);
	
}
dimensionInfoMap.setMap(dimensionInfosName, dimensionInfosMap);
_ThisInst.setSubMapX(hsbDimensionInfoName, dimensionInfoMap);

_Map.setMap("TSLBOM[]", tslBoms);			
_ThisInst.setHardWrComps(hwcs);
String compareKey = pBlockName;
compareKey += hardWareSubComponentCatalog;
setCompareKey(compareKey);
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
      <str nm="Comment" vl="Change offset for ruler line" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="7" />
      <str nm="Date" vl="8/11/2021 10:24:10 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Make topview text and frontview text independently adjustable. Make the offset properties only active in the insert, because the _PtG can be moved after insert." />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="6" />
      <str nm="Date" vl="8/11/2021 10:12:30 AM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add description properties. And add change for the BOM done by Robert" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="5" />
      <str nm="Date" vl="8/9/2021 10:01:59 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add dimension info" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="4" />
      <str nm="Date" vl="7/26/2021 3:12:35 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add hardware and Bom" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="4/20/2021 5:04:54 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="Add rotation with jigging on insert" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="2" />
      <str nm="Date" vl="4/20/2021 11:48:07 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End