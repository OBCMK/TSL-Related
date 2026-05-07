#Version 8
#BeginDescription
Modified by: Mick Kelly
Date: 19.08.2019  -  version 1.08
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 9
#MinorVersion 10
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2009 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena
* date: 31.10.2018
* version 1.0: Release Version
*
* Modified by: Alberto Jena
* date: 07.11.2018
* version 1.1: Changes to nailing solution  
*
* Modified by: Mick Kelly
* date: 08.11.2018
* version 1.2: Inclusion of SW properties & adjustments to display of text 
*
* Modified by: Alberto Jena
* date: 11.11.2018
* version 1.3: Inclusion of option to define sheet colour and auto inclusion of shear wall length.  
*
* Modified by: Mick Kelly
* date: 26.11.2018
* version 1.4: Changes to text displayed - 2 to 3 lines - set display set to zone 5 - Fixing Down option changed
*
* Modified by: Mick Kelly
* date: 25.03.2019 
* version 1.5: Default Colour set to "3". DIMSTYLE has been defaulted to ENK_ShearWall
*
* Modified by: Robert Pol
* date: 05.06.2019 
* version 1.6: Change tsl name to ENK
*
* Modified by: Mick Kelly
* date: 19.08.2019 
* version 1.8: Inclusion of a main reference to allow us to handle the differences of the fixings per level of the building. 
*
*
* Modified by: Mick Kelly
* date: 05.10.2020 
* version 1.9: Check on name of nailing TSL.  
*
*/

Unit(1,"mm"); // script uses mm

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
String horizontalTextAlignmentKey = "HorizontalTextAlignment";
String verticalTextAlignmentKey = "VerticalTextAlignment";
String visualisationKey = "Visualisation";

int nValidZones[]={1,2,3,4,5,6,7,8,9,10};
int nRealZones[]={1,2,3,4,5,-1,-2,-3,-4,-5};

String shearWallMainReferences[0];
String shearWallReferences[0];
Map shearWallDataMaps[0];
Map shearWallDataSet = subMapXProject("ShearWallData[]");
for(int m=0;m<shearWallDataSet.length();m++)
{
	Map shearWallData = shearWallDataSet.getMap(m);
	String shearWallMainReference = shearWallData.getString("ShearWallMainReference");
	shearWallMainReferences.append(shearWallMainReference);
	shearWallDataMaps.append(shearWallData);
}
PropString shearWallMainReference(2, shearWallMainReferences, T("|Shear Wall Reference|"));

PropDouble dOffset (0, U(100, 7), T("|Offset|"));
PropInt nColor(0,1,T("|Text Color|"));
PropInt nZone (1, nValidZones, T("|Nailing Zone|"), 0); nZone.setCategory(T("|Nailing|"));
PropInt nSheetColor(2,3,T("|Sheet Color Overwrite|"));

if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	if( insertCycleCount()>1 )
	{
		eraseInstance();
		return;
	}

	if (_kExecuteKey=="")
		showDialog();

	_Element.append(getElement(T("Please select a Element")));
	_Pt0=getPoint(T("Pick Starting Point"));
	_PtG.append(getPoint(T("Pick End Point")));

	_Map.setInt("ExecutionMode",0);
	_Map.setString("CommentId", createNewGuid());

	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

int nZoneIndex = nRealZones[nValidZones.find(nZone, 99)];

Map shearWallData = shearWallDataMaps[shearWallMainReferences.find(shearWallMainReference, 0)];
String sSWLabel = shearWallData.getString("ShearWallReference");
String sSWHolddown = shearWallData.getString("HoldDown");
double dSpacingEdge = shearWallData.getDouble("EdgeNailSpacing");
double dSpacingCenter = shearWallData.getDouble("FieldNailSpacing");

if (nZoneIndex==99)
{ 
	eraseInstance();
	return;
}

ElementWallSF el= (ElementWallSF) _Element[0];

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
//_Pt0=csEl.ptOrg();

