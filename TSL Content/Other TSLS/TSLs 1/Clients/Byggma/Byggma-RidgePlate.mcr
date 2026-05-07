#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
24.11.2009  -  version 1.11






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 11
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates ridge plates on two selected beams. It also creates truss subAssemblies from those two rafters and ridgeplates.
/// </summary>

/// <insert>
/// 1. Select first beam
/// 2. Select second beam
/// 3. Change properties if needed
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.10" date="24.11.2009"></version>

/// <history>
/// AS - 1.00 - 04.09.2008 - Pilot version
/// AS - 1.01 - 01.10.2008 - Re-written the tsl
/// AS - 1.02 - 02.10.2008 - Add types: On web rectangular & On web staggered
/// AS - 1.03 - 03.10.2008 - Solve bug for 'On web rectangular'
/// AS - 1.04 - 11.11.2008 - Tsl assigned to element group
/// AS - 1.05 - 12.11.2008 - Toolpalette code added
///							Shopdraw info added
///							Pricelevel added
/// AS - 1.06 - 13.11.2008 - Store state in dwg, do not recalc at dwgin
/// AS - 1.07 - 29.01.2009 - Add label
/// AS - 1.08 - 29.01.2009 - Implement Ridge type 4: OnFlangesToTop
/// AS - 1.09 - 26.03.2009 - Create nested subAssemblies
/// AS - 1.10 - 24.11.2009 - Change name of subAssembly tsl
/// AS - 1.11 - 24.11.2009 - Create beams insetad of sheets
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
PropDouble dPlateWidth(0, U(100), T("|Width|"));
PropDouble dPlateHeight(1, U(150), T("|Height|"));
PropDouble dPlateThickness(2, U(8), T("|Thickness|"));
PropString sPlateMaterial(0, "Plywood", T("|Material|"));

PropString sLabel(1, "", T("|Label|"));

PropString sBmCode(5, "", T("|Beamcode|"));

//Type
String arSType[] = {T("|Rectangular on flanges|"), T("|Adjusted to top of top flanges|"), T("|On web rectangular|"), T("|On web adjusted to flanges|"), T("|On web staggered|"), T("|On flanges to top|")};
PropString sType(2, arSType, T("|Type|"));

PropDouble dGapTopFlange(3, U(4), T("|Gap top-flange|"));
PropDouble dGapBottomFlange(4, U(0), T("|Gap bottom-flange|"));

//Sides
String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|")};
PropString sSide(3, arSSide, T("|Apply ridge plate on|"),2);

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(4, arSPriceLevel, T("|Price level|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	_Beam.append(getBeam(T("|Select first beam|")));
	_Beam.append(getBeam(T("|Select second beam|")));
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	return;
}


int nType = arSType.find(sType,0);

int bRectangular = (nType == 0);
int bAdjustedToTopFlanges = (nType == 1);
int bOnWebRectangular = (nType == 2);
int bOnWebAdjustedToFlanges = (nType == 3);
int bOnWebStaggered = (nType == 4);
int bOnFlangesToTop = (nType == 5);

int nBmType = _kSheeting;

int bCreateAsBeam = TRUE;

if( bOnWebStaggered ){
	sSide.set(arSSide[2]);
}
int nSide = arSSide.find(sSide,2);
int arNSide[0];
if( nSide != 1 ){
	arNSide.append(1);
}
if( nSide != 0 ){
	arNSide.append(-1);
}

//Check if there are beams selected
if( _Beam.length() < 2 ){
	eraseInstance();
	return;
}

//Selected beams
Beam bm1 = _Beam[0];
Beam bm2 = _Beam[1];
if( _YW.dotProduct( bm2.ptCen() - bm1.ptCen()) < 0  && !bOnFlangesToTop ){
	Beam bmTmp = bm1;
	bm1 = bm2;
	bm2 = bmTmp;
}

Element el = bm1.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}
assignToElementGroup(el, TRUE, 0, 'E');


