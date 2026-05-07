#Version 8
#BeginDescription
in this TSL, you will be allowed to select an insertion Point.
then fill out the Part and the notes and this will insertion it into the drawing and allow you to output this information to the database.














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 5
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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 11.02.2008
* version 0.5: Delete Option Added / Made the Scriptnames variables
*/

//Name of other TSLs Used
String strCatalogTSLName="Hsb_Op-OpeningCatalogTable";
String strShapeTSLName="Hsb_Op-Shape";


U(1,"mm");

PropString sDimStyle (0,_DimStyles,T("Select the DimStyle"));
PropInt nColor (0,171,T("Set the Color"));

PropDouble dScale1 (0, U(20),T("Scale"));



if (dScale1<=0.1)
	dScale1.set(1);


//control the color if the designer places a stupid value
if (nColor > 255 || nColor < -1) nColor.set(171);


if (_Map.hasPoint3d("ptOrg"))
	_Pt0=_Map.getPoint3d("ptOrg");
else
{
	eraseInstance();
	return;
}

Map mpShape;
if (_Map.hasMap("mpShape"))
	mpShape=_Map.getMap("mpShape");
else
{
	eraseInstance();
	return;
}

if (mpShape.length()==0)
{
	eraseInstance();
	return;
}

//setting the display colour
Display disp(nColor);
disp.dimStyle(sDimStyle);
//display the Strings

String strName = mpShape.getString("Name");
String strDesc = mpShape.getString("Description");

disp.draw(strName, _Pt0, _XW, _YW, 1, -1);
disp.draw(strDesc, _Pt0+_XW*U(1200), _XW, _YW, 1, -1);

PLine plShapeOp = mpShape.getPLine("PLine");
//setToAlignCoordSys(Point3d ptOrigFrom, Vector3d vecXFrom, Vector3d vecYFrom, Vector3d vecZFrom, Point3d ptOrigTo, Vector3d vecXTo, Vector3d vecYTo, Vector3d vecZTo);

CoordSys cs;
CoordSys csPl=plShapeOp.coordSys();
//CoordSys csTransfor (_Pt0+_XW*U(3000), _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));
cs.setToAlignCoordSys(csPl.ptOrg(), _XW, _YW, _ZW, _Pt0+_XW*U(4500), _XW*(1/dScale1), _YW*(1/dScale1), _ZW*(1/dScale1));
plShapeOp.transformBy(cs);

disp.draw(plShapeOp);
//disp.draw("(this is only on for test)" + " " +sArPlateTagArt[nPlate],_Pt0,_XW,_YW,0,-3,_kDeviceX);
//create the compare Keys for the number sequence
setCompareKey(strName);


//Triger SHAPE TSL to EDIT
String strChangeEntity = T("Edit Shape");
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
		if (sName == strShapeTSLName)
		{
			Map mapTsl = tsl.map();
			if (mapTsl.hasString("Name"))
			{
				String sNameTSLToEdit=mapTsl.getString("Name");
				if (sNameTSLToEdit==strName)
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
	String strScriptName = strShapeTSLName; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;
	lstPropString.setLength(0);
	lstPropString.append(strName);
	lstPropString.append(strDesc);
	lstPropString.append(sDimStyle);
	lstPoints.append(ptInsert);
	
	//ExecutionModes for shape tsl
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = ...
	mpShape.setInt("ExecutionMode",2);
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpShape); // create new instance
	tsl.transformBy(ptInsert-tsl.ptOrg());
	//tsl.showDialog(); // allows the user to input the values of the newly created tsl
}


//Triger SHAPE TSL to Erase
String strEraseEntity = T("Erase Shape");
addRecalcTrigger(_kContext, strEraseEntity);
if (_bOnRecalc && _kExecuteKey==strEraseEntity)
{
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
		if (sName == strShapeTSLName)
		{
			Map mapTsl = tsl.map();
			if (mapTsl.hasString("Name"))
			{
				String sNameTSLToErase=mapTsl.getString("Name");
				if (sNameTSLToErase==strName)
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
			mapTslTable.setString("sNameToErase", strName);
			tslEnt.setMap(mapTslTable);
			tslEnt.transformBy (_XW * 0);
		}
	}
}


#End
#BeginThumbnail


#End
