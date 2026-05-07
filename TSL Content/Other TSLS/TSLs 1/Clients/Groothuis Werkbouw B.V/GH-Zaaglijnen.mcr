#Version 7
#BeginDescription
Deze tsl plaatst zaaglijnen rondom het element en rondom de openingen. De zaaglijnen worden op de buitenste zones geplaatst (beide kanten van het element)

		--------------------------------------------------------------------------------
			Version: 	1.3
			Date: 	24.10.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------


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
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 21.06.2007
* version 1.0: First revision
* date: 23.08.2007
* version 1.1: Add insertCycleCount to insert
* date: 12.10.2007
* version 1.2: Apply tsl element per element
*				use outline of outer zones as saw lines
* date: 24.10.2007
* version 1.3: Correct depth of sawlines
*
*/

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSSideRight[]= {T("Left"),T("Right")};
int arNSideRight[]={_kLeft, _kRight};
PropString sSideRight(0,arSSideRight,T("Side right"),0);
int nSideRight = arNSideRight[arSSideRight.find(sSideRight,0)];

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString sTurn(1,arSTurn,T("Turning direction"),0);
int nTurn = arNTurn[arSTurn.find(sTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString sOShoot(2,arSOShoot,T("Overshoot"),0);
int nOShoot = arNOShoot[arSOShoot.find(sOShoot,0)];

PropDouble dAdditionalDepth(0, U(6), T("Additional depth"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	PrEntity ssEl(T("Selecteer één, of meer elementen"), ElementWallSF());
	if( ssEl.go() ){
		_Element.append(ssEl.elementSet());
	}
	
	showDialogOnce("|_Default|");
	
	String sScriptName = scriptName();
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	
	int nArPropInt[0];
	nArPropInt.append(nToolingIndex); //00
	double dArPropDouble[0];
	dArPropDouble.append(dAdditionalDepth); //00
	String sArPropString[0];
	sArPropString.append(sSideRight);//00
	sArPropString.append(sTurn);  //01
	sArPropString.append(sOShoot); //02
	
	Point3d ptAr[0];
	GenBeam gBmAr[0];
	Element elAr[0];

	for( int e=0;e<_Element.length();e++ ){
		elAr.setLength(0);
		elAr.append(_Element[e]);
		
		TslInst thisTsl;
		thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, gBmAr, elAr, ptAr, nArPropInt, dArPropDouble, sArPropString);
	}

	eraseInstance();
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];

assignToElementGroup(el, TRUE, 0, 'E');

_Pt0 = el.ptOrg();

TslInst tslAr[] = el.tslInst();
for( int i=0;i<tslAr.length();i++ ){
	TslInst tsl = tslAr[i];
	
	if( tsl.scriptName() == scriptName() ){
		if( tsl.handle() == _ThisInst.handle() ){
			continue;
		}
		tsl.dbErase();
	}
}

double dDepthFront = 0;
int nZoneIndexFront;
double dDepthBack = 0;
int nZoneIndexBack;

for( int i=1;i<6;i++ ){
	double dZoneFront = el.zone(i).dH();
	dDepthFront += dZoneFront;
	if( dZoneFront>0 ){
		nZoneIndexFront = i;
	}
	
	double dZoneBack = el.zone(-i).dH();
	dDepthBack += dZoneBack;
	if( dZoneBack>0 ){
		nZoneIndexBack = -i;
	}
}

if( dDepthFront > 0 ){
	PlaneProfile pp = el.profNetto(nZoneIndexFront);
	pp.vis(1);
	PLine plArRings[] = pp.allRings();
	
	for( int i=0;i<plArRings.length();i++ ){
		PLine pl = plArRings[i];
		pl.reverse();
		ElemSaw elSaw(nZoneIndexFront, pl, dDepthFront + dAdditionalDepth, nToolingIndex, nSideRight, nTurn, nOShoot);
		el.addTool(elSaw);
	}
}

if( dDepthBack > 0 ){
	PlaneProfile pp = el.profNetto(nZoneIndexBack);
	PLine plArRings[] = pp.allRings();
	
	for( int i=0;i<plArRings.length();i++ ){
		PLine pl = plArRings[i];
		pl.reverse();
		ElemSaw elSaw(nZoneIndexBack, pl, dDepthBack + dAdditionalDepth, nToolingIndex, nSideRight, nTurn, nOShoot);
		el.addTool(elSaw);
	}
}

#End
#BeginThumbnail



#End
