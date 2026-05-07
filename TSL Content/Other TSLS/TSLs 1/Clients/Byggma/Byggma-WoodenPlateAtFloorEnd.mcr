#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
20.11.2009  -  version 1.9










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates wooden reinforcement plates on I joists.
/// </summary>

/// <insert>
/// Select a beam and a position
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.09" date="20.11.2009"></version>

/// <history>
/// AS - 1.00 - 17.10.2008 - 	Pilot version
/// AS - 1.01 - 12.11.2008 - 	Shopdrawinformation added
///								Price level added
///								Toolpalette code added
/// AS - 1.02 - 14.11.2008 - 	Store state in dwg, do not recalc at dwgin
/// AS - 1.03 - 29.01.2009 - 	Changed the insert routine
/// AS - 1.04 - 29.01.2009 - 	Add label
/// AS - 1.05 - 25.03.2009 - 	shopDrawInfo == AH, use beam vectors for subAssembly
/// AS - 1.06 - 20.11.2009 - 	Create beam with beamtype 'sheeting'
///								Add option to set beamcode and beamtype \
/// AS - 1.07 - 20.11.2009 - 	Assign to element of main beam, instead of new beam
/// AS - 1.08 - 20.11.2009 - 	Remove beamtype property
/// AS - 1.09 - 20.11.2009 - 	Update & trigger subAssmebly, if available
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

//Symbol size
double dSymbolSize = U(50);

String sShopdrawInformation = "ABH"; //AH = After Hundegger; BH = Before Hundegger; ABH = After & Before Hundegger

//Catalogue information on the extrusion profiles
String sFileLocation = _kPathHsbCompany+"\\Profile";
String sFileName = "ByggmaProfileCatalogue.xml";
String sFullPath = sFileLocation + "\\" + sFileName;
//Read this into a local map
Map mapExtrProfiles;
int bMapIsRead = mapExtrProfiles.readFromXmlFile(sFullPath);
if( !bMapIsRead ){
	reportWarning(TN("|The following file is missing:|")+"\n"+sFullPath);
	eraseInstance();
	return;
} 

//Properties
//Sides
String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|")};
PropString sSide(0, arSSide, T("|Apply reinforcement plate on|"),2);

PropDouble dLReinforcementPlate(0, U(500), T("|Length of reinforcement plate|"));
PropDouble dWReinforcementPlate (1, U(18), T("|Thickness of reinforcement plate|"));

PropString sMaterial(1, "18 mm Plywood", T("|Material|"));

PropString sLabel(2, "", T("|Label|"));

PropString sBmCode(8, "", T("|Beamcode|"));

PropDouble dGapTopFlange(3, U(4), T("|Gap top-flange|"));
PropDouble dGapBottomFlange(4, U(0), T("|Gap bottom-flange|"));

//Apply cuts
String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sApplyFrontCut(5, arSYesNo, T("|Apply front cut|"));

PropString sApplyEndCut(6, arSYesNo, T("|Apply end cut|"));

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(7, arSPriceLevel, T("|Price level|"));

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
	PrEntity ssE(T("|Select one or more beams|"), Beam());
	if (ssE.go()) {
		Beam arSelectedBeams[] = ssE.beamSet();

		_Pt0 = getPoint(T("|Select an insertion point|"));
		
		String strScriptName = "Byggma-WoodenPlateAtFloorEnd"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[2];
		Element lstElements[0];
		
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedBeams.length();i++ ){
			Beam selectedBm = arSelectedBeams[i];
			Element el = selectedBm.element();
			
			lstBeams[0] = selectedBm;
			Beam arBmToCheck[] = el.beam();
			arBmToCheck = selectedBm.filterGenBeamsNotThis(arBmToCheck);
			
			Vector3d vToPt0 = selectedBm.vecX();
			if( vToPt0.dotProduct(_Pt0 - selectedBm.ptCen()) < 0 )
				vToPt0 = -vToPt0;
			Point3d ptBm = _Pt0 - vToPt0 * U(100);
			Line lnBm(selectedBm.ptCen(), selectedBm.vecX());
			ptBm = lnBm.closestPointTo(ptBm);
			
			Beam arBmT[] = selectedBm.filterBeamsHalfLineIntersectSort(arBmToCheck, ptBm, vToPt0);
			if( arBmT.length() > 0 ){
				Beam bmT = arBmT[0];
				lstBeams[1] = bmT;
				
				Point3d ptInsert = bmT.ptCen() + bmT.vecX() * bmT.vecX().dotProduct(selectedBm.ptCen() - bmT.ptCen());
				Vector3d vxToPtInsert(ptInsert - selectedBm.ptCen());
				Vector3d vxBm = selectedBm.vecX(); 
				if( vxBm.dotProduct(vxToPtInsert) < 0 )
					vxBm = -vxBm;
				ptInsert -= vxBm * .5 * bmT.dD(vxBm);
				lstPoints[0] = ptInsert;
				
				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
			}
		}
	}
	
	return;
	eraseInstance();
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

