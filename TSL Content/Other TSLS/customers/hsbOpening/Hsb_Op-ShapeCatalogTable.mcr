#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
03.03.2008  -  version 0.6

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 6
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
* date: 23.01.2008
* version 0.1: Pilot version
*
* date: 11.02.2008
* version 0.5: Erase implemented / Made the Scriptnames variables
* date: 03.03.2008
* version 0.6: Change the name of the Catalog Table TSL.
*
*/

String strTableEntryName="Hsb_Op-ShapeTableEntry";
String strShapeTSLName="Hsb_Op-Shape";


// basics and props
U(1,"mm");
String sArNY[] = { T("No"), T("Yes")};
PropString sType(1, "Opening Catalog", T("Type"));
sType.setReadOnly(TRUE);

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	

//Colors
PropInt nTitleColor(0, 98, T("Title color"));
PropInt nHeaderColor(1, 96, T("Header color"));
PropInt nContentColor(2, -1, T("Content color"));
PropInt nLineColor(3, -1, T("Line color"));

PropDouble dScale1 (0, U(20),T("Scale"));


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

		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();			
		_Pt0 = getPoint();
		
		// collect from empty group
		Group gr;
		Entity ents[0];
		ents = gr.collectEntities(TRUE, TslInst(), _kModelSpace);
		
		for (int i = 0; i < ents.length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
			String sName = tsl.scriptName();
			//sName.makeUpper();
			if (sName == strShapeTSLName)
			{
				//sTypeSingle= tsl.propString(1);
				//sTypeSingle.makeUpper();
				Map mapTsl = tsl.map();
				//if (sTypeMaster == sTypeSingle )
				_Map.setEntity(tsl.handle(),tsl);
				
			}	
		}		
}//end bOnInsert


String sArName[0];
String sArDescription[0];

String sShapeToErase;
if (_Map.hasString("sNameToErase"))
{
	sShapeToErase=_Map.getString("sNameToErase");
	_Map.setString("sNameToErase", "");
}