if (!_Map.hasString("CommentId"))
{
	_Map.setString("CommentId", createNewGuid());
}
String commentId = _Map.getString("CommentId");
_Map=Map();
_Map.setString("CommentId", commentId);


PlaneProfile ppThisElement = el.profBrutto(0);
LineSeg lsHeight = ppThisElement.extentInDir(vy);

double dElementHeight = vy.dotProduct(lsHeight.ptEnd() - lsHeight.ptStart());

//Beam bmAll[]=el.beam();
//Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
//Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAll);
//if (bmVer.length()<1)	
//{
//	return;
//}
//double dBeamWidth=bmVer[0].dD(vx);
//double dBeamHeight=bmVer[0].dD(vz);

Plane plnZ (csEl.ptOrg(), vz);
Plane plnY (csEl.ptOrg(), vy);

Point3d ptStart=_Pt0;
Point3d ptEnd=_PtG[0];

ptStart=plnZ.closestPointTo(ptStart);
ptEnd=plnZ.closestPointTo(ptEnd);

ptStart=plnY.closestPointTo(ptStart);
ptEnd=plnY.closestPointTo(ptEnd);

Vector3d vAux=ptEnd-ptStart;
vAux.normalize();

if (vx.dotProduct(vAux)<0)
{
	Point3d ptA=ptStart;
	ptStart = ptEnd;
	ptEnd = ptA;
}

_Pt0=ptStart;
_PtG[0]=ptEnd;

double dShearWallLength = (ptStart - ptEnd).length();
String sSWLength; 
sSWLength.formatUnit(dShearWallLength, _kLength);

Map mpNailingOverwrite();
mpNailingOverwrite.setInt("Zone", nZoneIndex);
mpNailingOverwrite.setPoint3d("Start", ptStart);
mpNailingOverwrite.setPoint3d("End", ptEnd);
mpNailingOverwrite.setDouble("Perimeter", dSpacingEdge);
mpNailingOverwrite.setDouble("Intermediate", dSpacingCenter);

_Map.setMap("NailingOverwrite", mpNailingOverwrite);

Sheet shThisZone[] = el.sheet(nZoneIndex);

int nDefaultColor = el.zone(nZoneIndex).color();

//nSheetColor
LineSeg lsThisArea(ptStart, ptEnd + vy * dElementHeight);
PLine plShear (vz);
plShear.createRectangle(lsThisArea, vx, vy);

PlaneProfile ppShearArea(plnZ);
ppShearArea.joinRing(plShear, false);

for (int i=0; i<shThisZone.length(); i++)
{ 
	Sheet sh = shThisZone[i];
	PlaneProfile ppThisSheet = sh.profShape();
	int nSuccess = ppThisSheet.intersectWith(ppShearArea);
	if (nSuccess && ppThisSheet.area()>U(1, 0.1)*U(1, 0.1))
	{ 
		sh.setColor(nSheetColor);
	}
	else
	{
		sh.setColor(nDefaultColor);
	}
}


Display dp(nColor);
dp.dimStyle("ENK_ShearWall");
LineSeg ls (_Pt0+vz*dOffset, _PtG[0]+vz*dOffset);
LineSeg ls1 (_Pt0+vz*(dOffset-U(10,0.5)), _Pt0+vz*(dOffset+U(10,0.5)));
dp.draw("Type " + sSWLabel +" - Length " + sSWLength, ls.ptMid(), vx, -vz, 0, -1.5);
dp.draw("Fix down - " + sSWHolddown, ls.ptMid(), vx, -vz, 0, -4.5);
dp.draw("Sheath Nailing @ Edge " + dSpacingEdge +"in / Field " + dSpacingCenter + "in", ls.ptMid(), vx, -vz, 0, -7.5);
dp.draw(ls);
dp.draw(ls1);
dp.addViewDirection(vy);
dp.showInDxa(true);

