#Version 7
#BeginDescription
				---= version 1.1 - 20.4.2007 - as@hsb-cad.com =---
Skanska-Radiator Blocking
-----------------------------------------------------








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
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
* Revised: Anno Sportel 070418 (v1.0)
* Change:  First revision
*
* Revised: Anno Sportel 070420 (v1.1)
* Change:  Make it more robust
* 
* Revised: Anno Sportel 070522 (v1.2)
* Change:  Make tsl a msater-satelite tsl.
* 
* Revised: Anno Sportel 071130 (v1.3)
* Change:  Add dialog to insert procedure

*reviseda Niklas CAD-Q 080221
*
*Revised PCA, BBE Skanska 080327
*Change: Changed "Hatch at Back" to "Hatch at front"
*/
double dEps = U(0.01,"mm");

//List of beamcode that are not taken into account
String arSFilterBmCode[] = {
	"C",
	"D",
	"MM",
	"PM"
};


//                    Properties
//--------------------------------------------
//Name
PropString sName(0, "KORTLING", T("Name"));
//Material
PropString sMaterial(1, "KORTLING", T("Material"));
//BeamCode
PropString sBeamCode(2, "KL", T("BeamCode"));
//Height
PropDouble dBmH(0, U(100), T("Height"));
//Thickness
PropDouble dBmT(1, U(12), T("Thickness"));
//Number of blocks
PropInt nNrOfBlocks(0, 1, T("Number of blocks"));
//Distance to top of bottomplate
PropDouble dDistToBP(2, U(75), T("Distance to bottom plate"));
//Vertical gap beteen blocking pieces
PropDouble dVertGap(3, U(5), T("Vertical gap"));
//Position in wall
String arSSide[] = {T("Front"), T("Back")};
PropString sSide(3,arSSide,T("Position in wall"));
int arNSide[] = {-1, 1};
int nSide = arNSide[arSSide.find(sSide,0)];
//Hatch on back
PropString sHatchBack(4, _HatchPatterns, T("Hatch at front"));

//                    Insert
//--------------------------------------------
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelect a set of openings",OpeningSF());
	
	if( ssE.go() ){
		_Entity.append(ssE.set());
	}
	
	showDialogOnce();
	return;
};

//Check if there are entities selected.
if( _Entity.length() == 0 ){eraseInstance(); return; }

String sScriptName = "Skanska-Radiator Blocking";
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam arBm[0];
Entity arEnt[0];
Point3d arPt[0];
int arPropInt[0];
double arPropDouble[0];
String arPropString[0];

arPropString.append(sName);
arPropString.append(sMaterial);

arPropString.append(sBeamCode);
arPropString.append(sSide);
arPropString.append(sHatchBack);

arPropDouble.append(dBmH);
arPropDouble.append(dBmT);
arPropDouble.append(dDistToBP);
arPropDouble.append(dVertGap);

arPropInt.append(nNrOfBlocks);

//Get the selected openingSFs
OpeningSF arOpSF[0];
for( int i=0;i<_Entity.length();i++ ){
	Entity ent = _Entity[i];
	OpeningSF opSF = (OpeningSF)ent;
	if( opSF.bIsValid() ){
		arEnt.setLength(0);
		arEnt.append(ent);
		TslInst tsl;
		tsl.dbCreate( sScriptName, vecUcsX, vecUcsY, arBm, arEnt, arPt, arPropInt, arPropDouble, arPropString );
	}
}

eraseInstance();


#End
#BeginThumbnail



#End
