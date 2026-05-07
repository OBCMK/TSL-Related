#Version 7
#BeginDescription





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
String arBmInvalidBeamCodes[] = {
	"REPLACE THIS WITH A BEAMCODE THAT CANNOT HAVE A STRAP",
	"EXTEND THE LIST OF YOU LIKE",
	"A"
};


Unit (1,"mm");
double dEps = U(0.1);

double arDMass[] = {U(15.0), U(25.0)};//kg/m^2
String arSWithDoor[] = {T("Med dörr"), T("Utan dörr")};
PropString sWithDoor(0,arSWithDoor, T("Door"),1);
double dWeightDoor = arDMass[arSWithDoor.find(sWithDoor,1)];
String arSWithGlass[] = {T("Med glas"), T("Utan glas")};
PropString sWithGlass(1,arSWithGlass, T("Window"),1);
double dWeightWindow = arDMass[arSWithGlass.find(sWithGlass,1)];

PropDouble dOffSet(0, U(80), T("Avstånd mellan borrhål"));
PropDouble dDiam(1, U(16), T("Håldiameter"));

double dSpecificMassZone00 = 500; //kg/m3
double dSpecificMassZone01 = 500; //kg/m3
double dSpecificMassZone02 = 500; //kg/m3
double dSpecificMassZone03 = 500; //kg/m3
double dSpecificMassZone04 = 500; //kg/m3
double dSpecificMassZone05 = 500; //kg/m3
double dSpecificMassZone06 = 500; //kg/m3
double dSpecificMassZone07 = 500; //kg/m3
double dSpecificMassZone08 = 500; //kg/m3
double dSpecificMassZone09 = 500; //kg/m3
double dSpecificMassZone10 = 500; //kg/m3

Body arBody[0];				int arNZoneIndex[0];
arBody.append(Body());		arNZoneIndex.append(0);
arBody.append(Body());		arNZoneIndex.append(1);
arBody.append(Body());		arNZoneIndex.append(2);	
arBody.append(Body());		arNZoneIndex.append(3);
arBody.append(Body());		arNZoneIndex.append(4);
arBody.append(Body());		arNZoneIndex.append(5);
arBody.append(Body());		arNZoneIndex.append(-1);
arBody.append(Body());		arNZoneIndex.append(-2);
arBody.append(Body());		arNZoneIndex.append(-3);
arBody.append(Body());		arNZoneIndex.append(-4);
arBody.append(Body());		arNZoneIndex.append(-5);

double arDSpecificMass[0];						double arDVolume[0];
arDSpecificMass.append(dSpecificMassZone00);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone01);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone02);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone03);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone04);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone05);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone06);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone07);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone08);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone09);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone10);		arDVolume.append(0);

//Insert
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	showDialog();
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

Display dp(-1);
dp.textHeight(U(5));

Element el = _Element[0];
assignToElementGroup(el, TRUE, -5, 'I');

GenBeam arGBm[] = el.genBeam();
	
Point3d ptCentroid;
double dWeight = 0;

for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	int nThisIndex = arNZoneIndex.find(gBm.myZoneIndex());
	if( nThisIndex == -1 )return;
		
	Body bd(gBm.envelopeBody());
	arDVolume[nThisIndex] = arDVolume[nThisIndex] + bd.volume();
	
	if( i==0 ){
		arBody[nThisIndex] = bd;
	}
	else{
		arBody[nThisIndex].addPart(bd);
	}
}

//Calculate centroid points of zones
Point3d arPtCentroid[0];
double arDWeight[0];
for( int i=0;i<arDVolume.length();i++ ){
	if( arDVolume[i] == 0 )continue;
		
	arPtCentroid.append(arBody[i].ptCen());
		
	arDVolume[i] = arDVolume[i]/1000000000;
	arDWeight.append(arDVolume[i] * arDSpecificMass[i]);
}
//Calculate centroid points of openings
Opening arOp[] = el.opening();
for( int i=0;i<arOp.length();i++ ){
	Opening op = arOp[i];
	double dWOpening = 0;
	if( op.openingType() == _kDoor ){
		dWOpening = dWeightDoor;
	}
	else if( op.openingType() == _kWindow ){
		dWOpening = dWeightWindow;
	}
	if( dWOpening == 0 )continue;
	
	Body bd(op.plShape(),el.vecZ());	
	Point3d ptCentroidOpening = bd.ptCen();
	arPtCentroid.append(ptCentroidOpening);
	
	//Area
	double dArea = bd.volume()/1000000;//Able to use volume because thickness is 1
	double dWeightOpening = dArea * dWOpening;
	arDWeight.append(dWeightOpening);
}
//Calculate THE centroid pointof the element
for( int i=0;i<arPtCentroid.length();i++ ){
	if( dWeight == 0 ){
		ptCentroid = arPtCentroid[i];
		dWeight = arDWeight[i];
	}
	else{
		Vector3d vec(ptCentroid - arPtCentroid[i]);
		double dFraction =  1 - 1/(dWeight/arDWeight[i] +1);
			
		ptCentroid = arPtCentroid[i] + vec * dFraction;
		dWeight = dWeight + arDWeight[i];
	}		
}

