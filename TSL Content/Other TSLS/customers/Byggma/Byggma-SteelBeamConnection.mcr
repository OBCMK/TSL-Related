#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
01.04.2010  -  version 1.8


































#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// 
/// </summary>

/// <insert>
/// 
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.08" date="01.04.2010"></version>

/// <history>
/// 1.00 - 03.11.2009 - 	Pilot version
/// 1.01 - 17.11.2009 - 	Change gap to radius of web
/// 1.02 - 18.11.2009 - 	Undo the 'readonly'status of the properties
/// 1.03 - 10.12.2009 - 	Reinforcement plates created; erase tsl
/// 1.04 - 22.12.2009 - 	Add option for side positioning of plates: 'No plates' is added
/// 1.05 - 18.01.2010 - 	Replace the roundwoodmilll with a mortise
/// 1.06 - 23.01.2010 - 	Tsl remains in drawing and controls the connection
/// 1.07 - 04.02.2010 - 	Make this tsl work for roof elements also
/// 1.08 - 01.04.2010 - 	Re-orientate vectors for roof beams, mortise from one side
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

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

// gap between two beams
PropDouble dGapToWebRadius(0, U(3), T("|Gap to radius of web|"));
//dGapToWebRadius.setReadOnly(TRUE);

// gap to side
PropDouble dGapToSide(1, U(10), T("|Gap to side|"));
//dGapToSide.setReadOnly(TRUE);

// width at top
PropDouble dWidthTopMill(2, U(40), T("|Width milling at top|"));
// radius tool at top
double dRadiusTool = .5 * dWidthTopMill;
if( dRadiusTool <= 0 ){
	reportMessage(TN("|Radius must be >= 0; set to 10 mm|"));
	dRadiusTool = U(10);
}


String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|"), T("|No plates|")};
PropString sSide(0, arSSide, T("|Apply reinforcement plate on|"),2);

PropDouble dLReinforcementPlate(3, U(500), T("|Length of reinforcement plate|"));
PropDouble dWReinforcementPlate (4, U(18), T("|Thickness of reinforcement plate|"));

PropString sMaterial(1, "18 mm Plywood", T("|Material|"));

PropString sLabel(2, "", T("|Label|"));

PropString sBmCode(3, "", T("|Beamcode|"));

PropDouble dGapTopFlange(5, U(4), T("|Gap top-flange|"));
PropDouble dGapBottomFlange(6, U(0), T("|Gap bottom-flange|"));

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

int nSide = arSSide.find(sSide,2);
int bApplyFrontCut = arNYesNo[arSYesNo.find(sApplyFrontCut,0)];
int bApplyEndCut = arNYesNo[arSYesNo.find(sApplyEndCut,0)];
int nBmType = _kSheeting;

int bCreateAsBeam = TRUE;

double dRoofAngle = _Z0.angleTo(_ZW, _Y0);

// Vectors of steelbeam
Vector3d vxSteel = _X1;
Vector3d vySteel = _Beam1.vecD(_ZW);
Vector3d vzSteel = vxSteel.crossProduct(vySteel);
if( _X0.dotProduct(vzSteel) < 0 ){
	vxSteel *= -1;
	vzSteel *= -1;
}
Point3d ptSteel = _Beam1.ptCen() - vzSteel * .5 * _Beam1.dD(vzSteel);
_Pt0 += vzSteel * vzSteel.dotProduct(ptSteel - _Pt0);
_Pt0 += vySteel * vySteel.dotProduct(ptSteel - _Pt0);

// find reference point
Point3d ptReference = _Beam1.ptCen() + vxSteel * vxSteel.dotProduct(_Pt0 - _Beam1.ptCen());

Display dp(-1);

// relavant coordinate system
Vector3d vxTool = vzSteel;
Vector3d vzTool = vySteel;
if( vzTool.dotProduct(_ZW) < 0 )
	vzTool = -vzSteel;
Vector3d vyTool = vzTool.crossProduct(vxTool);
CoordSys csTooling(ptReference, vxTool, vyTool, vzTool);
csTooling.vis(3);

Vector3d vxBeam = _X0;
Vector3d vyBeam = _Y0;
Vector3d vzBeam = _Z0;
vzBeam.vis(_Pt0, 1);


// draw visualization
PLine plFemale(ptReference - vyTool * dSymbolSize, ptReference + vyTool * dSymbolSize);
PLine plMale(ptReference, ptReference - vxTool * dSymbolSize);

dp.draw(plFemale);
dp.draw(plMale);



// line for sorting
Line lnX(ptReference, vxTool);
Line lnZ(ptReference, vzTool);

