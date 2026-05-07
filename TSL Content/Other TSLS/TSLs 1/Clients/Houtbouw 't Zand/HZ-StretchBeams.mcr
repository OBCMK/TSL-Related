#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
08.01.2009  -  version 1.0

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2009 by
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
* date: 08.01.2009
* version 1.0: 	Pilot version
*
*/

//Script uses mm
double dEps = U(.001,"mm");

//Beamcode topplate
PropString sBmCodeToStretch(0, "A;B", T("|Beamcode(s) to stretch|"));
//Beamcode very topplate
PropString sBmCodeToStretchTo(1, "RAND", T("|Beamcode to stretch to|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		//insertion point
		String strScriptName = "HZ-StretchBeams"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element el = arSelectedElements[i];
			if( !el.bIsValid() ){
				continue;
			}
			lstEntities[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

//Check if there is a valid element present
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Beamcode(s) to stretch
String sBCToStretch = sBmCodeToStretch + ";";
String arSBCToStretch[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sBCToStretch.length()-1){
	String sTokenBC = sBCToStretch.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sBCToStretch.find(sTokenBC,0);
	
	arSBCToStretch.append(sTokenBC);
}

//Get selected element
Element el = (Element)_Entity[0];
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

//CoordSys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

//Beams from element
Beam arBm[] = el.beam();

//Rafters
Beam arBmRafter[0];
int arNBmTypeRafter[] = {
	_kDakCenterJoist
};
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( arNBmTypeRafter.find(bm.type()) != -1 ){
		arBmRafter.append(bm);
	}
}

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	//Beamcode
	String sBmCode = bm.name("beamCode").token(0);
	//Check if this is a beam to stretch
	if( arSBCToStretch.find(sBmCode) == -1 )continue;
	
	//CoordSys beam
	Vector3d vxBm = bm.vecX();
	if( vxBm.dotProduct(vyEl) > 0 ){
		vxBm = -vxBm;
	}
	Vector3d vzBm = bm.vecD(vzEl);
	Vector3d vyBm = vzBm.crossProduct(vxBm);
	
	//Find closest beam to stretch to
	Beam arBmToStretchTo[0];
	for( int j=0;j<arBm.length();j++ ){
		//Skip beam to stretch
		if( i==j )continue;
		Beam bmToStretchTo = arBm[j];
		
		//Skip beams with other beamcodes
		if( bmToStretchTo.name("beamCode").token(0) != sBmCodeToStretchTo )continue;
		
		//Add it to the list of valid beams
		arBmToStretchTo.append(bmToStretchTo);
	}
	
	//Ordered list of beams
	Beam arValidBmToStretchTo[] = bm.filterBeamsHalfLineIntersectSort(arBmToStretchTo, bm.ptCen(), vxBm);
	if( arValidBmToStretchTo.length() == 0 )continue;
	
	bm.stretchStaticTo(arValidBmToStretchTo[0], TRUE);//Remove other endtoold
	
	for( int j=0;j<arBmRafter.length();j++ ){
		Beam bmRafter = arBmRafter[j];
		if( bmRafter.realBody().hasIntersection(bm.realBody()) ){
			bmRafter.stretchStaticTo(bm, TRUE);
		}
	}
}

eraseInstance();
#End
#BeginThumbnail

#End
