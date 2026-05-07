#Version 8
#BeginDescription
#Versions:
4.2 07.02.2023 HSB-17864: project grips at planes on insert
4.1 07.02.2023 HSB-17864: add grip points to control separately top and elevation view; add trigger to reset location 
Version 4.0 23-1-2023 Optimize the placement of the text to the top of the element in the frontview. Ronald van Wijngaarden
Version 3.9 16-1-2023 Add option to move the text using a grippoint and showing a leader. Not moving the line defining the width of the area. Ronald van Wijngaarden
Version 3.8 24-1-2022 Update/ merge this tsl with the changes as done in ENK_ShearWall tsl.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 4
#MinorVersion 3
#KeyWords Entekra,Sheathing,Text,Display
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
* Modified by: Anno Sportel
* date: 11.02.2020 
* version 2.0: Replace elevation text with a comment (Comment Management)
*
* Modified by: Ronald van Wijngaarden
* date: 08.02.2021
* version 2.1: Add check for minimum sheet width in shearwall. Display X when sheetsize is exeeded.
*
* Modified by: Robert Pol
* date: 22.02.2021
* version 3.0: Use map from shearwalltable to set minimum width and create tsl for detail assignment
*
* Modified by: Robert Pol
* date: 23.02.2021
* version 3.1: Get min sheet with from main map.
*
* Modified by: Robert Pol
* date: 08.03.2021
* version 3.2: Fix bug in name of detail script
*
* Modified by: Robert Pol
* date: 08.03.2021
* version 3.3: Remove tsl when no PTG[0]
*
* Modified by: Robert Pol
* date: 08.03.2021
* version 3.4: Re-add display for front and setting of the material and thickness 
*
* Modified by: Robert Pol
* date: 08.03.2021
* version 3.5: Fix typo for getting thickness and material from the map
*
* Modified by: Robert Pol
* date: 09.03.2021
* version 3.6: FormatUnit on sheet thickness
*
* Modified by: Robert Pol
* date: 09.03.2021
* version 3.7: Minimum thickness should come from main map
*/

//#Versions:
// 4.2 07.02.2023 HSB-17864: project grips at planes on insert Author: Marsel Nakuci
// 4.1 07.02.2023 HSB-17864: add grip points to control separately top and elevation view; add trigger to reset location Author: Marsel Nakuci
//4.0 23-1-2023 Optimize the placement of the text to the top of the element in the frontview. Ronald van Wijngaarden
//3.9 16-1-2023 Add option to move the text using a grippoint and showing a leader. Not moving the line defining the width of the area. Ronald van Wijngaarden
//3.8 24-1-2022 Update/ merge this tsl with the changes as done in ENK_ShearWall tsl.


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

if (_bOnInsert)
{
	if ( insertCycleCount() > 1 )
	{
		eraseInstance();
		return;
	}
	
	if (_kExecuteKey == "")
		showDialog();
	
	_Element.append(getElement(T("Please select a Element")));
	//	_Pt0=getPoint(T("Pick Starting Point"));
	//	_PtG.append(getPoint(T("Pick End Point")));
	if (_Element.length()==0)
	{
		eraseInstance();
		return;
	}
	_PtG.append(getPoint(T("Pick Start Point")));
	_PtG.append(getPoint(T("Pick End Point")));
	CoordSys csEl = _Element[0].coordSys();
	Plane plnZ (csEl.ptOrg(), _Element[0].vecZ());
	Plane plnY (csEl.ptOrg(), _Element[0].vecZ());
	if(_PtG.length()<2)
	{ 
		reportMessage("\n"+scriptName()+" "+T("|Two points needed|"));
		eraseInstance();
		return;
	}
	_PtG[0] = plnZ.closestPointTo(_PtG[0]);
	_PtG[0] = plnY.closestPointTo(_PtG[0]);
	_PtG[1] = plnZ.closestPointTo(_PtG[1]);
	_PtG[1] = plnY.closestPointTo(_PtG[1]);
	_Pt0=.5*(_PtG[0] + _PtG[1]);
	_Map.setInt("ExecutionMode",0);
	
// Store the default points as absolute
	_Map.setPoint3d("ptg0",_PtG[0],_kAbsolute);
	_Map.setPoint3d("ptg1",_PtG[1],_kAbsolute);
//	_Map.setString("CommentId", createNewGuid());
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}
_ThisInst.setAllowGripAtPt0(false);
int nZoneIndex = nRealZones[nValidZones.find(nZone, 99)];

