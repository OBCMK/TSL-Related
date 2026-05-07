#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
02.07.2008  -  version 0.3

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 20.05.2008
* version 0.1: Pilot version
* date: 10.06.2008
* version 0.2: Create group structure for all MEP objects
* date: 02.07.2008
* version 0.3: Correct nameing of groups
*
*/

//Valid connection domain
String arSValidConnectionDomains[] = {
	"Conduit_Component",
	"Duct_Component",
	"Pipe_Component"
};

//Key to get connection domain out of auto property map
String arSKeys[] = {
	"Connection Domain"
};

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("Select the MEP objects"), Entity());
	if( ssE.go() ){
		Group grpMEP("MEP");
		
		//Electricity
		String arSElectricityMEPObjects[] = {
			"AecbDbConduit",
			"AecbDbConduitFitting",
			"AecbDbMvPart"
		};
		String arSElectricityGroupName[] = {
			"Conduit",
			"Fitting",
			"MvPart"
		};
		//Ventilation
		String arSVentilationMEPObjects[] = {
			"AecbDbDuct",
			"AecbDbDuctFitting",
			"AecbDbMvPart"
		};
		String arSVentilationGroupName[] = {
			"Duct",
			"DuctFitting",
			"MvPart"
		};
		//Plumbing
		String arSPlumbingMEPObjects[] = {
			"AecbDbPipe",
			"AecbDbPipeFitting",
			"AecbDbMvPart"
		};
		String arSPlumbingGroupName[] = {
			"Pipe",
			"PipeFitting",
			"MvPart"
		};
		
		Entity arEnt[] = ssE.set();
		for( int e=0;e<arEnt.length();e++ ){
			Entity ent = arEnt[e];
			
			String sObjectType = ent.typeName();
			
			int nElectricityIndex = arSElectricityMEPObjects.find(sObjectType);
			int nVentilationIndex = arSVentilationMEPObjects.find(sObjectType);
			int nPlumbingIndex = arSPlumbingMEPObjects.find(sObjectType);

			if( sObjectType == "AecbDbMvPart" ){
				Map mapEnt = ent.getAutoPropertyMap(arSKeys);
				int nConnectionDomain = arSValidConnectionDomains.find(mapEnt.getString("Connection Domain"));
				if( nConnectionDomain == 0 ){
					//Electricity
					nElectricityIndex = arSElectricityMEPObjects.find(sObjectType);
					nVentilationIndex = -1;
					nPlumbingIndex = -1;
				}
				else if( nConnectionDomain == 1 ){
					//Ventilation
					nElectricityIndex = -1;
					nVentilationIndex = arSVentilationMEPObjects.find(sObjectType);
					nPlumbingIndex = -1;
				}
				else if( nConnectionDomain == 2 ){
					//Plumbing
					nElectricityIndex = -1;
					nVentilationIndex = -1;
					nPlumbingIndex = arSPlumbingMEPObjects.find(sObjectType);
				}
				else{
					continue;
				}
			}
			
			if( nElectricityIndex != -1 ) {
				Group grp(grpMEP.namePart(0) + "\\EL\\" + arSElectricityGroupName[nElectricityIndex]);
				grp.addEntity(ent, TRUE);
			}
			else if( nVentilationIndex != -1 ) {
				Group grp(grpMEP.namePart(0) + "\\VENT\\" + arSVentilationGroupName[nVentilationIndex]);
				grp.addEntity(ent, TRUE);
			}
			else if( nPlumbingIndex != -1 ) {
				Group grp(grpMEP.namePart(0) + "\\VS\\" + arSPlumbingGroupName[nPlumbingIndex]);
				grp.addEntity(ent, TRUE);
			}
			else{
			}
		}
	}
	eraseInstance();
	return;
}


#End
#BeginThumbnail


#End
