#Version 7
#BeginDescription
Deze tsl plaatst een tsl voor markeringen op alle geslecteerde elementen

		--------------------------------------------------------------------------------
			Version: 	1.0
			Date: 	23.08.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords Connected elements, 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 23.08.2007 (v1.0)
* Change: First revision
*
*/


double dEps(0.1,"mm");

int nToolIndex;

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	PrEntity ssBm(T("Selecteer de ringbalken"), Beam());
	if( ssBm.go() ){
		Beam arSelectedBm[] = ssBm.beamSet();
		for( int i=0;i<arSelectedBm.length();i++ ){
			Beam bm = arSelectedBm[i];
			if( bm.beamCode() == "RB" ){
				_Beam.append(bm);
			}
		}
	}
	
	PrEntity ssEl(T("Selecteer de betrokken wand elementen"), ElementWallSF());
	if( ssEl.go() ){
		_Element.append(ssEl.elementSet());
	}
	
	return;
}

if( _Beam.length() == 0 || _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Attributes used to place a tsl
String strScriptName = "GH-Markering"; // name of the script  	
Vector3d vecUcsX(1,0,0);  	
Vector3d vecUcsY(0,1,0);  	
Beam lstBeams[0];
Element lstElements[0];  	
Point3d lstPoints[0];  	
 	
int lstPropInt[0];  	
double lstPropDouble[0];  	
String lstPropString[0];  	

lstBeams.append(_Beam);

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	lstElements.setLength(0);
	lstElements.append(el);
	
	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance 	
}

eraseInstance();
#End
#BeginThumbnail





#End