Map shearWallData = shearWallDataMaps[shearWallMainReferences.find(shearWallMainReference, 0)];
String sSWLabel = shearWallData.getString("ShearWallReference");
String sSWHolddown = shearWallData.getString("HoldDown");
double dSpacingEdge = shearWallData.getDouble("EdgeNailSpacing");
double dSpacingCenter = shearWallData.getDouble("FieldNailSpacing");
double dMinimumSheetWidth = shearWallDataSet.getDouble("MinimalSheathingWidth");
double dSheatingThickness = shearWallData.getDouble("SheathingMaterialThickness");
String sBottomPlateDetail = shearWallData.getString("ShearWallBottomPlateDetail");
String sSheatingMaterial = shearWallData.getString("SheathingMaterial");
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

if (_PtG.length() < 1)
{
	eraseInstance();
	return;
}

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

// remove legacy comment
if (!_Map.hasString("CommentId"))
{
	Map commentsMapX = el.subMapX(commentsMapKey);
	Map commentsMap = commentsMapX.getMap(commentsKey);
	for (int index=0;index<commentsMap.length();index++) 
	{ 
		Map commentMap = commentsMap.getMap(index);
		if (!commentMap.hasString(commentIdKey)) continue;
		String id=commentMap.getString(commentIdKey);
		if (id!=_Map.getString("CommentId")) continue;
		commentsMap.removeAt(index, true);
		break;
	}
	commentsMapX.setMap(commentsKey, commentsMap);
	el.setSubMapX(commentsMapKey, commentsMapX);
	_Map.removeAt("CommentId", true);
}

PlaneProfile ppThisElement = el.profBrutto(0);
LineSeg lsHeight = ppThisElement.extentInDir(vy);

double dElementHeight = vy.dotProduct(lsHeight.ptEnd() - lsHeight.ptStart());

Plane plnZ (csEl.ptOrg(), vz);
Plane plnY (csEl.ptOrg(), vy);

if(!_Map.hasPoint3d("ptg0") || !_Map.hasPoint3d("ptg1"))
{ 
// default points not saved on insert
	
	if(_PtG.length()==0)
	{ 
		reportMessage("\n"+scriptName()+" "+T("|Unexpected: No grip point found|"));
		eraseInstance();
		return;
	}
	_Map.setPoint3d("ptg0",_Pt0,_kAbsolute);
	_Map.setPoint3d("ptg1",_PtG[0],_kAbsolute);
	Point3d ptg0;
	if(_PtG.length()>0)
	{ 
		ptg0 = _PtG[0];
		_PtG[0] = _Pt0;
	}
	if(_PtG.length()>1)
	{ 
		_PtG[1] = ptg0;
	}
	else
	{ 
		_PtG.append(ptg0);
	}
	_Pt0=.5*(_PtG[0]+_PtG[1]);
}
if(_PtG.length()<2)
{ 
	reportMessage("\n"+scriptName()+" "+T("|2 grip points needed|"));
	eraseInstance();
	return;
}

//Point3d ptStart=_Pt0;
//Point3d ptEnd=_PtG[0];

Point3d ptStart=_PtG[0];
Point3d ptEnd=_PtG[1];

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

//_Pt0=ptStart;
//_PtG[0]=ptEnd;

_PtG[0]=ptStart;
_PtG[1]=ptEnd;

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

if (sBottomPlateDetail.length() > 0)
{
	// prepare tsl cloning
	TslInst tslNew;
	Vector3d vecXTsl= _XE;
	Vector3d vecYTsl= _YE;
	GenBeam gbsTsl[] = {};
	Entity entsTsl[0];
	entsTsl.append(el);
	Point3d ptsTsl[] = {};
	int nProps[]={};
	double dProps[]={};
	String sProps[]={};
	Map mapTsl;	
	String sScriptname = "ENK_hsbExtraDetails";
	
	ptsTsl.append(el.coordSys().ptOrg());
	
	tslNew.dbCreate(sScriptname,vecXTsl, vecYTsl, gbsTsl, entsTsl, ptsTsl, sBottomPlateDetail, true, mapTsl, "", "");
}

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
		sh.setName(sSheatingMaterial);	
		sh.setMaterial(sSheatingMaterial);
		sh.setDH(dSheatingThickness);
	}
	else
	{
		sh.setColor(nDefaultColor);
	}
}

Display dp(nColor);
Point3d ptTextMid;
//double dDistance = vx.dotProduct((_PtG[0] + vz * dOffset) - (_Pt0 + vz * dOffset));
double dDistance=vx.dotProduct((_PtG[1]+vz*dOffset)-(_PtG[0]+vz*dOffset));
//ptTextMid = (_Pt0 + vz * dOffset + _PtG[0] + vz * dOffset) * 0.5;
ptTextMid=(_PtG[0]+vz*dOffset+_PtG[1]+vz*dOffset)*0.5;

