#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
06.07.2010  -  version 1.8


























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
/// Calculate weight of the element
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.08" date="06.07.2010"></version>

/// <history>
/// AS - 1.00 - 22.01.2009	- Pilot version
/// AS - 1.01 - 05.02.2009	- Add a material catalogue
/// AS - 1.02 - 13.02.2009	- If it is a beam the material is ignored
/// AS - 1.03 - 23.02.2009	- Add calculation of insulation
///							- Check if there is already a weight tsl attached
/// AS - 1.04 - 27.02.2009	- eraseInstance when _bOnElementDeleted == TRUE
///							- Added some materials
///							- Only update catalogue when weight is more than 0 kg
/// AS - 1.05 - 20.05.2009	- Showdialog, add property for thickness of density
/// AS - 1.06 - 07.12.2009	- Add materials
/// AS - 1.07 - 31.03.2010	- Reimplement subtract of ppBm from ppInsulation
/// AS - 1.08 - 06.07.2010	- Customize for SFT
/// </history>

double dEps = U(.1,"mm");

Map mapMaterialCatalogue;
Map mapMaterial;

//Default
mapMaterial.setDouble("Density", 500); //kg/m3
mapMaterialCatalogue.setMap("DEFAULT", mapMaterial);
mapMaterial = Map();

//OSB
mapMaterial.setDouble("Density", 600); //kg/m3
mapMaterialCatalogue.setMap("OSB", mapMaterial);
mapMaterial = Map();
//SPANO
mapMaterial.setDouble("Density", 700); //kg/m3
mapMaterialCatalogue.setMap("SPANO", mapMaterial);
mapMaterial = Map();
//INSULATION
mapMaterial.setDouble("Density", 28); //kg/m3
mapMaterialCatalogue.setMap("INSULATION", mapMaterial);
mapMaterial = Map();
//Isover 200
mapMaterial.setDouble("Density", 12); //kg/m3
mapMaterialCatalogue.setMap("ISOVER SYSTEMROLL 200", mapMaterial);
mapMaterial = Map();
//Isover 400
mapMaterial.setDouble("Density", 15); //kg/m3
mapMaterialCatalogue.setMap("ISOVER SYSTEMROLL 400", mapMaterial);
mapMaterial = Map();
//FERMACELL
mapMaterial.setDouble("Density", 1240); //kg/m3
mapMaterialCatalogue.setMap("FERMACELL", mapMaterial);
mapMaterial = Map();
//RIGIDUR H
mapMaterial.setDouble("Density", 1240); //kg/m3
mapMaterialCatalogue.setMap("RIGIDUR H", mapMaterial);
mapMaterial = Map();
//BEAM
mapMaterial.setDouble("Density", 350); //kg/m3
mapMaterialCatalogue.setMap("TENGEL", mapMaterial);
mapMaterial = Map();
//BEAM
mapMaterial.setDouble("Density", 350); //kg/m3
mapMaterialCatalogue.setMap("PANLAT", mapMaterial);
mapMaterial = Map();
//BEAM
mapMaterial.setDouble("Density", 350); //kg/m3
mapMaterialCatalogue.setMap("GOOTPLANK", mapMaterial);
mapMaterial = Map();
//BEAM
mapMaterial.setDouble("Density", 7850); //kg/m3
mapMaterialCatalogue.setMap("BEAM", mapMaterial);
mapMaterial = Map();
/*
//SHEET ZONE 1
mapMaterial.setDouble("Density", 740); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 1", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 2
mapMaterial.setDouble("Density", 600); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 2", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 3
mapMaterial.setDouble("Density", 600); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 3", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 4
mapMaterial.setDouble("Density", 600); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 4", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 5
mapMaterial.setDouble("Density", 500); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 5", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 6
mapMaterial.setDouble("Density", 960); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 6", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 7
mapMaterial.setDouble("Density", 500); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 7", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 8
mapMaterial.setDouble("Density", 500); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 8", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 9
mapMaterial.setDouble("Density", 500); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 9", mapMaterial);
mapMaterial = Map();
//SHEET ZONE 10
mapMaterial.setDouble("Density", 28); //kg/m3
mapMaterialCatalogue.setMap("SHEET ZONE 10", mapMaterial);
mapMaterial = Map();
*/