_Pt0 = ptCentroid;


PLine plWall = el.plOutlineWall();
Plane pnEl( el.ptOrg() - el.vecZ() * 0.5 * el.zone(0).dH(), el.vecZ() );
Point3d arPtEl[] = plWall.intersectPoints(pnEl);

Line lnSort(el.ptOrg(), el.vecX());
arPtEl = lnSort.orderPoints(arPtEl);

if( arPtEl.length() == 0 )return;
Point3d ptMax = arPtEl[arPtEl.length() - 1];
Point3d ptMin = arPtEl[0];

Point3d ptLeft = ptMin + el.vecX() * 0.5 * el.vecX().dotProduct(ptCentroid - ptMin);
Point3d ptRight = ptMax + el.vecX() * 0.5 * el.vecX().dotProduct(ptCentroid - ptMax);

if( _PtG.length() != 2 ){
	_PtG.setLength(0);
	_PtG.append(ptLeft);
	_PtG.append(ptRight);
}
if( (Vector3d(_PtG[1] - _PtG[0])).length() < dEps ){
	_PtG.setLength(0);
	_PtG.append(ptLeft);
	_PtG.append(ptRight);
}

ptLeft.vis(2);
ptRight.vis(3);

//int arNBmType[] = {
//	_kStud,
//	_kSFStudLeft,
//	_kSFStudRight,
//	_kKingStud,
//	_kSFSupportingBeam
//};

int arNTypeTopPlate[] = {
	_kSFTopPlate,
	_kTopPlate,
	_kSFAngledTPLeft,
	_kSFAngledTPRight
};

double dMinLeft;
double dMinRight;
int bMinSet = FALSE;
Beam bmMinLeft;
Beam bmMinRight;
Beam arBm[] = el.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( arBmInvalidBeamCodes.find(bm.name("beamcode").token(0)) != -1 )continue;
	if( !bm.vecX().isParallelTo(el.vecY()) || bm.solidLength() < U(1500) )continue;
	
	Beam arBmTConnection[] = bm.filterBeamsTConnection(arBm, 0, TRUE);
	int bHasTConnectionWithTopPlate = FALSE;
	
	for( int j=0;j<arBmTConnection.length();j++ ){
		Beam bmT = arBmTConnection[j];
		
		if( arNTypeTopPlate.find(bmT.type()) != -1 ){
			bHasTConnectionWithTopPlate = TRUE;
			break;
		}
	}
	
	if( !bHasTConnectionWithTopPlate )continue;
	
	double dDistLeft = abs( el.vecX().dotProduct(bm.ptCen() - _PtG[0]) );
	double dDistRight = abs( el.vecX().dotProduct(bm.ptCen() - _PtG[1]) );
	
	if( !bMinSet ){
		bMinSet = TRUE;
		
		dMinLeft = dDistLeft;
		dMinRight = dDistRight;
		bmMinLeft = bm;
		bmMinRight = bm;
	}
	else{
		if( (dMinLeft - dDistLeft) > dEps ){
			dMinLeft = dDistLeft;
			bmMinLeft = bm;
		}
		
		if( (dMinRight - dDistRight) > dEps ){
			dMinRight = dDistRight;
			bmMinRight = bm;
		}
	}
}

Beam arBmStud[] = {bmMinLeft, bmMinRight};

