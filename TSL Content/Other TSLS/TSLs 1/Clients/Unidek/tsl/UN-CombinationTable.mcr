#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
07.02.2008  -  version 0.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 1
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
*
*/

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Name of combination tsl
String sNameOfCombinationTsl = "UN-Combination";
String sNameOfTableEntryTsl = "UN-TableEntry";

//Colors
PropInt nTitleColor(0, 31, T("Title color"));
PropInt nHeaderColor(1, 31, T("Header color"));
PropInt nContentColor(2, -1, T("Content color"));
PropInt nLineColor(3, -1, T("Line color"));


//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	_Pt0 = getPoint(T("Select the upperleft point for the table"));
	
	//Find Combination tsl's
	Entity arEnt[] = Group().collectEntities(TRUE, TslInst(), _kModelSpace);
	for( int i=0;i<arEnt.length();i++ ){
		TslInst tsl = (TslInst)arEnt[i];
		if( !tsl.bIsValid() )continue;
		
		if( tsl.scriptName() == sNameOfCombinationTsl ){
			_Map.setEntity(tsl.handle(),tsl);
		}
	}
	
	//Showdialog
	showDialogOnce();
	return;
}

//Make this tsl 'The one and only!'
Entity arEnt[] = Group().collectEntities(TRUE, TslInst(), _kModelSpace);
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

//Collect all tsl's from the drawing
//Entity arEnt[] = Group().collectEntities(TRUE, TslInst(), _kModelSpace);
//for( int i=0;i<arEnt.length();i++ ){
//	TslInst tsl = (TslInst)arEnt[i];
//	if( tsl.scriptName() == sNameOfCombinationTsl ){
//		_Map.setEntity(tsl.handle(),tsl);
//	}
//}

//Create table-entries
//Row index
int nRowIndex = 0;
//Row height
double dRowHeight = 1.25 * dpHeader.textHeightForStyle("Optimized width", sDimStyle);
//Column width
double dColumnWidth = 1.25 * dpHeader.textLengthForStyle("Optimized width", sDimStyle);
//Draw header of table
dpLine.draw( PLine(_Pt0 + _YW * dRowHeight, _Pt0 + _XW * 4 * dColumnWidth + _YW * dRowHeight) );
dpTitle.draw( "UNIDEK COMBINATION MANAGER", _Pt0 + _XW * 2 * dColumnWidth + _YW * .5 * dRowHeight, _XW, _YW, 0, 0);
dpLine.draw( PLine(_Pt0, _Pt0 + _XW * 4 * dColumnWidth) );
PLine plColumnBorder(_Pt0, _Pt0 + _YW * dRowHeight);
dpLine.draw(plColumnBorder);
plColumnBorder.transformBy(_XW * 4 * dColumnWidth);
dpLine.draw(plColumnBorder);
//Draw column-names of table
Point3d ptTxt = _Pt0 - _YW * nRowIndex * dRowHeight - _YW * .5 * dRowHeight;
dpHeader.draw("Element 1", ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Element 2", ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Width", ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Optimized width", ptTxt + _XW * 3.5 * dColumnWidth, _XW, _YW, 0, 0);

plColumnBorder.transformBy(-_XW * 4 * dColumnWidth - _YW * dRowHeight);
dpLine.draw(plColumnBorder);
for( int i=0;i<4;i++ ){
	plColumnBorder.transformBy(_XW * dColumnWidth);
	dpLine.draw(plColumnBorder);
}

nRowIndex++;

//Go over map
//Draw row borders
//Create table entry tsl's
String strScriptName = "UN-TableEntry";
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;

Beam lstBeams[0];
Entity lstEntity[0];
Point3d lstPoints[0];

int lstPropInt[0];
lstPropInt.append(nContentColor);
double lstPropDouble[0];
lstPropDouble.append(dRowHeight);
lstPropDouble.append(dColumnWidth);
String lstPropString[0];
lstPropString.append(sDimStyle);

for( int i=0;i<_Map.length();i++ ){
	//Upper left corner of row
	Point3d ptRow = _Pt0 - _YW * nRowIndex * dRowHeight;
	//Create PLine to draw as border of the row
	PLine plRowBorder(ptRow, ptRow + _XW * 4 * dColumnWidth);
	
	//Check if it has an entity
	if( _Map.hasEntity(i) ){
		Entity ent = _Map.getEntity(i);
		//Check if it is a tsl
		if( ent.bIsKindOf(TslInst()) ){
			_Entity.append(ent);
			setDependencyOnEntity(ent);
			//Cast it into a tsl
			TslInst tslCombination = (TslInst)ent;
			//Check if it is a combination tsl
			if( tslCombination.scriptName() != sNameOfCombinationTsl )continue;
			
			//Row border
			dpLine.draw(plRowBorder);
			//Column borders
			plColumnBorder.transformBy(-_XW * 4 * dColumnWidth - _YW * dRowHeight);
			dpLine.draw(plColumnBorder);
			for( int i=0;i<4;i++ ){
				plColumnBorder.transformBy(_XW * dColumnWidth);
				dpLine.draw(plColumnBorder);
			}			
			
			//Create entry tsl
			Map mapTableEntry;
			mapTableEntry.setPoint3d("ptOrg", ptRow);
			mapTableEntry.setEntity("Combination", tslCombination);
			TslInst tslTableEntry;
			tslTableEntry.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntity, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTableEntry);
			
			//Transform row border and Increase row-index
			plRowBorder.transformBy(-_YW * dRowHeight);
			nRowIndex++;
			
			//Set dependency on this tsl
			_Entity.append(ent);
			setDependencyOnEntity(ent);
		}
		else{
			int nIndex = _Entity.find(ent);
			_Map.removeAt(ent.handle(),FALSE);	
			if (nIndex > -1){
				_Entity.removeAt(nIndex);	
			}
		}
	}
}

//Border of last row
if( nRowIndex > 0 ){
	dpLine.draw(PLine(_Pt0 - _YW * nRowIndex * dRowHeight, _Pt0 - _YW * nRowIndex * dRowHeight + _XW * 4 * dColumnWidth));
}
#End
#BeginThumbnail

#End
