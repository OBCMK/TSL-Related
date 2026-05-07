#Version 8
#BeginDescription
Last modified by: 
Alberto Jena (aj@hsb-cad.com)
01.07.2008  -  version 1.0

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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 01.07.2008
* version 1.0: Release Version
*
*/

//Script uses mm
double dEps = Unit(.01,"mm");

//Name of other tsl's Used
String sCatalogTableScriptName = "hsb_SolePlate Material Table";

//Recalc triggers
String sEditTableObject = T("Edit Profile");
String sEraseTableObject = T("Erase Profile");

//UInique key of this object
String sUniqueKey = T("sMaterial");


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
String sMaterial = mapTableObject.getString("sMaterial");
String sDimension = mapTableObject.getString("sDimension");
int nQty = mapTableObject.getInt("nQty");

//Start point for text
Point3d ptTxt = _Pt0 - _YW * .5 * dRowHeight;

//PLine of the object

//Draw the table object information
dp.draw(sMaterial, ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(sDimension, ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(nQty, ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);

Map mp;
mp.setString("Name", sMaterial);
mp.setInt("Qty", nQty);

_Map.setMap("TSLBOM", mp);


Group grp[]=_Entity[0].groups();

if (grp.length()>0)
	grp[0].addEntity(_ThisInst, TRUE); 

//Set comparison key; used for numbering
setCompareKey(sMaterial + sDimension);

/*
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
			mapCatalogTable.setString("sDimensionToErase", sUniqueValue);
			tslCatalogTable.setMap(mapCatalogTable);
			tslCatalogTable.transformBy (_XW * 0);
		}
	}
}
*/





#End
#BeginThumbnail





#End
