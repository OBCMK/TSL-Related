#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.03.2008  -  version 0.7





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 7
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 03.03.2008
* version 0.1: Pilot version
* version 0.2: Add section headers (name, description, thickness)
* version 0.3: Add list of profiles used for this filling
* date: 20.03.2008
* version 0.4: Add link to filling-profile combiner
* date: 21.03.2008
* version 0.5: Add an execution mode: '4 = Properties changed' 
* date: 22.03.2008
* version 0.6: Update properties after filling-profile combiner
* date: 24.03.2008
* version 0.7: Minor layout issue
*
*/

//Eps used for rounding issues
double dEps = Unit(.1,"mm");

//Name of table tsl
String sCatalogTSLName="Hsb_Op-FillingCatalogTable";
	
//Execution modes:
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = Properties changed

//Code
PropString sCode(0, "<code>", T("Code"));
//Name
PropString sName(1, "<name>", T("Name"));
//Description
PropString sDescription(2, "<description>", T("Description"));
//Thickness
PropDouble dFillingThickness(0, U(12), T("Thickness"));
//Hatch pattern
PropString sHatchPattern(3, _HatchPatterns, T("Hatch pattern"));
//Hatch scale
PropDouble dHatchScale(1, 100, T("Hatch scale"));
//Hatch color
PropInt nHatchColor(0, 5, T("Hatch color"));

//Find information of profiles
String sAllValidProfiles;
String arSProfileCode[0];
double arDFillingDepth[0];
//Read the information of the profiles from the map
if( _Map.hasMap("Profile[]") ){
	Map mapValidProfiles =  _Map.getMap("Profile[]");
	for( int i=0;i<mapValidProfiles.length();i++ ){
		if( !mapValidProfiles.hasMap(i) )continue;

		Map mapProfile = mapValidProfiles.getMap(i);
		String sThisCode = mapProfile.getString("Code");
		sAllValidProfiles += (sThisCode + ";");
		arSProfileCode.append(sThisCode);
		arDFillingDepth.append(mapProfile.getDouble("FillingDepth"));
	}
}
else{
	Map mpRead;
	mpRead.readFromXmlFile(_kPathHsbCompany+"\\hsbOpening\\ProfileCatalog.xml");
	for( int i=0; i<mpRead.length(); i++ ){
		if( mpRead.hasMap(i) ){
			Map mpShape=mpRead.getMap(i);
			if( mpShape.hasString("Code") && mpShape.hasString("Name") ){
				arSProfileCode.append(mpShape.getString("Code"));
				arDFillingDepth.append(mpShape.getDouble("FillingDepth"));
			}
		}
	}
}

//Default profiles
PropString sDefaultProfile(4, arSProfileCode, T("Default profile"));

//Valid profiles
PropString sValidProfiles(5, sDefaultProfile + ";", T("Valid profiles"));
sValidProfiles.setReadOnly(TRUE);

//DimensionStyle
PropString sDimStyle(6, _DimStyles, T("Dimension style"));

//Scale factor 3D-View
PropDouble dScaleFactor(2, 30, T("Scale factor for 3D-view"));
//Different views
String arSView[0];						double arDAngleX[0];		double arDAngleY[0];		double arDAngleZ[0];
arSView.append("SW Isometric");		arDAngleX.append(45);	arDAngleY.append(45);	arDAngleZ.append(0);
arSView.append("SE Isometric");		arDAngleX.append(45);	arDAngleY.append(-45);	arDAngleZ.append(0);
arSView.append("NE Isometric");		arDAngleX.append(45);	arDAngleY.append(-135);	arDAngleZ.append(0);
arSView.append("NW Isometric");	arDAngleX.append(45);	arDAngleY.append(135);	arDAngleZ.append(0);
PropString sView(7, arSView, T("View"),0);

