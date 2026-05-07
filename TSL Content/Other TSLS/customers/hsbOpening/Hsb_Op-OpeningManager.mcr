#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.03.2008  -  version 0.5


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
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
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 28.02.2008
* version 0.1: Pilot version
* date: 29.02.2008
* version 0.2: Add CoordSys to satelite tsl. 
* version 0.3: Add a display representation to the tsl.
*				Store _Pt0 and PLine absolute
* date: 24.03.2008
* version 0.4: Add corner tsl's
* version 0.5: Add executionMode to the insertion of the opening tsl
*				Add dimStyle as a property to the opening tsl
*
*/
//Sript uses mm
Unit (1, "mm");

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Default corner solution
String sArCornerType[] = {T("Extend Vertical"), T("Extend Horizontal"), T("Mitre")};
PropString sDefaultCornerType(1, sArCornerType, T("Corner Type"));

//Execution modes:
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = ...

//Insert
if( _bOnInsert ){
	_Entity.append(getEntity(T("Select an opening")));
	_Map.setInt("ExecutionMode",0);
	
	showDialogOnce();
	return;
}

//Check if there is an entity selected
if( _Entity.length()==0 ){
	reportNotice("\n No Valid Opening");
	eraseInstance();
	return;
}

//Set the execution mode
//See top of tsl for enum meaning
int nExecutionMode = 1;
if( _Map.hasInt("ExecutionMode") ){
	nExecutionMode = _Map.getInt("ExecutionMode");
}

//Add execution modes
//Delete
String sDeleteOpeningManager = T("Delete the opening manager");
addRecalcTrigger(_kContext, sDeleteOpeningManager);
if( _kExecuteKey==sDeleteOpeningManager ){
	nExecutionMode = 3;
}

//Get properties of entity.
Entity entOp = _Entity[0];
Map mapEntOp = entOp.getAutoPropertyMap();

////Display properties (debug)
//for( int i=0;i<mapEntOp.length();i++ ){
//	reportNotice("\n"+mapEntOp.keyAt(i));
//}
//reportNotice("\nFrame Width:\t"+mapEntOp.getDouble("Frame Width"));
//reportNotice("\nFrame Depth:\t"+mapEntOp.getDouble("Frame Depth"));
//reportNotice("\nInner Width:\t"+mapEntOp.getDouble("Inner Width"));
//reportNotice("\nInner Height:\t"+mapEntOp.getDouble("Inner Height"));
//reportNotice("\nThickness:\t"+mapEntOp.getDouble("Thickness"));
//reportNotice("\nGlass Thickness:\t"+mapEntOp.getDouble("Glass Thickness"));
//reportNotice("\nShape:\t"+mapEntOp.getString("Shape"));

//Opening
Opening op = (Opening)entOp;
//Check if it is a valid opening
if (!op.bIsValid()){
	reportNotice("\nThere is no valid opening found!");
	eraseInstance();
	return;
}
//Shape of the opening
PLine plOp = op.plShape();

//Find coordsys of the opening
CoordSys csOp = op.coordSys();
csOp.vis();
//Set _Pt0
_Pt0 = csOp.ptOrg();
//Vectors of the opening
Vector3d vxOp = csOp.vecX();
Vector3d vyOp = csOp.vecY();
Vector3d vzOp = csOp.vecZ();

//Get the beam sizes from the opening properties
double dWBm = mapEntOp.getDouble("Frame Width");
double dHBm = mapEntOp.getDouble("Frame Depth");

//Draw opening information
//Set a display
Display dp(-1);
Display dpTxt(4);
dpTxt.dimStyle(sDimStyle);
//Draw text in front of opening
//Get the sill height and opening sizes
double dSillHeight = mapEntOp.getDouble("Sill Height");
double dOpWidth = mapEntOp.getDouble("Width");
double dOpHeight = mapEntOp.getDouble("Height");
//Calculate point to place the text
Point3d ptTxt = _Pt0 + vxOp * .5 * dOpWidth - vyOp * dSillHeight + vzOp * (dWBm + U(150));
//Format sizes to text
String sSillHeight; 
sSillHeight.formatUnit(dSillHeight, 2, 2);
String sOpWidth;
sOpWidth.formatUnit(dOpWidth, 2, 2);
String sOpHeight;
sOpHeight.formatUnit(dOpHeight, 2, 2);
dpTxt.draw(sSillHeight, ptTxt, vxOp, -vzOp, 0, 0);
dpTxt.draw(sOpHeight + " x " + sOpWidth, ptTxt, vxOp, -vzOp, 0, -3);

//Draw the opening outline
dp.draw (plOp);

