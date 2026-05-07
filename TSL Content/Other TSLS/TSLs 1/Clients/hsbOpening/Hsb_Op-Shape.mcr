#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
03.03.2008  -  version 0.13




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 13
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
* date: 23.01.2008
* version 0.1: Pilot version
* version 0.2: Add info to map
* version 0.3: Insert Frame tsl
* version 0.4: Create a link between Shape and Frames
* date: 24.01.2008
* version 0.5: Try to figure out how the link between the shape and frame should work
* version 0.6: Figured out how the link between the shape and frame should works -> Solved
* version 0.7: Add beams
* date: 28.01.2008
* version 0.8: Add _Pt0 to map. Re-set _Pt0 with this point, after the insert
* version 0.9: Add execution mode and link to the table tsl
* version 0.10: Implement ExecutionMode: Delete
* version 0.11: Change name of catalog tsl
* date: 14.02.2008
* version 0.12: Add Color and CoordSys to the Maps.
* date: 03.03.2008
* version 0.13: Change the name of the Catalog Table TSL.
*
*/

//Eps used for rounding issues
double dEps = Unit(.1,"mm");

//Execution modes:
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = ...

//Name
PropString sName(0, "<name>", T("Name"));
//Description
PropString sDescription(1, "<description>", T("Description"));
//DimensionStyle
PropString sDimStyle(2, _DimStyles, T("Dimension style"));

//Draw shape in this color
int nColorShape = 1;
Display dpShape(nColorShape);
dpShape.dimStyle(sDimStyle);

//Draw frame in this color
int nColorFrame = 3;
Display dpFrame(nColorFrame);
dpFrame.dimStyle(sDimStyle);

//Draw beam in this color
int nColorBeam = 4;
Display dpBeam(nColorBeam);
dpBeam.dimStyle(sDimStyle);

//Insert
if( _bOnInsert ){
	//Show dialog
	showDialogOnce();
	
	//Check if the name is valid
	int nNrOfAttempts = 0;
	//Check name
	String sPropName = sName;
	//remove spaces
	sPropName.trimLeft();
	sPropName.trimRight();
	while( sPropName.length() == 0 ){
		//Show warning
		reportWarning("\nPlease fill in a valid name!");
		
		//Show dialog again
		showDialog();
		
		//Re-check name
		sPropName = sName;
		//remove spaces
		sPropName.trimLeft();
		sPropName.trimRight();

		//Increase number of attempts
		nNrOfAttempts++;
		//3 is the max
		if( nNrOfAttempts > 2 ){
			reportWarning("\nName is still not valid!\nTsl is removed!");
			
			//I give it up.... and commit suicide....
			eraseInstance();
			return;
		}
	}		
}

//Set name readonly
sName.setReadOnly(TRUE);

