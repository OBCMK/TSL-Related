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
* date: 11.01.2008
* version 0.5: Erase implemented / Made the Scriptnames variables
*/

String shapeTableEntry="Hsb_Op-OpeningTableEntry";
String strShapeTSLName="Hsb_Op-Shape";


// basics and props
U(1,"mm");
String sArNY[] = { T("No"), T("Yes")};
PropString sType(1, "Opening Catalog", T("Type"));
sType.setReadOnly(TRUE);

PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	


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
	if (sName == shapeTableEntry )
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

dp.draw("Name", _Pt0, _XW, _YW, 1, -1);
dp.draw("Description", _Pt0+_XW*U(1200), _XW, _YW, 1, -1);
dp.draw("Shape", _Pt0+_XW*U(4000), _XW, _YW, 1, -1);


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

int nRow=1;
for (int i=0; i<mpAllShapes.length(); i++)
{
	//Triger SHAPE TSL
	//Create a New instance of the shapeTableEntry TSL
	String strScriptName = shapeTableEntry; // name of the script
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
	lstEntity.append(_ThisInst);
	mpToClone.setPoint3d("ptOrg", _Pt0-_YW*U(400*nRow), _kAbsolute);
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

#End
#BeginThumbnail


#End