//CoordinateSystems
//bm1
Vector3d vxBm1 = bm1.vecX();
if( vxBm1.dotProduct(_ZW) < 0 ){
	vxBm1 = -vxBm1;
}
Vector3d vzBm1 = bm1.vecD(_ZW);
Vector3d vyBm1 = vzBm1.crossProduct(vxBm1);
//bm2
Vector3d vxBm2 = bm2.vecX();
if( vxBm2.dotProduct(_ZW) < 0 ){
	vxBm2 = -vxBm2;
}
Vector3d vzBm2 = bm2.vecD(_ZW);
Vector3d vyBm2 = vzBm2.crossProduct(vxBm2);
//World
Vector3d vyW = vyBm1;
Vector3d vzW = _ZW;
Vector3d vxW = vyW.crossProduct(vzW);

//Find _Pt0
Line lnBm1(bm1.ptCen(), vxBm1);
Plane pnBm2(bm2.ptCen(), vzBm2);
_Pt0 = lnBm1.intersect(pnBm2, 0);

//CoordSys World
CoordSys csWorld(_Pt0, vxW, vyW, vzW);
//csWorld.vis();

//Get information on the extrusion profile
String sExtrProfileBm1 = bm1.extrProfile();
double dProfileHeightBm1;
double dFlangeWidthBm1;
double dFlangeHeightBm1;
double dWebWidthBm1;
if( mapExtrProfiles.hasMap(sExtrProfileBm1) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfileBm1);
	
	dProfileHeightBm1 = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidthBm1 = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeightBm1 = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidthBm1 = mapThisExtrProfile.getDouble("WebWidth");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeightBm1 = dProfileHeightBm1 - 2 * dFlangeHeightBm1;

String sExtrProfileBm2 = bm2.extrProfile();
double dProfileHeightBm2;
double dFlangeWidthBm2;
double dFlangeHeightBm2;
double dWebWidthBm2;
if( mapExtrProfiles.hasMap(sExtrProfileBm2) ){
	Map mapThisExtrProfile = mapExtrProfiles.getMap(sExtrProfileBm2);
	
	dProfileHeightBm2 = mapThisExtrProfile.getDouble("ProfileHeight");
	dFlangeWidthBm2 = mapThisExtrProfile.getDouble("FlangeWidth");
	dFlangeHeightBm2 = mapThisExtrProfile.getDouble("FlangeHeight");
	dWebWidthBm2 = mapThisExtrProfile.getDouble("WebWidth");
}
else{
	reportWarning(TN("|No profile with this name found!|")+TN("|Please update the catalogue|"));
	return;
}
double dWebHeightBm2 = dProfileHeightBm2 - 2 * dFlangeHeightBm2;

//Angles of beams
double dAngleBm1 = vzBm1.angleTo(vzW, vyW);
double dAngleBm2 = vzBm2.angleTo(vzW, -vyW);

//Distances depending on roofslopes
double dTopRight = dPlateWidth * tan(dAngleBm1) / (tan(dAngleBm1) + tan(dAngleBm2));
double dTopLeft = dPlateWidth - dTopRight;

//PLine to define plate
PLine plPlate(vyW);
Vector3d vxPlate = vxW;

//Find ptTop & bottom
Point3d ptTop;
Point3d ptBottom;
//Staggered
Point3d ptTopStaggeredLeft;
Point3d ptTopStaggeredRight;
double dTransform;
if( bRectangular || bAdjustedToTopFlanges || bOnFlangesToTop){
	Line lnTopBm1(bm1.ptCen() + vzBm1 * .5 * bm1.dD(vzBm1), vxBm1);
	Plane pnTopBm2(bm2.ptCen() + vzBm2 * .5 * bm2.dD(vzBm2), vzBm2);
	ptTop = lnTopBm1.intersect(pnTopBm2, 0);
	ptTop.vis(1);
}
else if( bOnWebAdjustedToFlanges || bOnWebRectangular || bOnWebStaggered ){
	Line lnTopBm1(bm1.ptCen() + vzBm1 * (.5 * bm1.dD(vzBm1) - (dFlangeHeightBm1 + dGapTopFlange)), vxBm1);
	Plane pnTopBm2(bm2.ptCen() + vzBm2 * (.5 * bm2.dD(vzBm2) - (dFlangeHeightBm2 + dGapTopFlange)), vzBm2);
	ptTop = lnTopBm1.intersect(pnTopBm2, 0);
	ptTop.vis(1);
	
	Line lnBottomBm1(bm1.ptCen() - vzBm1 * (.5 * bm1.dD(vzBm1) - (dFlangeHeightBm1 + dGapBottomFlange)), vxBm1);
	Plane pnBottomBm2(bm2.ptCen() - vzBm2 * (.5 * bm2.dD(vzBm2) - (dFlangeHeightBm2 + dGapBottomFlange)), vzBm2);
	ptBottom = lnBottomBm1.intersect(pnBottomBm2, 0);
	ptBottom.vis(1);
	
	//Staggered
	ptTopStaggeredLeft = lnBottomBm1.intersect(pnTopBm2,0);
	ptTopStaggeredRight = lnTopBm1.intersect(pnBottomBm2,0);
}