Display dp2(nColor);
dp2.dimStyle("ENK_ShearWall");
LineSeg lsB (_Pt0+vy*(dElementHeight+U(50, 2)), _PtG[0]+vy*(dElementHeight+U(50, 2)));
LineSeg lsB1 (_Pt0+vy*(dElementHeight+U(50, 2))-vy*(U(10,0.5)), _Pt0+vy*(dElementHeight+U(50, 2))+vy*(U(10,0.5)));
dp2.draw(lsB);
dp2.draw(lsB1);
dp2.draw("Type " + sSWLabel +" - Length " + sSWLength, lsB.ptMid(), vx, vy, 0, 7.5);
dp2.draw("Fix down - " + sSWHolddown, lsB.ptMid(), vx, vy, 0, 4.5);
dp2.draw("Sheath Nailing@ Edge " + dSpacingEdge +"in / Field " + dSpacingCenter +"in", lsB.ptMid(), vx, vy, 0, 1.5);
dp2.addViewDirection(vz);
dp2.addViewDirection(-vz);
dp2.showInDxa(true);

TslInst tslAll[]=el.tslInstAttached();
for (int i=0; i<tslAll.length(); i++)
{
	if ( tslAll[i].scriptName() == "ENK_Apply Naillines to Elements NEW" )
	{
		tslAll[i].recalc();
	}
}

/* when the ENK_Apply Naillines to Elements is corrected, then we will switch back to the option below. 
{
	if ( tslAll[i].scriptName() == "ENK_Apply Naillines to Elements" )
	{
		tslAll[i].recalc();
	}
}
*/

ModelMapComposeSettings mmFlags;

// compose ModelMap
ModelMap mm;

Entity ents[0];
ents.append(el);
	
mm.setEntities(ents);
mm.dbComposeMap(mmFlags);

String strAssemblyPath = _kPathHsbInstall + "\\Utilities\\CadUtilities\\hsbCommentManagement\\hsbCommentManagement.dll";
String strType = "hsbSoft.Cad.UI.CommentManager";
String updateAddCommentFunction = "UpdateAddComment";

Map mapIn;
mapIn.setMap(modelMapKey, mm.map());

// Comment ID
mapIn.setString(commentIdKey, commentId);
// Comment Geometry
Map geometryMap;
geometryMap.setInt(geometryTypeKey, 1);
Point3d start = _Pt0 + vy * (dElementHeight + U(50, 2));
Point3d end = _PtG[0] + vy * (dElementHeight + U(50, 2));
geometryMap.setPoint3d(startPointKey, start);
geometryMap.setPoint3d(endPointKey, end);
mapIn.setMap(geometryKey, geometryMap);
// Comment Tags
mapIn.setString("Tags", "ShearWall, Test");
// Comment Lines
String text =  	"Type " + sSWLabel + " - Length " + sSWLength + 
			"\nFix down - " + sSWHolddown + 
			"\nSheath Nailing @ Edge " + dSpacingEdge + "in / Field " + dSpacingCenter + "in";
mapIn.setString("Text", text);
// Direction and alignment
double textHeight = dp.textHeightForStyle("HSB", "ENK_ShearWall");
mapIn.setPoint3d(textOriginKey, (start + end) / 2 + vy * 0.25 * textHeight);
mapIn.setVector3d(textOrientationKey, vx);
mapIn.setInt(horizontalTextAlignmentKey, 1);
mapIn.setInt(verticalTextAlignmentKey, 0);

mapIn.writeToDxxFile("C:\\Temp\\ToCommentManagerFromManagementTsl.dxx");
Map mapOut;
mapOut = callDotNetFunction2(strAssemblyPath, strType, updateAddCommentFunction, mapIn);

if (mapOut.hasMap(modelMapKey))
{
	// set some import flags
	ModelMapInterpretSettings mmImportFlags;
	mmImportFlags.resolveEntitiesByHandle(TRUE); //default FALSE
	
	// interpret ModelMap
	mm.setMap(mapOut.getMap(modelMapKey));
	//mm.writeToDxxFile("C:\\temp\\test.dxx");
	mm.dbInterpretMap(mmImportFlags);
}
//// Comment saved.

assignToElementGroup(el, TRUE, 5, 'I');


assignToElementGroup(el, TRUE, 5, 'I');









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