_PtG[0] = bmMinLeft.ptRef() + bmMinLeft.vecX() * bmMinLeft.dLMax();
if( el.vecY().dotProduct(bmMinLeft.vecX()) < 0 ){
	_PtG[0] = bmMinLeft.ptRef() + bmMinLeft.vecX() * bmMinLeft.dLMin();
}
_PtG[1] = bmMinRight.ptRef() + bmMinRight.vecX() * bmMinRight.dLMax();
if( el.vecY().dotProduct(bmMinRight.vecX()) < 0 ){
	_PtG[1] = bmMinRight.ptRef() + bmMinRight.vecX() * bmMinRight.dLMin();
}

_PtG[0].vis(2);
_PtG[1].vis(2);

double dStrapHeight = U(200);
double dStrapWidth = U(50);
double dStrapThickness = U(8);

for( int i=0;i<_PtG.length();i++ ){
//	Body bd(_PtG[i], el.vecY(), el.vecX(), el.vecZ(), dStrapHeight, dStrapWidth, dStrapThickness, 0.75, 0, 0);
//	Drill drill(_PtG[i] + el.vecY() * 0.75 * dStrapHeight + el.vecZ() * 0.5 * dStrapThickness,_PtG[i] + el.vecY() * 0.75 * dStrapHeight - el.vecZ() * 0.5 * dStrapThickness,0.25 * dStrapWidth);
//	bd.addTool(drill);
//	dp.draw(bd);
	
	Beam bm = arBmStud[i];
	double dBmW = bm.dD(el.vecX());
//	Drill drillStud( _PtG[i] - el.vecY() * dOffSet - el.vecX() * 0.51 * dBmW, _PtG[i] - el.vecY() * dOffSet + el.vecX() * 0.51 * dBmW, 0.5 * dDiam);
	Drill drillStud( _PtG[i] - el.vecY() * dOffSet - el.vecX() * dOffSet, _PtG[i] - el.vecY() * dOffSet + el.vecX() * dOffSet, 0.5 * dDiam);
	Body bdDrillStud = drillStud.cuttingBody();
	Point3d arPtStudCen[0];
	Point3d ptStudCen;
	for( int j=0;j<arBm.length();j++ ){
		Beam bm=arBm[j];
		if( bdDrillStud.hasIntersection(bm.envelopeBody()) ){
			ptStudCen += bm.ptCen();
			if( arPtStudCen.length() == 0 ){
				ptStudCen = bm.ptCen();
			}
			arPtStudCen.append(bm.ptCen());
		}
	}
	if( arPtStudCen.length() > 1 ){
		Point3d p = ptStudCen/arPtStudCen.length();
		p.vis();
		_PtG[i] += el.vecX() * el.vecX().dotProduct(ptStudCen/arPtStudCen.length() - _PtG[i]);
		drillStud = Drill( _PtG[i] - el.vecY() * dOffSet - el.vecX() * dOffSet, _PtG[i] - el.vecY() * dOffSet + el.vecX() * dOffSet, 0.5 * dDiam);
	}
	
	int nNrOfStudsDrilled = drillStud.addMeToGenBeamsIntersect(arBm);
	//bm.addTool(drillStud);
	
	Drill drillLeft( _PtG[i] - el.vecX() * dOffSet- el.vecY() * U(1), _PtG[i] - el.vecX() * dOffSet + el.vecY() * U(150), 0.5 * dDiam);
	int nNrOfDrillsLeft = drillLeft.addMeToGenBeamsIntersect(arBm);
	
	Drill drillRight( _PtG[i] + el.vecX() * dOffSet- el.vecY() * U(1), _PtG[i] + el.vecX() * dOffSet + el.vecY() * U(150), 0.5 * dDiam);
	int nNrOfDrillsRight = drillRight.addMeToGenBeamsIntersect(arBm);
	
	PLine pl(el.vecZ());
	Point3d pt01 = _PtG[i] + (el.vecY() - el.vecX()) * dOffSet;
	Point3d pt02 = _PtG[i] - el.vecX() * dOffSet;
	Point3d pt03 = _PtG[i] + el.vecX() * dOffSet;
	Point3d pt04 = _PtG[i] + (el.vecY() + el.vecX()) * dOffSet;
	pl.addVertex(pt01);
	pl.addVertex(pt02);
	pl.addVertex(pt03, 1);
	pl.addVertex(pt04);
	pl.close(1);
	dp.draw(pl);
}





#End
#BeginThumbnail





#End