//Define main shape of plate
PLine arPlPlateStaggered[2];
Vector3d arVXPlateStaggered[2];

Point3d ptTopMid = ptTop - vzW * dTopLeft * tan(dAngleBm1);
Point3d ptTopLeft = ptTopMid - vxW * dTopLeft; 
Point3d ptTopRight = ptTopMid + vxW * dTopRight; 
Point3d ptBottomLeft;
Point3d ptBottomRight;
if( bRectangular || bAdjustedToTopFlanges ){
	ptBottomLeft = ptTopLeft - vzW * dPlateHeight; ptBottomLeft.vis(3);
	ptBottomRight = ptTopRight - vzW * dPlateHeight; ptBottomRight.vis(4);
	
	dTransform = dFlangeWidthBm1;
}
else if( bOnWebAdjustedToFlanges || bOnWebRectangular || bOnWebStaggered ){
	ptBottomLeft = ptBottom - vxW * dTopLeft; ptBottomLeft.vis(3);
	ptBottomRight = ptBottom + vxW * dTopRight; ptBottomRight.vis(4);
	
	dTransform = dWebWidthBm1;
}
else if( bOnFlangesToTop ){
	ptBottomLeft = ptTop - vxBm1 * dPlateWidth; ptBottomLeft.vis(3);
	ptBottomRight = ptBottomLeft - vzBm1 * (dWebHeightBm1 + 2 * dFlangeHeightBm1); ptBottomRight.vis(4);
	ptTopLeft = ptTop;
	ptTopRight = Line(ptBottomRight, vxBm1).intersect(Plane(ptTop, -vzBm2),0);
	
	dTransform = dFlangeWidthBm1;
	
	vxPlate = vxBm1;
}
ptTopLeft.vis(1);
ptTopRight.vis(4);

if( bOnWebStaggered ){
	PLine plPlateLeft(vyW);
	plPlateLeft.addVertex(ptTop);
	plPlateLeft.addVertex(ptTopStaggeredLeft);
	plPlateLeft.addVertex(ptTopStaggeredLeft - vxBm1 * dPlateWidth);
	plPlateLeft.addVertex(ptTopStaggeredLeft - vxBm1 * dPlateWidth + vzBm1 * (dWebHeightBm1 - dGapBottomFlange - dGapTopFlange));
	plPlateLeft.close();
	plPlateLeft.vis(1);
	
	PLine plPlateRight(vyW);
	plPlateRight.addVertex(ptTop);
	plPlateRight.addVertex(ptTopStaggeredRight);
	plPlateRight.addVertex(ptTopStaggeredRight - vxBm2 * dPlateWidth);
	plPlateRight.addVertex(ptTopStaggeredRight - vxBm2 * dPlateWidth + vzBm2 * (dWebHeightBm2 - dGapBottomFlange - dGapTopFlange));
	plPlateRight.close();
	plPlateRight.vis(3);
	
	arPlPlateStaggered[0] = plPlateLeft;
	arPlPlateStaggered[1] = plPlateRight;
	
	arVXPlateStaggered[0] = vxBm1;
	arVXPlateStaggered[1] = vxBm2;
}
else{
	plPlate.addVertex(ptTopLeft);
	plPlate.addVertex(ptBottomLeft);
	plPlate.addVertex(ptBottomRight);
	plPlate.addVertex(ptTopRight);
	if( bAdjustedToTopFlanges || bOnWebAdjustedToFlanges ){
		plPlate.addVertex(ptTop);
	}
	plPlate.close();
}

