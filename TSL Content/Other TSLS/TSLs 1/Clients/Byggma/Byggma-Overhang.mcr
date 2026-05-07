#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
23.11.2008  -  version 1.17







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 17
#KeyWords 
#BeginContents

/// <summary Lang=en>
/// This tsl creates an overhang at I-joists.
/// </summary>

/// <insert>
/// Select a beam and a position
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.17" date="23.11.2009"></version>

/// <history>
/// AS - 1.00 - 19.09.2008 - 	Pilot version
/// AS - 1.01 - 23.09.2008 - 	Different types added
/// AS - 1.02 - 23.09.2008 - 	Nail plates added
/// AS - 1.03 - 23.09.2008 - 	Nail plates added as tsls
/// AS - 1.04 - 15.10.2008 - 	Add rotation of overhang, Modify perpendicular/angled type
/// AS - 1.05 - 15.10.2008 - 	Position nailplates variable
/// AS - 1.06 - 15.10.2008 - 	Nailplates adjusted. update this tsl accordingly
/// AS - 1.07 - 04.11.2008 - 	Offset rafter added. Property names changed
/// AS - 1.08 - 04.11.2008 - 	SubTypes added for different ways of fixating the overhang
/// AS - 1.09 - 04.11.2008 - 	Rotation of inserted nailplates set to 0
///								Assign to element layer
/// AS - 1.10 - 04.11.2008 - 	CoordSys of groove changed
/// AS - 1.11 - 04.11.2008 - 	Overhang at ridge added (Property = Location)
/// AS - 1.12 - 11.11.2008 - 	ShopdrawInformation added
/// AS - 1.13 - 12.11.2008 - 	Export overhang to element as an ElemItem, with articleNumber
/// AS - 1.14 - 12.11.2008 - 	Add toolpalette code
/// AS - 1.15 - 13.11.2008 - 	Store state in dwg, do not recalc at dwgin
/// AS - 1.16 - 14.11.2008 - 	Change description of properties
/// AS - 1.17 - 23.11.2009 - 	Remove creation of subassembly tsl
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

String sShopdrawInformation = "AH"; //AH = After Hundegger; BH = Before Hundegger, ABH = After & Before Hundegger

//Position
String arSLocation[] = {
	T("|Eave|"),
	T("|Ridge|")
};
int arNLocation[] = {
	1,
	-1
};
PropString sLocation(0, arSLocation, T("|Location|"));

//Type of overhang
String arSType[] = {
	T("|Horizontal & vertical|"),
	T("|Angle in world UCS|"),
	T("|Angle in element UCS|"),
	T("|Perpendicular & angled|")
};
PropString sType(1, arSType, T("|Type|"));

//Subtype
String arSSubType[] = {
	T("|Fixated with nailplates|"),
	T("|Fixated to the rafter web|")
};
PropString sSubType(2, arSSubType, T("|Subtype|"));

PropString sArticleNumber(3, "", T("|Articlenumber|"));

//Length of overhang
PropDouble dLengthOfOverhang(0, U(500), T("|(L) Length of overhang|"));
PropDouble dBmW(1, U(70), T("|Width of beam|"));
PropDouble dBmH(2, U(195), T("|(H) Height of beam|"));
//Horizontal
PropDouble dVerticalHeight(3, U(148), T("|(A) Vertical height|"));

//Angle
PropDouble dAngleCut(4, 0, T("|(a) Angle|"));
dAngleCut.setFormat(_kAngle);

//Perpendicular & angles
PropDouble dPerpendicularHeight(5, U(123), T("|(B) Perpendicular height|"));
PropDouble dAngledLength(6, U(336), T("|(C) Angled length|"));

//Angle Rafter
PropDouble dAngleRafter(7, U(0), T("|Angle of rafter|"));

//Offset from rafter
PropDouble dOffsetRafter(8, U(0), T("|(O) Offset rafter|"));

//Overhang rotation
PropDouble dOverhangRotation(9, U(0), T("|(R) Overhang rotation|"));

if( dPerpendicularHeight >= dBmH ){
	reportWarning(TN("|Perpendicular height must be less than the height of the beam!|")+TN("|Adjust one or both of those properties.|"));
	return;
}

