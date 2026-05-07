#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
15.05.2008  -  version 0.1

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2006 by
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
* date: 15.05.2008
* version 0.1: 	Pilot version
*
*/

PropDouble dShThickness(0, U(52,"mm"), T("Thickness"));

if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	showDialogOnce("_Default");
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	String strScriptName = "Hsb-Insulation"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropDouble.append(dShThickness);
	
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
	
		lstElements.setLength(0);
		lstElements.append(el);
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	
	eraseInstance();
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];

CoordSys csEl = el.coordSys();
_Pt0 = csEl.ptOrg();

CoordSys csBeam = el.zone(-1).coordSys();

PlaneProfile ppBeam(csBeam);

//Plane describing the beam
Plane pnBeam(csBeam.ptOrg(),csBeam.vecZ());
		
Beam arBm[] = el.beam();
Opening arOp[] = el.opening();

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	ppBeam.unionWith(bm.realBody().extractContactFaceInPlane(pnBeam, U(10)));
}
for( int i=0;i<arOp.length();i++ ){
	Opening op = arOp[i];
	ppBeam.joinRing(op.plShape(), _kAdd);
}

ppBeam.shrink(-U(5));
ppBeam.shrink(U(5));

ppBeam.vis();

PLine arPLineBeam[] = ppBeam.allRings();
int arNRingIsOpening[] = ppBeam.ringIsOpening();

for( int i=0;i<arPLineBeam.length();i++ ){
	PLine plBeam = arPLineBeam[i];
	int bIsRing = arNRingIsOpening[i];

	if( bIsRing){
		Sheet sh;
		sh.dbCreate(PlaneProfile(plBeam), dShThickness, -1);
		sh.setColor(61);
		sh.assignToElementGroup(el, TRUE, -5, 'Z');
	}
}

eraseInstance();


#End
#BeginThumbnail


#End
