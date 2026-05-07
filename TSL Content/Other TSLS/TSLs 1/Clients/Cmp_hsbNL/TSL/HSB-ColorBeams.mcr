#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
15.04.2010  -  version 1.0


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
/// <summary Lang=en>
/// This tsl set a particular color to a beam
/// </summary>

/// <insert>
/// Select a set of beams
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="15.04.2010"></version>

/// <history>
/// AS - 1.00 - 15.04.2010 	- Pilot version
/// </history>

double dEps = Unit(0.01, "mm");

String arSBmCode[0];					double arDWidth[0];		int arNColor[0];
arSBmCode.append("BR");			arDWidth.append(0);		arNColor.append(2);
arSBmCode.append("BBR");			arDWidth.append(0);		arNColor.append(2);
arSBmCode.append("B2R");			arDWidth.append(0);		arNColor.append(3);
arSBmCode.append("LAT");			arDWidth.append(0);		arNColor.append(150);
arSBmCode.append("");				arDWidth.append(38);		arNColor.append(1);
arSBmCode.append("K38");			arDWidth.append(0);		arNColor.append(1);
arSBmCode.append("DGB");			arDWidth.append(0);		arNColor.append(121);
arSBmCode.append("DGZ");			arDWidth.append(0);		arNColor.append(121);

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
		
	PrEntity ssE("\nSelect a set of elements",Element());
	Element arSelectedEl[0];
	if(ssE.go()){
		arSelectedEl.append(ssE.elementSet());
	}
	
	String strScriptName = "HSB-ColorBeams"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[1];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTsl;
	mapTsl.setInt("MasterToSatellite", TRUE);
	setCatalogFromPropValues("MasterToSatellite");
	
	for( int e=0;e<arSelectedEl.length();e++ ){
		Element el = arSelectedEl[e];
		lstElements[0] = el;
		
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
// element
Element el = _Element[0];

// beams
Beam arBm[] = el.beam();

// color beams
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	String sBmCode = bm.beamCode().token(0);
	double dBmW = bm.dW();
	
	int nIndexBmCode = arSBmCode.find(sBmCode);
	int nIndexWidth = arDWidth.find(dBmW);
	
	if( nIndexBmCode == -1 )
		if( nIndexWidth == -1 )
			bm.setColor(32);
		else if( arSBmCode[nIndexWidth] == "" )
			bm.setColor(arNColor[nIndexWidth]);
		else
			bm.setColor(32);
	else
		bm.setColor(arNColor[nIndexBmCode]);	
}

eraseInstance();

#End
#BeginThumbnail


#End