//reset properties when execution mode is set to edit.
if( _Map.getInt("ExecutionMode") == 2 ){//edit
	sCode.set(_Map.getString("Code"));
	sName.set(_Map.getString("Name"));
	sDescription.set(_Map.getString("Description"));
	dFillingThickness.set(_Map.getDouble("Thickness"));
	Map mapHatch = _Map.getMap("Hatch");
	sHatchPattern.set(mapHatch.getString("Pattern"));
	dHatchScale.set(mapHatch.getDouble("Scale"));
	nHatchColor.set(mapHatch.getInt("Color"));
	int nDefaultProfileIndex = _Map.getInt("DefaultProfileIndex");
	sDefaultProfile.set(arSProfileCode[nDefaultProfileIndex]);
	sValidProfiles.set(sAllValidProfiles);
	sDimStyle.set(_Map.getString("DimensionStyle"));
	dScaleFactor.set(_Map.getDouble("3DViewScale"));
	sView.set(_Map.getString("View"));
	
	//Collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	//Go over the instances
	for (int i = 0; i < ents.length();i++){
		TslInst tsl = (TslInst)ents[i];
		if (tsl.bIsValid()){
			String sName = tsl.scriptName();
			if(sName == sCatalogTSLName){
				_Map.setEntity("TableTSL", tsl);
			}
			//Erase any instance with the same name as this one, but is not this one
			if( sName == "Hsb_Op-Filling" && tsl.handle() != _ThisInst.handle() && tsl.map().getString("Code") == sCode ){
				reportWarning(T("\nThere is already a filling with this code, edit this one!"));
				eraseInstance();
				return;
			}
		}
		
	}
}

//Set view angles
double dAngleX = arDAngleX[arSView.find(sView,0)];
double dAngleY = arDAngleY[arSView.find(sView,0)];
double dAngleZ = arDAngleZ[arSView.find(sView,0)];

//Sizes of filling 3D view
double dFillingWidth = U(1000);
double dFillingHeight = U(1500);

//Draw frame in this color
int nColorFrame = 5;
Display dpFrame(nColorFrame);
dpFrame.dimStyle(sDimStyle);

//Draw text in this color
int nColorText = -1;
Display dpText(nColorText);
dpText.dimStyle(sDimStyle);

//Draw profile in this color
int nColorProfile = 1;
Display dpProfile(nColorProfile);
dpProfile.dimStyle(sDimStyle);

//Draw body in this color
Display dpBody(nHatchColor);
dpBody.dimStyle(sDimStyle);

//Location of profile
double dXProfile = U(43);
double dYProfile = U(111);

//Location of code
double dXCode = U(5);
double dYCode = U(5);

//Location of name
double dXName = U(105);
double dYName = U(5);

//Location of description
double dXDescription = U(105);
double dYDescription = U(25);

//Location of thickness
double dXThickness = U(105);
double dYThickness = U(65);

//Location of view
double dXView = U(50);
double dYView = U(50);

//Location of list of valid profiles
double dXValidProfiles = U(5);
double dYValidProfiles = U(105);

//Size of frame
double dXFrame = U(200);
double dYFrame = U(200);

//Insert
if( _bOnInsert ){
	//Show dialog
	showDialog();
	sValidProfiles.set(sDefaultProfile + ";");
	//Check if the code is valid
	int nNrOfAttempts = 0;
	//Check code
	String sPropCode = sCode;
	//remove spaces
	sPropCode.trimLeft();
	sPropCode.trimRight();
	while( sPropCode.length() == 0 ){
		//Show warning
		reportWarning("\nPlease fill in a valid code!");
		
		//Show dialog again
		showDialog();
		
		//Re-check name
		sPropCode = sCode;
		//remove spaces
		sPropCode.trimLeft();
		sPropCode.trimRight();

		//Increase number of attempts
		nNrOfAttempts++;
		//3 is the max...
		if( nNrOfAttempts > 2 ){
			reportWarning("\nCode is still not valid!\nTsl is removed!");
			
			//I give it up.... and commit suicide....
			eraseInstance();
			return;
		}
	}		
}

//Set code readonly
sCode.setReadOnly(TRUE);

//Fillingdepth 
double dFillingDepth = arDFillingDepth[arSProfileCode.find(sDefaultProfile, 0)];

