#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.03.2008  -  version 2.3












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 3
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
* date: 29.08.2007
* version 1.0: Initial version
* date: 03.09.2007
* version 1.1: Check if there is already a tsl with the same name at _Pt0. Replace it with the new one.
* date: 04.09.2007
* version 1.2: Add tooling for beam/plate behind channel.
* date: 05.09.2007
* version 1.3: ignore tooling at position B if dB is set to 0.
* date: 12.09.2007
* version 1.4: Solve issue with vyCh and vyT
* date: 13.09.2007
* version 1.5: Check if tooling is on a valid location. There must be a fysical T_Connection
* date: 18.10.2007
* version 1.6: Use centre of envelope body of channel
* date: 05.11.2007
* version 2.0: Add vectors to steeltool
* date: 29.11.2007                                                                                 |      --
* version 2.1: Vectors of channel are fixed ones.                   vWeb  v     |__       --> vFlange
* date: 13.03.2008
* version 2.2: Remove tool at edge of beam
* version 2.3: Also allow rectangular profiles as channel
*
*/

int arBTrueFalse[] = {TRUE,FALSE};

String arSHoleCode[] = {
	"OA (Horz. 14x18)",			//00
	"S2 (28x14 Slot)",				//01
	"10",							//02
	"12",							//03
	"14"							//04
};
String arSToolCode[] = {
	"OA",							//00
	"S2",							//01
	"10",							//02
	"12",							//03
	"14"							//04
};

String arSDVisualisation[] = {
	"18.014",						//00
	"28.14",						//01
	"5",							//02
	"6",							//03
	"7"								//04
};

PropString sHoleCodeChannel(0, arSHoleCode, T("Hole Code (Channel)"),0);
String sToolCodeChannel = arSToolCode[arSHoleCode.find(sHoleCodeChannel,0)];
String sDVisChannel = arSDVisualisation[arSHoleCode.find(sHoleCodeChannel,0)];
String sDVisChannelX = sDVisChannel.token(0,".");
String sDVisChannelY = sDVisChannel.token(1,".");

String arSFixingObject[] = {
	"Bolt - M12 x 40mm",			//00
	"Nut - M12",					//01
	"Washer - M12 Flat",			//02
	"<none>"						//arSFixingObject.length() - 1
};

String arSArtNr[] = {
	"000000",						//00
	"111111",						//01
	"222222",						//02
	"<none>"						//arSArtNr.length() - 1
};