int nSide = arSSide.find(sSide,2);
int bApplyFrontCut = arNYesNo[arSYesNo.find(sApplyFrontCut,0)];
int bApplyEndCut = arNYesNo[arSYesNo.find(sApplyEndCut,0)];
int nBmType = _kSheeting;

int bCreateAsBeam = TRUE;

//Check if there is a valid beam present
if( _Beam.length() != 2 ){
	eraseInstance();
	return;
}

//Get selected beam
Beam bmMain = _Beam[0];
Beam bmT = _Beam[1];
if( !bmMain.bIsValid() ){
	eraseInstance();
	return;
}

//CoordSys of beam
Point3d ptOrgBm = bmMain.ptCen();
Vector3d vxBm = bmMain.vecX();
if( vxBm.dotProduct(_Pt0 - bmMain.ptCen()) < 0 ){
	vxBm = -bmMain.vecX();
}
Vector3d vzBm = bmMain.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//Shape of beam
PlaneProfile ppBm(CoordSys(ptOrgBm, vzBm, vxBm, vyBm));
ppBm = bmMain.realBody().shadowProfile(Plane(ptOrgBm, vyBm));

//Project point on beam axis
Line lnBmX(ptOrgBm, vxBm);
_Pt0 = lnBmX.closestPointTo(_Pt0);

//Draw symbol
Display dp(-1);
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

//Get information on the extrusion profile
String sExtrProfile = bmMain.extrProfile();
PlaneProfile ppBmProfileShape = ExtrProfile(sExtrProfile).planeProfile();
ppBmProfileShape.vis();
double dProfileHeight;
double dFlangeWidth;
double dFlangeHeight;
double dWebWidth;
if( mapExtrProfiles.hasMap(sExtrProfile) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfile);
	
	dProfileHeight = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidth = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeight = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidth = mapThisExtrProfile.getDouble("WebWidth");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeight = dProfileHeight - 2 * dFlangeHeight;

//Get information on the extrusion profile
String sExtrProfileBmT = bmT.extrProfile();
PlaneProfile ppBmTProfileShape = ExtrProfile(sExtrProfileBmT).planeProfile();
ppBmTProfileShape.vis();
double dProfileHeightBmT;
double dFlangeWidthBmT;
double dFlangeHeightBmT;
double dWebWidthBmT;
if( mapExtrProfiles.hasMap(sExtrProfileBmT) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfileBmT);
	
	dProfileHeightBmT = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidthBmT = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeightBmT = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidthBmT = mapThisExtrProfile.getDouble("WebWidth");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeightBmT = dProfileHeightBmT - 2 * dFlangeHeightBmT;


//Insertion point for reinforcement plate
Point3d ptReinforcementPlate = _Pt0 - vxBm * .5 * (dLReinforcementPlate - (dFlangeWidthBmT - dWebWidthBmT )) + vzBm * .5 * (dGapBottomFlange - dGapTopFlange);
ptReinforcementPlate.vis();
//Calculate insertion point
//double dWReinforcementPlate = (dFlangeWidth - dWebWidth)/2;
double dHReinforcementPlate = dProfileHeight - 2 * dFlangeHeight - dGapTopFlange - dGapBottomFlange;

//Apply on the right side
int arNSide[0];
if( nSide == 0 ){//left
	arNSide.append(-1);
}
else if( nSide == 1 ){//right
	arNSide.append(1);
}
else{//both
	arNSide.append(-1);
	arNSide.append(1);
}

//Remove old beam first
for( int i=0;i<_Map.length();i++ ){
	if( _Map.keyAt(i) == "CreatedEntity" ){
		Entity ent = _Map.getEntity(i);
		ent.dbErase();
		_Map.removeAt(i, TRUE);
		i--;
	}
}

