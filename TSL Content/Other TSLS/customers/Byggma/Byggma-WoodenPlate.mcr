#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
01.07.2010  -  version 1.22










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 22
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

/// <version  value="1.22" date="01.07.2010"></version>

/// <history>
/// AS - 1.00 - 04.09.2008 - 	Pilot version
/// AS - 1.01 - 04.09.2008 - 	Make it a master-child tsl
/// AS - 1.02 - 05.09.2008 - 	Add length and thickness as a property
/// AS - 1.03 - 08.09.2008 - 	Use planeprofiles to find the right shape of the reinforcement plate
/// AS - 1.04 - 09.09.2008 - 	Properties for gap on top and bottom flange added
/// AS - 1.05 - 17.09.2008 - 	Assign plate to element
/// AS - 1.06 - 19.09.2008 - 	Add vertical cuts
/// AS - 1.07 - 19.09.2008 - 	Solve minor bug on master-child relation
/// AS - 1.08 - 19.09.2008 - 	Property for end cut and front cut
/// AS - 1.09 - 11.11.2008 - 	ShopdrawInformation added; Toolpalette code added
/// AS - 1.10 - 12.11.2008 - 	Add price level
/// AS - 1.11 - 14.11.2008 - 	Store state in dwg, do not recalc at dwgin
/// AS - 1.12 - 29.01.2009 - 	Add label
/// AS - 1.13 - 29.01.2009 - 	Implement wooden plate on web
/// AS - 1.14 - 19.11.2009 - 	Create wooden plate as beam, add tooling static with stretchOnInsert
///								SubAssembly is no longer created
/// AS - 1.15 - 19.11.2009 - 	Create beam with beamtype 'sheeting'
/// AS - 1.16 - 19.11.2009 - 	Add option to set beamcode and beamtype 
/// AS - 1.17 - 20.11.2009 - 	Set default for beamtype (index 20 == sheeting)
/// AS - 1.18 - 20.11.2009 - 	Assign beam to main beam instead of new beam
/// AS - 1.19 - 20.11.2009 - 	Remove beamtype property
/// AS - 1.20 - 20.11.2009 - 	Update & trigger subassembly tsl, if available
/// AS - 1.21 - 10.12.2009 - 	Add option for measurement of offset and length in horizontal direction
/// AS - 1.22 - 01.07.2010 - 	Invert the planeProfileIntersection from beam with genBeam to genBeam with beam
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

// calculate length and offset in 
String arSMeasurementDirection[] = {T("|Along beam-axis|"), T("|Horizontal|")};
PropString sMeasurementDirection(9, arSMeasurementDirection, T("|Measure length and offset|"));

//Properties
PropDouble dOffset(0, U(0), T("|Offset along beam-axis|"));

//Alignment
double arDFlagX[] = {-1, 0, 1};
String arSFlagX[] = {T("|Towards insertion point|"), T("|Centred|"), T("|Away from insertion point|")};
PropString sAlignmentX(0, arSFlagX, T("Alignment relative to beam-axis"),1);

//Sides
String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|")};
PropString sSide(1, arSSide, T("|Apply reinforcement plate on|"),2);

PropDouble dLReinforcementPlate(1, U(500), T("|Length of reinforcement plate|"));
PropDouble dWReinforcementPlate (2, U(18), T("|Thickness of reinforcement plate|"));

PropString sMaterial(2, "18 mm Plywood", T("|Material|"));

PropString sLabel(3, "", T("|Label|"));

PropString sBmCode(8, "", T("|Beamcode|"));

PropDouble dGapTopFlange(3, U(4), T("|Gap top-flange|"));
PropDouble dGapBottomFlange(4, U(0), T("|Gap bottom-flange|"));

//Apply cuts
String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sApplyFrontCut(4, arSYesNo, T("|Apply front cut|"));
PropString sApplyEndCut(5, arSYesNo, T("|Apply end cut|"));

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(6, arSPriceLevel, T("|Price level|"));

