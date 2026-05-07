#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
Date: 21.01.2008 (v1.2)











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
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
* created by: Anno Sportel (as@hsb-cad.com)
* date: 24.12.2007
* version 1.0: Initial version
* modified by: Anno Sportel (as@hsb-cad.com)
* date: 18.01.2008
* version 1.1: Change insert order
* date: 21.01.2008
* version 1.2: Add pipe size
*
*/

//Script uses mm
Unit (1,"mm");
double dEps = U(0.1);

String arSObject[0];
arSObject.append(T("Outlet"));
//arSObject.append(T("Double outlet"));
arSObject.append(T("Switch"));
arSObject.append(T("Double switch"));
arSObject.append(T("Double-pole switch"));
arSObject.append(T("Pull switch"));
arSObject.append(T("Double-pole pull switch"));
arSObject.append(T("Light connection"));
arSObject.append(T("Water"));
arSObject.append(T("Ground"));
arSObject.append(T("Additional open"));
arSObject.append(T("Additional closed"));

PropString sObject(0, arSObject, T("Electrical object"));
PropDouble dBoxSize(0, U(72), T("Diamter of box"));
PropInt nBoxColor(0, 5, T("Color of box"));
PropInt nSymbolColor(1, 1, T("Color of symbol"));

PropDouble dSymbolSize(1, U(50), T("Symbol/Text size"));

PropDouble dHeight(2, U(200), T("Height"));

String arSSide[] = { T("Front"), T("Back") };
PropString sSide(1, arSSide, T("Side"));

int arNZoneIndex[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZoneIndex(2, arNZoneIndex, T("Assign to zone"),6);

String arSConduit[] = { T("T"), T("B"), T("TB"), T("N") };
int arNConduit[] = { 0, 1, 2, 3 };
PropString sConduit(2, "T;B;TB;N;B", T("Direction of conduit"));

PropInt nConduitColor(3, 5, T("Color of conduit"));

String arSYesNo[] = { T("Yes"), T("No") };
PropString sDrill(3, arSYesNo, T("Mill conduit"));

String arSPipeSize[] = {"3/4", "5/8"};
PropString sPipeSize(4, arSPipeSize, T("Pipe size"));
PropDouble dConduit(3, U(19), T("Diameter of conduit"));
PropDouble dDrillWidth(4, U(20), T("Width mill"));
PropDouble dDrillDepth(5, U(20), T("Depth mill"));

PropString sOverruleDescription(5, "", T("Overrule description"));

PropString sNoNail(6, arSYesNo, T("Add no nailing zones"), 1);

String arSShowInElevationView[] = {T("Symbol"), T("Description"), T("None")};
PropString sShowInElevationView(7, arSShowInElevationView, T("Show in elevation view"));

//-------------------------------------------------------------------
//Properties for drilling
PropString sShCutOut(8, arSYesNo, T("Show cut out in sheeting"), 0);

PropString sDrillBox(9, arSYesNo, T("Mill sheeting at position of box"), 1);

PropInt nToolingIndex(4,0,T("Tooling index"));

String arSVacuum[]= {T("No"),T("Yes")};
PropString sVacuum(10,arSVacuum,T("Vacuum"));

//-------------------------------------------------------------------

//Insert
if (_bOnInsert) {
	//Fill in properties
	showDialogOnce();
}

String sMultipleConduit = sConduit+";";
int nIndexConduit = 0;
int sIndexConduit = 0;
int arNMultipleConduit[0];
while( sIndexConduit < (sMultipleConduit.length() - 1) ){
	String sToken = sMultipleConduit.token(nIndexConduit);
	nIndexConduit++;
	if( sToken.length() == 0 ){
		sIndexConduit++;
		continue;
	}
	sIndexConduit = sMultipleConduit.find(sToken,0);
	
	arNMultipleConduit.append(arNConduit[ arSConduit.find(sToken) ]);
}

if (_bOnInsert) {
	//Select element
	Element el;
	int i=0;
	while( !((ElementWall)el).bIsValid() ){
		reportMessage(T("Select a wallelement"));
		el = getElement(T("Select a wallelement"));
	}
	_Element.append(el);
	
	//Select insertion point
	_Pt0 = getPoint(T("Pick an insertion point"));
	
	//Insert a tsl per electra object
	String sScriptName = "HSB-Electra";
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	
	int nArPropInt[0];
	nArPropInt.append(nBoxColor); //00
	nArPropInt.append(nSymbolColor); //01
	nArPropInt.append(nZoneIndex); //02
	nArPropInt.append(nConduitColor); //03
	nArPropInt.append(nToolingIndex); //04
	double dArPropDouble[0];
	dArPropDouble.append(dBoxSize); //00
	dArPropDouble.append(dSymbolSize); //01
	dArPropDouble.append(dHeight); //02
	dArPropDouble.append(dConduit); //03
	dArPropDouble.append(dDrillWidth); //04
	dArPropDouble.append(dDrillDepth); //05
	String sArPropString[0];
	sArPropString.append(sObject);//00
	sArPropString.append(sSide);  //01
	sArPropString.append(""); //02
	sArPropString.append(sDrill); //03
	sArPropString.append(sPipeSize); //04
	sArPropString.append(sOverruleDescription); //05
	sArPropString.append(sNoNail); //06
	sArPropString.append(sShowInElevationView); //07
	sArPropString.append(sShCutOut); //08
	sArPropString.append(sDrillBox); //09
	sArPropString.append(sVacuum); //10
		
	Point3d ptAr[0];
	GenBeam gBmAr[0];
		
	String arSConduitTypes[] = { T("Top"), T("Bottom"), T("Top & bottom"), T("None") };
	for( int i=0;i<arNMultipleConduit.length();i++ ){
		int nThisConduit = arNMultipleConduit[i];
		String sThisConduit = arSConduitTypes[nThisConduit];
		sArPropString[2] = sThisConduit;
		
		//only display symbol/description at last object
		if( i<(arNMultipleConduit.length()-1) ){
			sArPropString[6] = T("None");
		}
		else{
			sArPropString[6] = sShowInElevationView;
		}	
		
		Point3d ptThisConduit = _Pt0 + i * el.vecX() * dBoxSize;
		ptAr.setLength(0);
		ptAr.append(ptThisConduit);
				
		TslInst thisTsl;
		thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, gBmAr, _Element, ptAr, nArPropInt, dArPropDouble, sArPropString);
	}
	
	//erase this one
	eraseInstance();
	return;
}

#End
#BeginThumbnail













#End
