#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
23.01.2010  -  version 1.01







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Add insulation to I joists
/// </summary>

/// <insert>
/// Select a beam and a position
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="23.01.2010"></version>

/// <history>
/// AS - 1.00 - 02.02.2009 - Pilot version
/// AS - 1.01 - 23.01.2010 -	Remove insert of subAssembly; create beam instead of sheet
/// </history>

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
PropDouble dOffset(0, U(0), T("|Offset along beam-axis|"));

//Alignment
double arDFlagX[] = {-1, 0, 1, 0};
String arSFlagX[] = {T("|Towards insertion point|"), T("|Centred|"), T("|Away from insertion point|"), T("|Full beam|")};
PropString sAlignmentX(0, arSFlagX, T("Alignment relative to beam-axis"),1);

PropDouble dLInsulation(1, U(500), T("|Length of insulation|"));
PropDouble dWInsulation(2, U(18), T("|Thickness of insulation|"));

PropString sMaterial(1, "18 mm Plywood", T("|Material|"));

PropString sLabel(2, "", T("|Label|"));

PropDouble dGapTopFlange(3, U(4), T("|Gap top-flange|"));
PropDouble dGapBottomFlange(4, U(0), T("|Gap bottom-flange|"));

//PriceLabel
String arSPriceLevel[] = {
	T("|Price level 1|"),
	T("|Price level 2|"),
	T("|Price level 3|"),
	T("|Price level 4|")
};
PropString sPriceLevel(3, arSPriceLevel, T("|Price level|"));

PropInt nColor(0, 1, T("|Color|"));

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
		
		String strScriptName = "Byggma-Insulation"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[1];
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
			
			lstBeams[0] = selectedBm;
			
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

int nAlignmentX = arSFlagX.find(sAlignmentX,2);
double dAlignmentX = arDFlagX[nAlignmentX];
int nSide = 2;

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

//CoordSys of beam
Point3d ptOrgBm = bm.ptCen();
Vector3d vxBm = bm.vecX();
if( vxBm.dotProduct(_ZW) < 0 ){
	vxBm = -bm.vecX();
}
Vector3d vzBm = bm.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//Shape of beam
PlaneProfile ppBm(CoordSys(ptOrgBm, vzBm, vxBm, vyBm));
ppBm = bm.realBody().shadowProfile(Plane(ptOrgBm, vyBm));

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

//Calculate insertion point
double dHInsulation = dWebHeight - dGapTopFlange - dGapBottomFlange;
//Insertion point for reinforcement plate
Point3d ptEntity = _Pt0 + vxBm * dOffset + vzBm * .5 * (dGapBottomFlange - dGapTopFlange);

double dWEntity = dWInsulation;
double dHEntity = dHInsulation;
double dLEntity = dLInsulation;
if( nAlignmentX == 3 ){
	ptEntity += vxBm * vxBm.dotProduct(bm.ptCen() - ptEntity);
	dLEntity = 2 * bm.solidLength();
}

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
	Point3d ptInsertEntity = ptEntity - vyBm * nSide * .5 * (dWEntity + dWebWidth);
		
	//Main shape of reinforcement plate
	Point3d ptA = ptInsertEntity - vzBm * .5 * dHEntity - vxBm * -(dAlignmentX-1) * .5 * dLEntity;
	Point3d ptB = ptA + vxBm * dLEntity;
	Point3d ptC = ptB + vzBm * dHEntity;
	Point3d ptD = ptC - vxBm * dLEntity;
	PLine plSh(ptA, ptB, ptC, ptD);
	plSh.close();
	PlaneProfile ppSh(CoordSys(ptInsertEntity, vzBm, vxBm, vyBm));
	ppSh.joinRing(plSh, _kAdd);
	
	//Subtract original beam shape
	int bSheetProfileModified = ppSh.intersectWith(ppBm);
	
	// get the pline
	PLine arPlSheet[] = ppSh.allRings();
	Body bd(arPlSheet[0], vyBm * dWEntity * -nSide,0);
	Beam bmNew;
	bmNew.dbCreate(bd, vxBm, vyBm, vzBm);
	
	//Create sheet
//	Sheet sh;
//	sh.dbCreate(ppSh, dWEntity);
	_Map.appendEntity("CreatedEntity", bmNew);
	bmNew.setMaterial(sMaterial);
	bmNew.setColor(nColor);
	bmNew.setLabel(sLabel);
	bmNew.setSubLabel(sPriceLevel);
	bmNew.setSubLabel2(sShopdrawInformation);

	bmNew.assignToElementGroup(bm.element(), TRUE, 0, 'Z');
	
	arCreatedEntity.append(bmNew);
}

//Subassembly
TslInst tslSubAssembly = bm.subAssembly();
if( tslSubAssembly.bIsValid() ){
	//Add those plates to the sub assembly tsl
	Map mapSubAssembly = tslSubAssembly.map();
	for( int i=0;i<arCreatedEntity.length();i++ ){
		mapSubAssembly.appendEntity("LinkedEntity", arCreatedEntity[i]);
	}
	tslSubAssembly.setMap(mapSubAssembly);
	tslSubAssembly.transformBy(_XW*0);
}

//Erase this tsl
eraseInstance();












#End
#BeginThumbnail


#End
