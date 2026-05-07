#Version 7
#BeginDescription
This tsl outputs one or multiple suction cup simulators to a dxf file. The name of the dxf file is the dwg name.

		--------------------------------------------------------------------------------
			Version: 	1.2
			Date: 	30.08.2007
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------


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
* Revised: Anno Sportel 22.08.2007 (v1.0)
* Change: First revision
*
* Revised: Anno Sportel 24.08.2007 (v1.1)
* Change: Change naming of dxf files
*
* Revised: Anno Sportel 30.08.2007 (v1.2)
* Change: Correct path and output extra information to command line
*
*/

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	Display dpDxf(-1);// display for DXF output 
	dpDxf.showInTslInst(_bOnDebug);// only during debugging show in drawing

	// determine pathname from drawing name
	String dwgFName = dwgFullName();
	String dwgTName = dwgName();
	String strDwgPath = dwgFName.left(dwgFName.length() - dwgTName.length()-4);
	int bRelativeToPt0 = TRUE;

	PrEntity ssE(T("Select one or multiple 'AHW-Suction blocks simulators'"), TslInst());
	TslInst arTsl[0];
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			TslInst tsl = (TslInst)ent;
			
			//verify if entity is a tsl
			if( tsl.bIsValid() ){
				//verify if it is a suction block simulator
				String sScriptNameSuctionCups = "AHW-Suction blocks simulator";
				if( tsl.scriptName() != sScriptNameSuctionCups )continue;
				
				arTsl.append(tsl);
			}	
		}
	}
	
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		
		//get the map out of the selected tsl
		Map mapTsl = tsl.map();
		
		//check if this map has a map with the name mapPlSuctionCup
		if( mapTsl.hasMap("mapPlSuctionCup") ){
			//get this map
			Map mapPlSuctionCup = mapTsl.getMap("mapPlSuctionCup");
			//draw all plines from this map
			while( mapPlSuctionCup.hasPLine("plSuctionCup") ){
				PLine plSuctionCup = mapPlSuctionCup.getPLine("plSuctionCup");
				// draw polyline in active color
				dpDxf.draw(plSuctionCup);
				//remove pline from local map
				mapPlSuctionCup.removeAt("plSuctionCup", TRUE);
			}
		}
			
		String strFile = strDwgPath + projectNumber() + "_" + int(i+1) + "_" + arTsl.length() + ".dxf";
			
		//write display to dxfFile
		reportMessage("\n"+strFile+" created.");
		dpDxf.writeToDxfFile(strFile, bRelativeToPt0); // actually output to dxf
	}

	//remove tsl
	eraseInstance();
	return;
}

#End
#BeginThumbnail


#End
