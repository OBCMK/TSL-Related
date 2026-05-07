#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.06.2009  -  version 1.3






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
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
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 07.02.2008
* version 0.1: Pilot version
* date: 08.02.2008
* version 0.2: Find combinations and create table entries
* date: 27.03.2008
* version 0.3: Layout-update
* date: 09.05.2008
* version 0.4: 	Make it part of one group
* date: 06.06.2008
* version 1.0: 	Update
* date: 30.06.2008
* version 1.1: 	Update after testing
* date: 23.04.2009
* version 1.2: 	Add code for toolpalettes
* date: 17.06.2009
* version 1.3: 	Combinations are part of another floor group
*
*/

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Table properties
String sTableTitle = "OPSTALAN COMBINATION MANAGER";
String arSTableHeader[] = {
	"Combination type",
	"Element 1",
	"Element 2",
	"Width",
	"Optimized width",
	"Length",
	"Optimized length"
};

//Tsl names
String sTableEntryScriptName="OP_Cmb-CombinationTableEntry";

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Name of combination tsl
String sNameOfCombinationTsl = "OP_Cmb-Combination";
String sNameOfTableEntryTsl = "OP_Cmb-CombinationTableEntry";

//Colors
PropInt nTitleColor(0, 1, T("Title color"));
PropInt nHeaderColor(1, 11, T("Header color"));
PropInt nContentColor(2, -1, T("Content color"));
PropInt nLineColor(3, -1, T("Line color"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	int bFloorGroupIsCurrent = FALSE;
	Group grpFloor = Group();
	if( (_kCurrentGroup.namePart(1) != "") && (_kCurrentGroup.namePart(2) == "") ){
		bFloorGroupIsCurrent = TRUE;
		grpFloor = Group(_kCurrentGroup.name() + "-CMB");
		_Map.setString("FloorGroup", grpFloor);
	}
	if( !bFloorGroupIsCurrent ){
		reportWarning("\nSet floorgroup current!");
		eraseInstance();
		return;
	}
	
		
	_Pt0 = getPoint(T("Select the upperleft point for the table"));
	
	//Find Combination tsl's
	Entity arEnt[] = grpFloor.collectEntities(TRUE, TslInst(), _kModelSpace);
	for( int i=0;i<arEnt.length();i++ ){
		TslInst tsl = (TslInst)arEnt[i];
		if( !tsl.bIsValid() )continue;
		
		if( tsl.scriptName() == sNameOfCombinationTsl ){
			_Map.setEntity(tsl.handle(),tsl);
		}
	}
	
	//Showdialog
	if (_kExecuteKey=="")
		showDialogOnce();
	return;
}

Group grpFloor = Group();
if( _Map.hasString("FloorGroup") ){
	grpFloor = Group(_Map.getString("FloorGroup"));
	grpFloor.addEntity(_ThisInst, TRUE);
	
	_Map.removeAt("FloorGroup", TRUE);
}
else{
	Group arGrp[] = _ThisInst.groups();
	for( int i=0;i<arGrp.length();i++ ){
		grpFloor = arGrp[0];
		break;
	}
}

//Make this tsl 'The one and only!'
Entity arEnt[] = grpFloor.collectEntities(TRUE, TslInst(), _kModelSpace);
for( int i=0;i<arEnt.length();i++ ){
	TslInst tsl = (TslInst)arEnt[i];
	if( !tsl.bIsValid() )continue;
	
	//check if there is already a tsl with this name. Erase that one
	if( tsl.handle() != _ThisInst.handle() && tsl.scriptName() == _ThisInst.scriptName() ){
		//Erase tsl which has the same name
		tsl.dbErase();
	}
	else if( tsl.scriptName() == sNameOfTableEntryTsl ){
		tsl.dbErase();
	}
}
//This tsl is 'The one and only!'
	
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