if(_PtG.length()<3) 
{
// top view
	_PtG.append(ptTextMid);
}
if(_PtG.length()<4) 
{
// elevation view
	Point3d ptt=.5*(_PtG[0]+_PtG[1]);
	ptt+=vy*(dElementHeight+U(50, 2));
	_PtG.append(ptt);	
}


Plane pnTopView(el.ptOrg(),vy);
_PtG[2]=pnTopView.closestPointTo(_PtG[2]);
Plane pnElevationView(el.ptOrg(),vz);
_PtG[3]=pnElevationView.closestPointTo(_PtG[3]);

//LineSeg ls (_Pt0+vz*dOffset, _PtG[0]+vz*dOffset);
LineSeg ls (_PtG[0]+vz*dOffset, _PtG[1]+vz*dOffset);
//LineSeg ls1 (_Pt0+vz*(dOffset-U(10,0.5)), _Pt0+vz*(dOffset+U(10,0.5)));
LineSeg ls1 (_PtG[0]+vz*(dOffset-U(10,0.5)), _PtG[0]+vz*(dOffset+U(10,0.5)));
LineSeg leader (ptTextMid, _PtG[2]);
dp.draw(leader);

dp.dimStyle("ENK_ShearWall");
Point3d textPosition = _PtG[2];


String sText="Type " + sSWLabel +" - Length " + sSWLength;
sText+="\P"+"Fix down - " + sSWHolddown;
sText+="\P"+"Sheath Nailing @ Edge " + dSpacingEdge +"in / Field " + dSpacingCenter + "in";
sText+="\P"+"Sheathing: " + sSheatingMaterial +" - "+ String().formatUnit(dSheatingThickness, _kLength);


//dp.draw("Type " + sSWLabel +" - Length " + sSWLength, textPosition, vx, -vz, 0, -1.5);
//dp.draw("Fix down - " + sSWHolddown, textPosition, vx, -vz, 0, -4.5);
//dp.draw("Sheath Nailing @ Edge " + dSpacingEdge +"in / Field " + dSpacingCenter + "in", textPosition, vx, -vz, 0, -7.5);
//dp.draw("Sheathing: " + sSheatingMaterial +" - "+ String().formatUnit(dSheatingThickness, _kLength), textPosition, vx, -vz, 0, -10.5);

dp.draw(sText,textPosition, vx, -vz, 0, -1.0);

dp.draw(ls);
dp.draw(ls1);
dp.addViewDirection(vy);
dp.showInDxa(false); // should not be shown in make client

Display dp2(nColor);
dp2.dimStyle("ENK_ShearWall");

//LineSeg lsB (_Pt0+vy*(dElementHeight+U(50, 2)), _PtG[0]+vy*(dElementHeight+U(50, 2)));
LineSeg lsB (_PtG[0]+vy*(dElementHeight+U(50, 2)), _PtG[1]+vy*(dElementHeight+U(50, 2)));
//LineSeg lsB1 (_Pt0+vy*(dElementHeight+U(50, 2))-vy*(U(10,0.5)), _Pt0+vy*(dElementHeight+U(50, 2))+vy*(U(10,0.5)));
LineSeg lsB1 (_PtG[0]+vy*(dElementHeight+U(50, 2))-vy*(U(10,0.5)), _PtG[0]+vy*(dElementHeight+U(50, 2))+vy*(U(10,0.5)));
//LineSeg leaderB (ptTextMid+vy*(dElementHeight+U(50, 2)), _PtG[2] +  vy*(dElementHeight+dOffset));
LineSeg leaderB (ptTextMid+vy*(dElementHeight+U(50, 2)), _PtG[3] );
dp2.draw(leaderB);

//Point3d textPositionB = _PtG[2]+vy*(dElementHeight+dOffset);
Point3d textPositionB = _PtG[3];
dp2.draw(lsB);
dp2.draw(lsB1);
//dp2.draw("Type " + sSWLabel +" - Length " + sSWLength, textPositionB, vx, vy, 0, 10.5);
//dp2.draw("Fix down - " + sSWHolddown, textPositionB, vx, vy, 0, 7.5);
//dp2.draw("Sheath Nailing@ Edge " + dSpacingEdge +"in / Field " + dSpacingCenter +"in", textPositionB, vx, vy, 0, 4.5);
//dp2.draw("Sheathing: " + sSheatingMaterial + " - "+ String().formatUnit(dSheatingThickness, _kLength), textPositionB, vx, vy, 0, 1.5);

dp2.draw(sText,textPositionB, vx, vy, 0, 1);

dp2.addViewDirection(vz);
dp2.addViewDirection(-vz);
dp2.showInDxa(true);