PropString sOnWeb(7, arSYesNo, T("|On web|"));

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

		//insertion point
		_Pt0 = getPoint(T("|Select an insertion point|"));
		
		String strScriptName = "Byggma-WoodenPlate"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[0];
		
		Point3d lstPoints[1];
		lstPoints[0] = _Pt0;
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedBeams.length();i++ ){
			Beam selectedBm = arSelectedBeams[i];
			
			lstBeams.setLength(0);
			lstBeams.append(selectedBm);
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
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

int nMeasurementDirection = arSMeasurementDirection.find(sMeasurementDirection,1);
double dAlignmentX = arDFlagX[arSFlagX.find(sAlignmentX,1)];
int nSide = arSSide.find(sSide,2);
int bApplyFrontCut = arNYesNo[arSYesNo.find(sApplyFrontCut,0)];
int bApplyEndCut = arNYesNo[arSYesNo.find(sApplyEndCut,0)];
int bOnWeb = arNYesNo[arSYesNo.find(sOnWeb,0)];
int nBmType = _kSheeting;

int bCreateAsBeam = TRUE;

//Check if there is a valid beam present
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected beam
Beam bmMain = _Beam[0];
if( !bmMain.bIsValid() ){
	eraseInstance();
	return;
}

//CoordSys of beam
Point3d ptOrgBm = bmMain.ptCen();
Vector3d vxBm = bmMain.vecX();
if( vxBm.dotProduct(_ZW) < 0 ){
	vxBm = -bmMain.vecX();
}
Vector3d vzBm = bmMain.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

// measurement direction
double dAngle = 0;
Vector3d vxRef = vxBm;
Vector3d vzRef = vzBm;
if( nMeasurementDirection == 1 ){//horizontal
	dAngle = vzBm.angleTo(_ZW);
	vxRef = vyBm.crossProduct(_ZW);
	vzRef = _ZW;
}

//Shape of beam
PlaneProfile ppBm(CoordSys(ptOrgBm, vzBm, vxBm, vyBm));
ppBm = bmMain.realBody().shadowProfile(Plane(ptOrgBm, vyBm));
PlaneProfile ppBmTmp = ppBm;
ppBmTmp.transformBy(vyBm * 50);
ppBmTmp.vis();

//Project point on beam axis
Line lnBmX(ptOrgBm, vxBm);
Plane pnRef(_Pt0, vxRef);
_Pt0 = lnBmX.intersect(pnRef, 0);//closestPointTo(_Pt0);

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

//Calculate insertion point
//double dWReinforcementPlate = (dFlangeWidth - dWebWidth)/2;
double dHReinforcementPlate = dProfileHeight - dGapTopFlange - dGapBottomFlange;
if( bOnWeb ){
	 dHReinforcementPlate -= 2 * dFlangeHeight;
}

// insertion point for reinforcement plate, on center of plate
Point3d ptReinforcementPlate = _Pt0 + vzRef * .5 * (dGapBottomFlange - dGapTopFlange)/cos(dAngle);
// add offset
ptReinforcementPlate += vxBm * dOffset/cos(dAngle);
ptReinforcementPlate.vis(3);

// align to plate direction (towards insertion point, centered or away from insert point)
ptReinforcementPlate -= vxBm * dAlignmentX * .5 * dHReinforcementPlate * tan(dAngle);
ptReinforcementPlate += vxBm * (dAlignmentX-1) * .5 * (dLReinforcementPlate/cos(dAngle) + dHReinforcementPlate * tan(dAngle));
ptReinforcementPlate.vis(1);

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
	if( !bOnWeb ){
		ptInsertReinforcementPlate = ptReinforcementPlate - vyBm * nSide * .5 * (dWReinforcementPlate + dFlangeWidth);
	}
	
	//Main shape of reinforcement plate
	Point3d ptA = ptInsertReinforcementPlate - vzBm * .5 * dHReinforcementPlate;
	Point3d ptB = ptA + vxBm * (dLReinforcementPlate/cos(dAngle) +dHReinforcementPlate * tan(dAngle));
	Point3d ptC = ptB + vzBm * dHReinforcementPlate;
	Point3d ptD = ptC - vxBm * (dLReinforcementPlate/cos(dAngle) + dHReinforcementPlate * tan(dAngle));
	PLine plGBm(ptA, ptB, ptC, ptD);
	plGBm.close();
	
	PlaneProfile ppGBm(CoordSys(ptInsertReinforcementPlate, vzBm, vxBm, vyBm));
	ppGBm.joinRing(plGBm, _kAdd);

	ppBm.vis(4);
	ppGBm.vis(5);

	//Subtract original beam shape
	int bBeamProfileModified = ppBm.intersectWith(ppGBm);	
	ppBm.transformBy(vyBm * vyBm.dotProduct(ppGBm.coordSys().ptOrg() - ppBm.coordSys().ptOrg()));
	ppGBm = ppBm;
	ppGBm.vis(6);
		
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
			//Cut cutA(ptA + vzBm * .5 * dHReinforcementPlate, vNormalA);
			Cut cutA(ptA, vNormalA);
			bdBm.addTool(cutA, _kStretchOnInsert);
		}
		if( bApplyEndCut ){
			//C
			Vector3d vNormalC = vyBm.crossProduct(_ZW);
			if( vNormalC.dotProduct(vxBm)<0 ){
				vNormalC = -vNormalC;
			}
			//Cut cutC(ptC - vzBm * .5 * dHReinforcementPlate, vNormalC);
			Cut cutC(ptC, vNormalC);
			bdBm.addTool(cutC, _kStretchOnInsert);		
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
		sh.setMaterial(sMaterial);
		sh.setColor(40);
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
/*
if( !tslSubAssembly.bIsValid() ){
	String strScriptName = "Byggma-SubAssembly"; // name of the script
	Vector3d vecUcsX(vxBm);
	Vector3d vecUcsY(vzBm);
	Beam lstBeams[1];
	lstBeams[0] = bm;
	Element lstElements[0];
	
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	tslSubAssembly.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}
*/

//Erase this tsl
eraseInstance();















#End
#BeginThumbnail





#End