//Create plates on the one or two sides of the beam
Entity arCreatedEntity[0];
for( int s=0;s<arNSide.length();s++ ){
	int nSide = arNSide[s];
	
	//Insertion point
	Point3d ptInsertReinforcementPlate = ptReinforcementPlate - vyBm * nSide * .5 * (dWReinforcementPlate + dWebWidth);
	
	//Main shape of reinforcement plate
	Point3d ptA = ptInsertReinforcementPlate - vzBm * .5 * dHReinforcementPlate - vxBm * .5 * dLReinforcementPlate;
	Point3d ptB = ptA + vxBm * dLReinforcementPlate;
	Point3d ptC = ptB + vzBm * dHReinforcementPlate;
	Point3d ptD = ptC - vxBm * dLReinforcementPlate;
	PLine plGBm(ptA, ptB, ptC, ptD);
	plGBm.close();
	PlaneProfile ppGBm(CoordSys(ptInsertReinforcementPlate, vzBm, vxBm, vyBm));
	ppGBm.joinRing(plGBm, _kAdd);
	
	GenBeam gBm;
	if( bCreateAsBeam ){
		// create a body
		PLine arPlBm[] = ppGBm.allRings();
		int arIsOpening[] = ppGBm.ringIsOpening();
		Body bdBm;
		for( int i=0;i<arPlBm.length();i++ ){
			PLine pl = arPlBm[i];
			int bIsOpening = arIsOpening[i];
			if( bIsOpening )
				continue;
			
			bdBm.addPart(Body(pl, dWReinforcementPlate * vyBm, 0));
		}
		bdBm.vis();

		if( bApplyFrontCut ){
			//A
			Vector3d vNormalA = vyBm.crossProduct(_ZW);
			if( vNormalA.dotProduct(vxBm)>0 ){
				vNormalA = -vNormalA;
			}
			Cut cutA(ptA, vNormalA);
			bdBm.addTool(cutA);
		}
		if( bApplyEndCut ){
			//C
			Vector3d vNormalC = vyBm.crossProduct(_ZW);
			if( vNormalC.dotProduct(vxBm)<0 ){
				vNormalC = -vNormalC;
			}
			Cut cutC(ptC, vNormalC);
			bdBm.addTool(cutC);		
		}

		Beam bm;
		bm.dbCreate(bdBm,ptInsertReinforcementPlate, vxBm, vyBm, vzBm, dWReinforcementPlate, dHReinforcementPlate);
		_Map.appendEntity("CreatedEntity", bm);
		bm.setMaterial(sMaterial);
		bm.setColor(40);
		bm.setLabel(sLabel);
		bm.setSubLabel(sPriceLevel);
		bm.setSubLabel2(sShopdrawInformation);
		bm.setBeamCode(sBmCode);
		bm.setType(nBmType);
	
		bm.assignToElementGroup(bmMain.element(), TRUE, 0, 'Z');
		
		gBm = bm;
	}
	else{	
		//Create sheet
		Sheet sh;

		sh.dbCreate(ppGBm, dWReinforcementPlate);
		_Map.appendEntity("CreatedEntity", sh);
		sh.setColor(40);
		sh.setMaterial(sMaterial);
		sh.setLabel(sLabel);
		sh.setSubLabel(sPriceLevel);
		sh.setSubLabel2(sShopdrawInformation);
		sh.assignToElementGroup(bmMain.element(), TRUE, 0, 'Z');
		
		if( bApplyFrontCut ){
			//A
			Vector3d vNormalA = vyBm.crossProduct(_ZW);
			if( vNormalA.dotProduct(vxBm)>0 ){
				vNormalA = -vNormalA;
			}
			Cut cutA(ptA, vNormalA);
			sh.addToolStatic(cutA);
		}
		if( bApplyEndCut ){
			//C
			Vector3d vNormalC = vyBm.crossProduct(_ZW);
			if( vNormalC.dotProduct(vxBm)<0 ){
				vNormalC = -vNormalC;
			}
			Cut cutC(ptC, vNormalC);
			sh.addToolStatic(cutC);		
		}
		
		gBm = sh;
	}
	
	arCreatedEntity.append(gBm);
}

//Subassembly
TslInst tslSubAssembly = bmMain.subAssembly();
if( tslSubAssembly.bIsValid() ){
	//Add those plates to the sub assembly tsl
	Map mapSubAssembly = tslSubAssembly.map();
	for( int i=0;i<arCreatedEntity.length();i++ ){
		mapSubAssembly.appendEntity("SubEntity", arCreatedEntity[i]);
	}
	tslSubAssembly.setMap(mapSubAssembly);
	
	tslSubAssembly.transformBy(_XW*0);
}

//Erase this tsl
eraseInstance();














#End
#BeginThumbnail







#End