//Continue insert
if( _bOnInsert ){
	//Origin point
	_Pt0 = getPoint(T("Select insertion point"));
	
	//Fill _Map
	_Map.setPoint3d("PtOrigin", _Pt0);
	_Map.setVector3d("VecX", _XW);
	_Map.setVector3d("VecY", _YW);
	_Map.setVector3d("VecZ", _ZW);
	_Map.setInt("StorageStatus", FALSE);
	_Map.setString("Code", sCode);
	_Map.setString("Name", sName);
	_Map.setString("Description", sDescription);
	_Map.setDouble("Thickness", dFillingThickness);
	Map mapHatch;
	mapHatch.setString("Pattern", sHatchPattern);
	mapHatch.setDouble("Scale", dHatchScale);
	mapHatch.setInt("Color", nHatchColor);
	_Map.setMap("Hatch", mapHatch);
	Map mapDefaultProfile;
	mapDefaultProfile.setString("Code", sDefaultProfile);
	mapDefaultProfile.setDouble("FillingDepth", dFillingDepth);
	_Map.setInt("DefaultProfileIndex", 0);
	Map mapValidProfiles;
	mapValidProfiles.appendMap("Profile",mapDefaultProfile);
	_Map.setMap("Profile[]", mapValidProfiles);		
	_Map.setString("DimensionStyle", sDimStyle);
	_Map.setDouble("3DViewScale", dScaleFactor);
	_Map.setString("View", sView);
	
	//ExecutionModes for profile tsl
	//See top of tsl for enum meaning
	_Map.setInt("ExecutionMode",0);
	
	//Link it to the table if the table is present
	//Collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	//Go over the instances
	for (int i = 0; i < ents.length();i++){
		TslInst tsl = (TslInst)ents[i];
		if (tsl.bIsValid()){
			String sName = tsl.scriptName();
			if(sName == sCatalogTSLName){
				_Map.setEntity("TableTSL", tsl);
			}
			//Erase any instance with the same name as this one, but is not this one
			if( sName == "Hsb_Op-Filling" && tsl.handle() != _ThisInst.handle() && tsl.map().getString("Code") == sCode ){
				reportWarning(T("\nThere is already a filling with this code!"));
				eraseInstance();
				return;
			}
		}
		
	}

	//End of insert
	return;
}

//Triger FILLING TSL to EDIT
String strChangeEntity = T("Link to profiles");
addRecalcTrigger(_kContext, strChangeEntity );
if( _bOnRecalc && _kExecuteKey==strChangeEntity ){
	//Link this filling with profiles
	String strAssemblyPath = _kPathHsbCompany + "\\TSL\\customers\\hsbOpening\\hsbOpening\\hsbOpening.exe";
	String strType = "hsbSoft.Cad.Opening.FillingProfileEditor";
	String strFunction = "ShowTslDialog";

	Map mapIn;
	mapIn.setString("PATH", _kPathHsbCompany + "\\hsbOpening");
	mapIn.setString("FILLINGCODE", sCode);

	Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn);
	
	//Update the list of valid profiles
	if( mapOut.hasMap("Profile") ){
		_Map.setMap("Profile[]", mapOut);
		
		sAllValidProfiles = "";
		arSProfileCode.setLength(0);
		
		for( int i=0;i<mapOut.length();i++ ){
			if( !mapOut.hasMap(i) )continue;
	
			Map mapProfile = mapOut.getMap(i);
			String sThisCode = mapProfile.getString("Code");
			sAllValidProfiles += (sThisCode + ";");
			arSProfileCode.append(sThisCode);
		}
		
		sValidProfiles.set(sAllValidProfiles);
	}
}

//Properties changed (execution mode = 4)
if( 	_kNameLastChangedProp == "Name" ||
	_kNameLastChangedProp == "Description" || 
	_kNameLastChangedProp == "Thickness" || 
	_kNameLastChangedProp == "Hatch pattern" || 
	_kNameLastChangedProp == "Hatch scale" || 
	_kNameLastChangedProp == "Hatch color" ||
	_kNameLastChangedProp == "Default profile" ||
	_kNameLastChangedProp == "Dimension style" ||
	_kNameLastChangedProp == "Scale factor for 3D-view" ||
	_kNameLastChangedProp == "View"
){
	_Map.setString("Name", sName);
	_Map.setString("Description", sDescription);
	_Map.setDouble("Thickness", dFillingThickness);
	Map mapHatch;
	mapHatch.setString("Pattern", sHatchPattern);
	mapHatch.setDouble("Scale", dHatchScale);
	mapHatch.setInt("Color", nHatchColor);
	_Map.setMap("Hatch", mapHatch);
	_Map.setInt("DefaultProfileIndex", arSProfileCode.find(sDefaultProfile));
	_Map.setInt("ExecutionMode", 4);//properties changed
	_Map.setString("DimensionStyle", sDimStyle);
	_Map.setDouble("3DViewScale", dScaleFactor);
	_Map.setString("View", sView);
}
//ExecutionModes for profile tsl
//See top of tsl for enum meaning
int nExecutionMode = 1;
if( _Map.hasInt("ExecutionMode") ){
	nExecutionMode = _Map.getInt("ExecutionMode");
}

