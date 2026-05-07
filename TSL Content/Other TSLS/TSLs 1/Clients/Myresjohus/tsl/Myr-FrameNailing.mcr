#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.11.2008  -  version 1.0

This tsl places nails in the studs. This is the master tsl. It inserts a satelite tsl for each nailing position. This nailing position is outputted to the dxa file with a specific index. Depending on the index there might be more than one nail applied.











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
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
* date: 21.02.2008
* version 0.1: Pilot version
* date: 10.03.2008
* version 0.2: Find all t-connections for the 9 mm top- & bottom plate.
* version 0.3: Insert for multiple elements implemented.
* date: 17.11.2008
* version 1.0: Remove double nailing
*
*/
//Script uses mm
Unit (1,"mm");
//Used for precision/rounding
double dEps = U(0.05);

//Properties
//Tool index
int arNIndex[] = {1,12,13,14,2,3,4};
PropInt nIndex(0, arNIndex, T("Tooling index"),3);

//Insert
if(_bOnInsert){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Show dialog
	showDialog();
	
	//Select a set of walls
	PrEntity ssE(T("Select one, or more elements"), ElementWallSF());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	//Return to dwg
	return;
}

//Check element
if(_Element.length()==0 || _bOnElementDeleted){eraseInstance(); return;}

//Grades to exclude
String arSGradeToExclude[] = {
	 "PLYWOOD"
};

//Find top and bottom plates
int arNTopPlate[] = {
	_kSFTopPlate,
	_kTopPlate
};
int arNBottomPlate[] = {
	_kSFBottomPlate
};

//General tsl settings
//Name of frame nail tsl
String strScriptName = "Myr-FrameNail"; // name of the script that is inserted by this tsl.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[2];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[] = {nIndex};
double lstPropDouble[0];
String lstPropString[0];

for( int e=0;e<_Element.length();e++ ){
	//Get element
	Element el = _Element[e];
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = el.vecX();
	Vector3d vyEl = el.vecY();
	Vector3d vzEl = el.vecZ();
	//Origin point 
	_Pt0 = csEl.ptOrg();
	
	//Erase existing frame nail tsl's
	TslInst arTsl[] = el.tslInst();
	for(int i=0;i<arTsl.length();i++){
		TslInst tsl = arTsl[i];
		if( tsl.scriptName() == strScriptName ){
			tsl.dbErase();
		}
	}
	
	Beam arBm[] = el.beam();
	Beam arBmTopPlate[0];
	Beam arBmBottomPlate[0];
	for(int i=0;i<arBm.length();i++){
		Beam bm = arBm[i];
		
		//Only check the 9 mm top/bottom plates
		if( bm.dW() != U(9) )continue;
		if( arNTopPlate.find(bm.type()) != -1 ){
			arBmTopPlate.append(bm);
		}
		else if( arNBottomPlate.find(bm.type()) != -1 ){
			arBmBottomPlate.append(bm);
		}
	}
	
	//Nail the beams
	double arDFrameNailTop[0];
	double arDFrameNailBottom[0];
	for(int i=0;i<arBm.length();i++){
		Beam bm = arBm[i];
		//Beam must be vertical
		if( !bm.vecX().isParallelTo(el.vecY()) )continue;
		//Beam must be inside zone0
		if( vzEl.dotProduct(bm.ptCen() - el.ptOrg()) > 0 )continue;
		//Exclude these grades
		if( arSGradeToExclude.find(bm.grade()) != -1 )continue;
		
		//Include beams with intersection to top/bottom plate
		Beam arBmIntersectTop[] = bm.filterBeamsCapsuleIntersect(arBmTopPlate);
		Beam arBmIntersectBottom[] = bm.filterBeamsCapsuleIntersect(arBmBottomPlate);
	
		//Apply nailing
		lstBeams[0] = bm;
		Plane pnBm(bm.ptCen(), vxEl);
		//Nailing at top plate
		for( int j=0;j<arBmIntersectTop.length();j++ ){
			Beam bmTop = arBmIntersectTop[j];
			
			//CoordSys
			CoordSys csBmTop = bmTop.coordSys();
			Vector3d vxBmTop = csBmTop.vecX();
			
			//Check if there is already a frameNail at this location.
			Line lnBmTop(bmTop.ptCen(), vxBmTop);
			Point3d ptFrameNail = lnBmTop.intersect(pnBm, 0);
			//Calculate the rounded value
			double dFrameNail = round( vxEl.dotProduct(ptFrameNail - el.ptOrg()) );
			if( arDFrameNailTop.find(dFrameNail) != -1 )continue;
		
			//Beam needed for FrameNail tsl
			lstBeams[1] = bmTop;

			//_XU & _YU of FrameNail tsl
			vecUcsX = bm.vecX();
			vecUcsY = vzEl.crossProduct(vecUcsX);
			
			//Create tsl
			TslInst tslNailTop;
			tslNailTop.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
								lstPropInt, lstPropDouble, lstPropString ); // create new instance
			
			//Store the location
			arDFrameNailTop.append(dFrameNail);
		}
		
		//Nailing at bottom plate
		for( int j=0;j<arBmIntersectBottom.length();j++ ){
			Beam bmBottom = arBmIntersectBottom[j];
			
			//CoordSys
			CoordSys csBmBottom = bmBottom.coordSys();
			Vector3d vxBmBottom = csBmBottom.vecX();
			
			//Check if there is already a frameNail at this location.
			Line lnBmBottom(bmBottom.ptCen(), vxBmBottom);
			Point3d ptFrameNail = lnBmBottom.intersect(pnBm, 0);
			//Calculate the rounded value
			double dFrameNail = round( vxEl.dotProduct(ptFrameNail - el.ptOrg()) );
			if( arDFrameNailBottom.find(dFrameNail) != -1 )continue;
			
			//Beam needed for FrameNail tsl			
			lstBeams[1] = bmBottom;
			
			//_XU & _YU of FrameNail tsl
			vecUcsX = -bm.vecX();
			vecUcsY = vzEl.crossProduct(vecUcsX);
			
			//Create tsl
			TslInst tslNailBottom;
			tslNailBottom.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
								lstPropInt, lstPropDouble, lstPropString ); // create new instance
			
			//Store the location
			arDFrameNailBottom.append(dFrameNail);
		}
		
		//Draw this beam on debug	
		if(_bOnDebug){
			Display dpDebug(bm.color());
			dpDebug.draw(Body(bm.realBody()));
		}
	}
}
eraseInstance();






#End
#BeginThumbnail







#End
