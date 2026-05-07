#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
18.06.2008  -  version 1.1

By selecting a range of element, this Tsl change a beam (select on type) from 1 in 2 beams, or from 1 in 3 beams



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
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
* Created by: Gerrit Jan Brandriet (gjb@hsb-cad.com)
* date: 17.03.2007
* version 1.0: 	Pilot verison
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 18.06.2008
* version 1.1: 	Add revision, eraseInstance at the end. Assign beams to element
*
*/

PropInt nNumberOfStuds(0, 2, T("|Number of studs|"));
PropInt nColorStuds(1, 32, T("|Color of studs|"));

if (_bOnInsert) {
	PrEntity ssE("\nSelect a set of elements",ElementWallSF());
  	if (ssE.go()) { 
		_Element.append(ssE.elementSet());
		showDialogOnce();
	}
}


int arValidBeamType[]={
	_kStud
};

String strScriptName = "HSB-MultipleStuds"; // name of the script
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
 
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

lstPropInt.append(nNumberOfStuds);
lstPropInt.append(nColorStuds);

TslInst tsl;


for (int iElement=0;iElement<_Element.length();iElement++){
	Element el  = _Element[iElement];
	lstElements.setLength(0);
	lstElements.append(el);

	Beam arBeam[] = el.beam();
	for (int i=0; i<arBeam.length(); i++) {
		if (arValidBeamType.find(arBeam[i].type()) != -1 ){
			lstPoints.setLength(0);
			lstPoints.append(arBeam[i].ptCen());
			arBeam[i].dbErase();
			  
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance
		}
	}
}

eraseInstance();





#End
#BeginThumbnail




#End
