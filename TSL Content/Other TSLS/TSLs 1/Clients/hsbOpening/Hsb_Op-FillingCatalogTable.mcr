#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.03.2008  -  version 0.4


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 4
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
* date: 18.03.2008
* version 0.1: Pilot version
* date: 21.03.2008
* version 0.2: Fix bug on Edit mode
* date: 23.03.2008
* version 0.3: Make this one more general.
* date: 24.03.2008
* version 0.4: Minor layout issues.
*
*/
double dEps = Unit(.01,"mm");

//Catalog properties
String sCatalogFullPath = _kPathHsbCompany+"\\hsbOpening\\FillingCatalog.xml";
String sTableObjectKey = "Filling";
//Table properties
String sTableTitle = "FILLING CATALOG TABLE";
String arSTableHeader[] = {
	"Code",
	"Name",
	"Thickness"
};

//Tsl names
String sTableEntryScriptName="Hsb_Op-FillingTableEntry";
String sTableObjectScriptName="Hsb_Op-Filling";

//Keys used to fill the columns
String sUniqueKey = "Code";
String sArUniqueValue[0];

PropString sType(0, "Filling Catalog", T("Type"));
sType.setReadOnly(TRUE);

PropString sDimStyle(1, _DimStyles, T("Dimstyle"));	

//Colors
PropInt nTitleColor(0, 98, T("Title color"));
PropInt nHeaderColor(1, 96, T("Header color"));
PropInt nContentColor(2, -1, T("Content color"));
PropInt nLineColor(3, -1, T("Line color"));

//Inset the TSL in the current Group
Group grAll[] = Group().allExistingGroups();
String sCurrent = _kCurrentGroup.name();
if( _Map.hasString("CurrentGroup") ){
	sCurrent = _Map.getString("CurrentGroup");
}
else{
	_Map.setString("CurrentGroup", sCurrent);
}
Group grCurrent = (sCurrent);

//this tsl instance must add to the current group
grCurrent.addEntity(_ThisInst,TRUE,0,'E');

//Insert
if (_bOnInsert) {  	
	//Only one insert cycle
	
	if (insertCycleCount()>1) { eraseInstance(); return; }
	showDialog();	
	_Pt0 = getPoint();
	
	// collect from empty group
	Entity ents[] = Group().collectEntities(TRUE, TslInst(), _kModelSpace);
	
	for( int i = 0; i < ents.length();i++ ){
		TslInst tsl = (TslInst)ents[i];
		String sName = tsl.scriptName();
		//Fill _Map with filling tsl's
		if( sName == sTableObjectScriptName ){
			Map mapTsl = tsl.map();
			_Map.setEntity(tsl.handle(),tsl);
		}	
	}		
}

//There might be a filling set to be erased. The tablke needs to set the execution mode of the filling tsl to 'delete'
String sTableObjectToErase;
if (_Map.hasString("sNameToErase")){
	sTableObjectToErase=_Map.getString("sNameToErase");
	_Map.setString("sNameToErase", "");
}