if( _Map.hasEntity("TableTSL") ){
	Entity entTableTsl = _Map.getEntity("TableTSL");
	TslInst tableTsl = (TslInst)entTableTsl;
	if( tableTsl.bIsValid() ){
		//Get the map of the table tsl
		Map mapTableTsl = tableTsl.map();
		//Add this instance to the map
		mapTableTsl.setEntity(_ThisInst.handle(),_ThisInst);
		//Store the map to the table tsl again
		tableTsl.setMap(mapTableTsl);
		//Trigger the table tsl.
		tableTsl.transformBy(0 * _XW);
		_Map.removeAt("TableTSL", TRUE);
	}
}

if( !(_Map.hasInt("StorageStatus") && _Map.hasString("Code") && _Map.hasString("Name") && _Map.hasString("Description")) ){
	reportWarning("\nProfile is not valid!");
	eraseInstance();
	return;
}
if( _Map.hasPoint3d("PtOrigin") ){
	_Pt0 = _Map.getPoint3d("PtOrigin");
}

String arSValidProfileCode[0];
double arDValidFillingDepth[0];
if( _Map.hasMap("Profile[]") ){
	Map mapValidProfiles =  _Map.getMap("Profile[]");
	for( int i=0;i<mapValidProfiles.length();i++ ){
		if( !mapValidProfiles.hasMap(i) )continue;

		Map mapProfile = mapValidProfiles.getMap(i);
		arSValidProfileCode.append(mapProfile.getString("Code"));
		arDValidFillingDepth.append(mapProfile.getDouble("FillingDepth"));
	}
}


//Code
String sFillingCode = sCode;//_Map.getString("Code");
//Name
String sFillingName = sName;//_Map.getString("Name");
//Description
String sFillingDescription = sDescription;//_Map.getString("Description");

//Draw profile code, name & description
Point3d ptCode = _Pt0 + _XW * dXCode - _YW * dYCode;
dpText.textHeight(2 * dpText.textHeightForStyle("A", sDimStyle));
dpText.draw(sFillingCode, ptCode, _XW, _YW, 1, -1);
dpText.textHeight(dpText.textHeightForStyle("A", sDimStyle));
Point3d ptName = _Pt0 + _XW * dXName - _YW * dYName;
PLine pl(_Pt0 + _XW * .5 * dXFrame - _YW * dYName, _Pt0 + _XW * dXFrame - _YW * dYName);
dpText.draw("Name", ptName - _XW * U(4) + _YW * U(1), _XW, _YW, 1, 1);
dpFrame.draw(pl);
dpText.draw(sFillingName, ptName - _YW * U(1), _XW, _YW, 1, -1);
Point3d ptDescription = _Pt0 + _XW * dXDescription - _YW * dYDescription;
dpText.draw("Description", ptDescription - _XW * U(4) + _YW * U(1), _XW, _YW, 1, 1);
pl.transformBy(Vector3d((ptDescription + _YW * U(5)) - ptName));
dpFrame.draw(pl);
pl.transformBy(Vector3d(-_YW * U(5)));
dpFrame.draw(pl);
int nLocationLastWhiteSpace = 0;
int nStartIndexOfSubString = 0;
String sTextTmp = "";
int nNrOfRows = 0;
for( int i=0;i<sFillingDescription.length(); i++){	
	//@@TODO -> do the same with a space as token. This is probably faster.
	char chChar = sFillingDescription.getAt(i);
	String sChar = (String)chChar;
	if( sChar == " " )nLocationLastWhiteSpace = i;
	sTextTmp += sChar;
	if( dpText.textLengthForStyle(sTextTmp, sDimStyle) > (.5 * dXFrame - 2 * (dXDescription - .5 * dXFrame)) ){
		sTextTmp = sTextTmp.left(nLocationLastWhiteSpace - nStartIndexOfSubString);
		
		dpText.draw(sTextTmp, ptDescription - _YW * U(1), _XW, _YW, 1, -3 * nNrOfRows-1);
		i = nLocationLastWhiteSpace;
		nStartIndexOfSubString = nLocationLastWhiteSpace;
		sTextTmp = "";
		nNrOfRows++;
	}
	else if( i == (sFillingDescription.length() - 1) ){
		dpText.draw(sTextTmp, ptDescription - _YW * U(1), _XW, _YW, 1, -3 * nNrOfRows-1);
	}
	if( nNrOfRows > 20 )break;
}
//Thickness
Point3d ptThickness = _Pt0 + _XW * dXThickness - _YW * dYThickness;
dpText.draw("Thickness", ptThickness - _XW * U(4) + _YW * U(1), _XW, _YW, 1, 1);
pl.transformBy(Vector3d((ptThickness + _YW * U(5)) - ptDescription));
dpFrame.draw(pl);
pl.transformBy(Vector3d(-_YW * U(5)));
dpFrame.draw(pl);
String sFillingThickness;
sFillingThickness.formatUnit(dFillingThickness, 2, 1);
//Valid profiles
Point3d ptValidProfiles = _Pt0 + _XW * dXValidProfiles - _YW * dYValidProfiles;
pl =PLine(_Pt0 - _YW * dYValidProfiles, _Pt0 + _XW * dXFrame - _YW * dYValidProfiles);
dpText.draw(sFillingThickness + " mm", ptThickness - _YW * U(1), _XW, _YW, 1, -1);
dpText.draw("Valid profiles", ptValidProfiles - _XW * U(4) + _YW * U(1), _XW, _YW, 1, 1);
dpFrame.draw(pl);
for( int i=0;i<arSValidProfileCode.length();i++ ){
	String sValidProfileCode = arSValidProfileCode[i];
	if( i==_Map.getInt("DefaultProfileIndex") ) sValidProfileCode += " (default)";
	dpText.draw(sValidProfileCode, ptValidProfiles - _YW * U(1), _XW, _YW, 1, (-1 - 3 * i));
}

