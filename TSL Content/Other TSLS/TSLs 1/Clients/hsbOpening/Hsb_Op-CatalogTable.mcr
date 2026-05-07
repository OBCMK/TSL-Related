#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
23.01.2008  -  version 0.4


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
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 23.01.2008
* version 0.1: Pilot version
*
*/


// basics and props
U(1,"mm");
String sArNY[] = { T("No"), T("Yes")};
PropString sType(1, "Opening Catalog", T("Type"));
sType.setReadOnly(TRUE);

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	

//Names of the TSL used... always capital
String shapeTableEntry="Hsb_Op-Shape";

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


if (_bOnInsert) {  	

		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();			
		_Pt0 = getPoint();
		
		// collect from empty group
		Group gr;
		Entity ents[0];
		ents = gr.collectEntities(TRUE,TslInst(),_kModelSpace);
		
		String sTypeMaster, sTypeSingle;
		sTypeMaster= sType;
		sTypeMaster.makeUpper();
		
		for (int i = 0; i < ents.length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
			String sName = tsl.scriptName();
			//sName.makeUpper();
			if (sName == shapeTableEntry)
			{
				//sTypeSingle= tsl.propString(1);
				//sTypeSingle.makeUpper();
				Map mapTsl = tsl.map();
				//if (sTypeMaster == sTypeSingle )
					_Map.setEntity(tsl.handle(),tsl);
			}	
		}		
}//end bOnInsert

/*
//Triger SHAPE TSL to Create a New Entry into the catalog
String strChangeEntity = T("Create Shape");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity)
{
	//Create a New instance of the shapeTableEntry TSL
	String strScriptName = "HSB-OpeningShape"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;
	//Map mpToClone;
	//mpToClone.setPoint3d("ptOrg", _Pt0+_YW*U(100));
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance
	tsl.showDialog(); // allows the user to input the values of the newly created tsl
}
*/

String sArName[0];
String sArDescription[0];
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
			sArName.append(mpShape.getString("Name"));
			sArDescription.append(mpShape.getString("Desccription"));
			mpAllShapes.append(mpShape);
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
	sName.makeUpper();
	if (sName == "HSB_OP-TABLEENTRY" )
		tsl.dbErase(); 		
	if (sName == "HSB_OP-CATALOGTABLE" && tsl.handle() != _ThisInst.handle())
		tsl.dbErase();
}

Map mpTitles; // Mapa del Header de la tabla
mpTitles.setString("Name", "Name");
mpTitles.setString("Description", "Description");


Map mpCuadro;	// Mapa principal, incluye el header y cada una de las filas
mpCuadro.setMap("header", mpTitles);

double dTotal;
// display
	
Display dp(5);
dp.dimStyle(sDimStyle);
LineSeg ls(_Pt0-_XW*U(100), _Pt0+_XW*U(100));
LineSeg ls1(_Pt0-_YW*U(100), _Pt0+_YW*U(100));
dp.draw(ls);
dp.draw(ls1);


String sName = "Name";
String sDesc = "Description";

dp.draw("Name", _Pt0, _XW, _YW, 1, 1);
dp.draw("Description", _Pt0+_XW*U(1200), _XW, _YW, 1, 1);
dp.draw("Shape", _Pt0+_XW*U(4000), _XW, _YW, 1, 1);


//dp.dimStyle(sDimStyle);
//dp.draw(scriptName(),_Pt0, _XW,_YW,1,3);
	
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
						//New Entry so Create a new instance of ShapeTable TSL
						mapTsl.setInt("StorageStatus", TRUE);
						sArName.append(mapTsl.getString("Name"));
						sArDescription.append(mapTsl.getString("Description"));
				
						//Store the new map into the main map with the name of the profile
						mpAllShapes.append(mapTsl);
						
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

int nRow=1;
for (int i=0; i<mpAllShapes.length(); i++)
{
	//Triger SHAPE TSL
	//Create a New instance of the shapeTableEntry TSL
	String strScriptName = "Hsb_Op-TableEntry"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Entity lstEntity[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;
	Map mpToClone;
	mpToClone.setPoint3d("ptOrg", _Pt0-_YW*U(400*nRow));
	mpToClone.setMap("mpShape",mpAllShapes[i]);
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntity, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone); // create new instance
	nRow++;
}

Map mpToWrite;
for (int i=0; i<mpAllShapes.length(); i++)
{
	mpToWrite.appendMap("Opening", mpAllShapes[i]);
}

mpToWrite.writeToXmlFile(_kPathHsbCompany+"\\hsbOpening\\OpeningCatalog.xml");


//for (int i=0; i<sName.length(); i++)
//{
//	Map mp;
//	mp.setString("Type", sName[i]);
//	mp.setInt("Qty", nArQty[i]);
//	mpCuadro.appendMap("data",mp);
	
	//Export to Excel
//	dxaout("DESCRIPTION", sName[i]);
//	dxaout("QTY",nArQty[i]);
//}

//Map mpGlobal;
//mpGlobal.setMap("cuadro",mpCuadro);

/*
//Clone the TSL
TslInst tsl;
String sScriptName;
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Entity lstEnts[0];
Beam lstBeams[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
	
sScriptName = "DrawTable"; // name of the script
lstPropString.append(sDimStyle);
lstPropString.append("Opening Catalog");

//----------sr
lstPropString.append(prStrType);
lstPropString.append(prDbleType);
lstPropString.append(prIntType);
lstPropString.append(prPlineType);

lstPropDouble.append(dScalePl);
//--------sr

lstPoints.append(_Pt0);

tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpGlobal);

exportToDxi(TRUE);



#End
#BeginThumbnail



#End