//Only execute this code in specific execution modes
if( nExecutionMode == 0 || nExecutionMode == 2 ){
	//Tsl arguments
	String strScriptName;
	Vector3d vecUcsX = vxOp;
	Vector3d vecUcsY = vyOp;
	Beam lstBeams[0];
	Entity lstEntities[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTslOpening;
	
	//All the vertices of the opening shape
	Point3d arPtOp[] = plOp.vertexPoints(FALSE);
	
	//Plane profile of opening manager
	PlaneProfile ppOpeningManager(csOp);
	
	//Create beams
	//NOTE: This works for 'closed-pline' openings only...
	//TODO: Make this work per lineSeg
	Beam arBmOpeningManager[0];
	for( int i=0;i<(arPtOp.length() - 1);i++ ){
		//Endpoints of beam
		Point3d ptThis = arPtOp[i];
		Point3d ptNext = arPtOp[i+1];
		
		//Vectors of beams
		Vector3d vxBm(ptNext - ptThis);
		vxBm.normalize();
		Vector3d vzBm = vzOp;
		Vector3d vyBm = vzBm.crossProduct(vxBm);
		
		//Beam length
		double dLBm = (ptNext - ptThis).length();
		
		//Body of beam
		Body bdBm(ptThis, vxBm, vyBm, vzBm, dLBm, dWBm, dHBm, 1, 1, 1);
		ppOpeningManager.unionWith(bdBm.shadowProfile(Plane(_Pt0, vzOp)));
		
		Beam bm;
		bm.dbCreate(bdBm);
		arBmOpeningManager.append(bm);
		_Map.appendEntity("Beam", bm);
	}
	//Add corner connections
	strScriptName = "Hsb_Op-Corner";
	lstPropString.setLength(0);
	lstPropString.append(sDefaultCornerType);
	//NOTE: This works for 'closed-pline' openings only...
	//TODO: Make this work per lineSeg
	int arNIndexThis[0];
	int arNIndexConnected[0];
	for( int i=0;i<arBmOpeningManager.length();i++ ){
		Beam bmThis = arBmOpeningManager[i];
		Beam bmNext;
		if( i==(arBmOpeningManager.length() - 1) ){
			bmNext = arBmOpeningManager[0];
		}
		else{
			bmNext = arBmOpeningManager[i+1];
		}
		lstBeams.setLength(0);
		lstBeams.append(bmThis);
		lstBeams.append(bmNext);
		TslInst tslCorner;
		tslCorner.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstEntities, lstPoints, lstPropInt,  lstPropDouble, lstPropString);
	}

	
	//Shrink and strech opening profile. 
	ppOpeningManager.shrink(-U(2));
	ppOpeningManager.shrink(U(2));
	//Draw plane profile of opening manager
//	dp.draw(ppOpeningManager, _kDrawFilled);
	
	//Insert a tsl for each opening
	strScriptName = "Hsb_Op-Opening";
	lstPropString.setLength(0);//reset after corners..
	lstPropString.append(sDimStyle);
	
	PLine arPlOpening[] = ppOpeningManager.allRings();
	int arBRingIsOpening[] = ppOpeningManager.ringIsOpening();
		
	//Go over all rings
	for( int i=0;i<arPlOpening.length();i++ ){
		PLine plOpening = arPlOpening[i];
		int bRingIsOpening = arBRingIsOpening[i];
		
		//Enlarge opening
		PlaneProfile ppEnlargedOpening(csOp);
		ppEnlargedOpening.joinRing(plOpening, _kAdd);
		ppEnlargedOpening.shrink(-U(5));
		PLine arPlEnlargedOpening[] = ppEnlargedOpening.allRings();
		if( arPlEnlargedOpening.length() == 0 ){
			reportWarning("No rings found!");
			return;
		}
		PLine plEnlargedOpening = arPlEnlargedOpening[0];
		Body bdOpening(plEnlargedOpening, vzOp);
		
		//Find intersecting beams
		Beam arBmOpening[0];
		for( int j=0;j<arBmOpeningManager.length();j++ ){
			Beam bm = arBmOpeningManager[j];
			
			//Check if it has intersection with the opening
			if( bm.envelopeBody().hasIntersection(bdOpening) ){
				arBmOpening.append(bm);
			}
		}
		
		//Check if it is an opening
		if( bRingIsOpening ){
			//Create a tsl
			//Add beams
			lstBeams.setLength(0);
			lstBeams.append(arBmOpening);
			//Add opening pline
			mapTslOpening = Map();
			//CoordSys
			mapTslOpening.setPoint3d("PtOrigin", _Pt0, _kAbsolute);
			mapTslOpening.setVector3d("VecX", vxOp);
			mapTslOpening.setVector3d("VecY", vyOp);
			mapTslOpening.setVector3d("VecZ", vzOp);
			//PLine that describes the inside of the opening
			mapTslOpening.setPLine("PLine", plOpening, _kAbsolute);
			mapTslOpening.setInt("ExecutionMode",0);
			//Create tsl instance for this opening
			TslInst tslOpening;
			tslOpening.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstEntities, lstPoints, lstPropInt,  lstPropDouble, lstPropString, TRUE, mapTslOpening);
		}
	}
}

//Delete?
if( nExecutionMode == 3 ){//Delete mode
	for( int i=0;i<_Map.length();i++ ){
		if( _Map.keyAt(i) == "Beam" ){
			Entity ent = _Map.getEntity(i);
			ent.dbErase();
			_Map.removeAt(i, TRUE);
			i--;
		}
	}
	eraseInstance();
}

//ExecutionModes for tsl
//0 = Insert
//1 = Recalc (default)
//2 = Edit
//3 = Delete
//4 = ...
_Map.setInt("ExecutionMode",1);
#End
#BeginThumbnail


#End
