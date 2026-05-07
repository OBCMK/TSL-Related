#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
22.05.2008  -  version 0.1

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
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
* date: 22.05.2008
* version 0.1: Pilot version
*
*/

//Used to round numbers
double dEps(U(.1,"mm"));

//Valid MEP objects
String arSValidObjectTypes[] = {
	"AecbDbConduit",
	"AecbDbConduitFitting",
	"AecbDbMvPart"
};

//Valid connection domain
String arSValidConnectionDomains[] = {
	"Conduit_Component"
};

//Key to get connection domain out of auto property map
String arSKeys[] = {
	"Connection Domain"
};

//Insert
if (_bOnInsert) {
	//Only one execution loop
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select the MEP objects
	PrEntity ssE(T("Select the electrical MEP objects"), Entity());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int e=0;e<arEnt.length();e++ ){
			Entity ent = arEnt[e];
			
			//Get the object type
			String sObjectType = ent.typeName();
			
			//Check the type. Must be one of the valid object types (see list at top of tsl)
			if( arSValidObjectTypes.find(sObjectType) != -1 ) {
				//Multi view Part must have a valid domain
				if( sObjectType == "AecbDbMvPart" ){
					Map mapEnt = ent.getAutoPropertyMap(arSKeys);
					if( arSValidConnectionDomains.find(mapEnt.getString("Connection Domain")) == -1 )continue;
				}
				//Valid one.. add it!
				_Entity.append(ent);
			}
		}
	}
	
	//Return to dwg.. Add tsl to database
	return;
}

if( _Entity.length() == 0 ){eraseInstance(); return;}
Display dp(-1);

for( int e=0;e<_Entity.length();e++ ){
	Entity ent = _Entity[e];
	
	Map mapEnt = ent.getAutoPropertyMap();
	reportNotice("\n-----------------------------------------------------------------------\n");
	for( int i=0;i<mapEnt.length();i++ ){
		reportNotice("\n\n"+mapEnt.keyAt(i));
		reportNotice("\n\tStr: "+mapEnt.getString(i));
		reportNotice("\n\tDbl: "+mapEnt.getDouble(i));
		reportNotice("\n\tInt: "+mapEnt.getInt(i));
	}
}

eraseInstance();
#End
#BeginThumbnail


#End