//SubType == 0
//Nail plates
PropDouble dOffsetXPlate1(10, U(73), T("|(D) Distance from point for upper plate|"));
PropDouble dOffsetZPlate1(11, U(5), T("|(E) Distance from beamedge for upper plate|"));
PropDouble dxPlate1(12, U(203), T("|(F) Length of upper plate|"));
PropDouble dzPlate1(13, U(127), T("|(G) Width of upper plate|"));
PropDouble dyPlate1(14, U(2), T("|Thickness of upper plate|"));

PropDouble dOffsetXPlate2(15, U(10), T("|(M) Distance from point for lower plate|"));
PropDouble dOffsetZPlate2(16, U(5), T("|(I) Distance from bottom flange for lower plate|"));
PropDouble dxPlate2(17, U(127), T("|(J) Length of lower plate|"));
PropDouble dzPlate2(18, U(76), T("|(K) Width of lower plate|"));
PropDouble dyPlate2(19, U(2), T("|Thickness of lower plate|"));

//SubType == 1
//Insertion length
PropDouble dInsertionLength(20, U(600), T("|Insertion length|"));

//Width of groove
PropDouble dWidthGroove(21, U(10), T("|Width of groove|"));

//Dimensionstyle
PropString sDimensionStyle(4, _DimStyles, T("|Dimension style|"));

//Offset dimline
double dOffset = U(100);

//Symbol size
double dSymbolSize = U(50);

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
		
		String strScriptName = "Byggma-Overhang"; // name of the script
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
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

int nLocation = arNLocation[arSLocation.find(sLocation,0)];
int nType = arSType.find(sType,0);
int nSubType = arSSubType.find(sSubType,0);

//Check if there is a valid beam present
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected beam
Beam bm = _Beam[0];
if( !bm.bIsValid() ){
	eraseInstance();
	return;
}

Element el = bm.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}
assignToElementGroup(el, TRUE, 0, 'E');

//CoordSys of beam
Point3d ptOrgBm = bm.ptCen();
Vector3d vxBm = bm.vecX() * nLocation;
if( vxBm.dotProduct(_ZW) < 0 ){
	vxBm = -bm.vecX();
}
Vector3d vzBm = bm.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//CoordSys world aligned to beam
Vector3d vyW = vyBm;
Vector3d vzW = _ZW;
Vector3d vxW = vyW.crossProduct(vzW);
vxW.vis(_Pt0, 1);
vyW.vis(_Pt0, 3);
vzW.vis(_Pt0, 150);

//CoordSys overhang
Vector3d vxOH = vxBm.rotateBy(dOverhangRotation, vyBm);
Vector3d vyOH = vyBm;
Vector3d vzOH = vxOH.crossProduct(vyOH);

//Roof angle
double dRoofAngle = _ZW.angleTo(vzBm, -vyBm);

//Offset overhang to rafter
Vector3d vzCutHead = vzW.rotateBy(dAngleRafter, -vyBm);
Vector3d vyCutHead = vyBm;
Vector3d vxCutHead = vyCutHead.crossProduct(vzCutHead);

//Project point on beam axis
Line lnBmX(ptOrgBm, vxBm);
_Pt0 = lnBmX.closestPointTo(_Pt0);

//Displays
Display dp(-1);
Display dpDim(-1);
dpDim.dimStyle(sDimensionStyle);

//Draw symbol
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

//Get information on the extrusion profile
String sExtrProfile = bm.extrProfile();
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

//Insertion point
Point3d ptReference = _Pt0 + vyBm * vyBm.dotProduct(bm.ptCen() - _Pt0) + vzBm * vzBm.dotProduct((bm.ptCen() + vzBm * .5 * dProfileHeight) - _Pt0) + vzCutHead * dOffsetRafter/cos(dAngleRafter - dRoofAngle);
Entity arCreatedEntity[0];

//Point at eave
Point3d ptEave = ptReference - vxOH * dLengthOfOverhang/cos(dRoofAngle - dOverhangRotation);

//Dimension length of overhang
DimLine dimLineLengthOfOverhang(ptReference + vzW * dOffset, -vxW, vzW);
Dim dimLengthOfOverhang(dimLineLengthOfOverhang, ptReference, ptEave, "L = <>");
//dpDim.draw(dimLengthOfOverhang);

//Sizes of overhang beam
double dBmL = dLengthOfOverhang/cos(dRoofAngle - dOverhangRotation);

//Erase previously created entities
for( int i=0;i<_Map.length();i++ ){
	if( _Map.keyAt(i) == "CreatedEntity" ){
		Entity ent = _Map.getEntity(i);
		ent.dbErase();
		_Map.removeAt(i, FALSE);
		i--;
	}
}

