#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.03.2008  -  version 0.3















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 3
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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 12.01.2008
* version 0.1: Pilot version
* date: 11.02.2008
* version 0.2: Delete Option Added / Made the Scriptnames variables
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 24.03.2008
* version 0.3: Bugfix edit-recalctrigger; Generalize this tsl
*
*/
//Script uses mm
double dEps = Unit(.01,"mm");

//Name of other tsl's Used
String sCatalogTableScriptName = "Hsb_Op-ProfileCatalogTable";
String sTableObjectScriptName = "Hsb_Op-Profile";

//Recalc triggers
String sEditTableObject = T("Edit Profile");
String sEraseTableObject = T("Erase Profile");

//UInique key of this object
String sUniqueKey = T("Code");


//Row height
PropDouble dRowHeight(0, U(100), T("Row height"));
dRowHeight.setReadOnly(TRUE);
//Column width
PropDouble dColumnWidth(1, U(1000), T("Column width"));
dColumnWidth.setReadOnly(TRUE);

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));
sDimStyle.setReadOnly(TRUE);

//Color
PropInt nContentColor(0, -1, T("Content color"));
nContentColor.setReadOnly(TRUE);

PropDouble dScale1 (2, U(20),T("Scale"));

if( dScale1<=0.1 ){
	dScale1.set(1);
}

//control the color if the designer places a stupid value
if (nContentColor > 255 || nContentColor < -1) nContentColor.set(171);

//Map must have an origin point
if( _Map.hasPoint3d("ptOrg") ){
	_Pt0=_Map.getPoint3d("ptOrg");
}
else{
	eraseInstance();
	return;
}

//Get map of this table object
Map mapTableObject;
if( _Map.hasMap("mapTableObject") ){
	mapTableObject=_Map.getMap("mapTableObject");
}
else{
	eraseInstance();
	return;
}

//Map should contain some information
if( mapTableObject.length()==0 ){
	eraseInstance();
	return;
}

//setting the display colour
Display dp(nContentColor);
dp.dimStyle(sDimStyle);

//Identifier
String sUniqueValue = mapTableObject.getString(sUniqueKey);
//Text to display..
String sCode = mapTableObject.getString("Code");
String sName = mapTableObject.getString("Name");

//Start point for text
Point3d ptTxt = _Pt0 - _YW * .5 * dRowHeight;

//PLine of the object
PLine plTableObject = mapTableObject.getPLine("PLine");
//Define a transformation
CoordSys cs;
CoordSys csPl=plTableObject.coordSys();
cs.setToAlignCoordSys(csPl.ptOrg(), _XW, _YW, _ZW, ptTxt + _XW * 2.5 * dColumnWidth, _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));
//Transform PLine
plTableObject.transformBy(cs);

//Draw the table object information
dp.draw(sCode, ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(sName, ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(plTableObject);

//Set comparison key; used for numbering
setCompareKey(sCode);

//Triger table object tsl to EDIT
addRecalcTrigger( _kContext, sEditTableObject );
if( _bOnRecalc && _kExecuteKey==sEditTableObject ){
	// collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	
	//go over entities
	for( int i=0;i<ents.length();i++ ){
		//Cast to tsl
		TslInst tsl = (TslInst)ents[i];
		//Check if it is a tsl-type
		if( !tsl.bIsValid() )continue;
		//Get scriptname of this tsl
		String sScriptName = tsl.scriptName();
		//Check if it is an table object
		if( sScriptName == sTableObjectScriptName ){
			//Get map of table object tsl
			Map mapTsl = tsl.map();
			//Map needs to have the unique identifier
			if( mapTsl.hasString(sUniqueKey) ){
				String sUniqueValueToEdit = mapTsl.getString(sUniqueKey);
				if( sUniqueValueToEdit == sUniqueValue ){
					//ExecutionModes for shape tsl
					//0 = Insert
					//1 = Recalc (default)
					//2 = Edit
					//3 = Delete
					//4 = Properties changed
					//5=...				
					mapTsl.setInt("ExecutionMode",3);
					tsl.setMap(mapTsl);
					tsl.transformBy(_XW*(0));
				}
			}
		}
	}

	//Re-insert the table object
	Point3d ptInsert=getPoint(T("Select Insertion Point"));
	String strScriptName = sTableObjectScriptName; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;
	lstPoints.append(ptInsert);
	
	//ExecutionModes for shape tsl
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = Properties changed
	//5=...
	mapTableObject.setInt("ExecutionMode",2);
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTableObject); // create new instance
	//Transform the original insertion point to the new insertion point
	tsl.transformBy(ptInsert-tsl.ptOrg());
}


//Triger SHAPE TSL to Erase
addRecalcTrigger( _kContext, sEraseTableObject );
if( _bOnRecalc && _kExecuteKey==sEraseTableObject ){
	// collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	
	// check if of same type
	//go over entities
	for( int i=0;i<ents.length();i++ ){
		//Cast to tsl
		TslInst tsl = (TslInst)ents[i];
		//Check if it is a tsl-type
		if( !tsl.bIsValid() )continue;
		//Get scriptname of this tsl
		String sScriptName = tsl.scriptName();
		//Check if it is an table object
		if( sScriptName == sTableObjectScriptName ){
			//Get map of table object tsl
			Map mapTsl = tsl.map();
			//Map needs to have the unique identifier
			if( mapTsl.hasString(sUniqueKey) ){
				String sUniqueValueToEdit = mapTsl.getString(sUniqueKey);
				if( sUniqueValueToEdit == sUniqueValue ){
					//ExecutionModes for shape tsl
					//0 = Insert
					//1 = Recalc (default)
					//2 = Edit
					//3 = Delete
					//4 = ...
				
					mapTsl.setInt("ExecutionMode",3);
					tsl.setMap(mapTsl);
					tsl.transformBy(_XW*(0));
				}
			}
		}

		//Add erase information to the table
		TslInst tslCatalogTable = (TslInst)_Entity[0];
		if( tslCatalogTable.bIsValid() ){
			Map mapCatalogTable = tslCatalogTable.map();
			mapCatalogTable.setString("sNameToErase", sUniqueValue);
			tslCatalogTable.setMap(mapCatalogTable);
			tslCatalogTable.transformBy (_XW * 0);
		}
	}
}



#End
#BeginThumbnail


#End