String arSFixing[0];
PropString sFixing01(1, arSFixingObject, T("Part 1 - Fixings"), 0);								arSFixing.append(sFixing01);
PropString sFixing02(2, arSFixingObject, T("Part 2 - Fixings"), 1);								arSFixing.append(sFixing02);
PropString sFixing03(3, arSFixingObject, T("Part 3 - Fixings"), 2);								arSFixing.append(sFixing03);
PropString sFixing04(4, arSFixingObject, T("Part 4 - Fixings"), 2);								arSFixing.append(sFixing04);
PropString sFixing05(5, arSFixingObject, T("Part 5 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing05);
PropString sFixing06(6, arSFixingObject, T("Part 6 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing06);
PropString sFixing07(7, arSFixingObject, T("Part 7 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing07);
PropString sFixing08(8, arSFixingObject, T("Part 8 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing08);

String arSIsStudTooling[] = {T("Stud tooling"), T("Beam tooling")};
PropString sIsStudTooling(9,arSIsStudTooling,T("Tooling type"),0);
int bIsStudTooling = arBTrueFalse[arSIsStudTooling.find(sIsStudTooling,0)];

PropString sHoleCodeStud(10, arSHoleCode, T("Hole Code (Stud)"),4);
String sToolCodeStud = arSToolCode[arSHoleCode.find(sHoleCodeStud,4)];
String sDVisStud = arSDVisualisation[arSHoleCode.find(sHoleCodeStud,0)];
String sDVisStudX = sDVisStud.token(0,".");
String sDVisStudY = sDVisStud.token(1,".");

String arSLocation[] = {T("Single Flange"), T("Both Flanges")};
double arDLocation[] = {1,2.5};
PropString sLocation(11, arSLocation, T("Location"), 1);
double dLocation = arDLocation[arSLocation.find(sLocation,1)];

PropString sHoleCodeBeam(12, arSHoleCode, T("Hole Code (Beam)"),4);
String sToolCodeBeam = arSToolCode[arSHoleCode.find(sHoleCodeBeam,4)];
String sDVisBeam = arSDVisualisation[arSHoleCode.find(sHoleCodeBeam,0)];
String sDVisBeamX = sDVisBeam.token(0,".");
String sDVisBeamY = sDVisBeam.token(1,".");

PropDouble dDepth(0, U(20), T("Depth"));
PropDouble dCentres(1, U(600), T("Centres"));

PropDouble dA(2, U(90), "A");
PropDouble dB(3, U(40), "B");

if( _bOnInsert ){
	_Beam.append(getBeam(T("Select channel")));
	_Beam.append(getBeam(T("Select beam to connect channel to")));
	
	showDialog(T("|_Default|"));
	return;
}

if( _Beam.length() != 2 ){
	reportNotice("\nNOTE: This tsl needs 2 beams as input!");
	eraseInstance();
	return;
}

Beam bmChannel = _Beam[0];
Beam bmTooling = _Beam[1];

Point3d ptChMin = bmChannel.envelopeBody().ptCen() - bmChannel.vecX() * .5 * bmChannel.solidLength();
Point3d ptChMax = bmChannel.envelopeBody().ptCen() + bmChannel.vecX() * .5 * bmChannel.solidLength();
if( (bmChannel.vecX().dotProduct(ptChMin - bmTooling.ptCen()) * bmChannel.vecX().dotProduct(ptChMax - bmTooling.ptCen())) > 0 ){
	//invalid connection.
	eraseInstance();
	return;
}

//Element
Element el = bmTooling.element();
assignToElementGroup(el, TRUE, 0, 'T');

//Vectors of bmChannel
//Vectors for steeltool
	
Vector3d vFlangeBmCh(bmChannel.ptCenSolid() - bmChannel.realBody().ptCen());
vFlangeBmCh.normalize();
Vector3d vFlangeTmp = bmChannel.vecD(vFlangeBmCh);
if( vFlangeBmCh.dotProduct(vFlangeTmp) < 0 ){
	vFlangeBmCh = -vFlangeTmp;
}
else{
	vFlangeBmCh = vFlangeTmp;
}
Vector3d vWebBmCh = -_ZW;//vBeamBmCh.crossProduct(vFlangeBmCh);
Vector3d vBeamBmCh = vFlangeBmCh.crossProduct(vWebBmCh);	


vBeamBmCh.vis(bmChannel.ptCen(), 3);
vFlangeBmCh.vis(bmChannel.ptCen(), 4);
vWebBmCh.vis(bmChannel.ptCen(), 2);
bmChannel.realBody().vis();

Vector3d vzCh = _ZW;
Vector3d vyCh = vzCh.crossProduct(bmChannel.vecX());
if( el.bIsValid() ){
	if( vyCh.dotProduct(el.ptOrg() - bmChannel.envelopeBody().ptCen()) < 0 ){
		vyCh = -vyCh;
	}
}
else{
	if( vyCh.dotProduct(bmChannel.realBody().ptCen() - bmChannel.envelopeBody().ptCen()) < 0 ){
		vyCh = -vyCh;
	}
}
Vector3d vxCh = vyCh.crossProduct(vzCh);
vxCh.vis(_Pt0, 1);
vyCh.vis(_Pt0, 3);
vzCh.vis(_Pt0, 150);

//Set _Pt0
_Pt0 = bmChannel.envelopeBody().ptCen() + vxCh * vxCh.dotProduct(bmTooling.ptCen() - bmChannel.envelopeBody().ptCen()) + vyCh * .5 * bmChannel.dD(vyCh);

Entity arAllTslInst[] = Group().collectEntities(TRUE, TslInst(), _kModelSpace);
for( int i=0;i<arAllTslInst.length();i++ ){
	TslInst tsl = (TslInst)arAllTslInst[i];

	if( !tsl.bIsValid() )continue;
	if( tsl.handle() == _ThisInst.handle() )continue;
	String sScriptName = tsl.scriptName();
	if( sScriptName != scriptName() )continue;
	Point3d ptTsl = tsl.ptOrg();
	
	if( Vector3d(_Pt0 - ptTsl).length() < U(1) ){
//		reportNotice("\nTsl is erased");
		tsl.dbErase();
		//eraseInstance();
		//return;
	}
}

//Check distance between beams
double dAllowedDistance = dDepth;
if( bIsStudTooling ){
	dAllowedDistance = bmTooling.dD(vyCh);
}
if( abs(vyCh.dotProduct(bmTooling.ptCen() - _Pt0)) > dAllowedDistance ){
	reportError("\nBeams are not close enough to each other. Tsl will be removed!");
}

//Planes used for calculation of tooling points
Plane pnA(bmChannel.ptCen() - _ZW * (dA - .5 * bmChannel.dD(_ZW)), _ZW);
Plane pnB(bmChannel.ptCen() - _ZW * (dA + dB - .5 * bmChannel.dD(_ZW)), _ZW);

//Array of points to apply tooling to channel
Point3d arPtToolChannel[0];
if( bIsStudTooling ){
	//Find points for tooling
	//Line used for calculation of tooling points
	Line lnTooling(bmTooling.ptCen(), _ZW);
	//Points to apply tooling
	Point3d ptToolA = lnTooling.intersect(pnA,0);
	Point3d ptToolB = lnTooling.intersect(pnB,0);
	ptToolA += vyCh * vyCh.dotProduct(_Pt0 - ptToolA);
	ptToolB += vyCh * vyCh.dotProduct(_Pt0 - ptToolB);
	//visualize points (debug)
	ptToolA.vis(1);
	ptToolB.vis(3);	
	//Add to arPtToolChannel
	arPtToolChannel.append(ptToolA);
	if( dB > 0 ){
		arPtToolChannel.append(ptToolB);
	}
	
	//Check to which flange the channel will be attached
	String sFaceCode;
	String sOtherFaceCode;
	
	//Vectors for steeltool
	Vector3d vBeamBmT = bmTooling.vecX();		
	Vector3d vFlangeBmT(bmTooling.ptCenSolid() - bmTooling.realBody().ptCen());
	vFlangeBmT.normalize();
	Vector3d vFlangeTmp = bmTooling.vecD(vFlangeBmT);
	if( vFlangeBmT.dotProduct(vFlangeTmp) < 0 ){
		vFlangeBmT = -vFlangeTmp;
	}
	else{
		vFlangeBmT = vFlangeTmp;
	}
	Vector3d vWebBmT = vBeamBmT.crossProduct(vFlangeBmT);
	
//	Vector3d vyT = vxCh;
//	if( vyT.dotProduct(bmTooling.realBody().ptCen() - bmTooling.ptCen()) < 0 ){
//		vyT = -vyT;
//	}
//	vyT.vis(bmTooling.ptCen(), 3);
	
	if( vWebBmT.dotProduct(bmTooling.ptCenSolid() - bmChannel.ptCenSolid()) < 0 ){
//	if( vxCh.dotProduct(vyT) > 0 ){
		sFaceCode = "FB";
		sOtherFaceCode = "FT";
	}
	else{
		sFaceCode = "FT";
		sOtherFaceCode = "FB";
	}
	
	//Apply tooling
	//Check existing tooling
	CncExport arExistingCncExport[] = bmTooling.getToolsOfTypeCncExport();
	int bIsValidPositionToolAThisFace = TRUE;
	int bIsValidPositionToolAOtherFace = TRUE;
	int bIsValidPositionToolBThisFace = TRUE;
	int bIsValidPositionToolBOtherFace = TRUE;
	for( int i=0;i<arExistingCncExport.length();i++ ){
		CncExport existingCncExport = arExistingCncExport[i];
		if( existingCncExport.toolName() != "STEELTOOL" )continue;
		Map mapCncExport = existingCncExport.map();
		if( mapCncExport.hasPoint3d("POSITION") && mapCncExport.hasString("FACE") && mapCncExport.hasString("TSLHANDLE")){
			String sFace = mapCncExport.getString("FACE");
			Point3d ptTool  = mapCncExport.getPoint3d("POSITION");
			String sHandle = mapCncExport.getString("TSLHANDLE");
			if( sHandle != _ThisInst.handle() ){
//				reportNotice("\n"+sHandle+" - "+_ThisInst.handle());
				if( vzCh.dotProduct(ptTool - ptToolA) < U(1) ){
					if( sFace == sFaceCode ){
						bIsValidPositionToolAThisFace = FALSE;
					}
					else if( sFace == sOtherFaceCode ){
						bIsValidPositionToolAOtherFace = FALSE;
					}
				}
				if( vzCh.dotProduct(ptTool - ptToolB) < U(1) ){
					if( sFace == sFaceCode ){
						bIsValidPositionToolBThisFace = FALSE;
					}
					else if( sFace == sOtherFaceCode ){
						bIsValidPositionToolBOtherFace = FALSE;
					}
				}
			}			
		}		
	}
	//Tool A
	if( bIsValidPositionToolAThisFace ){
		//Tool to dxa file
		Map mapCncExportHoleInStudA;
		mapCncExportHoleInStudA.setString("FACE",sFaceCode);
		mapCncExportHoleInStudA.setPoint3d("POSITION",ptToolA );
		mapCncExportHoleInStudA.setString("TOOLCODE", sToolCodeStud);
		mapCncExportHoleInStudA.setString("TSLHANDLE", _ThisInst.handle());
		mapCncExportHoleInStudA.setVector3d("VEC_BEAM", vBeamBmT);
		mapCncExportHoleInStudA.setVector3d("VEC_WEB", vWebBmT);
		mapCncExportHoleInStudA.setVector3d("VEC_FLANGE", vFlangeBmT);
		CncExport cncExportHoleInStudA("STEELTOOL", mapCncExportHoleInStudA);
		//Add tool to beam
		bmTooling.addTool(cncExportHoleInStudA);
	}
	if( dLocation > 2 && bIsValidPositionToolAOtherFace ){
		//Tool A, other face
		//Tool to dxa file
		Map mapCncExport2ndHoleInStudA;
		mapCncExport2ndHoleInStudA.setString("FACE",sOtherFaceCode);
		mapCncExport2ndHoleInStudA.setPoint3d("POSITION",ptToolA );
		mapCncExport2ndHoleInStudA.setString("TOOLCODE", sToolCodeStud);
		mapCncExport2ndHoleInStudA.setString("TSLHANDLE", _ThisInst.handle());
		mapCncExport2ndHoleInStudA.setVector3d("VEC_BEAM", vBeamBmT);
		mapCncExport2ndHoleInStudA.setVector3d("VEC_WEB", vWebBmT);
		mapCncExport2ndHoleInStudA.setVector3d("VEC_FLANGE", vFlangeBmT);
		CncExport cncExport2ndHoleInStudA("STEELTOOL", mapCncExport2ndHoleInStudA);
		//Add tool to beam
		bmTooling.addTool(cncExport2ndHoleInStudA);
	}
	//Visualize tool
	if( sDVisStudY == "" ){//Drill with radius: sDVisStudX.atof()
		Drill drillHoleInStudA(ptToolA, vyCh, dLocation * bmTooling.dD(vyCh),sDVisStudX.atof());
		drillHoleInStudA.excludeMachineForCNC(_kAnyMachine);
		bmTooling.addTool(drillHoleInStudA);
	}
	else{
		double dDVisStudX = sDVisStudX.atof();
		double dDVisStudY = sDVisStudY.atof();
		if( sDVisStudX.left(1) == "0" ){//Vertical slot
			//Center of slot
			BeamCut bmCutStudA(ptToolA, vxCh, vyCh, vzCh, dDVisStudY, dLocation * bmTooling.dD(vyCh), dDVisStudX - dDVisStudY);
			bmCutStudA.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(bmCutStudA);
			//Drill 1
			Drill drillHoleInStudA1(ptToolA + vzCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudX);
			drillHoleInStudA1.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(drillHoleInStudA1);
			//Drill 2
			Drill drillHoleInStudA2(ptToolA - vzCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudX);
			drillHoleInStudA2.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(drillHoleInStudA2);

		}
		else if( sDVisStudY.left(1) == "0"){//Horizontal slot
			//Center of slot
			BeamCut bmCutStudA(ptToolA, vxCh, vyCh, vzCh, dDVisStudX - dDVisStudY, dLocation * bmTooling.dD(vyCh), dDVisStudY);
			bmCutStudA.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(bmCutStudA);
			//Drill 1
			Drill drillHoleInStudA1(ptToolA + vxCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudY);
			drillHoleInStudA1.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(drillHoleInStudA1);
			//Drill 1
			Drill drillHoleInStudA2(ptToolA - vxCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudY);
			drillHoleInStudA2.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(drillHoleInStudA2);
		}
		else{ //Square
			BeamCut bmCutStudA(ptToolA, vxCh, vyCh, vzCh, dDVisStudX, dLocation * bmTooling.dD(vyCh), dDVisStudY);
			bmCutStudA.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(bmCutStudA);
		}
	}
	
	//Tool B
	if( dB > 0 ){
		if( bIsValidPositionToolBThisFace ){
			//Tool to dxa file
			Map mapCncExportHoleInStudB;
			mapCncExportHoleInStudB.setString("FACE",sFaceCode);
			mapCncExportHoleInStudB.setPoint3d("POSITION",ptToolB );
			mapCncExportHoleInStudB.setString("TOOLCODE", sToolCodeStud);
			mapCncExportHoleInStudB.setString("TSLHANDLE", _ThisInst.handle());
			mapCncExportHoleInStudB.setVector3d("VEC_BEAM", vBeamBmT);
			mapCncExportHoleInStudB.setVector3d("VEC_WEB", vWebBmT);
			mapCncExportHoleInStudB.setVector3d("VEC_FLANGE", vFlangeBmT);
			CncExport cncExportHoleInStudB("STEELTOOL", mapCncExportHoleInStudB);
			//Add tool to beam
			bmTooling.addTool(cncExportHoleInStudB);
		}
		if( dLocation > 2 &&  bIsValidPositionToolBOtherFace ){
			//Tool B, other face
			//Tool to dxa file
			Map mapCncExport2ndHoleInStudB;
			mapCncExport2ndHoleInStudB.setString("FACE",sOtherFaceCode);
			mapCncExport2ndHoleInStudB.setPoint3d("POSITION",ptToolB );
			mapCncExport2ndHoleInStudB.setString("TOOLCODE", sToolCodeStud);
			mapCncExport2ndHoleInStudB.setString("TSLHANDLE", _ThisInst.handle());
			mapCncExport2ndHoleInStudB.setVector3d("VEC_BEAM", vBeamBmT);
			mapCncExport2ndHoleInStudB.setVector3d("VEC_WEB", vWebBmT);
			mapCncExport2ndHoleInStudB.setVector3d("VEC_FLANGE", vFlangeBmT);
			CncExport cncExport2ndHoleInStudB("STEELTOOL", mapCncExport2ndHoleInStudB);
			//Add tool to beam
			bmTooling.addTool(cncExport2ndHoleInStudB);
		}
			//Visualize tool
		if( sDVisStudY == "" ){//Drill with radius: sDVisStudX.atof()
			Drill drillHoleInStudB(ptToolB, vyCh, dLocation * bmTooling.dD(vyCh),sDVisStudX.atof());
			drillHoleInStudB.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(drillHoleInStudB);
		}
		else{
			double dDVisStudX = sDVisStudX.atof();
			double dDVisStudY = sDVisStudY.atof();
			if( sDVisStudX.left(1) == "0" ){//Vertical slot
				//Center of slot
				BeamCut bmCutStudB(ptToolB, vxCh, vyCh, vzCh, dDVisStudY, dLocation * bmTooling.dD(vyCh), dDVisStudX - dDVisStudY);
				bmCutStudB.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutStudB);
				//Drill 1
				Drill drillHoleInStudB1(ptToolB + vzCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudX);
				drillHoleInStudB1.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInStudB1);
				//Drill 2
				Drill drillHoleInStudB2(ptToolB - vzCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudX);
				drillHoleInStudB2.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInStudB2);
	
			}
			else if( sDVisStudY.left(1) == "0"){//Horizontal slot
				//Center of slot
				BeamCut bmCutStudB(ptToolB, vxCh, vyCh, vzCh, dDVisStudX - dDVisStudY, dLocation * bmTooling.dD(vyCh), dDVisStudY);
				bmCutStudB.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutStudB);
				//Drill 1
				Drill drillHoleInStudB1(ptToolB + vxCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudY);
				drillHoleInStudB1.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInStudB1);
				//Drill 1
				Drill drillHoleInStudB2(ptToolB - vxCh * .5 * (dDVisStudX - dDVisStudY), vyCh, dLocation * bmTooling.dD(vyCh), .5 * dDVisStudY);
				drillHoleInStudB2.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInStudB2);
			}
			else{ //Square
				BeamCut bmCutStudB(ptToolB, vxCh, vyCh, vzCh, dDVisStudX, dLocation * bmTooling.dD(vyCh), dDVisStudY);
				bmCutStudB.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutStudB);
			}
		}
	}
}
else{
	Point3d ptMin = bmTooling.ptCenSolid() - bmTooling.vecX() * .5 * bmTooling.solidLength();
	Point3d ptMax = bmTooling.ptCenSolid() + bmTooling.vecX() * .5 * bmTooling.solidLength();
	
	Vector3d vxTool = bmTooling.vecX();
	Point3d ptTool = ptMin + vxTool * dCentres;
	
	while( vxTool.dotProduct(ptMax - ptTool) > sDVisBeamX.atof() ){
		//Find points for tooling
		//Line used for calculation of tooling points
		Line lnTooling(ptTool, _ZW);
		//Points to apply tooling
		Point3d ptToolA = lnTooling.intersect(pnA,0);
		Point3d ptToolB = lnTooling.intersect(pnB,0);
		ptToolA += vyCh * vyCh.dotProduct(_Pt0 - ptToolA);
		ptToolB += vyCh * vyCh.dotProduct(_Pt0 - ptToolB);
		//visualize points (debug)
		ptToolA.vis(1);
		ptToolB.vis(3);	
		//Add to arPtToolChannel
		arPtToolChannel.append(ptToolA);
		arPtToolChannel.append(ptToolB);
		
		//Visualize tool
		if( sDVisBeamY == "" ){//Drill with radius: sDVisBeamX.atof()
			Drill drillHoleInBeamA(ptToolA, vyCh, 3*dDepth,sDVisBeamX.atof());
			drillHoleInBeamA.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(drillHoleInBeamA);
		}
		else{
			double dDVisBeamX = sDVisBeamX.atof();
			double dDVisBeamY = sDVisBeamY.atof();
			if( sDVisBeamX.left(1) == "0" ){//Vertical slot
				//Center of slot
				BeamCut bmCutBeamA(ptToolA, vxCh, vyCh, vzCh, dDVisBeamY, 3*dDepth, dDVisBeamX - dDVisBeamY);
				bmCutBeamA.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutBeamA);
				//Drill 1
				Drill drillHoleInBeamA1(ptToolA + vzCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamX);
				drillHoleInBeamA1.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamA1);
				//Drill 2
				Drill drillHoleInBeamA2(ptToolA - vzCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamX);
				drillHoleInBeamA2.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamA2);
			}
			else if( sDVisBeamY.left(1) == "0"){//Horizontal slot
				//Center of slot
				BeamCut bmCutBeamA(ptToolA, vxCh, vyCh, vzCh, dDVisBeamX - dDVisBeamY,3*dDepth, dDVisBeamY);
				bmCutBeamA.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutBeamA);
				//Drill 1
				Drill drillHoleInBeamA1(ptToolA + vxCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamY);
				drillHoleInBeamA1.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamA1);
				//Drill 1
				Drill drillHoleInBeamA2(ptToolA - vxCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamY);
				drillHoleInBeamA2.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamA2);
			}
			else{ //Square
				BeamCut bmCutBeamA(ptToolA, vxCh, vyCh, vzCh, dDVisBeamX, 3*dDepth, dDVisBeamY);
				bmCutBeamA.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutBeamA);
			}
		}
		
		//Tool B
		//Visualize tool
		if( sDVisBeamY == "" ){//Drill with radius: sDVisBeamX.atof()
			Drill drillHoleInBeamB(ptToolB, vyCh, 3*dDepth,sDVisBeamX.atof());
			drillHoleInBeamB.excludeMachineForCNC(_kAnyMachine);
			bmTooling.addTool(drillHoleInBeamB);
		}
		else{
			double dDVisBeamX = sDVisBeamX.atof();
			double dDVisBeamY = sDVisBeamY.atof();
			if( sDVisStudX.left(1) == "0" ){//Vertical slot
				//Center of slot
				BeamCut bmCutBeamB(ptToolB, vxCh, vyCh, vzCh, dDVisBeamY, 3*dDepth, dDVisBeamX - dDVisBeamY);
				bmCutBeamB.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutBeamB);
				//Drill 1
				Drill drillHoleInBeamB1(ptToolB + vzCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamX);
				drillHoleInBeamB1.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamB1);
				//Drill 2
				Drill drillHoleInBeamB2(ptToolB - vzCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamX);
				drillHoleInBeamB2.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamB2);
	
			}
			else if( sDVisBeamY.left(1) == "0"){//Horizontal slot
				//Center of slot
				BeamCut bmCutBeamB(ptToolB, vxCh, vyCh, vzCh, dDVisBeamX - dDVisBeamY, 3*dDepth, dDVisBeamY);
				bmCutBeamB.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutBeamB);
				//Drill 1
				Drill drillHoleInBeamB1(ptToolB + vxCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamY);
				drillHoleInBeamB1.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamB1);
				//Drill 1
				Drill drillHoleInBeamB2(ptToolB - vxCh * .5 * (dDVisBeamX - dDVisBeamY), vyCh, 3*dDepth, .5 * dDVisBeamY);
				drillHoleInBeamB2.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(drillHoleInBeamB2);
			}
			else{ //Square
				BeamCut bmCutBeamB(ptToolB, vxCh, vyCh, vzCh, dDVisBeamX, 3*dDepth, dDVisBeamY);
				bmCutBeamB.excludeMachineForCNC(_kAnyMachine);
				bmTooling.addTool(bmCutBeamB);
			}
		}

		ptTool += vxTool * dCentres;
	}
}