//DOOR
mapMaterial.setDouble("Density", 31); //kg/m2
mapMaterialCatalogue.setMap("DOOR", mapMaterial);
mapMaterial = Map();
//WINDOW
mapMaterial.setDouble("Density", 31); //kg/m2
mapMaterialCatalogue.setMap("WINDOW", mapMaterial);
mapMaterial = Map();
//OPENING
mapMaterial.setDouble("Density", 31); //kg/m2
mapMaterialCatalogue.setMap("OPENING", mapMaterial);
mapMaterial = Map();

//Thickness insulation
PropDouble dThinknessInsulation(0 , U(0), T("|Thickness insulation|"));

//Readonly property
PropDouble dElementWeight(1, 0, T("|Weight|"));
dElementWeight.setReadOnly(TRUE);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Show dialog
	showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		String strScriptName = "SFT-Weight"; // name of the script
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
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element selectedEl = arSelectedElements[i];
		
			lstElements[0] = selectedEl;
			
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

//Number of elements
if( _Element.length() == 0 || _bOnElementDeleted ){
	eraseInstance();
	return;
}

//Element
Element el = _Element[0];

//Remove existing weight tsls for this element
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	
	if( tsl.handle() != _ThisInst.handle() && tsl.scriptName() == _ThisInst.scriptName() )
		tsl.dbErase();
}

//CoordSys of the element
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//CoordSys of zone 6 (ptZn06 is at the back of the element)
CoordSys csZn06 = el.zone(-1).coordSys();
Point3d ptZn06 = csZn06.ptOrg();

//Plane element Z
Plane pnElZ(ptEl, vzEl);

assignToElementGroup(el, true, -5, 'I');

GenBeam arGBm[] = el.genBeam();

PlaneProfile ppInsulation(csZn06);
ppInsulation.joinRing(el.plEnvelope(), _kAdd);
ppInsulation.shrink(U(5));

PlaneProfile ppBm(csZn06);

for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	//Is it a beam...?
	Beam bm = (Beam)gBm;
	int bIsBeam = bm.bIsValid();
	//is it a sheet...?
	Sheet sh = (Sheet)gBm;
	int bIsSheet = sh.bIsValid();
	//...no its 'SuperGenBeam'!
	
	//Zone index
	int nZoneIndex = gBm.myZoneIndex();
	
	//Material
	String sMaterial = gBm.material().makeUpper();
	if( bIsBeam ){
		sMaterial = "BEAM";	
		ppBm.unionWith(bm.envelopeBody(false, true).shadowProfile(pnElZ));
		
	}

	if( sMaterial == "" ){
		if( bIsBeam ){
			sMaterial = "BEAM";
		}
		else if( bIsSheet ){
			sMaterial = "SHEET ZONE " + nZoneIndex;
		}
		else{
			reportMessage(	TN("|Unknown genBeam found in element| ") + 
								gBm.element().code() + gBm.element().number() +
								T(" |with posnum| ") + gBm.posnum() );
		}
	}
	//Get the map for this material
	Map mapMaterial;
	if( mapMaterialCatalogue.hasMap(sMaterial) ){
		mapMaterial = mapMaterialCatalogue.getMap(sMaterial);
	}
	else{
		reportMessage(	TN("|Material | ") + sMaterial + T(" |not found in catalogue|!") + 
							T("|Default density used.|") );
		mapMaterial = mapMaterialCatalogue.getMap("Default");
	}
	//Density of this material
	double dDensity = mapMaterial.getDouble("Density");
	
	//Realbody
	Body bd(gBm.realBody());bd.vis();
	//Weight
	double dVolume = bd.volume()/1000000000;
	double dWeight = dVolume * dDensity;
	//Centroid point
	Point3d ptCentroid = bd.ptCen();
	
	//New centroid point and weight for this material
	if( mapMaterial.hasPoint3d("Centroid") ){
		Point3d ptExistingCentroid = mapMaterial.getPoint3d("Centroid");
		double dExistingWeight = mapMaterial.getDouble("Weight");
		
		//Transformation of centroid point
		Vector3d vec(ptCentroid - ptExistingCentroid);
		double dFraction =  1 - 1/(dWeight/dExistingWeight  +1);
		
		//Update point and weight
		ptCentroid = ptExistingCentroid  + vec * dFraction;
		dWeight += dExistingWeight;		
	}
	
	if( dWeight > 0 ){
		//Update material
		mapMaterial.setDouble("Weight", dWeight);
		mapMaterial.setPoint3d("Centroid", ptCentroid, _kAbsolute);
		
		//Update catalogue
		mapMaterialCatalogue.setMap(sMaterial, mapMaterial);
	}
}

