#Version 7
#BeginDescription
This tsl creates insulation and places small pieces of timber (30x30x30mm) under the topplate/above the bottomplate (beamtypes: SF Topplate, SF Bottomplate).
The pieces are placed on 1/4 of the distance between studs and jacks (beamtypes: Jack under opening, Jack over opening, Stud, King stud, Left stud, Right stud

This is the master tsl. It inserts 2 satelites one for the insulation and one for the blocks.


		--------------------------------------------------------------------------------
			Version: 	1.0
			Date: 	19-02-2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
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
* Revised: Anno Sportel 070219 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 070220 (v1.1)
* Change: Insulation tsl will not be removed after insertion
*
*/

Unit(1,"mm");

int arNTrueFalse[] = {TRUE,FALSE};
String arSYesNo[] = {T("Yes"),T("No")};

PropString sInsulation(0,arSYesNo,T("Insert insulation"));
PropString sBlocks(1,arSYesNo,T("Insert insulation blocks"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance();return;}
	
	PrEntity ssE(T("Select a set of elements"),Element());
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		for( int i=0;i<arSelectedElement.length();i++ ){
			Element el = arSelectedElement[i];
			if( ((ElementWallSF)el).bIsValid() ){
				_Element.append(el);
			}
		}
	}

	showDialogOnce("|_Default|");

	int nInsulation= arNTrueFalse[arSYesNo.find(sInsulation,0)];
	int nBlocks= arNTrueFalse[arSYesNo.find(sBlocks,0)];

	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	if(nInsulation){
		TslInst tslInsulation;
		String strScriptName = "Cygnum-Insulation"; // name of the script
		tslInsulation.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints, lstPropInt, lstPropDouble,lstPropString ); // create new instance
		reportMessage("\nInsulation is created.");
		tslInsulation.showDialog();
		tslInsulation.dbErase();
	}

	if(nBlocks){
		TslInst tslBlocks;
		String strScriptName = "Cygnum-InsulationBlocks"; // name of the script
		tslBlocks.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints, lstPropInt, lstPropDouble,lstPropString ); // create new instance
		reportMessage("\nBlocks are placed.");
		tslBlocks.showDialog();
		tslBlocks.dbErase();
	}

	//Job done
	eraseInstance();
}








#End
#BeginThumbnail


#End