//Tooling on channel
for( int i=0;i<arPtToolChannel.length();i++ ){
	Point3d ptTool = arPtToolChannel[i];
	
	//Tool to dxa file
	Map mapCncExportHoleInChannel;
	mapCncExportHoleInChannel.setString("FACE","WE");
	mapCncExportHoleInChannel.setPoint3d("POSITION",ptTool );
	mapCncExportHoleInChannel.setString("TOOLCODE", sToolCodeChannel);
	mapCncExportHoleInChannel.setString("TSLHANDLE", _ThisInst.handle());
	mapCncExportHoleInChannel.setVector3d("VEC_BEAM", vBeamBmCh);
	mapCncExportHoleInChannel.setVector3d("VEC_WEB", vWebBmCh);
	mapCncExportHoleInChannel.setVector3d("VEC_FLANGE", vFlangeBmCh);
	CncExport cncExportHoleInChannel("STEELTOOL", mapCncExportHoleInChannel);
	//Add tool to beam
	bmChannel.addTool(cncExportHoleInChannel);

	//Visualize tool
	if( sDVisChannelY == "" ){//Drill with radius: sDVisChannelX.atof()
		Drill drillHoleInChannel(ptTool, -vyCh, bmChannel.dD(vyCh),sDVisChannelX.atof());
		drillHoleInChannel.excludeMachineForCNC(_kAnyMachine);
		bmChannel.addTool(drillHoleInChannel);
	}
	else{
		double dDVisChannelX = sDVisChannelX.atof();
		double dDVisChannelY = sDVisChannelY.atof();
		if( sDVisChannelX.left(1) == "0" ){//Vertical slot
			//Center of slot
			BeamCut bmCutChannel(ptTool, vxCh, vyCh, vzCh, dDVisChannelY, bmChannel.dD(vyCh), dDVisChannelX - dDVisChannelY);
			bmCutChannel.excludeMachineForCNC(_kAnyMachine);
			bmChannel.addTool(bmCutChannel);
			//Drill 1
			Drill drillHoleInChannel1(ptTool + vzCh * .5 * (dDVisChannelX - dDVisChannelY), -vyCh, bmChannel.dD(vyCh), .5 * dDVisChannelX);
			drillHoleInChannel1.excludeMachineForCNC(_kAnyMachine);
			bmChannel.addTool(drillHoleInChannel1);
			//Drill 2
			Drill drillHoleInChannel2(ptTool - vzCh * .5 * (dDVisChannelX - dDVisChannelY), -vyCh, bmChannel.dD(vyCh), .5 * dDVisChannelX);
			drillHoleInChannel2.excludeMachineForCNC(_kAnyMachine);
			bmChannel.addTool(drillHoleInChannel2);

		}
		else if( sDVisChannelY.left(1) == "0"){//Horizontal slot
			//Center of slot
			BeamCut bmCutChannel(ptTool, vxCh, vyCh, vzCh, dDVisChannelX - dDVisChannelY, bmChannel.dD(vyCh), dDVisChannelY);
			bmCutChannel.excludeMachineForCNC(_kAnyMachine);
			bmChannel.addTool(bmCutChannel);
			//Drill 1
			Drill drillHoleInChannel1(ptTool + vxCh * .5 * (dDVisChannelX - dDVisChannelY), -vyCh, bmChannel.dD(vyCh), .5 * dDVisChannelY);
			drillHoleInChannel1.excludeMachineForCNC(_kAnyMachine);
			bmChannel.addTool(drillHoleInChannel1);
			//Drill 1
			Drill drillHoleInChannel2(ptTool - vxCh * .5 * (dDVisChannelX - dDVisChannelY), -vyCh, bmChannel.dD(vyCh), .5 * dDVisChannelY);
			drillHoleInChannel2.excludeMachineForCNC(_kAnyMachine);
			bmChannel.addTool(drillHoleInChannel2);
		}
		else{ //Square
			BeamCut bmCutChannel(ptTool, vxCh, vyCh, vzCh, dDVisChannelX, bmChannel.dD(vyCh), dDVisChannelY);
			bmCutChannel.excludeMachineForCNC(_kAnyMachine);
			bmChannel.addTool(bmCutChannel);
		}
	}
}