ppInsulation.subtractProfile(ppBm);
ppInsulation.vis(1);

//Calculate centroid points of openings
Opening arOp[] = el.opening();
for( int i=0;i<arOp.length();i++ ){
	OpeningSF op = (OpeningSF)arOp[i];
	
	//Check if its a door
	String sOpeningType = op.type().token(0);
	if( sOpeningType == "" )
		sOpeningType = "OPENING";
	
	//Get the map for this material
	String sMaterial = sOpeningType.makeUpper();
	Map mapMaterial;
	if( mapMaterialCatalogue.hasMap(sMaterial) ){
		mapMaterial = mapMaterialCatalogue.getMap(sMaterial);
	}
	else{
		reportMessage(	TN("|Openingtype | ") + sMaterial + T(" |not found in catalogue|!") + 
							T("|Weight of a standard opening is used.|") );
		mapMaterial = mapMaterialCatalogue.getMap("OPENING");
	}
	//Density of this material
	double dDensity = mapMaterial.getDouble("Density");
	
	//Body
	Body bd(op.plShape(),vzEl);	
	//Centroid point
	Point3d ptCentroid = bd.ptCen();
	
	//Area
	double dArea = bd.volume()/1000000;//Able to use volume because thickness is 1
	//Weight
	double dWeight = dArea * dDensity;
	
	//Update insulation
	ppInsulation.subtractProfile(bd.shadowProfile(pnElZ));
	
	//New centroid point and weight for this material
	if( mapMaterial.hasPoint3d("Centroid") ){
		Point3d ptExistingCentroid = mapMaterial.getPoint3d("Centroid");
		double dExistingWeight = mapMaterial.getDouble("Weight");
		
		//Transformation of centroid point
		Vector3d vec(ptCentroid - ptExistingCentroid);
		double dFraction =  1 - 1/(dWeight/dExistingWeight  +1);
		
		//Update point and weight
		ptCentroid = ptExistingCentroid  + vec * dFraction;
		dWeight += dExistingWeight;		
	}
	
	//Update material
	mapMaterial.setDouble("Weight", dWeight);
	mapMaterial.setPoint3d("Centroid", ptCentroid, _kAbsolute);
	
	//Update catalogue
	mapMaterialCatalogue.setMap(sMaterial, mapMaterial);
}

//Insulation
//Get the map for this material
Map mapMaterialInsulation;
if( mapMaterialCatalogue.hasMap("INSULATION") ){
	mapMaterialInsulation = mapMaterialCatalogue.getMap("INSULATION");
}

//Create a temporary sheet
Sheet shInsulation;
shInsulation.dbCreate(ppInsulation, dThinknessInsulation, -1);
//Body
Body bdShInsulation = shInsulation.realBody();
bdShInsulation.vis(3);
//Density of this material
double dDensityInsulation = mapMaterialInsulation.getDouble("Density");

//Calculate weight and centroid
double dWeightInsulation = bdShInsulation.volume()/1000000000 * dDensityInsulation;
Point3d ptCentroidInsulation = bdShInsulation.ptCen();ptCentroidInsulation .vis(1);

//Delete sheet again
shInsulation.dbErase();

//Update material
mapMaterialInsulation.setDouble("Weight", dWeightInsulation);
mapMaterialInsulation.setPoint3d("Centroid", ptCentroidInsulation, _kAbsolute);

