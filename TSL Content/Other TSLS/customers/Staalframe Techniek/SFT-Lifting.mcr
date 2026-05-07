#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
06.07.2010  -  version 1.0











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Inserts lifting.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// Relies on HSB-Weight
/// </remark>

/// <version  value="1.00" date="06.07.2010"></version>

/// <history>
/// AS - 1.00 - 06.07.2010	- Pilot version
/// </history>

Unit (1,"mm");
double dEps = U(0.1);

int executeMode = 0; // 0 = default, 1 = insert/recalc, 2 = find closest lifting beam

String arSTrigger[] = {
	T("|Recalculate|")
};
for( int i=0;i<arSTrigger.length();i++ )
	addRecalcTrigger(_kContext, arSTrigger[i] );

// set props from execute key
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);


//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	showDialogOnce("_Default");
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	String strScriptName = "SFT-Lifting"; // name of the script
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
	mapTsl.setInt("ExecuteMode", 1);// 1 == recalc
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
		
		TslInst arTsl[] = el.tslInst();
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl = arTsl[i];
			if( tsl.scriptName() == strScriptName )
				tsl.dbErase();
		}
	
		lstElements[0] = el;
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", true);
	}
}

if( _Map.hasInt("ExecuteMode") ){
	executeMode = _Map.getInt("ExecuteMode");
	_Map.removeAt("ExecuteMode", true);
}

if( _bOnElementConstructed )
	executeMode = 1;

// recalculate
if( _kExecuteKey == arSTrigger[0] )
	executeMode = 1;

if( _kNameLastChangedProp == "_PtG0" || _kNameLastChangedProp == "_PtG1" )
	executeMode = 2;

if( _Element.length() == 0 ){eraseInstance(); return;}

Display dpLifting(1);
dpLifting.textHeight(U(50));
Display dpMass(3);
dpMass.textHeight(U(50));

ElementWallSF el = (ElementWallSF)_Element[0];
assignToElementGroup(el, TRUE, -5, 'I');

CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

int bWeightTslFound = false;
double dWeight;
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == "SFT-Weight" ){
		_Pt0 = tsl.ptOrg();
		bWeightTslFound = true;
		dWeight = tsl.propDouble(T("|Weight|"));
		break;
	}
}
if( !bWeightTslFound ){
	reportNotice(TN("|Please insert SFT-Weight first!|"));
	return;
}

PLine plWall = el.plOutlineWall();
Plane pnEl( el.ptOrg() - el.vecZ() * 0.5 * el.zone(0).dH(), el.vecZ() );
Point3d arPtEl[] = plWall.intersectPoints(pnEl);

Line lnElX(el.ptOrg(), vxEl);
arPtEl = lnElX.orderPoints(arPtEl);

if( arPtEl.length() == 0 )return;
Point3d ptMax = arPtEl[arPtEl.length() - 1];
Point3d ptMin = arPtEl[0];

Point3d ptLeft = ptMin + el.vecX() * 0.5 * el.vecX().dotProduct(_Pt0 - ptMin);
Point3d ptRight = ptMax + el.vecX() * 0.5 * el.vecX().dotProduct(_Pt0 - ptMax);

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

GenBeam arGBm[] = el.genBeam();

int arNTypeTopPlate[] = {
	_kSFTopPlate,
	_kTopPlate,
	_kSFAngledTPLeft,
	_kSFAngledTPRight
};

Beam arBm[] = el.beam();
Beam arBmLifting[0];
Beam arBmPlates[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( arNTypeTopPlate.find(bm.type()) != -1 ){
		arBmPlates.append(bm);
		arBmLifting.append(bm.filterBeamsCapsuleIntersect(arBm));
	}
}

Beam bmLiftingLeft;
Beam bmLiftingRight;

if( _Map.hasEntity("BmLeft") ){
	Entity ent = _Map.getEntity("BmLeft");
	bmLiftingLeft = (Beam)ent;
}
if( _Map.hasEntity("BmRight") ){
	Entity ent = _Map.getEntity("BmRight");
	bmLiftingRight = (Beam)ent;
}

Beam arBmVert[] = vxEl.filterBeamsPerpendicularSort(arBmLifting);