//---------------------------------------------------------
//                    Export data to dxa
//---------------------------------------------------------


int arNAmount[0];
String arSName[0];

for( int i=0;i<arSFixing.length();i++ ){
	String sFixing = arSFixing[i];
	int nFixingIndex = arSName.find(sFixing);
	if( nFixingIndex < 0 ){
		arSName.append(sFixing);
		arNAmount.append(1);
	}
	else{
		arNAmount[nFixingIndex]++;
	}
}

for( int i=0;i<arSName.length();i++ ){
	String sName = arSName[i];
	int nAmount = arNAmount[i];
	
	if( sName == "<none>" )continue;
	
	Map itemMapFixing= Map();
	itemMapFixing.setString("DESCRIPTION", sName);
	itemMapFixing.setString("LENGTH", "");
	itemMapFixing.setString("WIDTH", "");
	itemMapFixing.setString("THICKNESS","");
	itemMapFixing.setString("DIAMETER","");
	itemMapFixing.setString("QUANTITY",nAmount); 
	itemMapFixing.setString("MATERIAL","");
	itemMapFixing.setString("ARTICLENUMBER",arSArtNr[arSFixingObject.find(sName,(arSFixingObject.length() - 1))]);
	ElemItem itemFixing(1, sName, _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);
}

//Display dp(-1);









#End
#BeginThumbnail










#End