TslInst tslAll[]=el.tslInstAttached();
for (int i=0; i<tslAll.length(); i++)
{
	if ( tslAll[i].scriptName() == "ENK_Apply Naillines to Elements NEW" ||
		tslAll[i].scriptName() == "ENK_Apply Naillines to Elements")
	{
		tslAll[i].recalc();
	}
}

assignToElementGroup(el, TRUE, 5, 'I');

//Check sheets in shearwall for minimum width
Display dpSizeCheck(1);
Sheet sheetsToCheck[] = el.sheet(nZoneIndex);
Point3d insideElement = csEl.ptOrg();
insideElement.vis();
Point3d outsideElement = insideElement - vz * el.dBeamWidth();
outsideElement.vis();

if (dMinimumSheetWidth != 0)
{
	for (int s = 0; s < sheetsToCheck.length(); s++)
	{
		Sheet sheetToCheck = sheetsToCheck[s];
		if (abs(sheetToCheck.vecZ().dotProduct(vz)) < 1 - vectorTolerance || vz.dotProduct(insideElement - sheetToCheck.ptCen()) * vz.dotProduct(outsideElement - sheetToCheck.ptCen()) < 0) continue;
		if (vx.dotProduct(sheetToCheck.ptCen() - ptStart) * vx.dotProduct(sheetToCheck.ptCen() - ptEnd) < 0 && sheetToCheck.realBody().lengthInDirection(vx) < dMinimumSheetWidth)
		{
			Point3d shPtCenter = sheetToCheck.ptCen();
			double shWidth = sheetToCheck.realBody().lengthInDirection(vx);
			double shHeight = sheetToCheck.realBody().lengthInDirection(vy);
			
			LineSeg firstLine (shPtCenter - vx * (shWidth / 2) + vy * (shHeight / 2), shPtCenter + vx * (shWidth / 2) - vy * (shHeight / 2)); 
			LineSeg secondLine (shPtCenter + vx * (shWidth / 2) + vy * (shHeight / 2), shPtCenter - vx * (shWidth / 2) - vy * (shHeight / 2)); 
			
			dpSizeCheck.draw(firstLine);
			dpSizeCheck.draw(secondLine);
			
			//Draw circly for topview
			PLine circle1;
			PLine circle2;
			circle1.createCircle(shPtCenter, vy, U(8));
			circle2.createCircle(shPtCenter, vy, U(2));
			
			dpSizeCheck.draw(circle1);
			dpSizeCheck.draw(circle2);	
		}		
	}//next s
}
//_Map.getPoint3d("ptg0").vis(3);
//region Trigger Reset
	String sTriggerReset = T("|Reset|");
	addRecalcTrigger(_kContextRoot, sTriggerReset );
	if (_bOnRecalc && _kExecuteKey==sTriggerReset)
	{
//		_PtG[0]=_Map.getPoint3d("ptg0");
//		_PtG[1]=_Map.getPoint3d("ptg1");
		_PtG[2]=(_PtG[0]+_PtG[1])*0.5+vz*dOffset;
		_PtG[3]=(_PtG[0]+_PtG[1])*0.5+vy*(dElementHeight+U(50, 2));
		setExecutionLoops(2);
		return;
	}//endregion	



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
      <str nm="COMMENT" vl="HSB-17864: project grips at planes on insert" />
      <int nm="MAJORVERSION" vl="4" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="2/7/2023 6:16:52 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-17864: add grip points to control separately top and elevation view; add trigger to reset location" />
      <int nm="MAJORVERSION" vl="4" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="2/7/2023 4:15:37 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Optimize the placement of the text to the top of the element in the frontview." />
      <int nm="MAJORVERSION" vl="4" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="1/23/2023 10:40:13 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add option to move the text using a grippoint and showing a leader. Not moving the line defining the width of the area." />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="9" />
      <str nm="DATE" vl="1/16/2023 2:38:53 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Update/ merge this tsl with the changes as done in ENK_ShearWall tsl." />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="8" />
      <str nm="DATE" vl="1/24/2022 12:03:25 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Minimum thickness should come from main map" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="7" />
      <str nm="DATE" vl="3/9/2021 4:37:04 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="FormatUnit on sheet thickness" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="6" />
      <str nm="DATE" vl="3/9/2021 2:42:30 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Fix typo for getting thickness and material from the map" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="3/8/2021 6:05:48 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Re-add display for front and setting of the material and thickness " />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="3/8/2021 5:05:23 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Remove tsl when no PTG[0]" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="3/8/2021 4:43:23 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Fix bug in name of detail script" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="3/8/2021 4:28:32 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Get min sheet with from main map." />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="2/23/2021 10:10:08 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Use map from shearwalltable to set minimum width and create tsl for detail assignment" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="2/22/2021 4:26:55 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End