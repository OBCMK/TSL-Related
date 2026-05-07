#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
18.06.2010  -  version 1.5



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// -
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.05" date="18.06.2010"></version>

/// <history>
/// 1.00 - 07.06.2010 - 	Pilot version
/// 1.01 - 08.06.2010 - 	Add some checks on rulesets
/// 1.02 - 14.06.2010 - 	Extend ruleset
/// 1.03 - 16.06.2010 - 	Add steeltool as a tool, instead of the symbol shown
/// 1.04 - 17.06.2010 - 	Extend ruleset for beams with code U
/// 1.05 - 18.06.2010 - 	Create rule for U with top/bottom plate
/// </history>

// ruleset
// type male beam								OR == 0; AND == 1		beam code male beam			type female beam					OR == 0; AND == 1		beam code female beam	catalogue entry of SFT-SteelTool
int arNType1[0];								int arNLogic1[0];			String arSBmCode1[0];			int arNType2[0];					int arNLogic2[0];		String arSBmCode2[0];	String arSCatalogueKey[0];
// A
arNType1.append(_kSFStudLeft);				arNLogic1.append(0);		arSBmCode1.append("S");		arNType2.append(_kSFBottomPlate);		arNLogic2.append(0);		arSBmCode2.append("B");	arSCatalogueKey.append("A");
arNType1.append(_kSFStudRight);			arNLogic1.append(0);		arSBmCode1.append("S");		arNType2.append(_kSFBottomPlate);		arNLogic2.append(0);		arSBmCode2.append("B");	arSCatalogueKey.append("A");
arNType1.append(_kSFStudLeft);				arNLogic1.append(0);		arSBmCode1.append("S");		arNType2.append(_kSFTopPlate);		arNLogic2.append(0);		arSBmCode2.append("T");	arSCatalogueKey.append("A");
arNType1.append(_kSFStudRight);			arNLogic1.append(0);		arSBmCode1.append("S");		arNType2.append(_kSFTopPlate);		arNLogic2.append(0);		arSBmCode2.append("T");	arSCatalogueKey.append("A");
// B
arNType1.append(_kStud);					arNLogic1.append(0);		arSBmCode1.append("U");		arNType2.append(_kSFBottomPlate);		arNLogic2.append(0);		arSBmCode2.append("B");	arSCatalogueKey.append("B");
arNType1.append(_kStud);					arNLogic1.append(0);		arSBmCode1.append("W");		arNType2.append(_kSFBottomPlate);		arNLogic2.append(0);		arSBmCode2.append("B");	arSCatalogueKey.append("B");
arNType1.append(_kStud);					arNLogic1.append(0);		arSBmCode1.append("Z");		arNType2.append(_kSFBottomPlate);		arNLogic2.append(0);		arSBmCode2.append("B");	arSCatalogueKey.append("B");
arNType1.append(_kStud);					arNLogic1.append(0);		arSBmCode1.append("U");		arNType2.append(_kSFTopPlate);		arNLogic2.append(0);		arSBmCode2.append("T");	arSCatalogueKey.append("B");
arNType1.append(_kStud);					arNLogic1.append(0);		arSBmCode1.append("W");		arNType2.append(_kSFTopPlate);		arNLogic2.append(0);		arSBmCode2.append("T");	arSCatalogueKey.append("B");
arNType1.append(_kStud);					arNLogic1.append(0);		arSBmCode1.append("Z");		arNType2.append(_kSFTopPlate);		arNLogic2.append(0);		arSBmCode2.append("T");	arSCatalogueKey.append("B");
arNType1.append(_kSFJackUnderOpening);	arNLogic1.append(0);		arSBmCode1.append("");			arNType2.append(_kSFBottomPlate);		arNLogic2.append(0);		arSBmCode2.append("Y");	arSCatalogueKey.append("B");
arNType1.append(_kSFJackOverOpening);	arNLogic1.append(0);		arSBmCode1.append("");			arNType2.append(_kSFTopPlate);		arNLogic2.append(0);		arSBmCode2.append("X");	arSCatalogueKey.append("B");
// C
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("S");	arSCatalogueKey.append("C");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M2");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("S");	arSCatalogueKey.append("C");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("U");	arSCatalogueKey.append("C");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("Z");	arSCatalogueKey.append("C");
// D
//arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M2");		arNType2.append(_kSFJackOverOpening);	arNLogic2.append(0);		arSBmCode2.append("W");	arSCatalogueKey.append("D");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M2");		arNType2.append(_kSFJackUnderOpening);	arNLogic2.append(0);		arSBmCode2.append("");	arSCatalogueKey.append("D");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M");		arNType2.append(_kSFJackUnderOpening);	arNLogic2.append(0);		arSBmCode2.append("");	arSCatalogueKey.append("D");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M2");		arNType2.append(_kSFJackOverOpening);	arNLogic2.append(0);		arSBmCode2.append("");	arSCatalogueKey.append("D");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M");		arNType2.append(_kSFJackOverOpening);	arNLogic2.append(0);		arSBmCode2.append("");	arSCatalogueKey.append("D");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M");		arNType2.append(_kStud);			arNLogic2.append(0);		arSBmCode2.append("");	arSCatalogueKey.append("D");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M2");		arNType2.append(_kStud);			arNLogic2.append(0);		arSBmCode2.append("U");	arSCatalogueKey.append("D");
// E
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("W");	arSCatalogueKey.append("E");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M2");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("W");	arSCatalogueKey.append("E");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("M2");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("Z");	arSCatalogueKey.append("E");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("X");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("U");	arSCatalogueKey.append("E");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("Y");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("U");	arSCatalogueKey.append("E");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("X");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("Z");	arSCatalogueKey.append("E");
arNType1.append(-1);							arNLogic1.append(0);		arSBmCode1.append("Y");		arNType2.append(-1);				arNLogic2.append(0);		arSBmCode2.append("Z");	arSCatalogueKey.append("E");