//Continue insert
if( _bOnInsert ){
	//Select shape
	EntPLine entPLine = getEntPLine(T("Select the closed polyline that describes the opening shape"));
	PLine plOpeningShape = entPLine.getPLine();
	
	//Check if it is a closed polyline
	int bIsClosedPLine = ((plOpeningShape.ptStart() - plOpeningShape.ptEnd()).length() < dEps);
	if( !bIsClosedPLine ){
		reportWarning("\nSelected polyline is not a closed one!\nPlease, select a closed polyline.");
		eraseInstance();
		return;
	}
	//Check if the pline has an area
	double dArea = plOpeningShape.area();
	if( dArea < dEps ){
		reportWarning("\nSelected polyline is not creating an area!\nPlease, select a closed polyline that creates an area.");
		eraseInstance();
		return;
	}
	
	//Define the _Pt0
	Point3d arPtPl[] = plOpeningShape.vertexPoints(TRUE);
	//Lines to order vertexPoints of PLine
	Line lnXW(_PtW, _XW);
	Line lnYW(_PtW, _YW);
	Point3d arPtPlX[] = lnXW.orderPoints(arPtPl);
	Point3d arPtPlY[] = lnYW.orderPoints(arPtPl);
	
	if( arPtPlX.length() == 0 || arPtPlY.length() == 0 ){
		reportWarning("\nSomething wrong with the vertexPoints of the polyline!");
		eraseInstance();
		return;
	}
	//Pick upper left corner
	_Pt0 = arPtPlX[0] + _YW * _YW.dotProduct(arPtPlY[arPtPlY.length() - 1] - arPtPlX[0]);

	//Add CoordSys
	_Map.setInt("Color", nColorShape);
	_Map.setPoint3d("PtOrigin", _Pt0);
	_Map.setVector3d("VecX",_XW);
	_Map.setVector3d("VecY",_YW);
	_Map.setVector3d("VecZ",_ZW);
	
	//Select frames
	Map mapFrames;
	mapFrames.setInt("Color",nColorFrame);
	PrEntity ssE(T("Select one or more frames"), EntPLine());
	if( ssE.go() ){
		Entity arEntPLines[] = ssE.set();
		
		for( int i=0;i<arEntPLines.length();i++ ){
			//Selected PLine
			EntPLine entPLine = (EntPLine)arEntPLines[i];
			PLine plFrame = entPLine.getPLine();
			
			//Check if it is a closed polyline
			int bIsClosedPLine = ((plFrame.ptStart() - plFrame.ptEnd()).length() < dEps);
			if( !bIsClosedPLine ){
				reportWarning("\nSelected polyline is not a closed one!\nPlease, select a closed polyline.");
				continue;
			}
			//Check if the pline has an area
			double dArea = plFrame.area();
			if( dArea < dEps ){
				reportWarning("\nSelected polyline is not creating an area!\nPlease, select a closed polyline that creates an area.");
				continue;
			}			
			
			//Add plFrame to a map
			Map mapFrame;
			mapFrame.setPLine("PLine", plFrame);
			
			//add single frame to the map Frame[]
			mapFrames.appendMap("Frame", mapFrame);
			
			//Erase this EntPLine
			entPLine.dbErase();
		}
	}
	
	//Select beams (represented by PLines)
	Map mapBeams;
	mapBeams.setInt("Color",nColorBeam);
	PrEntity ssBms(T("Select one or more beams"), EntPLine());
	if( ssBms.go() ){
		Entity arEntPLines[] = ssBms.set();
		
		for( int i=0;i<arEntPLines.length();i++ ){
			//Selected PLine
			EntPLine entPLine = (EntPLine)arEntPLines[i];
			PLine pLine = entPLine.getPLine();
			Point3d arPtPlBeam[] = pLine.vertexPoints(TRUE);
			
			
			if( arPtPlBeam.length() > 2 ){
				reportWarning("\nNOTE!:\nCurved segments of polylines are converted to straight lines!");
				arPtPlBeam = pLine.vertexPoints(FALSE);
				for( int j=0; j<(arPtPlBeam.length() - 1);j++ ){
					PLine plBeam(arPtPlBeam[j], arPtPlBeam[j+1]);
					//Add plBeam to a map
					Map mapBeam;
					mapBeam.setPLine("PLine", plBeam);
				
					//add single frame to the map Beam[]
					mapBeams.appendMap("Beam", mapBeam);
				}
			}
			else{
				//Add plBeam to a map
				Map mapBeam;
				mapBeam.setPLine("PLine", pLine);
				
				//add single frame to the map Beam[]
				mapBeams.appendMap("Beam", mapBeam);
			}
			
			//Erase this EntPLine
			entPLine.dbErase();
		}
	}

	//Fill _Map
	_Map.setInt("StorageStatus", FALSE);
	_Map.setString("Name", sName);
	_Map.setString("Description", sDescription);
	_Map.setMap("Beam[]", mapBeams);
	_Map.setPLine("PLine", plOpeningShape);
	_Map.setMap("Frame[]", mapFrames);
	//ExecutionModes for shape tsl
	//See top of tsl for enum meaning
	_Map.setInt("ExecutionMode",0);
		
	//Remove EntPLine
	entPLine.dbErase();
	
	//Link it to the table if the table is present
	//Name of table tsl
	String sCatalogTSLName="Hsb_Op-ShapeCatalogTable";
	//Collect from empty group
	Entity ents[] = Group().collectEntities(TRUE,TslInst(),_kModelSpace);
	//Go over the instances
	for (int i = 0; i < ents.length();i++){
		TslInst tsl = (TslInst)ents[i];
		if (tsl.bIsValid()){
			if(tsl.scriptName() == sCatalogTSLName){
				_Map.setEntity("TableTSL", tsl);
			}
		}
	}

	//End of insert
	return;
}

//ExecutionModes for shape tsl
//See top of tsl for enum meaning
int nExecutionMode = 1;
if( _Map.hasInt("ExecutionMode") ){
	nExecutionMode = _Map.getInt("ExecutionMode");
}

if( _Map.hasEntity("TableTSL") ){
	Entity entTableTsl = _Map.getEntity("TableTSL");
	TslInst tableTsl = (TslInst)entTableTsl;
	if( tableTsl.bIsValid() ){
		//Get the map of the table tsl
		Map mapTableTsl = tableTsl.map();
		//Add this instance to the map
		mapTableTsl.setEntity(_ThisInst.handle(),_ThisInst);
		//Store the map to the table tsl again
		tableTsl.setMap(mapTableTsl);
		//Trigger the table tsl.
		tableTsl.transformBy(0 * _XW);
		_Map.removeAt("TableTSL", TRUE);
	}
}

