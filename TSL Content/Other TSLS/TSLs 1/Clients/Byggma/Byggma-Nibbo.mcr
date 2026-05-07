#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.11.2009  -  version 1.8




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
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

/// <version  value="1.08" date="24.11.2009"></version>

/// <history>
/// AS - 1.00 - 02.10.2008 - Pilot version
/// AS - 1.01 - 11.11.2008 - Tsl assigned to element group
/// AS - 1.02 - 12.11.2008 - Export overhang to element as an ElemItem, with articleNumber
/// AS - 1.03 - 12.11.2008 - Add toolpalette code
/// AS - 1.04 - 13.11.2008 - Correct name of elemItem
/// AS - 1.05 - 14.11.2008 - Store state in dwg, do not recalc at dwgin
/// AS - 1.06 - 18.03.2009 - Set compare key to article number for numbering
/// AS - 1.07 - 26.03.2009 - Create nested subAssemblies
/// AS - 1.08 - 24.11.2009 - SubAssembly is renamed
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

String sShopdrawInformation = "AH"; //AH = After Hundegger; BH = Before Hundegger; ABH = After & Before Hundegger

double dHNibbo = U(41.9);
double dWNibbo = U(90);
double dTNibbo = U(2);
double dAngleNibbo = 38;
double dNibboFromEdge = U(7);

double arDHorizontalHolePosition[] = {
	U(70),
	U(50),
	U(30),
	U(-30),
	U(-50),
	U(-70)
};
double dBetweenHoles = U(20);
double dHolesFromEdge = .5 * (dHNibbo - dBetweenHoles);
double arDVerticalHolePosition[] = {
	dHolesFromEdge,
	dHolesFromEdge + dBetweenHoles
};
double dHoleRadius = U(2);

PropString sArticleNumber(0, "", T("|Articlenumber|"));

PropString sPlateMaterial(1, "Steel", T("|Material|"));

PropString sLabel(2, "Nibbo", T("|Label|"));

//Sides
String arSSide[] = {T("|Left side|"), T("|Right side|"), T("|Both sides|")};
PropString sSide(3, arSSide, T("|Apply ridge plate on|"),2);

//Display
Display dp(-1);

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

//Check if there are beams selected
if( _Beam.length() < 2 ){
	eraseInstance();
	return;
}

int nSide = arSSide.find(sSide,2);
int arNSide[0];
if( nSide != 1 ){
	arNSide.append(1);
}
if( nSide != 0 ){
	arNSide.append(-1);
}

