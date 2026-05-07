#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
11.09.2008  -  version 0.6

This tsl places nails in the studs. This is the master tsl. It inserts a satelite tsl for each nailing position. This nailing position is outputted to the dxa file with a specific index. Depending on the index there might be more than one nail applied.












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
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
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 21.02.2008
* version 0.1: Pilot version
* date: 10.03.2008
* version 0.2: Find all t-connections for the 9 mm top- & bottom plate.
* version 0.3: Insert for multiple elements implemented.
* date: 19.08.2008
* version 0.4: Add beamcodes to exclude
* date: 29.08.2008
* version 0.5:	Add fixed tooling indexes
* date: 11.09.2008
* version 0.6:	Add filter on beamcodes
*
*/
//Script uses mm
Unit (1,"mm");
//Used for precision/rounding
double dEps = U(0.05);

//Width corresponds with nail index
double arDBmWidth[0];			int arNIndex[0];				String arSNailPositions[0];
arDBmWidth.append(70);			arNIndex.append(12);			arSNailPositions.append("-12;12");
arDBmWidth.append(144);		arNIndex.append(123);		arSNailPositions.append("-26;0;26");
arDBmWidth.append(220);		arNIndex.append(1234);		arSNailPositions.append("-66;-22;22;66");

// filter beams with beamcode
PropString sFilterBC(0,"J;",T("|Filter beams with beamcode|"));
String sFBC = sFilterBC + ";";
String arSBmCodeToExclude[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
	String sTokenBC = sFBC.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sFBC.find(sTokenBC,0);
	sTokenBC.trimLeft();
	sTokenBC.trimRight();
	arSBmCodeToExclude.append(sTokenBC);
}


//Insert
if(_bOnInsert){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}`
	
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
String strScriptName = "VDM-FrameNail"; // name of the script that is inserted by this tsl.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[2];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

for( int e=0;e<_Element.length();e++ ){
	//Get element
	Element el = _Element[e];
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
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
		
		if( arSBmCodeToExclude.find(bm.name("beamcode").token(0)) != -1 ){
			continue;
		}
		
		if( arNTopPlate.find(bm.type()) != -1 ){
			arBmTopPlate.append(bm);
		}
		else if( arNBottomPlate.find(bm.type()) != -1 ){
			arBmBottomPlate.append(bm);
		}
	}
	
	//Nail the beams
	for(int i=0;i<arBm.length();i++){
		Beam bm = arBm[i];
		//Beam must be vertical
		if( !bm.vecX().isParallelTo(el.vecY()) )continue;
		//Beam must be inside zone0
		if( el.vecZ().dotProduct(bm.ptCen() - el.ptOrg()) > 0 )continue;
		//Exclude these grades
		if( arSGradeToExclude.find(bm.grade()) != -1 )continue;
		
		//Include beams with intersection to top/bottom plate
		Beam arBmIntersectTop[] = bm.filterBeamsCapsuleIntersect(arBmTopPlate);
		Beam arBmIntersectBottom[] = bm.filterBeamsCapsuleIntersect(arBmBottomPlate);
	
		//Apply nailing
		lstBeams[0] = bm;

		//Nailing at top plate
		for( int j=0;j<arBmIntersectTop.length();j++ ){		
			Beam bmTop = arBmIntersectTop[j];
			lstBeams[1] = bmTop;
			
			double dBmW = bmTop.dD(el.vecZ());
			int nIndexBeamWidth = arDBmWidth.find( dBmW );
			if( nIndexBeamWidth == -1 ){
				reportWarning(TN("Beamwidth is not linked to a nailing index. Please add this to the tsl.") + TN("Beamwidth is: ")+dBmW);
				eraseInstance();
				return;
			}
			int nNailIndex = arNIndex[nIndexBeamWidth];
			lstPropInt.setLength(0);
			lstPropInt.append( nNailIndex );
			
			String sNailPositions = arSNailPositions[nIndexBeamWidth];
			Map mapNailPositions;
			mapNailPositions.setString("NailPositions", sNailPositions);			
	
			vecUcsX = bm.vecX();
			vecUcsY = el.vecZ().crossProduct(vecUcsX);
			
			TslInst tslCutTop;
			tslCutTop.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
								lstPropInt, lstPropDouble, lstPropString, TRUE, mapNailPositions ); // create new instance
		}
		
		//Nailing at bottom plate
		for( int j=0;j<arBmIntersectBottom.length();j++ ){
			Beam bmBottom = arBmIntersectBottom[j];
			lstBeams[1] = bmBottom;
			
			double dBmW = bmBottom.dD(el.vecZ());
			int nIndexBeamWidth = arDBmWidth.find( dBmW );
			if( nIndexBeamWidth == -1 ){
				reportWarning(TN("Beamwidth is not linked to a nailing index. Please add this to the tsl.") + TN("Beamwidth is: ")+dBmW);
				eraseInstance();
				return;
			}
			int nNailIndex = arNIndex[nIndexBeamWidth];
			lstPropInt.setLength(0);
			lstPropInt.append( nNailIndex );
			
			String sNailPositions = arSNailPositions[nIndexBeamWidth];
			Map mapNailPositions;
			mapNailPositions.setString("NailPositions", sNailPositions);
			
			vecUcsX = -bm.vecX();
			vecUcsY = el.vecZ().crossProduct(vecUcsX);
			
			TslInst tslCutBottom;
			tslCutBottom.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
								lstPropInt, lstPropDouble, lstPropString, TRUE, mapNailPositions ); // create new instance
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
