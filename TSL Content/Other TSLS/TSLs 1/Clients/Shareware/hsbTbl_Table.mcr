#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
27.08.2008  -  version 1.4






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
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
* date: 25.08.2008
* version 1.0: Pilot version
* date: 26.08.2008
* version 1.1: Update after first test
* date: 27.08.2008
* version 1.2: Add gridlines
*				Add option to import map from XML or from a tsl linked to a specified group
* version 1.3: Add precision
* version 1.4: Add textHeight
*
*/

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Table properties
String sTableTitle = "HSB-TABLE";

//Script name of table entry
String sRowScriptName="hsbTbl_Row";

//TableContent
int nContentLocation = 1; //0 = xml on fileSystem; 1 = TSL in specified group
String sGroupName = "House\\Wall";
String sTableContent = "TestLooseProvide";//_kPathHsbCompany+"\\LooseMaterials.xml";

//Dimension style
PropString sDimStyle(2, _DimStyles, T("Dimension style"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	_Pt0 = getPoint(T("Select position"));
	
	//Showdialog
	showDialogOnce();
	return;
}

//Display
Display dpLines(-1);

//CoordSys
CoordSys csTable(_Pt0, _XU, _YU, _ZU);
Vector3d vxTable = csTable.vecX();
Vector3d vyTable = csTable.vecY();
Vector3d vzTable = csTable.vecZ();

//Groups where table is assigned to
Group arGrp[] = _ThisInst.groups();
int bIsAssignedToDeliverableContainer = FALSE;
Map mapGroups;
for( int i=0;i<arGrp.length();i++ ){
	Group grp = arGrp[i];
	int bGrpIsDeliverableContainer = grp.bIsDeliverableContainer();
	
	if( bGrpIsDeliverableContainer ){
		if( bIsAssignedToDeliverableContainer ){
			reportMessage(TN("Note!")+" "+_ThisInst.scriptName()+" is assigned to more than 1 deliverable container!");
		}
		else{
			bIsAssignedToDeliverableContainer = TRUE;
		}
	}
	
	mapGroups.appendString("Group", grp.name());
}

//Possible content for the table
Map mapContent;
if( nContentLocation == 0 ){//xml
	mapContent.readFromXmlFile(sTableContent);
}
else{
	TslInst tslContent;
	Entity arAllTslInst[] = Group(sGroupName).collectEntities(TRUE, TslInst(), _kModelSpace);
	for( int i=0;i<arAllTslInst.length();i++ ){
		Entity ent = arAllTslInst[i];
		TslInst tsl = (TslInst)ent;
		if( !tsl.bIsValid() )continue;
		
		if( tsl.scriptName() == sTableContent ){
			tslContent = tsl;
			break;
		}
	}
		
	mapContent = tslContent.map();
}

//Result from the .net interface
//NOTE: This should be returned by the .Net interface
Map mapTable;
Map mapRows;
Map mapRow;
Map mapCells;
Map mapCell;
Map mapLinkedEntities;
	
	
		//Row
		mapRow = Map();
		mapRow.setDouble("Height", U(125));
		mapRow.setDouble("Length", U(1100));
		mapLinkedEntities = Map();
		mapRow.setMap("LinkedEntity[]", mapLinkedEntities);
		mapCells = Map();
			//Cell
			mapCell = Map();
			mapCell.setString("Value", "TITLE");
			mapCell.setInt("Format", 0);
			mapCell.setString("Unit", "");
			mapCell.setInt("Precision", 0);
			mapCell.setInt("HorizontalAlignment", 0);
			mapCell.setInt("VerticalAlignment", -1);
			mapCell.setInt("Color",7);
			mapCell.setDouble("TextHeight", U(100));
			mapCell.setDouble("Width", U(1100));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
		mapRow.setMap("Cell[]", mapCells);	
	//List of rows
	mapRows.appendMap("Row", mapRow);
		//Row
		mapRow = Map();
		mapRow.setDouble("Height", U(75));
		mapRow.setDouble("Length", U(1100));
		mapLinkedEntities = Map();
		mapRow.setMap("LinkedEntity[]", mapLinkedEntities);
		mapCells = Map();
			//Cell
			mapCell = Map();
			mapCell.setString("Value", "Header 1");
			mapCell.setInt("Format", 0);
			mapCell.setString("Unit", "");
			mapCell.setInt("Precision", 0);
			mapCell.setInt("HorizontalAlignment", 1);
			mapCell.setInt("VerticalAlignment", 1);
			mapCell.setInt("Color",1);
			mapCell.setDouble("TextHeight", U(50));
			mapCell.setDouble("Width", U(200));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
			//Cell
			mapCell = Map();
			mapCell.setString("Value", "Header 2");
			mapCell.setInt("Format", 0);
			mapCell.setString("Unit", "");
			mapCell.setInt("Precision", 0);
			mapCell.setInt("HorizontalAlignment", 0);
			mapCell.setInt("VerticalAlignment", 0);
			mapCell.setInt("Color",1);
			mapCell.setDouble("TextHeight", U(50.5));
			mapCell.setDouble("Width", U(600));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
			//Cell
			mapCell = Map();
			mapCell.setString("Value", "Header 3");
			mapCell.setInt("Format", 0);
			mapCell.setString("Unit", "");
			mapCell.setInt("Precision", 0);
			mapCell.setInt("HorizontalAlignment", -1);
			mapCell.setInt("VerticalAlignment", -1);
			mapCell.setInt("Color",1);
			mapCell.setDouble("TextHeight", U(70));
			mapCell.setDouble("Width", U(300));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
		mapRow.setMap("Cell[]", mapCells);	
	//List of rows
	mapRows.appendMap("Row", mapRow);
		//Row
		mapRow = Map();
		mapRow.setDouble("Height", U(50));
		mapRow.setDouble("Length", U(1100));
		mapLinkedEntities = Map();
		mapRow.setMap("LinkedEntity[]", mapLinkedEntities);
		mapCells = Map();
			//Cell
			mapCell = Map();
			mapCell.setString("Value", "Cell content 1");
			mapCell.setInt("Format", 0);
			mapCell.setString("Unit", "");
			mapCell.setInt("Precision", 0);
			mapCell.setInt("HorizontalAlignment", 0);
			mapCell.setInt("VerticalAlignment", 1);
			mapCell.setInt("Color",2);
			mapCell.setDouble("TextHeight", U(50));
			mapCell.setDouble("Width", U(200));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
			//Cell
			mapCell = Map();
			mapCell.setDouble("Value", 76.567);
			mapCell.setInt("Format", 2);
			mapCell.setString("Unit", "mm");
			mapCell.setInt("Precision", 5);
			mapCell.setInt("HorizontalAlignment", -1);
			mapCell.setInt("VerticalAlignment", 0);
			mapCell.setInt("Color",6);
			mapCell.setDouble("TextHeight", U(25));
			mapCell.setDouble("Width", U(600));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
			//Cell
			mapCell = Map();
			mapCell.setInt("Value", 3);
			mapCell.setInt("Format", 1);
			mapCell.setInt("Precision", 1);
			mapCell.setString("Unit", "pieces");
			mapCell.setInt("HorizontalAlignment", 1);
			mapCell.setInt("VerticalAlignment", -1);
			mapCell.setInt("Color",3);
			mapCell.setDouble("TextHeight", U(50));
			mapCell.setDouble("Width", U(300));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
		mapRow.setMap("Cell[]", mapCells);	
	//List of rows
	mapRows.appendMap("Row", mapRow);
		//Row
		mapRow = Map();
		mapRow.setDouble("Height", U(80));
		mapRow.setDouble("Length", U(1100));
		mapLinkedEntities = Map();
		mapRow.setMap("LinkedEntity[]", mapLinkedEntities);
		mapCells = Map();
			//Cell
			mapCell = Map();
			mapCell.setString("Value", "Cell content 1");
			mapCell.setInt("Format", 0);
			mapCell.setString("Unit", "");
			mapCell.setInt("Precision", 0);
			mapCell.setInt("HorizontalAlignment", 0);
			mapCell.setInt("VerticalAlignment", 1);
			mapCell.setInt("Color",2);
			mapCell.setDouble("TextHeight", U(50));
			mapCell.setDouble("Width", U(200));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
			//Cell
			mapCell = Map();
			mapCell.setDouble("Value", 12.0);
			mapCell.setInt("Format", 2);
			mapCell.setString("Unit", "mm");
			mapCell.setInt("Precision", 2);
			mapCell.setInt("HorizontalAlignment", -1);
			mapCell.setInt("VerticalAlignment", 0);
			mapCell.setInt("Color",6);
			mapCell.setDouble("TextHeight", U(50));
			mapCell.setDouble("Width", U(600));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
			//Cell
			mapCell = Map();
			mapCell.setInt("Value", 255);
			mapCell.setInt("Format", 1);
			mapCell.setString("Unit", "pieces");
			mapCell.setInt("Precision", 0);
			mapCell.setInt("HorizontalAlignment", 1);
			mapCell.setInt("VerticalAlignment", -1);
			mapCell.setInt("Color",3);
			mapCell.setDouble("TextHeight", U(50));
			mapCell.setDouble("Width", U(300));
		//List of cells
		mapCells.appendMap("Cell", mapCell);
		mapRow.setMap("Cell[]", mapCells);	
	//List of rows
	mapRows.appendMap("Row", mapRow);
mapTable.setMap("Row[]",mapRows);

//Insert rows
Vector3d vUcsX = vxTable;
Vector3d vUcsY = vyTable;
GenBeam arGenBeams[0];
Entity arEntity[0];
Point3d arPoints[0];
int arPropInt[0];
double arPropDouble[0];
String arPropString[0];

Point3d ptOrgThisRow = _Pt0;
for( int i=0;i<mapTable.length();i++ ){
	if( mapTable.keyAt(i) == "Row[]" ){
		Map mapRows = mapTable.getMap(i);
		double dLastRowLength;
		for( int j=0;j<mapRows.length();j++ ){
			if( mapRows.keyAt(i) == "Row" ){
				Map mapRow = mapRows.getMap(j);
				//Make a link to this entity
				mapRow.setEntity("Table", _ThisInst);
				//Link to groups
				mapRow.setMap("Group[]", mapGroups);
				//Origin point
				mapRow.setPoint3d("OriginPoint", ptOrgThisRow);
				
				
				//Create tsl
				TslInst tslRow;
				tslRow.dbCreate(sRowScriptName, vUcsX,vUcsY, arGenBeams, arEntity, arPoints, arPropInt, arPropDouble, arPropString, TRUE, mapRow);
				
				
				dLastRowLength = mapRow.getDouble("Length");
				dpLines.draw(PLine(ptOrgThisRow, ptOrgThisRow + vxTable * dLastRowLength));

				double dThisRowHeight = mapRow.getDouble("Height");
				Point3d ptOrgNextRow = ptOrgThisRow - vyTable * dThisRowHeight;
				ptOrgThisRow = ptOrgNextRow;
			}
		}
		dpLines.draw(PLine(ptOrgThisRow, ptOrgThisRow + vxTable * dLastRowLength));
	}
}


/*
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
int nRowIndex=0;
for( int i=0;i<_Map.length();i++ ){
	if( _Map.hasEntity(i) ){
		Entity ent = _Map.getEntity(i);
		//Check if it is a tsl
		if( ent.bIsKindOf(TslInst()) ){
			//Cast it into a tsl
			TslInst tslCombination = (TslInst)ent;
			//Check if it is a combination tsl
			if( tslCombination.scriptName() != sNameOfCombinationTsl )continue;
		
			//Upper left corner of row
			Point3d ptRow = ptStartContent - _YW * dRowHeight * nRowIndex;
			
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
			mapRow.setEntity("Combination", tslCombination);
		
			//Create tsl
			TslInst tslTableEntry;
			tslTableEntry.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEntity, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapRow);
			grpFloor.addEntity(tslTableEntry, TRUE);
			nRowIndex++;
		}
	}
}





#End
#BeginThumbnail





#End
