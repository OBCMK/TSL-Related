#Version 7
#BeginDescription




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
*  ---------
*  Copyright (C) 2005 by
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
* Revised: Anno Sportel 050614
* Change: First revision
*
* Revised: Anno Sportel 050811
* Change: Solved some bugs
*
*/

//Select tsl's to delete
if(_bOnInsert){
	PrEntity ssE("Select UN-CombineElements TSL's to remove.", TslInst()); 
	
	if( ssE.go() ){
		Entity arEnt[0];
		arEnt = ssE.set();
		for(int i=0;i<arEnt.length();i++){
			Entity ent = arEnt[i];
			_Entity.append(ent);
		}
	}
	
	return;
}

if(_Entity.length()==0){eraseInstance(); return;}



TslInst arTsl[0];
for(int i=0;i<_Entity.length();i++){
	TslInst tsl = (TslInst)_Entity[i];
	if( tsl.bIsValid() && tsl.scriptName() == "UN-CombineElements" ){
		arTsl.append(tsl);
	}
}

Element elFirst;
Element elSecond;
for(int i=0;i<arTsl.length();i++){
	String sDwgFullName = dwgFullName();
	String sPath = sDwgFullName.left(sDwgFullName.length() - 4);
	String sXmlFullName = sPath + "_Combined.xml";
	Map mapFile;
	int nMapFileRead = mapFile.readFromXmlFile(sXmlFullName);
	
	Map mapTemp;

	TslInst tsl = arTsl[i];
	Map mapTsl = tsl.map();
	if( mapTsl.hasEntity("elemFirst") ){
		Entity ent = mapTsl.getEntity("elemFirst");
		elFirst = (Element)ent;
		elFirst.setSubType("");
		elFirst.setInformation("");
	}
	if( mapTsl.hasEntity("elemSecond") ){
		Entity ent = mapTsl.getEntity("elemSecond");
		elSecond = (Element)ent;
		elSecond.setSubType("");
		elSecond.setInformation("");
	}
	
	for( int j=0;j<mapFile.length();j++ ){
		if( mapFile.keyAt(j) == "color"){
			mapTemp.setInt(mapFile.keyAt(j), mapFile.getInt(j));
			continue;
		}
		if( mapFile.keyAt(j) == elFirst.number() || mapFile.keyAt(j) == elSecond.number() ){
			continue;
		}
		else{
			mapTemp.setMap(mapFile.keyAt(j), mapFile.getMap(j));
		}
	}
	
	mapTemp.writeToXmlFile(sXmlFullName);	
	tsl.dbErase();
}
eraseInstance();




#End
#BeginThumbnail




#End