//Create beam
Point3d ptReferenceBeam = ptReference;
Point3d ptDoubleCut = ptReference - vzCutHead * (dOffsetRafter + dFlangeHeight) / cos(dAngleRafter - dRoofAngle);
if( nSubType == 1 ){
	ptReferenceBeam = ptDoubleCut + vxBm * dInsertionLength + vzBm * (dOffsetRafter + dFlangeHeight);
	dBmL += (dInsertionLength + vxBm.dotProduct(ptDoubleCut - ptReference));
}
Beam bmOverhang;
bmOverhang.dbCreate(ptReferenceBeam, vxOH, vyOH, vzOH, dBmL, dBmW, dBmH, -1,0,-1);
bmOverhang.setColor(32);
bmOverhang.setBeamCode("OH");
bmOverhang.setSubLabel2(sShopdrawInformation);
_Map.appendEntity("CreatedEntity", bmOverhang);
bmOverhang.assignToElementGroup(bm.element(), TRUE, 0, 'Z');
arCreatedEntity.append(bmOverhang);

if( nSubType == 0 ){//Fixated with nailplates
	//Cut the rafter
	double dxBmCut = U(500);
	double dyBmCut = U(500);
	double dzBmCut = U(500);
	Cut cutRafter(ptReference, vxW.rotateBy(dAngleRafter, -vyW));
	bmOverhang.addToolStatic( cutRafter, _kStretchOnInsert );
}
else if( nSubType == 1 ){//Fixated to rafter
	//Double cut
	DoubleCut doubleCutRafter(ptDoubleCut, vxCutHead, ptDoubleCut, vzBm );
	bmOverhang.addToolStatic( doubleCutRafter );
	
	//Groove
	BeamCut bmCutGroove(ptDoubleCut, vxCutHead, vyCutHead, vzCutHead, U(10000), dWidthGroove, U(10000), 1, 0, 0);
	bmOverhang.addToolStatic( bmCutGroove );
}

//Switch between different types
if( nType == 0 ){
	Cut cutVertical(ptEave, -vxW);vxW.vis(ptEave,1);
	bmOverhang.addToolStatic( cutVertical, _kStretchOnInsert );

	if( nLocation == 1 ){
		Cut cutHorizontal( ptEave - vzW * dVerticalHeight, -vzW );
		bmOverhang.addToolStatic(cutHorizontal);
	}

	//Dimension height of vertical part
	DimLine dimLineVerticalHeight(ptEave - vxW * dOffset, vzW, vxW);
	Dim dimVerticalHeight(dimLineVerticalHeight, ptEave, ptEave - vzW * dVerticalHeight, "A = <>");
//	dpDim.draw(dimVerticalHeight);
}
else if( nType == 1 ){
	Cut cutVertical(ptEave, -vxW.rotateBy(dAngleCut, -vyW) );
	bmOverhang.addToolStatic(cutVertical, _kStretchOnInsert );
}
else if( nType == 2 ){
	Cut cutPerpendicular(ptEave, -vxOH.rotateBy(dAngleCut, -vyOH) );
	bmOverhang.addToolStatic( cutPerpendicular, _kStretchOnInsert );
}
else if( nType == 3 ){
	Cut cutPerpendicular(ptEave, -vxW.rotateBy(dAngleCut, -vyW) );
	bmOverhang.addToolStatic(cutPerpendicular, _kStretchOnInsert);
	
	Vector3d vzAngledPerpendicular = -vzW.rotateBy(dAngleCut, -vyW); vzAngledPerpendicular .vis(ptEave, 5);
	
	Plane pnAngledCut(ptEave - vzOH * dBmH, -vzOH);pnAngledCut.vis(1);
	Line lnAngledCut(ptEave + vxW * dAngledLength, vzW); lnAngledCut.vis();
	Point3d ptAngledCutStart = ptEave + vzAngledPerpendicular * dPerpendicularHeight;
	Point3d ptAngledCutEnd = lnAngledCut.intersect(pnAngledCut, 0);
	Vector3d vAngledCut = (ptAngledCutEnd - ptAngledCutStart).crossProduct(vyBm);
	vAngledCut.normalize();
	Cut cutAngled(ptAngledCutStart , -vAngledCut );
	bmOverhang.addToolStatic(cutAngled);
}