//Erase previously created entities
for( int i=0;i<_Map.length();i++ ){
	if( _Map.keyAt(i) == "CreatedEntity" ){
		Entity ent = _Map.getEntity(i);
		ent.dbErase();
		_Map.removeAt(i, FALSE);
		i--;
	}
}

//Create sheeting based on this pline
Entity arCreatedEntity[0];
GenBeam shMainEntity;
for( int i=0;i<arNSide.length();i++ ){
	int nSide = arNSide[i];
	
	if( bOnWebStaggered ){
		plPlate = arPlPlateStaggered[i];
		vxPlate = arVXPlateStaggered[i];
	}	
	
	PlaneProfile ppGBm(CoordSys(_Pt0, -vxW, vzW, vyW));
	ppGBm.joinRing(plPlate, FALSE);
	ppGBm.transformBy(vyW * nSide *.5 * dTransform);
	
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
			
			bdBm.addPart(Body(pl, dPlateThickness * vyW, nSide));
		}
		bdBm.vis();

		Beam bm;
		bm.dbCreate(bdBm, vxPlate, vyW, vxPlate.crossProduct(vyW));
		bm.setColor(40);
		bm.setMaterial(sPlateMaterial);
		bm.setLabel(sLabel);
		bm.setSubLabel(sPriceLevel);
		bm.setSubLabel2(sShopdrawInformation);
		bm.setBeamCode(sBmCode);
		bm.setType(nBmType);
		bm.assignToElementGroup(bm1.element(), TRUE, 0, 'Z');
		_Map.appendEntity("CreatedEntity", bm);
		gBm = bm;		
	}
	else{	
		Sheet sh;
		sh.dbCreate(ppGBm, dPlateThickness, nSide);
		sh.setColor(40);
		sh.setMaterial(sPlateMaterial);
		sh.setLabel(sLabel);
		sh.setSubLabel(sPriceLevel);
		sh.setSubLabel2(sShopdrawInformation);
		sh.assignToElementGroup(bm1.element(), TRUE, 0, 'Z');
		_Map.appendEntity("CreatedEntity", sh);
		gBm = sh;
	}
	
	arCreatedEntity.append(gBm);
	if( i==0 )
		shMainEntity = gBm;
}

//Link to subassembly
TslInst tslSubAssembly;
String strScriptName = "Byggma-SA_Truss"; // name of the script
Vector3d vecUcsX(vxW);
Vector3d vecUcsY(vzW);
GenBeam lstGenBeams[1];
lstGenBeams[0] = shMainEntity;
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

tslSubAssembly.dbCreate(strScriptName, vecUcsX,vecUcsY,lstGenBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
tslSubAssembly.setPtOrg(_Pt0);

Entity arEntityToLink[0];
arEntityToLink.append(arCreatedEntity);
arEntityToLink.append(bm1);
arEntityToLink.append(bm2);

Map mapSubAssembly = tslSubAssembly.map();
for( int i=1;i<arEntityToLink.length();i++ ){
	Entity ent = arEntityToLink[i];
	if( !ent.bIsValid() )continue;
	mapSubAssembly.appendEntity("LinkedEntity", ent);
}
tslSubAssembly.setMap(mapSubAssembly);
tslSubAssembly.transformBy(_XW*0);

//Draw symbol
Display dp(-1);
dp.draw(PLine(_Pt0 + vxW * dSymbolSize, _Pt0 - vxW * dSymbolSize));
dp.draw(PLine(_Pt0 + vyW * dSymbolSize, _Pt0 - vyW * dSymbolSize));
dp.draw(PLine(_Pt0 + vzW * dSymbolSize, _Pt0 - vzW * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxW, vyW, 1.2, 2, _kDevice);

//Job's done
eraseInstance();








#End
#BeginThumbnail







#End
