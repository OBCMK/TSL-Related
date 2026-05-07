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
Unit (1,"mm");
double dEps = U(0.1);

String arSType[] = {T("Blik"), T("Lus")};
int arNType[] = {0,1};
PropString sTypeLeft(0, arSType, T("Hijsvoorziening links"));
int nTypeLeft = arNType[arSType.find(sTypeLeft,1)];
PropString sTypeRight(1, arSType, T("Hijsvoorziening rechts"));
int nTypeRight = arNType[arSType.find(sTypeRight,1)];

double arDMass[] = {U(15.0), U(25.0)};//kg/m^2
String arSWithDoor[] = {T("Zonder deur"), T("Met deur")};
PropString sWithDoor(2,arSWithDoor, T("Deurkozijn"),1);
double dWeightDoor = arDMass[arSWithDoor.find(sWithDoor,1)];
String arSWithGlass[] = {T("Zonder glas"), T("Met glas")};
PropString sWithGlass(3,arSWithGlass, T("Raamkozijn"),1);
double dWeightWindow = arDMass[arSWithGlass.find(sWithGlass,1)];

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
	_Element.append(getElement(T("Selecteer een element")));
	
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
		
	Body bd(gBm.realBody());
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

ptLeft.vis(2);
ptRight.vis(3);

int arNBmType[] = {
	_kStud,
	_kSFStudLeft,
	_kSFStudRight,
	_kKingStud,
	_kSFSupportingBeam
};

double dMinLeft;
double dMinRight;
int bMinSet = FALSE;
Beam bmMinLeft;
Beam bmMinRight;
Beam arBm[] = el.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	if( arNBmType.find(bm.type()) == -1 )continue;
	
	double dDistLeft = abs( el.vecX().dotProduct(bm.ptCen() - ptLeft) );
	double dDistRight = abs( el.vecX().dotProduct(bm.ptCen() - ptRight) );
	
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

Point3d ptStrapLeft = bmMinLeft.ptRef() + bmMinLeft.vecX() * bmMinLeft.dLMax();
if( el.vecY().dotProduct(bmMinLeft.vecX()) < 0 ){
	ptStrapLeft = bmMinLeft.ptRef() + bmMinLeft.vecX() * bmMinLeft.dLMin();
}
Point3d ptStrapRight = bmMinRight.ptRef() + bmMinRight.vecX() * bmMinRight.dLMax();
if( el.vecY().dotProduct(bmMinRight.vecX()) < 0 ){
	ptStrapRight = bmMinRight.ptRef() + bmMinRight.vecX() * bmMinRight.dLMin();
}

ptStrapLeft.vis(2);
ptStrapRight.vis(2);

Point3d arPtStrap[] = {ptStrapLeft, ptStrapRight};
int arNStrapType[] = {nTypeLeft, nTypeRight};

double dStrapHeight = U(200);
double dStrapWidth = U(50);
double dStrapThickness = U(8);

for( int i=0;i<arPtStrap.length();i++ ){
	Point3d pt = arPtStrap[i];
	int nType = arNStrapType[i];
	
	if( nType == 0 ){//blik
		Body bd(pt, el.vecY(), el.vecX(), el.vecZ(), dStrapHeight, dStrapWidth, dStrapThickness, 0.75, 0, 0);
		Drill drill(pt + el.vecY() * 0.75 * dStrapHeight + el.vecZ() * 0.5 * dStrapThickness,pt + el.vecY() * 0.75 * dStrapHeight - el.vecZ() * 0.5 * dStrapThickness,0.25 * dStrapWidth);
		bd.addTool(drill);
		dp.draw(bd); 
	}
	else{//lus
		PLine pl(el.vecZ());
		Point3d ptA = pt - el.vecX() * dStrapWidth;
		Point3d ptB = ptA + el.vecY() * 0.5 * dStrapHeight;
		Point3d ptC = ptB + el.vecX() * 2 * dStrapWidth;
		Point3d ptD = ptC - el.vecY() * 0.5 * dStrapHeight;
		
		pl.addVertex(ptA);
		pl.addVertex(ptB);
		pl.addVertex(ptC, -1);
		pl.addVertex(ptD);
		pl.close(-1);
		
		dp.draw(pl);
	}
}

#End
#BeginThumbnail

#End