//Insert satelite tsls
String strScriptName = "Byggma-Nailplate"; // name of the script
Vector3d vecUcsX(vxBm);
Vector3d vecUcsY(vzBm);
Beam lstBeams[1];
lstBeams[0] = bm;
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
if( nSubType == 0 ){
	Point3d arPtNailplate[] = {ptReference, ptReference};
	double arDOffsetPlate[] = {dOffsetXPlate1, dOffsetXPlate2};
	double arDLPlate[] = {dxPlate1, dxPlate2};
	double arDWPlate[] = {dzPlate1, dzPlate2};
	double arDTPlate[] = {dyPlate1, dyPlate2};
	int arNSidePlate[] = {2,2};
	double arDOffsetFlange[] = {dOffsetZPlate1 - dFlangeHeight, dOffsetZPlate2};
	String arSMeasureOffsetFrom [] = {T("|Top flange|"), T("|Bottom flange|")};
		
	for( int i=0;i<arPtNailplate.length();i++ ){
		Point3d ptNailplate = arPtNailplate[i];
		double dOffsetPlate = arDOffsetPlate[i];
		double dLPlate = arDLPlate[i];
		double dWPlate = arDWPlate[i];
		double dTPlate = arDTPlate[i];
		int nSidePlate = arNSidePlate[i];
		double dOffsetFromFlange = arDOffsetFlange[i];
		String sMeasureOffsetFrom = arSMeasureOffsetFrom[i];
		
		lstPropDouble.setLength(0);
		lstPropDouble.append(dOffsetPlate * nLocation);
		lstPropDouble.append(dLPlate);
		lstPropDouble.append(dWPlate);
		lstPropDouble.append(dTPlate);
		lstPropDouble.append(dOffsetFromFlange);
		lstPropDouble.append(0);//Rotation
		
		lstPoints.setLength(0);
		lstPoints.append(ptNailplate);
		
		if( nSidePlate == -1 || nSidePlate == 2 ){
			lstPropString.setLength(0);
			String sAlignment = T("|Towards insertion point|");
			if( nLocation == -1 ){
				sAlignment = T("|Away from insertion point|");
			}
			lstPropString.append(sAlignment);
			lstPropString.append(T("Left"));
			lstPropString.append(sMeasureOffsetFrom);
			TslInst tslNailplate;
			tslNailplate.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			//arCreatedEntity.append(tslNailplate);
			_Map.appendEntity("CreatedEntity", tslNailplate);
	
		}
		if( nSidePlate == 1 || nSidePlate == 2 ){
			lstPropString.setLength(0);
			String sAlignment = T("|Towards insertion point|");
			if( nLocation == -1 ){
				sAlignment = T("|Away from insertion point|");
			}
			lstPropString.append(sAlignment);
			lstPropString.append(T("Right"));
			lstPropString.append(sMeasureOffsetFrom);
			TslInst tslNailplate;
			tslNailplate.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			//arCreatedEntity.append(tslNailplate);
			_Map.appendEntity("CreatedEntity", tslNailplate);
		}		
	}
}

String sDescription = "Overhang at " + sLocation + " - " + sType + " - " + sSubType;
sDescription.makeUpper();
Map itemMapFixing= Map();
itemMapFixing.setString("DESCRIPTION", sDescription );
itemMapFixing.setString("LENGTH", "");
itemMapFixing.setString("WIDTH", "");
itemMapFixing.setString("THICKNESS","");
itemMapFixing.setString("DIAMETER","");
itemMapFixing.setString("QUANTITY",1); 
itemMapFixing.setString("MATERIAL","");
itemMapFixing.setString("ARTICLENUMBER",sArticleNumber);
ElemItem itemFixing(1, "OVERHANG", _Pt0, el.vecZ(), itemMapFixing);
itemFixing.setShow(_kNo);
el.addTool(itemFixing);

//Subassembly
TslInst tslSubAssembly = bm.subAssembly();
if( tslSubAssembly.bIsValid() ){
	//Add those plates to the sub assembly tsl
	Map mapSubAssembly = tslSubAssembly.map();
	for( int i=0;i<arCreatedEntity.length();i++ )
		mapSubAssembly.appendEntity("SubEntity", arCreatedEntity[i]);
	
	tslSubAssembly.setMap(mapSubAssembly);
	tslSubAssembly.transformBy(_XW*0);
}

//Erase this tsl
//eraseInstance();











#End
#BeginThumbnail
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
"_]D`
`




#End