Map mpAllShapes[0];
Map mpRead;
mpRead.readFromXmlFile(_kPathHsbCompany+"\\hsbOpening\\OpeningCatalog.xml");`

for (int i=0; i<mpRead.length(); i++)
{
	if (mpRead.hasMap(i))
	{
		Map mpShape=mpRead.getMap(i);
		if (mpShape.hasString("Name") && mpShape.hasString("Description"))
		{
			String strNameInMap=mpShape.getString("Name");
			if (sShapeToErase!=strNameInMap)
			{
				sArName.append(strNameInMap);
				sArDescription.append(mpShape.getString("Desccription"));
				mpAllShapes.append(mpShape);
			}
		}
	}
}


// collect from empty group
Group gr;
Entity ents[0];
ents = gr.collectEntities(TRUE,TslInst(),_kModelSpace);
	
// check if of same type

String sTypeMaster, sTypeSingle;
sTypeSingle = sType;
sTypeSingle.makeUpper();
for (int i = 0; i < ents.length();i++)
{
	TslInst tsl = (TslInst)ents[i];
	if (!tsl.bIsValid())
		continue;
	String sName = tsl.scriptName();
	//sName.makeUpper();
	if (sName == strTableEntryName )
		tsl.dbErase(); 		
	if (sName == scriptName() && tsl.handle() != _ThisInst.handle())
		tsl.dbErase();
}


// display
Display dp(5);
dp.dimStyle(sDimStyle);
LineSeg ls(_Pt0-_XW*U(100), _Pt0+_XW*U(100));
LineSeg ls1(_Pt0-_YW*U(100), _Pt0+_YW*U(100));
dp.draw(ls);
dp.draw(ls1);


String sName = "Name";
String sDesc = "Description";

	
for (int i = 0; i < _Map.length();i++)
{
	if (_Map.hasEntity(i))
	{
		Entity ent = _Map.getEntity(i);
		//Check if the 
		if (ent.bIsKindOf(TslInst()))
		{
			_Entity.append(ent);
			
			setDependencyOnEntity(ent);
				
			//String sInsertMode = getString(T("Koppel onderhoek aan viewport? [j/n]"));
			//if( sInsertMode == "j" ){
				
			//nRow++;
			TslInst tsl = (TslInst)ent;
			Map mapTsl = tsl.map();
			if (mapTsl.hasString("Name"))
			{
				int nFlag;
				if (mapTsl.hasInt("StorageStatus"))
					nFlag=mapTsl.getInt("StorageStatus");
				if (nFlag==FALSE)
				{
					String sNewName;
					if (mapTsl.hasString("Name"))
					{
						sNewName=mapTsl.getString("Name");
					}
					else
					{
						continue;
					}

					int nLoc=sArName.find(sNewName, -1);
					if (nLoc!=-1)
					{
						//The entry already exist on the map and need to ask if it's able to overwrite it.
						
						//String sInsertMode = getString(T("Koppel onderhoek aan viewport? [j/n]"));
						//if( sInsertMode == "j" ){
						//nArQty[nLoc]++;
					}
					else
					{
						if (sShapeToErase!=sNewName)
						{
							//New Entry so Create a new instance of ShapeTable TSL
							mapTsl.setInt("StorageStatus", TRUE);
							sArName.append(mapTsl.getString("Name"));
							sArDescription.append(mapTsl.getString("Description"));
					
							//Store the new map into the main map with the name of the profile
							mpAllShapes.append(mapTsl);
						}	
					}
				}
			}
			else
			{
				_Map.removeAt(mapTsl.getString("Name"),FALSE);
			}
		}
		else
		{
			int nIndex = _Entity.find(ent);
			_Map.removeAt(ent.handle(),FALSE);	
			if (nIndex > -1)
			{
				_Entity.removeAt(nIndex);	
			}
		}
	}
}
//////////////////////////////////

//Display
Display dpTitle(nTitleColor);
dpTitle.dimStyle(sDimStyle);
Display dpHeader(nHeaderColor);
dpHeader.dimStyle(sDimStyle);
Display dpLine(nLineColor);

int nNumberOfColumns=3;
//Create table-entries
//Row index
int nRowIndex = 0;
//Row height
double dRowHeight = 1.25 * dpHeader.textHeightForStyle("Optimized width", sDimStyle);
//Column width
double dColumnWidth = 1.25 * dpHeader.textLengthForStyle("Optimized width", sDimStyle);
//Draw header of table
dpLine.draw( PLine(_Pt0 + _YW * 2 * dRowHeight, _Pt0 + _XW * nNumberOfColumns * dColumnWidth + _YW * 2 * dRowHeight) );
dpTitle.textHeight(1.5 * dRowHeight);
dpTitle.draw( "OPENING CATALOG TABLE", _Pt0 + _XW * .5 * nNumberOfColumns * dColumnWidth + _YW * dRowHeight, _XW, _YW, 0, 0);
dpLine.draw( PLine(_Pt0, _Pt0 + _XW * nNumberOfColumns * dColumnWidth) );
PLine plColumnBorder(_Pt0, _Pt0 + _YW * 2 * dRowHeight);
dpLine.draw(plColumnBorder);
plColumnBorder.transformBy(_XW * nNumberOfColumns * dColumnWidth);
dpLine.draw(plColumnBorder);
//Draw column-names of table
Point3d ptTxt = _Pt0 - _YW * nRowIndex * dRowHeight - _YW * .5 * dRowHeight;
dpHeader.draw("Name", ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Description", ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dpHeader.draw("Shape", ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
//dpHeader.draw("Optimized width", ptTxt + _XW * 3.5 * dColumnWidth, _XW, _YW, 0, 0);

plColumnBorder = PLine(_Pt0, _Pt0 - _YW * dRowHeight);
dpLine.draw(plColumnBorder);
for( int i=0;i<nNumberOfColumns;i++ ){
	plColumnBorder.transformBy(_XW * dColumnWidth);
	dpLine.draw(plColumnBorder);
}

nRowIndex++;


//Create table entry tsl's
String strScriptName = strTableEntryName;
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
lstPropDouble.append(dScale1);
String lstPropString[0];
lstPropString.append(sDimStyle);
lstEntity.append(_ThisInst);

for (int i=0; i<mpAllShapes.length(); i++)
{
	//Upper left corner of row
	Point3d ptRow = _Pt0 - _YW * nRowIndex * dRowHeight;
	//Create PLine to draw as border of the row
	PLine plRowBorder(ptRow, ptRow + _XW * nNumberOfColumns * dColumnWidth);
	
	
	//Row border
	dpLine.draw(plRowBorder);
	//Column borders
	plColumnBorder.transformBy(-_XW * nNumberOfColumns * dColumnWidth - _YW * dRowHeight);
	dpLine.draw(plColumnBorder);
	for( int i=0;i<nNumberOfColumns;i++ ){
		plColumnBorder.transformBy(_XW * dColumnWidth);
		dpLine.draw(plColumnBorder);
	}			
			
	//Create entry tsl
	//Map mapTableEntry;
	//mapTableEntry.setPoint3d("ptOrg", ptRow);
	//mapTableEntry.setEntity("Combination", tslCombination);
	Map mpToClone;
	mpToClone.setPoint3d("ptOrg", ptRow, _kAbsolute);
	mpToClone.setMap("mpShape",mpAllShapes[i]);

	TslInst tslTableEntry;
	tslTableEntry.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntity, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone);
			
	//Transform row border and Increase row-index
	plRowBorder.transformBy(-_YW * dRowHeight);
	nRowIndex++;
}

//Border of last row
if( nRowIndex > 0 ){
	dpLine.draw(PLine(_Pt0 - _YW * nRowIndex * dRowHeight, _Pt0 - _YW * nRowIndex * dRowHeight + _XW * nNumberOfColumns * dColumnWidth));
}

// Write all the information into the XML
Map mpToWrite;
for (int i=0; i<mpAllShapes.length(); i++)
{
	mpToWrite.appendMap("Opening", mpAllShapes[i]);
}

mpToWrite.writeToXmlFile(_kPathHsbCompany+"\\hsbOpening\\OpeningCatalog.xml");

#End
#BeginThumbnail


#End