//Selected beams
Beam bm1 = _Beam[0];
Beam bm2 = _Beam[1];
if( _YW.dotProduct( bm2.ptCen() - bm1.ptCen()) < 0 ){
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
Line lnBm1(bm1.ptCen() - vzBm1 * (.5 * bm1.dD(vzBm1) - dNibboFromEdge) + vzW * dHNibbo, vxBm1);
Plane pnBm2(bm2.ptCen() - vzBm2 * (.5 * bm2.dD(vzBm2) - dNibboFromEdge) + vzW * dHNibbo, vzBm2);
_Pt0 = lnBm1.intersect(pnBm2, 0);

//CoordSys World
CoordSys csWorld(_Pt0, vxW, vyW, vzW);

//Create plNibbo
Point3d ptTopMiddle = _Pt0;
Point3d ptTopLeft = ptTopMiddle - vxW * dWNibbo - vzW * dWNibbo * tan(dAngleNibbo);
Point3d ptBottomLeft = ptTopLeft - vzW * dHNibbo;
Point3d ptBottomMiddle = ptTopMiddle - vzW * dHNibbo;
Point3d ptTopRight = ptTopMiddle + vxW * dWNibbo - vzW * dWNibbo * tan(dAngleNibbo);
Point3d ptBottomRight = ptTopRight - vzW * dHNibbo;

//pline describing the outline of the nibbo
PLine plNibbo(vyW);
plNibbo.addVertex(ptTopMiddle);
plNibbo.addVertex(ptTopLeft);
plNibbo.addVertex(ptBottomLeft);
plNibbo.addVertex(ptBottomMiddle);
plNibbo.addVertex(ptBottomRight);
plNibbo.addVertex(ptTopRight);
plNibbo.close();

//Nibbo as plane profile
PlaneProfile ppNibbo(plNibbo);

//Subtract holes
for( int i=0;i<arDHorizontalHolePosition.length();i++ ){
	double dHorizontalHolePosition = arDHorizontalHolePosition[i];
	for( int j=0;j<arDVerticalHolePosition.length();j++ ){
		double dVerticalHolePosition = arDVerticalHolePosition[j];
	
		Point3d ptHole = _Pt0 - vxW * dHorizontalHolePosition - vzW * (abs(dHorizontalHolePosition) * tan(dAngleNibbo) + dVerticalHolePosition);
				
		PLine plHole(vyW);
		plHole.createCircle(ptHole, vyW, dHoleRadius);
		ppNibbo.joinRing(plHole, TRUE);
	}
}

double dTransform = .5 * bm1.dD(vyW);
Entity arCreatedEntity[0];
Sheet shMainEntity;
for( int i=0;i<arNSide.length();i++ ){
	int nSide = arNSide[i];
	
	PlaneProfile ppThisNibbo(CoordSys(_Pt0, -vxW, vzW, vyW));
	ppThisNibbo = ppNibbo;
	ppThisNibbo.transformBy(vyW * nSide * dTransform);
	
	Sheet sh;
	sh.dbCreate(ppThisNibbo, dTNibbo, nSide);
	sh.setColor(40);
	sh.setMaterial(sPlateMaterial);
	sh.setLabel(sLabel);
//	sh.setSubLabel(sPriceLevel);
	sh.setSubLabel2(sShopdrawInformation);
	sh.assignToElementGroup(bm1.element(), TRUE, 0, 'Z');
	_Map.appendEntity("CreatedEntity", sh);
	
	arCreatedEntity.append(sh);
	
//	//Create a temporary sheet
//	Sheet sh;
//	sh.dbCreate(ppThisNibbo, dTNibbo, nSide);
//	//Find a body	
//	Body bdNibbo = sh.realBody();
//	dp.draw(bdNibbo);
	
	if( i==0 )
		shMainEntity = sh;

//	sh.dbErase();
}	

String sDescription = "Nibbo Steelplate";
sDescription.makeUpper();
Map itemMapFixing= Map();
itemMapFixing.setString("DESCRIPTION", sDescription );
itemMapFixing.setString("POSNUM", _ThisInst.posnum());
itemMapFixing.setString("LENGTH", "");
itemMapFixing.setString("WIDTH", "");
itemMapFixing.setString("THICKNESS","");
itemMapFixing.setString("DIAMETER","");
itemMapFixing.setString("QUANTITY",arNSide.length()); 
itemMapFixing.setString("MATERIAL","");
itemMapFixing.setString("ARTICLENUMBER",sArticleNumber);
ElemItem itemFixing(1, "NIBBO", _Pt0, el.vecZ(), itemMapFixing);
itemFixing.setShow(_kNo);
el.addTool(itemFixing);


//Link to subassembly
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

eraseInstance();
/*



GenBeam arAlreadyLinkedGenBeam[0];
Entity arAlreadyLinkedEntity[0];

TslInst tslSubAssemblyBm1 = bm1.subAssembly();
if( tslSubAssemblyBm1.bIsValid() ){
	arAlreadyLinkedGenBeam.append(tslSubAssemblyBm1.genBeam());
	arAlreadyLinkedEntity.append(tslSubAssemblyBm1.entity());
	tslSubAssemblyBm1.dbErase();
}
TslInst tslSubAssemblyBm2 = bm2.subAssembly();
if( tslSubAssemblyBm2.bIsValid() && (tslSubAssemblyBm2.handle() != tslSubAssemblyBm1.handle()) ){
	arAlreadyLinkedGenBeam.append(tslSubAssemblyBm2.genBeam());
	arAlreadyLinkedEntity.append(tslSubAssemblyBm2.entity());
	tslSubAssemblyBm2 .dbErase();
}

TslInst tslSubAssembly;
String strScriptName = "Byggma-SubAssembly"; // name of the script
Vector3d vecUcsX(vxW);
Vector3d vecUcsY(vzW);
Beam lstBeams[2];
lstBeams[0] = bm1;
lstBeams[1] = bm2;
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

tslSubAssembly.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
tslSubAssembly.setPtOrg(_Pt0);

//Add those plates to the sub assembly tsl
int bEntityAlreadyPartOfSubAssembly = FALSE;
Map mapSubAssembly;
for( int i=0;i<arAlreadyLinkedGenBeam.length();i++ ){
	GenBeam gBm = arAlreadyLinkedGenBeam[i];
	if( !gBm.bIsValid() || gBm.handle() == bm1.handle() || gBm.handle() == bm2.handle() )continue;
	mapSubAssembly.appendEntity("LinkedEntity", gBm);
}
for( int i=0;i<arAlreadyLinkedEntity.length();i++ ){
	Entity ent = arAlreadyLinkedEntity[i];
	if( !ent.bIsValid() )continue;
	if( ent.handle() == _ThisInst.handle() ){
		bEntityAlreadyPartOfSubAssembly = TRUE;
	}
	mapSubAssembly.appendEntity("LinkedEntity", ent);
}

if( !bEntityAlreadyPartOfSubAssembly ){
	mapSubAssembly.appendEntity("LinkedEntity", _ThisInst);
}

tslSubAssembly.setMap(mapSubAssembly);
tslSubAssembly.transformBy(_XW*0);

setCompareKey(sArticleNumber);



#End
#BeginThumbnail






#End
