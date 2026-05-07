#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
09.12.2008  -  version 1.3

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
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
*
* REVISION HISTORY
* ----------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 03.07.2007
* version 1.0: 	Pilot version
* date: 13.07.2007
* version 1.1: Add beam names for zone 0
* date: 08.12.2008
* version 1.2: Shape of element is based on zone1
* date: 09.12.2008
* version 1.3: Extend list of beamnames, add profile of zone to element, set subType
*
*/

Unit(1,"mm");
double dEps = U(0.1);

String arSBmNameZn0[0];
arSBmNameZn0.append("langsliggers");
arSBmNameZn0.append("langsligger");
arSBmNameZn0.append("tussenligger");
arSBmNameZn0.append("randligger");
arSBmNameZn0.append("hulpligger");
arSBmNameZn0.append("balklaag");
arSBmNameZn0.append("ligger");
arSBmNameZn0.append("kopplank");

//-----------------------------------------------------------------------------------------------------------------------
//                                                                Properties

PropString sElName(0,"",T("Element naam"));


//-----------------------------------------------------------------------------------------------------------------------
//                                                                  Insert

if( _bOnInsert ){
	PrEntity ssE("Selecteer de balken van het element", Beam());
	
	if( ssE.go() ){
		_Beam.append( ssE.beamSet() );
		reportMessage("\n"+_Beam.length() + T(" balken geselecteerd"));
	}
	
	int nNrOfBeams = _Beam.length();
	while( _Beam.length() == nNrOfBeams ){
		_Beam.append(getBeam(T("Selecteer een balk voor de hoofdrichting.")));
	}
	
	_Pt0 = getPoint(T("Selecteer een punt voor de hoofdrichting."));
	showDialogOnce();

}


//-----------------------------------------------------------------------------------------------------------------------
//                                          Check if current group is set at the right level

if( _Beam.length() == 0 ){eraseInstance(); return;}

Group grpCurrent = _kCurrentGroup;
if( _bOnInsert ){
	//Group name. Floor group needs to be current
	if( grpCurrent.namePart(0) == ""){
		reportError("\nGeen huidige groep geselecteerd");
	}
	else if( grpCurrent.namePart(1) == "" || grpCurrent.namePart(2) != "" ){
		reportError("\nMaak een groep op 'floor-niveau' huidig");
	}
	else{
		reportMessage("\nElement is toegevoegd aan " + grpCurrent.name());
	}
}

Group grpNew = grpCurrent.name() + "\\" + sElName;

//-----------------------------------------------------------------------------------------------------------------------
//                                                 Add selected beams to local array arBm

CoordSys csWorld(_PtW, _XW, _YW, _ZW);
PlaneProfile ppZn(csWorld);
Beam arBm[0];
Point3d arPtBm[0];
Beam arBmZn[0];
Vector3d vBeamMainDirection;
Beam bmDir;
for( int i=0;i<_Beam.length();i++ ){
	Beam bm = _Beam[i];
	if( i==(_Beam.length()-1) ){
		bmDir = bm;
		vBeamMainDirection = bm.vecX();
		if( vBeamMainDirection.dotProduct(_Pt0 - bm.ptCen()) < 0 ){
			vBeamMainDirection = -vBeamMainDirection;
		}
	}
	String sName = bm.name();
	if( arSBmNameZn0.find(sName) != -1 ){
		arBm.append(bm);
		arPtBm.append(bm.envelopeBody().allVertices());
	}
	else{
		arBmZn.append(bm);
		PlaneProfile ppThisBm(csWorld);
		ppThisBm = bm.realBody().shadowProfile(Plane(_PtW, _ZW));
		ppZn.unionWith(ppThisBm);
	}
}
ppZn.shrink(U(-5));
ppZn.shrink(U(5));

if( arBm.length() == 0 ){
	reportNotice("\n\n---------------------------------------");
	reportNotice("\nEr zijn geen balken in de selectie aanwezig met een naam uit deze lijst:");
	for( int i=0;i<arSBmNameZn0.length();i++ ){
		reportNotice("\n\t - "+arSBmNameZn0[i]);
	}
	reportNotice("\n\nVul deze lijst eventueel aan in de tsl");
	reportNotice("\n\n---------------------------------------");
	eraseInstance();
	return;	
}
	

Vector3d vy = vBeamMainDirection;
Vector3d vz = _ZU;
Vector3d vx = vy.crossProduct(vz);

_Pt0 += vz* vz.dotProduct((bmDir.ptCen() + vz * .5 * bmDir.dD(vz)) - _Pt0);
//Project plane profile to element level
ppZn.transformBy(_ZW * _ZW.dotProduct(_Pt0 - _PtW));

//Pick the shape of the element
PLine arPlZn[] = ppZn.allRings();
if( arPlZn.length() == 0 ){
	reportMessage(TN("|Invalid plane profile for zone. Shape of element could not be calculated.|"));
	eraseInstance();
	return;
}

Point3d arPtPlEl[] = arPlZn[0].vertexPoints(FALSE);
if( arPtPlEl.length() == 0 ){
	reportNotice(TN("|Not enough points found! Cannot create element|"));
	eraseInstance();
	return;
}
Point3d ptPrev = arPtPlEl[0];
PLine plEl(_ZW);
plEl.addVertex(ptPrev);
for( int i=1;i<(arPtPlEl.length() - 1);i++ ){
	//Vector towards this point
	Point3d ptThis = arPtPlEl[i];
	Vector3d vThis(ptThis - ptPrev);
	vThis.normalize();
	
	//Vector towards next point
	Point3d ptNext = arPtPlEl[i+1];
	Vector3d vNext(ptNext - ptThis);
	vNext.normalize();
	
	if( vNext.crossProduct(vThis).length() > 0.1 ){
		plEl.addVertex(ptThis);
	}
	
	ptPrev = ptThis;
}
plEl.close();

//Create element
if( _bOnInsert ){
	ElementRoof elNew;
	elNew.dbCreate(grpNew, plEl);
	_Element.setLength(0);
	_Element.append(elNew);
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
ElementRoof elRoof = (ElementRoof)el;
if( !elRoof.bIsValid() ){
	eraseInstance();
	return;
}
elRoof.setVecY(vy);
//Set the profNettoi of zone 1
elRoof.setProfNetto(1, ppZn);
//Set subtype
elRoof.setSubType(sElName);

Group grpEl[] = elRoof.groups();
if( grpEl.length() == 0 ){eraseInstance(); return;}

for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	for( int j=0;j<grpEl.length();j++){
		if( grpEl[j].namePart(2) != "" ){
			grpEl[j].addEntity(bm, FALSE, 0, 'Z');
		}
	}
}
for(int i=0;i<arBmZn.length();i++){
	Beam bm = arBmZn[i];
	for( int j=0;j<grpEl.length();j++){
		if( grpEl[j].namePart(2) != "" ){
			grpEl[j].addEntity(bm, FALSE, 1, 'Z');
		}
	}
}

//Job's done
eraseInstance();







#End
#BeginThumbnail









#End
