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
* version 0.2: Fix bug on edit mode
* date: 23.03.2008
* version 0.3: Generalize this one
* date: 24.03.2008
* version 0.4: Minor layout issues
*
*/

//Name of other TSLs Used
String strCatalogTSLName="Hsb_Op-FillingCatalogTable";
String strFillingTSLName="Hsb_Op-Filling";

U(1,"mm");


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

if (dScale1<=0.1)
	dScale1.set(1);

//control the color if the designer places a stupid value
if (nContentColor > 255 || nContentColor < -1) nContentColor.set(171);

if (_Map.hasPoint3d("ptOrg"))
	_Pt0=_Map.getPoint3d("ptOrg");
else
{
	eraseInstance();
	return;
}

Map mpFilling;
if (_Map.hasMap("mapTableObject"))
	mpFilling = _Map.getMap("mapTableObject");
else{
	eraseInstance();
	return;
}

if( mpFilling.length()==0 ){
	eraseInstance();
	return;
}

//setting the display colour
Display dp(nContentColor);
dp.dimStyle(sDimStyle);
//display the Strings

//Get information from filling
String strCode = mpFilling.getString("Code");
String strName = mpFilling.getString("Name");
double dFillingThickness = mpFilling.getDouble("Thickness");
String sFillingThickness;
sFillingThickness.formatUnit(dFillingThickness, 2,0);

Point3d ptTxt = _Pt0 - _YW * .5 * dRowHeight;

PLine plFillingOp = mpFilling.getPLine("PLine");
//setToAlignCoordSys(Point3d ptOrigFrom, Vector3d vecXFrom, Vector3d vecYFrom, Vector3d vecZFrom, Point3d ptOrigTo, Vector3d vecXTo, Vector3d vecYTo, Vector3d vecZTo);

CoordSys cs;
CoordSys csPl=plFillingOp.coordSys();
//cs.setToAlignCoordSys(csPl.ptOrg(), _XW, _YW, _ZW, _Pt0+_XW*U(4500), _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));

cs.setToAlignCoordSys(csPl.ptOrg(), _XW, _YW, _ZW, ptTxt + _XW * 3.5 * dColumnWidth, _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));

plFillingOp.transformBy(cs);

dp.draw(strCode, ptTxt + _XW * .5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(strName, ptTxt + _XW * 1.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(sFillingThickness, ptTxt + _XW * 2.5 * dColumnWidth, _XW, _YW, 0, 0);
dp.draw(plFillingOp);

//disp.draw(strName, _Pt0, _XW, _YW, 1, -1);
//disp.draw(strDesc, _Pt0+_XW*U(1200), _XW, _YW, 1, -1);
//disp.draw(plShapeOp);
//disp.draw("(this is only on for test)" + " " +sArPlateTagArt[nPlate],_Pt0,_XW,_YW,0,-3,_kDeviceX);
//create the compare Keys for the number sequence
setCompareKey(strCode);

//Triger FILLING TSL to EDIT
String strChangeEntity = T("Edit Filling");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity)
{
	//Edit this Shape
	
	// collect from empty group
	Group gr;
	Entity ents[0];
	ents = gr.collectEntities(TRUE,TslInst(),_kModelSpace);
	
	// check if of same type
	for (int i = 0; i < ents.length();i++)
	{
		TslInst tsl = (TslInst)ents[i];
		if (!tsl.bIsValid())
			continue;
		String sName = tsl.scriptName();
		//sName.makeUpper();
		if (sName == strFillingTSLName)
		{
			Map mapTsl = tsl.map();
			if (mapTsl.hasString("Code"))
			{
				String sCodeTslToEdit=mapTsl.getString("Code");
				if (sCodeTslToEdit==strCode)
				{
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
	}
	
	Point3d ptInsert=getPoint("Select Insertion Point");
	String strScriptName = strFillingTSLName; // name of the script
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
	//4 = ...
	mpFilling.setInt("ExecutionMode",2);
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpFilling); // create new instance
	tsl.transformBy(ptInsert-tsl.ptOrg());
	//tsl.showDialog(); // allows the user to input the values of the newly created tsl
}


//Triger FILLING TSL to Erase
String strEraseEntity = T("Erase Filling");
addRecalcTrigger(_kContext, strEraseEntity);
if (_bOnRecalc && _kExecuteKey==strEraseEntity)
{
	// collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	
	// check if of same type
	for( int i=0;i<ents.length();i++ ){
		TslInst tsl = (TslInst)ents[i];
		if (!tsl.bIsValid())
			continue;
		String sName = tsl.scriptName();
		//sName.makeUpper();
		if( sName == strFillingTSLName ){
			Map mapTsl = tsl.map();
			if( mapTsl.hasString("Code") ){
				String sCodeTslToErase=mapTsl.getString("Code");
				if (sCodeTslToErase==strCode)
				{
					//ExecutionModes for shape tsl
					//0 = Insert
					//1 = Recalc (default)
					//2 = Edit
					//3 = Delete
					//4 = ...
				
					mapTsl.setInt("ExecutionMode",3);
					tsl.setMap(mapTsl);
					tsl.transformBy(_XW * 0);
				}
			}
		}
		
		TslInst tslEnt = (TslInst)_Entity[0];
		if (tslEnt.bIsValid())
		{
			Map mapTslTable = tslEnt.map();
			mapTslTable.setString("sNameToErase", strCode);
			tslEnt.setMap(mapTslTable);
			tslEnt.transformBy (_XW * 0);
		}
	}
}



#End
#BeginThumbnail

#End
