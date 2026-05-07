#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
29.01.2008  -  version 2.0









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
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
* date: 03.09.2007
* version 1.0: Initial version
* version 1.1: Add beamcode J and C to list of valid beamcodes for studs
* date: 04.09.2007
* version 1.2: 	Implement option for tooling on beam/plate behind channel
* 				Implement manual insertion mode
* Modified by: Brian Hassett (bhassett@century.ie)
* date: 04.09.2007
* version 1.3: 	Added new chanel code I - this was changed in the wall details from H1 to I 
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 12.09.2007
* version 1.4: Only use vertical beams as studs
* date: 29.01.2008
* version 2.0: Ingnore beams with specific extrusion profiles (e.g. C100050200) when beamtooling is applied
*/

int arBTrueFalse[] = {TRUE,FALSE};

String arSAutoModeOn[] = {T("Automatic"), T("Manual")};
PropString sAutoModeOn(0, arSAutoModeOn, T("Method"),0);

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

PropString sHoleCodeChannel(1, arSHoleCode, T("Hole Code (Channel)"),0);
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
PropString sFixing01(2, arSFixingObject, T("Part 1 - Fixings"), 0);								arSFixing.append(sFixing01);
PropString sFixing02(3, arSFixingObject, T("Part 2 - Fixings"), 1);								arSFixing.append(sFixing02);
PropString sFixing03(4, arSFixingObject, T("Part 3 - Fixings"), 2);								arSFixing.append(sFixing03);
PropString sFixing04(5, arSFixingObject, T("Part 4 - Fixings"), 2);								arSFixing.append(sFixing04);
PropString sFixing05(6, arSFixingObject, T("Part 5 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing05);
PropString sFixing06(7, arSFixingObject, T("Part 6 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing06);
PropString sFixing07(8, arSFixingObject, T("Part 7 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing07);
PropString sFixing08(9, arSFixingObject, T("Part 8 - Fixings"), arSFixingObject.length() - 1);	arSFixing.append(sFixing08);

String arSIsStudTooling[] = {T("Stud tooling"), T("Beam tooling")};
PropString sIsStudTooling(10,arSIsStudTooling,T("Tooling type"),0);
int bIsStudTooling = arBTrueFalse[arSIsStudTooling.find(sIsStudTooling,0)];

PropString sHoleCodeStud(11, arSHoleCode, T("Hole Code (Stud)"),4);
String sToolCodeStud = arSToolCode[arSHoleCode.find(sHoleCodeStud,4)];
String sDVisStud = arSDVisualisation[arSHoleCode.find(sHoleCodeStud,0)];
String sDVisStudX = sDVisStud.token(0,".");
String sDVisStudY = sDVisStud.token(1,".");

String arSLocation[] = {T("Single Flange"), T("Both Flanges")};
double arDLocation[] = {1,2.5};
PropString sLocation(12, arSLocation, T("Location"), 1);
double dLocation = arDLocation[arSLocation.find(sLocation,1)];

PropString sHoleCodeBeam(13, arSHoleCode, T("Hole Code (Beam)"),4);
String sToolCodeBeam = arSToolCode[arSHoleCode.find(sHoleCodeBeam,4)];
String sDVisBeam = arSDVisualisation[arSHoleCode.find(sHoleCodeBeam,0)];
String sDVisBeamX = sDVisBeam.token(0,".");
String sDVisBeamY = sDVisBeam.token(1,".");

PropDouble dDepth(0, U(20), T("Depth"));
PropDouble dCentres(1, U(600), T("Centres"));

PropDouble dA(2, U(90), "A");
PropDouble dB(3, U(40), "B");

if( _bOnInsert ){
	showDialogOnce("|_Default|");
}

int bAutoModeOn = arBTrueFalse[arSAutoModeOn.find(sAutoModeOn,0)];
sAutoModeOn.setReadOnly(TRUE);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( bAutoModeOn ){
		PrEntity ssE(T("Select one or more elements"), ElementWallSF());
		if( ssE.go() ){
			_Element.append(ssE.elementSet());
		}
	}
	else{
		_Beam.append(getBeam(T("Select channel")));
	}
	
	return;
}

//Check if input values were valid.
if( bAutoModeOn ){
	if( _Element.length() == 0 ){
		eraseInstance();
		return;
	}
}
else{
	if( _Beam.length() != 1 ){
		eraseInstance();
		return;
	}
}

String arSValidChannelCodes[] = {
	"H",
	"H1",
	"I"
};
int arNValidStudTypes[] = {
	_kStud,
	_kSFStudLeft,
	_kSFStudRight,
	_kKingStud
};
String arSValidStudCodes[] = {
	"",
	"J",
	"C"
};

//TSL insert properties
String strScriptName = "KC-Multi-deck Channel Tooling"; // name of the script  	
Vector3d vecUcsX(1,0,0);  	
Vector3d vecUcsY(0,1,0);  

Beam lstBeams[0];  	
Element lstElements[0];  	
Point3d lstPoints[0];  	

int lstPropInt[0];  	
double lstPropDouble[0];  	
String lstPropString[0];  	

lstPropString.append(sHoleCodeChannel);
lstPropString.append(sFixing01);
lstPropString.append(sFixing02);
lstPropString.append(sFixing03);
lstPropString.append(sFixing04);
lstPropString.append(sFixing05);
lstPropString.append(sFixing06);
lstPropString.append(sFixing07);
lstPropString.append(sFixing08);
lstPropString.append(sIsStudTooling);
lstPropString.append(sHoleCodeStud);
lstPropString.append(sLocation);
lstPropString.append(sHoleCodeBeam);

lstPropDouble.append(dDepth);
lstPropDouble.append(dCentres);
lstPropDouble.append(dA);
lstPropDouble.append(dB);

//All beams from drawing
Entity arAllEntities[] = Group().collectEntities(TRUE, Beam(), _kModelSpace);
Beam arAllBeams[0];
for( int i=0;i<arAllEntities.length();i++ ){
	Beam bm = (Beam)arAllEntities[i];
	if( bm.bIsValid() )arAllBeams.append(bm);
}

String arSInvalidExtrusionProfilesForBeamTooling[] = {
	"C100050200"
};

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Beam arBm[] = el.beam();
	
	Beam arBmChannel[0];
	Beam arBmStud[0];
	Beam arBmPlate[0];
		
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( arSValidChannelCodes.find(bm.name("beamCode").token(0)) != -1 ){
			arBmChannel.append(bm);
		}
		
		if( bm.vecX().isParallelTo(_ZW) ){
			if( arNValidStudTypes.find(bm.type()) != -1 ){
				arBmStud.append(bm);
			}
			else if( arSValidStudCodes.find(bm.name("beamCode").token(0)) != -1 ){
				arBmStud.append(bm);
			}
		}
	}

	for( int i=0;i<arBmChannel.length();i++ ){
		Beam bmChannel = arBmChannel[i];
		arBmPlate = bmChannel.filterBeamsCapsuleIntersect(arAllBeams);
		lstBeams.setLength(2);
		lstBeams[0] = bmChannel;
		if( bIsStudTooling ){
			for( int j=0;j<arBmStud.length();j++ ){
				Beam bmStud = arBmStud[j];
				lstBeams[1] = bmStud;
				
				TslInst tsl;
				tsl.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 	
			}
		}
		else{
			for( int j=0;j<arBmPlate.length();j++ ){
				Beam bmPlate = arBmPlate[j];
				if( arSInvalidExtrusionProfilesForBeamTooling.find(bmPlate.extrProfile()) != -1 )continue;
				if( bmPlate.handle() == bmChannel.handle() )continue;

				if( abs(el.vecZ().dotProduct(bmChannel.ptCen() - bmPlate.ptCen())) > (dDepth + .5 * bmChannel.dD(el.vecZ())) )continue;
				
				lstBeams[1] = bmPlate;
				bmPlate.realBody().vis();
				TslInst tsl;
				tsl.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 	
			}
		}
	}
}

for( int b=0;b<_Beam.length();b++ ){
	Beam bmChannel = _Beam[b];
	Beam arBmTooling[0];
	
	arBmTooling = bmChannel.filterBeamsCapsuleIntersect(arAllBeams);
	Beam arBmStud[0];
	for( int i=0;i<arBmTooling.length();i++ ){
		Beam bm = arBmTooling[i];
		if( arNValidStudTypes.find(bm.type()) != -1 ){
			arBmStud.append(bm);
		}
		else if( arSValidStudCodes.find(bm.name("beamCode").token(0)) != -1 ){
			arBmStud.append(bm);
		}
	}
	
	lstBeams.setLength(2);
	lstBeams[0] = bmChannel;
	if( bIsStudTooling ){
		for( int j=0;j<arBmStud.length();j++ ){
			Beam bmStud = arBmStud[j];
			lstBeams[1] = bmStud;
				
			TslInst tsl;
			tsl.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 	
		}
	}
	else{
		Vector3d vz = _ZW.crossProduct(bmChannel.vecX());
		for( int j=0;j<arBmTooling.length();j++ ){
			Beam bmPlate = arBmTooling[j];
			if( bmPlate.handle() == bmChannel.handle() )continue;

			if( abs(vz.dotProduct(bmChannel.ptCen() - bmPlate.ptCen())) > (dDepth + .5 * bmChannel.dD(vz)) )continue;
			
			lstBeams[1] = bmPlate;
			bmPlate.realBody().vis();
			TslInst tsl;
			tsl.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 	
		}
	}
	
}
eraseInstance();






#End
#BeginThumbnail







#End