//Update catalogue
mapMaterialCatalogue.setMap("INSULATION", mapMaterialInsulation);

//Calculate THE centroid point of the element
Point3d ptCentroid;
double dWeight;
for( int i=0;i<mapMaterialCatalogue.length();i++ ){
	if( !mapMaterialCatalogue.hasMap(i) )continue;
	Map mapMaterial = mapMaterialCatalogue.getMap(i);
	
	if( mapMaterial.hasPoint3d("Centroid") ){
		Point3d ptExistingCentroid = mapMaterial.getPoint3d("Centroid");
		double dExistingWeight = mapMaterial.getDouble("Weight");
		
//		reportNotice(
//			"\n--------------------------\nMaterial:\t"+
//			mapMaterialCatalogue.keyAt(i)+
//			"\nWeight:\t"+dExistingWeight
//		);
		
		//Transformation of centroid point
		Vector3d vec(ptCentroid - ptExistingCentroid);
		double dFraction =  1 - 1/(dWeight/dExistingWeight  +1);
		
		//Update point and weight
		if( dWeight == 0 ){
			ptCentroid = ptExistingCentroid;
		}
		else{
			ptCentroid = ptExistingCentroid + vec * dFraction;
		}
		dWeight += dExistingWeight;
	}
}

_Pt0 = ptCentroid;

//Export weight to element
Map itemMap = Map();
itemMap.setDouble("WEIGHT",dWeight);
itemMap.setString("UNIT", "KG");
itemMap.setInt("VERSION", _ThisInst.version());
ElemItem elemItem(0, T("WEIGHT"), _Pt0, el.vecZ(), itemMap);
elemItem.setShow(_kNo);
el.addTool(elemItem);

itemMap.setPoint3d("CENTROID", _Pt0);
_Map = Map(itemMap);

dElementWeight.set(dWeight);

//visualize _Pt0
Display dp(-1);
dp.color(7);
double dHSymbol = U(100);
PLine plSymbol1(vzEl);
plSymbol1.addVertex(_Pt0 + vxEl * 0.5 * dHSymbol);
plSymbol1.addVertex(_Pt0 - vxEl * 0.5 * dHSymbol);
dp.draw( plSymbol1 );
PLine plSymbol2(vzEl);
plSymbol2.addVertex(_Pt0 + vyEl * 0.5 * dHSymbol);
plSymbol2.addVertex(_Pt0 - vyEl * 0.5 * dHSymbol);
dp.draw( plSymbol2 );
PLine plSymbol3(vzEl);
plSymbol3.addVertex(_Pt0);_Pt0.vis();
plSymbol3.addVertex(_Pt0 + vyEl * 0.25 * dHSymbol);
plSymbol3.addVertex(_Pt0 + vxEl * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol3.close();
dp.draw(plSymbol3);
PLine plSymbol4(vzEl);
plSymbol4.addVertex(_Pt0);_Pt0.vis();
plSymbol4.addVertex(_Pt0 - vyEl * 0.25 * dHSymbol);
plSymbol4.addVertex(_Pt0 - vxEl * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol4.close();
dp.draw(plSymbol4);
PLine plSymbol5(vzEl);
plSymbol5.addVertex(_Pt0);_Pt0.vis();
plSymbol5.addVertex(_Pt0 - vxEl * 0.25 * dHSymbol);
plSymbol5.addVertex(_Pt0 + vyEl * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol5.close();
PlaneProfile ppSymbol5(plSymbol5);
dp.draw(ppSymbol5, _kDrawFilled);
PLine plSymbol6(vzEl);
plSymbol6.addVertex(_Pt0);_Pt0.vis();
plSymbol6.addVertex(_Pt0 + vxEl * 0.25 * dHSymbol);
plSymbol6.addVertex(_Pt0 - vyEl * 0.25 * dHSymbol, 0.25 * dHSymbol, _kCWise);
plSymbol6.close();
PlaneProfile ppSymbol6(plSymbol6);
dp.draw(ppSymbol6, _kDrawFilled);
_Pt0.vis(2);












#End
#BeginThumbnail












#End