// find relevant points of the profile
ExtrProfile extrPrFemale(_Beam1.extrProfile());
PlaneProfile ppBmFemale = extrPrFemale.planeProfile();
ppBmFemale.transformBy(CoordSys(ptReference, -vxTool, vzTool, -vyTool));
ppBmFemale.vis(1);

Point3d arPtProfile[] = ppBmFemale.getGripVertexPoints();
// only look at half the profile
Point3d arPtHalfProfile[0];
for( int i=0;i<arPtProfile.length();i++ ){
	Point3d pt = arPtProfile[i];
	
	if( vxTool.dotProduct(pt - ptReference) > 0 )
		continue;
	
	pt.vis();
	arPtHalfProfile.append(pt);
}

// find point on web
Point3d arPtProfileX[] = lnX.orderPoints(arPtHalfProfile);
Point3d ptWeb = arPtProfileX[arPtProfileX.length() - 1];

// find closest to ptWeb
double dMinDistWeb;
Point3d ptWeb2;
for( int i=0;i<(arPtProfileX.length()-1);i++ ){
	Point3d pt = arPtProfileX[i];
	double dDistWeb = Vector3d(pt-ptWeb).length();
	if( i==0 || dDistWeb < dMinDistWeb ){
		dMinDistWeb = dDistWeb;
		ptWeb2 = pt;
	}
}

// find the top and bottom one
Point3d arPtProfileZ[] = lnZ.orderPoints(arPtHalfProfile);
Point3d ptTop = arPtProfileZ[arPtProfileZ.length() - 1];
Point3d ptBottom = arPtProfileZ[0];

// find closest one to ptTop and ptBottom
double dMinDistTop;
Point3d ptTop2;
double dMinDistBottom;
Point3d ptBottom2;
for( int i=1;i<(arPtProfileZ.length()-1);i++ ){
	Point3d pt = arPtProfileZ[i];
	double dDistTop = Vector3d(pt-ptTop).length();
	if( i==1 || dDistTop < dMinDistTop ){
		dMinDistTop = dDistTop;
		ptTop2 = pt;
	}
	
	double dDistBottom = Vector3d(pt-ptBottom).length();
	if( i==1 || dDistBottom < dMinDistBottom ){
		dMinDistBottom = dDistBottom;
		ptBottom2 = pt;
	}
}

//Get information on the extrusion profile
String sExtrProfile = _Beam[0].extrProfile();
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

//Height of plate
double dHReinforcementPlate = dWebHeight - (dGapBottomFlange + dGapTopFlange);

// create sheeting (as beam)
Point3d ptReinforcementPlate = ptWeb2;
//Line lnBmX(_Beam[0].ptCen(), vxBeam);
ptReinforcementPlate = Line(ptReinforcementPlate, vzTool).intersect(Plane(_Beam[0].ptCen(), _Beam[0].vecD(vzTool)),0);//lnBmX.closestPointTo(ptReinforcementPlate);
ptReinforcementPlate -= vxBeam * (dGapToWebRadius + .5 * dLReinforcementPlate) / cos(dRoofAngle) - vzTool * .5 * (dGapBottomFlange - dGapTopFlange) / cos(dRoofAngle);

//Apply on the right side
int arNSide[0];
if( nSide == 0 ){//left
	arNSide.append(-1);
}
else if( nSide == 1 ){//right
	arNSide.append(1);
}
else if ( nSide == 2 ){//both
	arNSide.append(-1);
	arNSide.append(1);
}
else{// no plates
	arNSide.setLength(0);
}

// add cut
Point3d ptCt = ptWeb2 - vxTool * dGapToWebRadius;
Cut ct(ptCt, vxTool);
_Beam0.addTool(ct, _kStretchOnToolChange);

// add tool at the top
vxTool.vis(ptTop,1);
//Point3d ptRoundWoodMill = (ptTop + ptTop2)/2 + vx * (dRadiusTool - dGapToSide);//_Pt0 + _Z0 * U(90) - _Z0 * U(45);
//ptRoundWoodMill.vis(3);
Point3d ptMortise = (ptTop + ptTop2)/2 - vxTool * dGapToSide - vyTool * U(200);
ptMortise.vis(5);
Mortise mortise(ptMortise, vxTool, vzTool, vyTool, U(500), 2 * dRadiusTool, U(500), 1, 0, 1);
//RoundWoodMill rwm(ptRoundWoodMill, vy, -vx, dRadiusTool, vy, 0);
_Beam0.addTool(mortise, _kStretchOnToolChange);

// add tool at the bottom
Point3d ptBeamCut = ptBottom2 - vxTool * dGapToSide;
ptBeamCut.vis(3);
BeamCut bc(ptBeamCut, vxTool, vyTool, vzTool, U(500), U(500), U(500), 1, 0, -1);
_Beam0.addTool(bc, _kStretchOnToolChange);