// properties
String arSInvalidBmCodes[] = {
	"R"
};

String sScriptNameTool = "SFT-SteelTool";

String arSYesNo[] = {
	T("|Enabled|"),
	T("|Disabled|")
};
int arNYesNo[] = {
	_kYes,
	_kNo
};
PropString sPreviewMode(0, arSYesNo, T("|Preview mode|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}

	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();

		String strScriptName = "SFT-Connections"; // name of the script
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
			
		for( int e=0;e<arSelectedElement.length();e++ ){
			Element el = arSelectedElement[e];
		
			lstElements[0] = el;
				
			// remove previously inserted tsls
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == strScriptName || tsl.scriptName() == sScriptNameTool ){
					tsl.dbErase();
				}
			}
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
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

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

int nPreviewMode = arNYesNo[arSYesNo.find(sPreviewMode, 0)];

Display dp(1);
dp.textHeight(U(30));

Element el = _Element[0];
//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Beam arBmAll[] = el.beam();
Beam arBm[0];
for( int i=0;i<arBmAll.length();i++ ){
	Beam bm = arBmAll[i];
	String sBmCode = bm.beamCode().token(0);
	sBmCode.trimLeft();
	sBmCode.trimRight();
	if( arSInvalidBmCodes.find(sBmCode) != -1 )
		continue;
	
	arBm.append(bm);
}

for( int i=0;i<arBm.length();i++ ){
	Beam bm1 = arBm[i];
	Body bdBm1 = bm1.envelopeBody(false, true);
	
	int nType1 = bm1.type();
	String sBmCode1 = bm1.beamCode().token(0);
	sBmCode1.trimLeft();
	sBmCode1.trimRight();
	// fill a list of valid ruleindexes for this beam
	int arNRuleIndex[0];
	for( int j=0;j<arNType1.length();j++ ){
		int nTp1 = arNType1[j];
		int nLogic1 = arNLogic1[j];
		String sBc1 = arSBmCode1[j];
		
		if( nLogic1 == 0 ){
			if( nType1 == nTp1 || (sBc1 != "" && sBmCode1 == sBc1) )
				arNRuleIndex.append(j);
		}
		else{
			if( nType1 == nTp1 && sBmCode1 == sBc1 )
				arNRuleIndex.append(j);
		}
	}
	if( arNRuleIndex.length() == 0 )
		continue;
	
	// find the intersecting beams
	Beam arBmIntersect[] = bm1.filterGenBeamsNotThis(arBm);
	arBmIntersect = bm1.filterBeamsCapsuleIntersect(arBmIntersect);
	for( int j=0;j<arBmIntersect.length();j++ ){
		Beam bm2 = arBmIntersect[j];
		Body bdBm2 = bm2.envelopeBody(false, true);
		if( !bdBm2.hasIntersection(bdBm1) )
			continue;
		
		int nType2 = bm2.type();
		String sBmCode2 = bm2.beamCode().token(0);
		sBmCode2.trimLeft();
		sBmCode2.trimRight();
		
		int nValidRuleIndex = -1;
		for( int k=0;k<arNRuleIndex.length();k++ ){
			int nRuleIndex = arNRuleIndex[k];
			
			int nTp2 = arNType2[nRuleIndex];
			int nLogic2 = arNLogic2[nRuleIndex];
			String sBc2 = arSBmCode2[nRuleIndex];
			
			if( nLogic2 == 0 ){
				if( nType2 == nTp2 || (sBc2 != "" && sBmCode2 == sBc2) ){
					nValidRuleIndex = nRuleIndex;
					break;
				}
			}
			else{
				if( nType2 == nTp2 && sBmCode2 == sBc2 ){
					nValidRuleIndex = nRuleIndex;
					break;
				}
			}
		}
		
		if( nValidRuleIndex != -1 ){
			String sCatalogueKey = arSCatalogueKey[nValidRuleIndex];
			
			Line lnBm1(bm1.ptCen(), bm1.vecX());
			Vector3d vPn = bm2.vecD(bm1.vecX());
			Plane pnBm2(bm2.ptCen(), vPn);
			
			dp.draw(sCatalogueKey, lnBm1.intersect(pnBm2,0), _XW, _YW, 0, 0, _kDeviceX);
			
			// insert SFT-SteelTool
			Vector3d vecUcsX(1,0,0);
			Vector3d vecUcsY(0,1,0);
			Beam lstBeams[] = {
				bm1,
				bm2
			};
			Element lstElements[0];
			
			Point3d lstPoints[] = {
				lnBm1.intersect(pnBm2,0)
			};
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			
			TslInst tsl;
			if( !nPreviewMode ){
				tsl.dbCreate(sScriptNameTool, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
				int bPropsSet = tsl.setPropValuesFromCatalog(sCatalogueKey);
			}
		}
	}
}
	

if( !nPreviewMode )
	eraseInstance();





#End
#BeginThumbnail




#End
