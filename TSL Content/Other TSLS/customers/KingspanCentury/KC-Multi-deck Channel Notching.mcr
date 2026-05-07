#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
19.12.2007  -  version 2.1










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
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
* REVISION HISTORY
* -------------------------
*
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 04.09.2007
* version 1.0: Initial version
* version 1.1: CNC tooling added
* date: 06.09.2007
* version 1.2: Correct values and orientation for depth and length
* Modified by: Brian Hassett (bhassett@century.ie)
* date: 06.09.2007
* version 1.3: Added channel code I - This was changed in the wall details from H1 to I
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 12.09.2007
* version 1.4: Solve issue with open connection
* date: 18.10.2007
* version 1.5: Use ptCen of envelopeBody instead of ptCen of beam (profile with reference point in top left corner)
* date: 05.11.2007
* version 2.0: Add vectors to steeltool
* date: 19.12.2007
* version 2.1: Solve issue with check on side of notching
*
*/

double dEps = U(0.01,"mm");

String arSValidChannelCode[] = {
	"H",
	"H1",
	"I"
};

PropDouble dNotchTopDepth(0, U(10), T("Notch depth on top")); 
PropDouble dNotchTopLength(1, U(30), T("Notch length on top"));
PropDouble dNotchBottomDepth(2, U(10), T("Notch depth on bottom")); 
PropDouble dNotchBottomLength(3, U(100), T("Notch length on bottom"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("Select channels to notch"), Beam());
	if( ssE.go() ){
		_Beam.append(ssE.beamSet());
	}
	
	showDialogOnce(T("|_Default|"));
	
	//Clonning TSL 
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropDouble.append(dNotchTopDepth);
	lstPropDouble.append(dNotchTopLength);
	lstPropDouble.append(dNotchBottomDepth);
	lstPropDouble.append(dNotchBottomLength);

	for (int i=0; i<_Beam.length(); i++)
	{
		lstBeams.setLength(0);
		lstBeams.append(_Beam[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}		
	eraseInstance();
	return;
}

if( _Beam.length() != 1 ){
	eraseInstance();
	return;
}

if( (dNotchTopDepth + dNotchTopLength) > 0 && (dNotchTopDepth * dNotchTopLength) == 0 ){
	reportWarning("Both values for the notching on the top must be equal to, or greater than zero!");
	return;
}
if( (dNotchBottomDepth + dNotchBottomLength) > 0 && (dNotchBottomDepth * dNotchBottomLength) == 0 ){
	reportWarning("Both values for the notching on the bottom must be equal to, or greater than zero!");
	return;
}

//Collect all entities of type Beam
Entity arAllEntities[] = Group().collectEntities(TRUE, Beam(), _kModelSpace);
Beam arAllBeams[0];
Beam arBmChannel[0];
for( int i=0;i<arAllEntities.length();i++ ){
	Beam bm = (Beam)arAllEntities[i];
	if( bm.bIsValid() ){
		arAllBeams.append(bm);
	}
	if( arSValidChannelCode.find( bm.name("beamCode").token(0) ) != -1 ){
		arBmChannel.append(bm);
	}
}

Beam bm = _Beam[0];
//Assign to element; if possible
Element elBm = bm.element();
if( elBm.bIsValid() ){
	assignToElementGroup(elBm);
}


//Vectors for steeltool
Vector3d vBeamBm = bm.vecX();		
Vector3d vFlangeBm(bm.ptCenSolid() - bm.realBody().ptCen());
vFlangeBm.normalize();
Vector3d vFlangeTmp = bm.vecD(vFlangeBm);
if( vFlangeBm.dotProduct(vFlangeTmp) < 0 ){
	vFlangeBm = -vFlangeTmp;
}
else{
	vFlangeBm = vFlangeTmp;
}
Vector3d vWebBm = vBeamBm.crossProduct(vFlangeBm);

Vector3d vyBm = _ZW.crossProduct(bm.vecX());
if( vyBm.dotProduct(bm.realBody().ptCen() - bm.envelopeBody().ptCen()) < 0 ){
	vyBm = -vyBm;
}
	
Point3d ptBmMin = bm.envelopeBody().ptCen() - bm.vecX() * .5 * bm.solidLength();
Point3d ptBmMax = bm.envelopeBody().ptCen() + bm.vecX() * .5 * bm.solidLength();

double dNotch1Depth = 0;
double dNotch1Length = 0;
double dNotch2Depth = 0;
double dNotch2Length = 0;
double dNotch3Depth = 0;
double dNotch3Length = 0;
double dNotch4Depth = 0;
double dNotch4Length = 0;

//_Pt0
_Pt0 = bm.envelopeBody().ptCen();

//Check if beamcode is valid
if( arSValidChannelCode.find( bm.name("beamCode").token(0) ) == -1 )return;
	
//Find intersecting channels
Beam arBmIntersectingChannels[0];
arBmIntersectingChannels = bm.filterBeamsCapsuleIntersect(arBmChannel);

//Check intersecting channels
for( int i=0;i<arBmIntersectingChannels.length();i++ ){
	Beam bmIntersectingChannel = arBmIntersectingChannels[i];
	
	//Check if beams are perpendicular
	if( abs(bm.vecX().crossProduct(bmIntersectingChannel.vecX()).length() - 1) > dEps )continue;
		
	//Check endpoints
	if( abs(bm.vecX().dotProduct(ptBmMin - bmIntersectingChannel.envelopeBody().ptCen())) < bm.dD(vyBm) ){
		//MinSide; notch 1 and 3
		
		//Check if intersecting channel is at open side of main channel
		if( vyBm.dotProduct(bm.envelopeBody().ptCen() - bmIntersectingChannel.envelopeBody().ptCen()) < 0 )continue;
		
		dNotch1Depth = dNotchTopDepth;
		dNotch1Length = dNotchTopLength;
		dNotch3Depth = dNotchBottomDepth;
		dNotch3Length = dNotchBottomLength;
		
		//Visualize notch 1 & 3
		Point3d ptNotch1 = ptBmMin + _ZW * (.5 * bm.dD(_ZW) - dNotch1Depth) + bm.vecX() * dNotch1Length;
		BeamCut bmCutNotch1(ptNotch1, bm.vecX(), vyBm, _ZW, 2* dNotch1Length, U(250), dNotch1Depth, -1, 0, 1);
		bmCutNotch1.excludeMachineForCNC(_kAnyMachine);
		bm.addTool(bmCutNotch1);
		Point3d ptNotch3 = ptBmMin - _ZW * (.5 * bm.dD(_ZW) - dNotch3Depth) + bm.vecX() * dNotch3Length;
		BeamCut bmCutNotch3(ptNotch3, bm.vecX(), vyBm, _ZW, 2* dNotch3Length, U(250), dNotch3Depth, -1, 0, -1);
		bmCutNotch3.excludeMachineForCNC(_kAnyMachine);
		bm.addTool(bmCutNotch3);
	}
	else if( abs(bm.vecX().dotProduct(ptBmMax - bmIntersectingChannel.envelopeBody().ptCen())) < bm.dD(vyBm) ){
		//MaxSide; notch 2 and 4
		
		//Check if intersecting channel is at open side of main channel
		if( vyBm.dotProduct(bm.envelopeBody().ptCen() - bmIntersectingChannel.envelopeBody().ptCen()) < 0 )continue;
		
		dNotch2Depth = dNotchTopDepth;
		dNotch2Length = dNotchTopLength;
		dNotch4Depth = dNotchBottomDepth;
		dNotch4Length = dNotchBottomLength;
		
		//Visualize notch 2 & 4
		Point3d ptNotch2 = ptBmMax + _ZW * (.5 * bm.dD(_ZW) - dNotch2Depth) - bm.vecX() * dNotch2Length;
		BeamCut bmCutNotch2(ptNotch2, bm.vecX(), vyBm, _ZW, 2* dNotch2Length, U(250), dNotch2Depth, 1, 0, 1);
		bmCutNotch2.excludeMachineForCNC(_kAnyMachine);
		bm.addTool(bmCutNotch2);
		Point3d ptNotch4 = ptBmMax - _ZW * (.5 * bm.dD(_ZW) - dNotch4Depth) - bm.vecX() * dNotch4Length;
		BeamCut bmCutNotch4(ptNotch4, bm.vecX(), vyBm, _ZW, 2* dNotch4Length, U(250), dNotch4Depth, 1, 0, -1);
		bmCutNotch4.excludeMachineForCNC(_kAnyMachine);
		bm.addTool(bmCutNotch4);
	}
	else{
		//No notch
		continue;
	}

	bmIntersectingChannel.realBody().vis();
}


Entity arEnt[] = bm.eToolsConnected();
for( int i=0;i<arEnt.length();i++ ){
	TslInst tsl = (TslInst)arEnt[i];
	if( !tsl.bIsValid() )continue;

	if( tsl.handle() == _ThisInst.handle() )continue;
	
	if( tsl.scriptName() == scriptName() ){
		tsl.dbErase();
	}
}

int bNotchIsValid = 
	((dNotch1Depth + dNotch2Depth + dNotch3Depth + dNotch4Depth) > 0 ) &&
	((dNotch1Length + dNotch2Length + dNotch3Length + dNotch4Length) > 0 );

if( bNotchIsValid ){
	Map mapCncExportNotch;
	mapCncExportNotch.setString("FACE","NA");
	mapCncExportNotch.setPoint3d("POSITION",bm.envelopeBody().ptCen() );
	mapCncExportNotch.setString("TOOLCODE", "KAXNOTCH");
	mapCncExportNotch.setDouble("NOTCH1DEPTH", dNotch1Depth);//optional
	mapCncExportNotch.setDouble("NOTCH1LENGTH", dNotch1Length);//optional 
	mapCncExportNotch.setDouble("NOTCH2DEPTH", dNotch2Depth);//optional
	mapCncExportNotch.setDouble("NOTCH2LENGTH", dNotch2Length);//optional
	mapCncExportNotch.setDouble("NOTCH3DEPTH", dNotch3Depth);//optional
	mapCncExportNotch.setDouble("NOTCH3LENGTH", dNotch3Length);//optional
	mapCncExportNotch.setDouble("NOTCH4DEPTH", dNotch4Depth);//optional
	mapCncExportNotch.setDouble("NOTCH4LENGTH", dNotch4Length);//optional
	mapCncExportNotch.setVector3d("VEC_BEAM", vBeamBm);
	mapCncExportNotch.setVector3d("VEC_WEB", vWebBm);
	mapCncExportNotch.setVector3d("VEC_FLANGE", vFlangeBm);
	CncExport cncExportNotch("STEELTOOL", mapCncExportNotch);
	//Add tool to beam
	bm.addTool(cncExportNotch);
}







#End
#BeginThumbnail







#End
