#Version 8
#BeginDescription
Last modified by: Alberto Jena (as@hsb-cad.com)
06.03.2009  -  version 1.1



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT
*  IRELAND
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
* date: 04.03.2009
* version 1.0: 	Pilot version
*
* date: 06.03.2009
* version 1.1: Erase the main beam if it's selected on the second group of beams.
*
*/
//Script uses mm
double dEps = U(.1,"mm");

if (_bOnInsert)
{
	_Beam.append(getBeam(T("Select Main Beam")));
	
	Beam bmSelect[0];
	PrEntity ssE(TN("Extra beams to create SubAssembly"),Beam());
	while (ssE.go() && (ssE.set().length()>0) ) { // let the prompt class do its job, only one run
		Beam ents[0]; // the PrEntity will return a list of entities, and not elements
		ents = ssE.beamSet();
		for (int i=0; i<ents.length(); i++) {
			Beam el = (Beam) ents[i]; // cast the entity to a element 
			bmSelect.append(el);
		}
		break;
	}
	
	bmSelect=_Beam[0].filterGenBeamsNotThis(bmSelect);
	_Beam.append(bmSelect);
	return;
}

if (_Beam.length()<1)
{
	eraseInstance();
	return;
}

Beam bm=_Beam[0];

//Subassembly
TslInst tslSubAssembly = bm.subAssembly();
if( !tslSubAssembly.bIsValid() ){
	String strScriptName = "hsb-SubAssembly"; // name of the script
	Vector3d vecUcsX=bm.vecX();
	Vector3d vecUcsY=bm.vecZ();
	Beam lstBeams[1];
	lstBeams[0] = bm;
	Element lstElements[0];
	
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	tslSubAssembly.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

//Add those plates to the sub assembly tsl
Map mapSubAssembly = tslSubAssembly.map();
for (int i=1; i<_Beam.length(); i++)
{
	mapSubAssembly.appendEntity("Beam", _Beam[i]);
	
}
//for( int i=0;i<arShPlate.length();i++ ){
	//mapSubAssembly.appendEntity("Plate", arShPlate[i]);
//}
tslSubAssembly.setMap(mapSubAssembly);
tslSubAssembly.transformBy(_XW*0);



#End
#BeginThumbnail



#End