// remove previously created sheets
for( int i=0;i<_Map.length();i++ ){
	if( _Map.keyAt(i) == "CreatedEntity" && _Map.hasEntity(i) ){
		Entity ent = _Map.getEntity(i);
		ent.dbErase();
		_Map.removeAt(i, false);
		i--;
	}
}

//Create plates on the one or two sides of the beam
Entity arCreatedEntity[0];
for( int s=0;s<arNSide.length();s++ ){
	int nSide = arNSide[s];
	
	//Insertion point
	Point3d ptInsertReinforcementPlate = ptReinforcementPlate - vyBeam * nSide * .5 * (dWReinforcementPlate + dWebWidth);
	ptInsertReinforcementPlate.vis(1);
	
	//Main shape of reinforcement plate
	Point3d ptA = ptInsertReinforcementPlate - vzTool * .5 * dHReinforcementPlate / cos(dRoofAngle) - vxBeam * .5 * dLReinforcementPlate / cos(dRoofAngle);
	Point3d ptB = ptA + vxBeam * dLReinforcementPlate / cos(dRoofAngle);
	Point3d ptC = ptB + vzTool * dHReinforcementPlate / cos(dRoofAngle);
	Point3d ptD = ptC - vxBeam * dLReinforcementPlate / cos(dRoofAngle);
	PLine plGBm(ptA, ptB, ptC, ptD);
	plGBm.close();
	
	PlaneProfile ppGBm(CoordSys(ptInsertReinforcementPlate, vzBeam, vxBeam, vyBeam));
	ppGBm.joinRing(plGBm, _kAdd);
	ppGBm.vis(1);
	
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
			
			bdBm.addPart(Body(pl, dWReinforcementPlate * vyBeam, 0));
		}
		bdBm.vis();

		if( bApplyFrontCut ){
			//A
			Vector3d vNormalA = vyBeam.crossProduct(_ZW);
			if( vNormalA.dotProduct(vxBeam)>0 ){
				vNormalA = -vNormalA;
			}
			vNormalA.vis(ptA, 3);
			Cut cutA(ptA, vNormalA);
			bdBm.addTool(cutA);
		}
		if( bApplyEndCut ){
			//C
			Vector3d vNormalC = vyBeam.crossProduct(_ZW);
			if( vNormalC.dotProduct(vxBeam)<0 ){
				vNormalC = -vNormalC;
			}
			vNormalC.vis(ptC, 3);
			Cut cutC(ptC, vNormalC);
			bdBm.addTool(cutC);		
		}

		Beam bm;
		bm.dbCreate(bdBm,ptInsertReinforcementPlate, vxBeam, vyBeam, vzBeam, dWReinforcementPlate, dHReinforcementPlate);
		_Map.appendEntity("CreatedEntity", bm);
		bm.setMaterial(sMaterial);
		bm.setColor(40);
		bm.setLabel(sLabel);
		bm.setSubLabel(sPriceLevel);
		bm.setSubLabel2(sShopdrawInformation);
		bm.setBeamCode(sBmCode);
		bm.setType(nBmType);
	
		bm.assignToElementGroup(_Beam[0].element(), TRUE, 0, 'Z');
		
		bm.addTool(mortise);//, _kStretchOnToolChange);
		bm.addTool(bc);//, _kStretchOnToolChange);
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
		sh.assignToElementGroup(_Beam[0].element(), TRUE, 0, 'Z');
		
		if( bApplyFrontCut ){
			//A
			Vector3d vNormalA = vyBeam.crossProduct(_ZW);
			if( vNormalA.dotProduct(vxBeam)>0 ){
				vNormalA = -vNormalA;
			}
			Cut cutA(ptA, vNormalA);
			sh.addTool(cutA);
		}
		if( bApplyEndCut ){
			//C
			Vector3d vNormalC = vyBeam.crossProduct(_ZW);
			if( vNormalC.dotProduct(vxBeam)<0 ){
				vNormalC = -vNormalC;
			}
			Cut cutC(ptC, vNormalC);
			sh.addTool(cutC);		
		}
		
		gBm = sh;
	}
	
	arCreatedEntity.append(gBm);
}

//Subassembly
TslInst tslSubAssembly = _Beam[0].subAssembly();
if( tslSubAssembly.bIsValid() ){
	//Add those plates to the sub assembly tsl
	Map mapSubAssembly = tslSubAssembly.map();
	for( int i=0;i<arCreatedEntity.length();i++ ){
		mapSubAssembly.appendEntity("SubEntity", arCreatedEntity[i]);
	}
	tslSubAssembly.setMap(mapSubAssembly);
	
//	tslSubAssembly.transformBy(_XW*0);
}

//Erase this tsl
//eraseInstance();









#End
#BeginThumbnail











#End
