#Version 7
#BeginDescription
Modified by: Anno Sportel (as@hsb-cad.com)
date: 19.12.2007 
version 1.7





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 7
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
* date: 18.07.2007
* version 1.0: Initial version
* date: 20.07.2007
* version 1.1: Filter StickFrame walls based on the wall type/code
* Modified by Alan F: (Afannin@century.ie)
* date: 24.07.2007
* Version 1.2 - Added HSBID of "61" and "30" to String as SStudId.
* Modified by: Anno Sportel (as@hsb-cad.com)
* date: 25.07.2007
* version 1.3: Erase stud2track tsl's if they are already attached to the element
* date: 21.09.2007
* version 1.4: Ignore channels (beamCode H)
* date: 22.10.2007
* version 1.5: Ignore channels (beamCode H & I)
* date: 16.11.2007
* version 1.6: Ignore studs with profile "D102051100"
* date: 19.12.2007
* version 1.7: Line up properties between master and child
*
*/
Unit(1, "mm");

String arSSFCodes[] = {"A","B","C","D","E","H","I","J","K","L","M","N","O","P","Q","R","S"};

String arSHoleCode[] = {
	"<none>",						//00
	"OI (M8 C.formed Hole)",		//01
	"9I (M12 C.formed Hole)",	//02
	"DM (St/Tr Side Dimples)"	//03
};
String arSToolCode[] = {
	"<none>",						//00
	"OI",							//01
	"9I",							//02
	"DM"							//03
};
PropString sHoleCodeWeb(0, arSHoleCode, T("Hole Code (Web)"),0);
PropString sHoleCodeTrackFlange(1, arSHoleCode, T("Hole Code (Track Flange)"),2);

String arSFixingObject[] = {
	"<none>",						//00
	"V-Bracket",					//01
	"M8 KAPti - Nut",				//02
	"Self Piercing Rivet",			//03
	"M8 countersunk bolt",		//04
	"M10 countersunk bolt"		//05
	
};

String arSArtNr[] = {
	"<none>",						//00
	"000000",						//01
	"111111",						//02
	"222222",						//03
	"333333",						//04
	"444444"						//05
	
};

String arSFixing[0];
PropString sFixing01(2, arSFixingObject, T("Part 1 - Fixings"),1);arSFixing.append(sFixing01);
PropString sFixing02(3, arSFixingObject, T("Part 2 - Fixings"),2);arSFixing.append(sFixing02);
PropString sFixing03(4, arSFixingObject, T("Part 3 - Fixings"),3);arSFixing.append(sFixing03);
PropString sFixing04(5, arSFixingObject, T("Part 4 - Fixings"),3);arSFixing.append(sFixing04);
PropString sFixing05(6, arSFixingObject, T("Part 5 - Fixings"),3);arSFixing.append(sFixing05);
PropString sFixing06(7, arSFixingObject, T("Part 6 - Fixings"),3);arSFixing.append(sFixing06);
PropString sFixing07(8, arSFixingObject, T("Part 7 - Fixings"),4);arSFixing.append(sFixing07);
PropString sFixing08(9, arSFixingObject, T("Part 8 - Fixings"),0);arSFixing.append(sFixing08);
PropString sFixing09(10, arSFixingObject, T("Part 9 - Fixings"),0);arSFixing.append(sFixing09);
PropString sFixing10(11, arSFixingObject, T("Part 10 - Fixings"),0);arSFixing.append(sFixing10);

String arSTrueFalse[] = {T("Yes"), T("No")};
int arNTrueFalse[] = {TRUE, FALSE};
PropString sShowVBracket(12, arSTrueFalse, T("Show V-Bracket"),1);
int bShowVBracket = arNTrueFalse[arSTrueFalse.find(sShowVBracket,1)];

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("Select one, or more elements"), ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialog(T("|_Default|"));

	if( _Element.length() == 0 ){
		eraseInstance();
		return;
	}
	
	String arSStudId[] = {
		"114",
		"18",
		"24",
		"61",
		"60",
		"30"
	};
	
	String arSTrackId[] = {
		"4",
		"32"
	};
	
	String arSIgnoreTrackCode[] = {
		"H",
		"I"
	};
	
	String arSIgnoreStudExtrusionProfiles[] = {
		"D102051100"
	};
	
	//Tsl arguments
	String sScriptName = "KC-StudToTrackConnection";
	Vector3d vecUcsX(1,0,0);  	
	Vector3d vecUcsY(0,1,0);  	
	Beam lstBeams[0];  	
	Element lstElements[0];  	
	Point3d lstPoints[0];  	
	int lstPropInt[0];  	
	double lstPropDouble[0];  	
	String lstPropString[0];
	lstPropString.append(sHoleCodeWeb);
	lstPropString.append(sHoleCodeTrackFlange);
	lstPropString.append(sFixing01);
	lstPropString.append(sFixing02);
	lstPropString.append(sFixing03);
	lstPropString.append(sFixing04);
	lstPropString.append(sFixing05);
	lstPropString.append(sFixing06);
	lstPropString.append(sFixing07);
	lstPropString.append(sFixing08);
	lstPropString.append(sFixing09);
	lstPropString.append(sFixing10);
	lstPropString.append(sShowVBracket);

	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
		if( !el.bIsValid() || arSSFCodes.find(el.code()) != -1 )continue;
		
		//remove stud2track tsl's if they are already attached to the element
		TslInst arTsl[] = el.tslInst();
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl = arTsl[i];
			String sTslName = tsl.scriptName();
			if( sScriptName == sTslName ){
				tsl.dbErase();
			}
		}
		
		Beam arBm[] = el.beam();
		Beam arBmStud[0];
		Beam arBmTrack[0];
		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			String sBmId = bm.hsbId();
			String sBmExtrusionProfile = bm.extrProfile();
			String sBmCode = bm.name("beamCode").token(0);
			if( arSStudId.find(sBmId) != -1 && arSIgnoreStudExtrusionProfiles.find(sBmExtrusionProfile) == -1 ){
				arBmStud.append(bm);
			}
			else if( arSTrackId.find(sBmId) != -1 && arSIgnoreTrackCode.find(sBmCode) == -1 ){
				arBmTrack.append(bm);
			}
		}
		
		//Find connections and place tsl
		for( int i=0;i<arBmStud.length();i++ ){
			Beam bmStud = arBmStud[i];
			Beam arBmT[] = bmStud.filterBeamsCapsuleIntersect(arBmTrack);
			
			for( int j=0;j<arBmT.length();j++ ){
				Beam bmT = arBmT[j];
				lstBeams.setLength(0);
				lstBeams.append(bmStud);
				lstBeams.append(bmT);
				TslInst tsl;
				tsl.dbCreate( sScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString );
			}
		}
	}
	eraseInstance();
}








#End
#BeginThumbnail









#End