if( executeMode == 1 ){
	if( arBmVert.length() > 3 ){
		bmLiftingLeft = arBmVert[1];
		bmLiftingRight = arBmVert[arBmVert.length() - 2];
		_Map.setEntity("BmLeft", bmLiftingLeft);
		_Map.setEntity("BmRight", bmLiftingRight);
	}
}
else if( executeMode == 2 ){
	double dMinDist0 = U(9999999);
	double dMinDist1 = U(9999999);
	for( int i=0;i<arBmVert.length();i++ ){
		Beam bm = arBmVert[i];
		double dDist0 = abs(vxEl.dotProduct(bm.ptCen() - _PtG[0]));
		if( dDist0 < dMinDist0 ){
			bmLiftingLeft = bm;
			dMinDist0 = dDist0;
		}
		double dDist1 = abs(vxEl.dotProduct(bm.ptCen() - _PtG[1]));
		if( dDist1 < dMinDist1 ){
			bmLiftingRight = bm;
			dMinDist1 = dDist1;
		}
	}
	_Map.setEntity("BmLeft", bmLiftingLeft);
	_Map.setEntity("BmRight", bmLiftingRight);
}

if( bmLiftingLeft.bIsValid() ){
	Beam arBmT[] = bmLiftingLeft.filterBeamsHalfLineIntersectSort(arBmPlates, bmLiftingLeft.ptCen(), vyEl);
	Beam bmT;
	if( arBmT.length() > 0 ){
		bmT = arBmT[0];
		Point3d ptLiftingLeft = Line(bmLiftingLeft.ptCen(), vyEl).intersect(Plane(bmT.ptCen(), bmT.vecD(vyEl)),0);
		ptLiftingLeft.vis();
		
		if( executeMode == 1 || executeMode == 2 )
			_PtG[0] = ptLiftingLeft;		
	}
	else{
		reportMessage(TN("|No connecting topplate for left lifting stud found!|"));
	}
}
else{
	reportMessage(TN("|No left lifting stud found!|"));
}

if( bmLiftingRight.bIsValid() ){
	Beam arBmT[] = bmLiftingRight.filterBeamsHalfLineIntersectSort(arBmPlates, bmLiftingRight.ptCen(), vyEl);
	Beam bmT;
	if( arBmT.length() > 0 ){
		bmT = arBmT[0];
		Point3d ptLiftingRight = Line(bmLiftingRight.ptCen(), vyEl).intersect(Plane(bmT.ptCen(), bmT.vecD(vyEl)),0);
		ptLiftingRight.vis();
		
		if( executeMode == 1 || executeMode == 2 )
			_PtG[1] = ptLiftingRight;		
	}
	else{
		reportMessage(TN("|No connecting topplate for right lifting stud found!|"));
	}
}
else{
	reportMessage(TN("|No right lifting stud found!|"));
}

double dLengthBetweenLifting = abs(vxEl.dotProduct(_PtG[1] - _PtG[0]));
double dLengthToLeft = abs(vxEl.dotProduct(_Pt0 - _PtG[0]));
double dLengthToRight = abs(vxEl.dotProduct(_PtG[1] - _Pt0));
double dFractionMassLeft = 1 - dLengthToLeft/dLengthBetweenLifting;
double dFractionMassRight = 1 - dLengthToRight/dLengthBetweenLifting;
double dMass = dWeight * 9.81;
double arDMass[] = {dMass * dFractionMassLeft, dMass * dFractionMassRight};
for( int i=0;i<_PtG.length();i++ ){
	Point3d pt = _PtG[i];
	double dThisMass = arDMass[i];
	
	PLine plLifting(vzEl);
	plLifting.addVertex(pt);
	plLifting.addVertex(pt + vyEl * U(100));
	plLifting.addVertex(pt + vyEl * U(80) - vxEl * U(15));
	plLifting.addVertex(pt + vyEl * U(100));
	plLifting.addVertex(pt + vyEl * U(80) + vxEl * U(15));
	
	dpLifting.draw(plLifting);
	String sThisMass;
	sThisMass.formatUnit(dThisMass, 2, 1);
	dpLifting.draw(dThisMass + " N", pt + vyEl * U(100), vxEl, vyEl, 0, 3);
}

PLine plMass(vzEl);
plMass.addVertex(_Pt0);
plMass.addVertex(_Pt0 - vyEl * U(100));
plMass.addVertex(_Pt0 - vyEl * U(80) - vxEl * U(15));
plMass.addVertex(_Pt0 - vyEl * U(100));
plMass.addVertex(_Pt0 - vyEl * U(80) + vxEl * U(15));

dpMass.draw(plMass);
String sMass;
sMass.formatUnit(dMass, 2, 1);
dpMass.draw(sMass + " N", _Pt0 - vyEl * U(100), vxEl, vyEl, 0, -3);

executeMode = 0;



#End
#BeginThumbnail












#End