//Draw isometric view of profile
Vector3d vzView = _ZW;
vzView = vzView.rotateBy(dAngleX, _XW);
Vector3d vyView = _YW;
vyView = vyView.rotateBy(dAngleX, _XW);
vzView = vzView.rotateBy(dAngleY, vyView);
Vector3d vxView = _XW;
vxView = vxView.rotateBy(dAngleY, vyView);

vxView.vis(_Pt0,1);
vyView.vis(_Pt0,3);
vzView.vis(_Pt0,150);

//Point original filling
Point3d ptBodyOriginal = _Pt0 + _XW * dXView  - _YW * dYView;
PLine plFilling(	ptBodyOriginal,
					ptBodyOriginal + _XW * dFillingWidth,
					ptBodyOriginal + _XW * dFillingWidth + _YW * dFillingHeight,
					ptBodyOriginal + _YW * dFillingHeight );
plFilling.close();
Body bdFilling(plFilling, _ZW * dFillingThickness);
PlaneProfile ppFilling(plFilling);
//Coordsys to transform body to
CoordSys csView;
csView.setToAlignCoordSys(	ptBodyOriginal, _XW, _YW, _ZW, 
								ptBodyOriginal - _XW * .5 * dFillingWidth/dScaleFactor - _YW * .5 * dFillingHeight/dScaleFactor, vxView/dScaleFactor, vyView/dScaleFactor, vzView/dScaleFactor);
//Transformby
bdFilling.transformBy(csView);
ppFilling.transformBy(csView);
//Draw body
dpBody.draw(bdFilling);
Hatch hatch(sHatchPattern, dHatchScale);
dpBody.draw(ppFilling, hatch);

//Draw frame
PLine plFrame(_ZW);
plFrame.createRectangle(LineSeg(_Pt0, _Pt0 + _XW * dXFrame - _YW * dYFrame), _XW, _YW);
dpFrame.draw(plFrame);
dpFrame.draw(PLine(_Pt0 - _YW * .5 * dYFrame, _Pt0 + _XW  * dXFrame - _YW * .5 * dYFrame));
dpFrame.draw(PLine(_Pt0 + _XW * .5 * dXFrame, _Pt0 + _XW  * .5 * dXFrame - _YW * .5 * dYFrame));

//Delete mode
if( nExecutionMode == 3 ){
	eraseInstance();
}

if( nExecutionMode != 4 ){
	//Set it to the default mode: Recalc
	_Map.setInt("ExecutionMode",1);
}




#End
#BeginThumbnail

#End