//Fill with objects from the xml file; fill columns
Map mpAllTableObjects[0];
Map mpRead;
mpRead.readFromXmlFile(sCatalogFullPath);`
for( int i=0;i<mpRead.length();i++ ){
	if( mpRead.hasMap(i) ){
		Map mpTableObject = mpRead.getMap(i);
		if( mpTableObject.hasString(sUniqueKey ) ){
			String sUniqueValue = mpTableObject.getString(sUniqueKey);
			if( sTableObjectToErase != sUniqueValue ){
				sArUniqueValue.append(sUniqueValue);
				mpAllTableObjects.append(mpTableObject);
			}
		}
	}
}

// collect from empty group
Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
//Erase tsl's
for( int i=0;i<ents.length();i++ ){
	TslInst tsl = (TslInst)ents[i];
	if (!tsl.bIsValid()) continue;
	
	//name of this (ents[i]) tsl
	String sName = tsl.scriptName();
	
	//Erase the table entry instances
	if( sName == sTableEntryScriptName ){
		tsl.dbErase();
	}
	
	//Erase any instance with the same name as this one, but is not this one
	if( sName == scriptName() && tsl.handle() != _ThisInst.handle() ){
		tsl.dbErase();
	}
}

for( int i=0;i<_Map.length();i++ ){
	if( _Map.hasEntity(i) ){
		Entity ent = _Map.getEntity(i);
		//Check if the 
		
		if( ent.bIsKindOf(TslInst()) ){
			_Entity.append(ent);
			setDependencyOnEntity(ent);

			TslInst tsl = (TslInst)ent;
			Map mapTsl = tsl.map();
			if( mapTsl.hasString(sUniqueKey ) ){
				String sNewUniqueValue = mapTsl.getString(sUniqueKey);
				//Check if this tsl is erased..
				if( sTableObjectToErase==sNewUniqueValue )continue;
				//See what the execution mode & storage status is.
				int nExecutionMode;
				if( mapTsl.hasInt("ExecutionMode") )
					nExecutionMode = mapTsl.getInt("ExecutionMode");
				int nStorageStatus;
				if( mapTsl.hasInt("StorageStatus") )
					nStorageStatus = mapTsl.getInt("StorageStatus");
				
				//Check if it is already in the Xml file... get the index		
				int nIndexInCatalog = sArUniqueValue.find(sNewUniqueValue); 
				if( nStorageStatus == TRUE && nIndexInCatalog != -1 ){//stored
					if( nExecutionMode == 4 ){//properties changed
						//change this instance
						mpAllTableObjects[nIndexInCatalog] = mapTsl;
						sArUniqueValue[nIndexInCatalog ] = mapTsl.getString(sUniqueKey);
						mapTsl.setInt("ExecutionMode",1);
					}
					else{
						//do nothing
					}
				}
				else{
					if( nIndexInCatalog == -1 ){//not stored yet
						//Add it
						mapTsl.setInt("StorageStatus", TRUE);
						sArUniqueValue.append(mapTsl.getString(sUniqueKey));
				
						//Store the new map into the main map
						mpAllTableObjects.append(mapTsl);
					}
					else{
						//Only set the storage status
						mapTsl.setInt("StorageStatus", TRUE);
						tsl.setMap(mapTsl);
					}
				}
			}
		}
		else{
			int nIndex = _Entity.find(ent);
			_Map.removeAt(ent.handle(),FALSE);	
			if( nIndex>-1 ){
				_Entity.removeAt(nIndex);	
			}
		}
	}
}

//Display
Display dpTitle(nTitleColor);
dpTitle.dimStyle(sDimStyle);
Display dpHeader(nHeaderColor);
dpHeader.dimStyle(sDimStyle);
Display dpLine(nLineColor);

int nNumberOfColumns=arSTableHeader.length();
//Create table-entries
//Row height
double dRowHeight = 1.5 * dpHeader.textHeightForStyle("www.hsbCAD.com", sDimStyle);
//Column width
double dColumnWidth = 1.5 * dpHeader.textLengthForStyle("www.hsbCAD.com", sDimStyle);
//Draw table-title
PLine plRow(_Pt0, _Pt0 + _XW * nNumberOfColumns * dColumnWidth);
dpLine.draw(plRow);
dpTitle.textHeight(1.5 * dRowHeight);
dpTitle.draw( sTableTitle, _Pt0 + _XW * .5 * nNumberOfColumns * dColumnWidth - _YW * dRowHeight, _XW, _YW, 0, 0);
plRow.transformBy(-_YW * 1.9 * dRowHeight);
dpLine.draw(plRow);
plRow.transformBy(-_YW * 0.1 * dRowHeight);
dpLine.draw(plRow);
PLine plColumn(_Pt0, _Pt0 - _YW * dRowHeight);
for( int i=0;i<2;i++ ){
	plColumn.transformBy(-_YW * dRowHeight * i);
	dpLine.draw(plColumn);
	plColumn.transformBy(_XW * nNumberOfColumns * dColumnWidth);
	dpLine.draw(plColumn);
	plColumn.transformBy(-_XW * nNumberOfColumns * dColumnWidth);	
}
//Draw headers
plColumn.transformBy(-_YW * dRowHeight);
Point3d ptStartTxt = _Pt0 - _YW * 2.5 * dRowHeight + _XW * .5 * dColumnWidth;
for( int i=0;i<arSTableHeader.length();i++ ){
	String sTableHeader = arSTableHeader[i];
	//Draw line
	if( i>0 ){
		plColumn.transformBy(_XW * dColumnWidth);
	}
	dpLine.draw(plColumn);
	//Draw text
	Point3d ptTxt = ptStartTxt + _XW * dColumnWidth * i;
	dpHeader.draw(sTableHeader, ptTxt, _XW, _YW, 0, 0);
}
//Draw last line
plColumn.transformBy(_XW * dColumnWidth);
dpLine.draw(plColumn);
plRow.transformBy(-_YW * dRowHeight);
dpLine.draw(plRow);

//Create table entry tsl's
String sScriptName = sTableEntryScriptName;
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
//Entities
Beam lstBeams[0];
Entity lstEntity[0];
Point3d lstPoints[0];
//Properties
int lstPropInt[0];
lstPropInt.append(nContentColor);
double lstPropDouble[0];
lstPropDouble.append(dRowHeight);
lstPropDouble.append(dColumnWidth);
String lstPropString[0];
lstPropString.append(sDimStyle);

//Start of content
Point3d ptStartContent = _Pt0 - _YW * 3 * dRowHeight;
//Go over map with table objects
for( int i=0;i<mpAllTableObjects.length();i++ ){
	Map mapThisTableObject = mpAllTableObjects[i];
	//Upper left corner of row
	Point3d ptRow = ptStartContent - _YW * dRowHeight * i;
	
	//Row border
	plRow.transformBy(-_YW * dRowHeight);
	dpLine.draw(plRow);
	//Column borders
	plColumn.transformBy(-_XW * nNumberOfColumns * dColumnWidth - _YW * dRowHeight);
	dpLine.draw(plColumn);
	for( int j=0;j<nNumberOfColumns;j++ ){
		plColumn.transformBy(_XW * dColumnWidth);
		dpLine.draw(plColumn);
	}		
	
	
	Map mapRow;
	lstEntity.append(_ThisInst);
	mapRow.setPoint3d("ptOrg", ptRow, _kAbsolute);
	mapRow.setMap("mapTableObject",mapThisTableObject);

	//Create tsl
	TslInst tslTableEntry;
	tslTableEntry.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEntity, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapRow);
}

Map mpToWrite;
for( int i=0;i<mpAllTableObjects.length();i++ ){
	mpToWrite.appendMap(sTableObjectKey, mpAllTableObjects[i]);
}
mpToWrite.writeToXmlFile(sCatalogFullPath);


#End
#BeginThumbnail

#End