if( !(_Map.hasInt("StorageStatus") && _Map.hasString("Name") && _Map.hasString("Description") && _Map.hasPLine("PLine")) ){
	reportError("\nShape is not valid!");
	eraseInstance();
	return;
}
if( _Map.hasPoint3d("PtOrigin") ){
	_Pt0 = _Map.getPoint3d("PtOrigin");
}

//Name
String sShapeName = _Map.getString("Name");
//Description
String sShapeDescription = _Map.getString("Description");
//PLine that describes this shape
PLine plOpeningShape = _Map.getPLine("PLine");

//Draw shape
dpShape.draw(plOpeningShape);
//Draw shape name
dpShape.draw(sName, _Pt0, _XW, _YW, 1, 2);

//Create frames
Map mapFrames;
if( _Map.hasMap("Frame[]") ){
	mapFrames = _Map.getMap("Frame[]");
}

//Draw frames
String strScriptName = "Hsb_Op-Frame"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Entity lstEntities[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

for( int i=0;i<mapFrames.length();i++ ){
	if( !mapFrames.hasMap(i) ) continue;
	Map mapFrame = mapFrames.getMap(i);	
	
	if( mapFrame.hasEntity("TslFrame") && nExecutionMode != 2 ){
		Entity entTslFrame = mapFrame.getEntity("TslFrame");
		TslInst tslFrame = (TslInst)entTslFrame;
		if( nExecutionMode == 3 ){
			tslFrame.dbErase();
			continue;
		}
		if( tslFrame.bIsValid() ){
			tslFrame.setMap(mapFrame);
		}
	}
	else{
		mapFrame.setEntity("TslShape", _ThisInst);
		mapFrame.setPoint3d("PtOrigin", _Pt0);
		TslInst tslFrame;
		tslFrame.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapFrame);
			
		if( tslFrame.bIsValid() ){
			//Update Map
			mapFrame.setEntity("TslFrame", tslFrame);
			mapFrames.removeAt(i,FALSE);
			mapFrames.appendMap("Frame", mapFrame);
			mapFrames.swapLastWith(i);
			_Map.setMap("Frame[]", mapFrames);
			
			//Set origin point and Map of frame TSL
			tslFrame.setPtOrg(_Pt0);
			tslFrame.setMap(mapFrame);
			
			//Create a dependency on the frame tsl
			_Entity.append(tslFrame);
			setDependencyOnEntity(tslFrame);
		}
	}
}

//Create Beams
Map mapBeams;
if( _Map.hasMap("Beam[]") ){
	mapBeams = _Map.getMap("Beam[]");
}

//Draw beams
strScriptName = "Hsb_Op-Beam"; // name of the script

for( int i=0;i<mapBeams.length();i++ ){
	if( !mapBeams.hasMap(i) ) continue;
	Map mapBeam = mapBeams.getMap(i);	
	
	if( mapBeam.hasEntity("TslBeam") && nExecutionMode != 2 ){
		Entity entTslBeam = mapBeam.getEntity("TslBeam");
		TslInst tslBeam = (TslInst)entTslBeam;
		if( nExecutionMode == 3 ){
			tslBeam.dbErase();
			continue;
		}
		if( tslBeam.bIsValid() ){
			tslBeam.setMap(mapBeam);
		}
	}
	else{
		mapBeam.setEntity("TslShape", _ThisInst);
		mapBeam.setPoint3d("PtOrigin", _Pt0);
		TslInst tslBeam;
		tslBeam.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapBeam);
			
		if( tslBeam.bIsValid() ){
			//Update Map
			mapBeam.setEntity("TslBeam", tslBeam);
			mapBeams.removeAt(i,FALSE);
			mapBeams.appendMap("Beam", mapBeam);
			mapBeams.swapLastWith(i);
			_Map.setMap("Beam[]", mapBeams);
			
			//Set origin point and Map of Beam TSL
			tslBeam.setPtOrg(_Pt0);
			tslBeam.setMap(mapBeam);
			
			//Create a dependency on the Beam tsl
			_Entity.append(tslBeam);
			setDependencyOnEntity(tslBeam);
		}
	}
}

if( nExecutionMode == 3 ){//Delete mode
	eraseInstance();
}

//ExecutionModes for shape tsl
//0 = Insert
//1 = Recalc (default)
//2 = Edit
//3 = Delete
//4 = ...
_Map.setInt("ExecutionMode",1);




#End
#BeginThumbnail





#End
