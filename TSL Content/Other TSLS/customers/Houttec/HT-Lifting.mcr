#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
12.04.2010  -  version 1.3












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Calculate weight of the element
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// Assigned to Info layer of zone 0: I0
/// </remark>

/// <version  value="1.03" date="12.04.2010"></version>

/// <history>
/// AS - 1.00 - 13.05.2009 	- Pilot version
/// AS - 1.01 - 20.05.2009 	- Change alignment of ropes
///							- Find ropes in adjacent elements and offset ropes if needed
/// AS - 1.02 - 07.12.2009	- Create line through centroid point
/// AS - 1.03 - 12.04.2010	- Left and right always on same height
/// </history>


Unit (1,"mm");
double dEps = U(0.1);

PropDouble dHeightAboveCentroid(0, U(100), T("|Height above centroid|"));
PropDouble dDistanceBetweenRopes(1, U(200), T("|Distance between ropes|"));

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sShowDimLines(0, arSYesNo, T("|Show dimension lines|"));
PropDouble dOffsetDim(2, U(100), T("|Offset dimension line|"));
PropString sDimStyle(1, _DimStyles, T("|Dimension style|"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	showDialogOnce("_Default");
	
	PrEntity ssE("\nSelect a set of elements",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}
	
	String strScriptName = "HT-Lifting"; // name of the script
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
	
	for( int e=0;e<_Element.length();e++ ){
		Element el = _Element[e];
	
		lstElements[0] = el;
	
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

if( _Element.length() == 0 ){eraseInstance(); return;}

//Show dimlines?
int bShowDimLines = arNYesNo[arSYesNo.find(sShowDimLines,0)];

Display dp(-1);
dp.dimStyle(sDimStyle);

Element el = _Element[0];
assignToElementGroup(el, TRUE, 0, 'I');

int bIsFirstRun = TRUE;
if( _Map.hasInt("FirstRun") )
	bIsFirstRun = _Map.getInt("FirstRun");

CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();



Beam arBm[] = el.beam();
Beam arBmVert[] = vxEl.filterBeamsPerpendicularSort(arBm);

int bWeightTslFound = FALSE;
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	String sScriptName = tsl.scriptName();
	if( sScriptName == "HSB-Weight" ){
		_Pt0 = tsl.ptOrg();
		bWeightTslFound = TRUE;
	}
	if( sScriptName == "HT-Lifting" && tsl.handle() != _ThisInst.handle() )
		tsl.dbErase();
}
if( !bWeightTslFound ){
	reportNotice(TN("|Please insert HSB-Weight first!|"));
	return;
}

//Element height
double dElH = el.zone(0).dH();

//Envelope
PLine plEl = el.plEnvelope();
Point3d arPtEl[] = plEl.vertexPoints(TRUE);

//Order and project points
//Line elementX and Y
Line lnElX(_Pt0, vxEl);
Line lnElY(_Pt0, vyEl);
arPtEl = lnElX.projectPoints(arPtEl);
arPtEl = lnElX.orderPoints(arPtEl);

//Extremes in elementX direction
if( arPtEl.length() == 0 )return;
Point3d ptMax = arPtEl[arPtEl.length() - 1];
Point3d ptMin = arPtEl[0];

//Insertion points
Point3d ptLeft = ptMin + vyEl * dHeightAboveCentroid;
Point3d ptRight = ptMax + vyEl * dHeightAboveCentroid;
ptLeft.vis(2);
ptRight.vis(3);

Group grpFloor(el.elementGroup().namePart(0)+"\\"+el.elementGroup().namePart(1));
Entity arEntTsl[] = grpFloor.collectEntities(TRUE, TslInst(), _kModelSpace);
//LEFT
if( !_Map.hasEntity("LinkedLeft") ){
	for( int i=0;i<arEntTsl.length();i++ ){
		Entity entTsl = arEntTsl[i];
		TslInst tsl = (TslInst)entTsl;
		if( !tsl.bIsValid() )
			continue;
			
		if( tsl.scriptName() != _ThisInst.scriptName() || tsl.handle() == _ThisInst.handle() )
			continue;
		
		Element elTsl = tsl.element();
		if( 	abs(elTsl.vecZ().dotProduct(vzEl) - 1) < dEps && 
			abs(vzEl.dotProduct(elTsl.ptOrg() - ptEl)) < dEps &&
			vxEl.dotProduct(elTsl.ptOrg() - ptEl) < 0
		){
			if( vxEl.dotProduct(ptLeft - tsl.gripPoint(1)) < U(50) ){
				_Map.setEntity("LinkedLeft", tsl);
				break;
			} 
		}
	}	
}

//RIGHT
if( !_Map.hasEntity("LinkedRight") ){
	for( int i=0;i<arEntTsl.length();i++ ){
		Entity entTsl = arEntTsl[i];
		TslInst tsl = (TslInst)entTsl;
		if( !tsl.bIsValid() )
			continue;
			
		if( tsl.scriptName() != _ThisInst.scriptName() || tsl.handle() == _ThisInst.handle() )
			continue;
		
		Element elTsl = tsl.element();
		if( 	abs(elTsl.vecZ().dotProduct(vzEl) - 1) < dEps && 
			abs(vzEl.dotProduct(elTsl.ptOrg() - ptEl)) < dEps &&
			vxEl.dotProduct(ptEl - elTsl.ptOrg()) < 0
		){
			if( vxEl.dotProduct(tsl.gripPoint(0) - ptRight) < U(50) ){
				_Map.setEntity("LinkedRight", tsl);
				break;
			} 
		}
	}	
}


if( _PtG.length() != 2 || _kNameLastChangedProp == T("|Height above centroid|")){
	_PtG.setLength(0);
	_PtG.append(ptLeft);
	_PtG.append(ptRight);
}
if( (Vector3d(_PtG[1] - _PtG[0])).length() < dEps ){
	_PtG.setLength(0);
	_PtG.append(ptLeft);
	_PtG.append(ptRight);
}

if( _kNameLastChangedProp == "_PtG0" || _kNameLastChangedProp == T("|Distance between ropes|") || bIsFirstRun ){
	Line lnLeft(ptLeft, vyEl);
	_PtG[0] = lnLeft.closestPointTo(_PtG[0]);

	double dDistLeft;
	int bLeft = false;
	if( _Map.hasEntity("LinkedLeft") ){
		Entity ent = _Map.getEntity("LinkedLeft");
		TslInst tsl = (TslInst)ent;
		if( tsl.bIsValid() ){
			Point3d pt = tsl.gripPoint(1);
			dDistLeft = vyEl.dotProduct(pt - _PtG[0]);
			bLeft = true;
		}
	}
	
	double dDistRight;
	int bRight = false;
	if( _Map.hasEntity("LinkedRight") ){
		Entity ent = _Map.getEntity("LinkedRight");
		TslInst tsl = (TslInst)ent;
		if( tsl.bIsValid() ){
			Point3d pt = tsl.gripPoint(0);
			dDistRight = vyEl.dotProduct(pt - _PtG[0]);
			bRight = true;
		}
	}
	
	// only one adjecent element has a rope
	if( (bLeft || bRight) && !(bLeft && bRight) ){
		double dDist = dDistLeft;
		if( bRight )
			dDist = dDistRight;
		
		if( abs(dDist) < dDistanceBetweenRopes ){
			int nSign = -1;
			if( dDist < 0 )
				nSign = 1;
		
			_PtG[0] += vyEl * nSign * (dDistanceBetweenRopes - abs(dDist));
		}
		_PtG[1] += vyEl * vyEl.dotProduct(_PtG[0] - _PtG[1]);
	}
	else if( bLeft && bRight ){
		double dDist = dDistLeft;
		int bFitsBetween = true;
		if( (dDistLeft * dDistRight) < 0 ){
			if( (dDistLeft + dDistRight) < dDistanceBetweenRopes ){
				bFitsBetween = false;
				if( abs(dDistRight) < abs(dDistLeft) )
					dDist = dDistRight;
				
				int nSign = 1;
				if( dDist < 0 )
					nSign = -1;
			
				_PtG[0] += vyEl * nSign * (dDistanceBetweenRopes + abs(dDist));
				_PtG[1] += vyEl * vyEl.dotProduct(_PtG[0] - _PtG[1]);
			}
			else{
				if( abs(dDistRight) < abs(dDistLeft) )
					dDist = dDistRight;
			}
		}
		else{
			if( abs(dDistRight) < abs(dDistLeft) )
				dDist = dDistRight;
		}
		if( bFitsBetween ){
			if( abs(dDist) < dDistanceBetweenRopes ){
				int nSign = -1;
				if( dDist < 0 )
					nSign = 1;
			
				_PtG[0] += vyEl * nSign * (dDistanceBetweenRopes - abs(dDist));
			}
			_PtG[1] += vyEl * vyEl.dotProduct(_PtG[0] - _PtG[1]);
		}
	}
	else{
		// do nothing
	}
}

if( _kNameLastChangedProp == "_PtG1" || _kNameLastChangedProp == T("|Distance between ropes|") || bIsFirstRun ){
	Line lnRight(ptRight, vyEl);
	_PtG[1] = lnRight.closestPointTo(_PtG[1]);
	
	double dDistLeft;
	int bLeft = false;
	if( _Map.hasEntity("LinkedLeft") ){
		Entity ent = _Map.getEntity("LinkedLeft");
		TslInst tsl = (TslInst)ent;
		if( tsl.bIsValid() ){
			Point3d pt = tsl.gripPoint(1);
			dDistLeft = vyEl.dotProduct(pt - _PtG[1]);
			bLeft = true;
		}
	}
	
	double dDistRight;
	int bRight = false;
	if( _Map.hasEntity("LinkedRight") ){
		Entity ent = _Map.getEntity("LinkedRight");
		TslInst tsl = (TslInst)ent;
		if( tsl.bIsValid() ){
			Point3d pt = tsl.gripPoint(0);
			dDistRight = vyEl.dotProduct(pt - _PtG[1]);
			bRight = true;
		}
	}
	
	// only one adjecent element has a rope
	if( (bLeft || bRight) && !(bLeft && bRight) ){
		double dDist = dDistLeft;
		if( bRight )
			dDist = dDistRight;
		
		if( abs(dDist) < dDistanceBetweenRopes ){
			int nSign = -1;
			if( dDist < 0 )
				nSign = 1;
		
			_PtG[1] += vyEl * nSign * (dDistanceBetweenRopes - abs(dDist));
		}
		_PtG[0] += vyEl * vyEl.dotProduct(_PtG[1] - _PtG[0]);
	}
	else if( bLeft && bRight ){
		double dDist = dDistLeft;
		int bFitsBetween = true;
		if( (dDistLeft * dDistRight) < 0 ){
			if( (dDistLeft + dDistRight) < dDistanceBetweenRopes ){
				bFitsBetween = false;
				if( abs(dDistRight) < abs(dDistLeft) )
					dDist = dDistRight;
				
				int nSign = 1;
				if( dDist < 0 )
					nSign = -1;
			
				_PtG[1] += vyEl * nSign * (dDistanceBetweenRopes + abs(dDist));
				_PtG[0] += vyEl * vyEl.dotProduct(_PtG[1] - _PtG[0]);
			}
			else{
				if( abs(dDistRight) < abs(dDistLeft) )
					dDist = dDistRight;
			}
		}
		else{
			if( abs(dDistRight) < abs(dDistLeft) )
				dDist = dDistRight;
		}
		
		if( bFitsBetween ){
			if( abs(dDist) < dDistanceBetweenRopes ){
				int nSign = -1;
				if( dDist < 0 )
					nSign = 1;
			
				_PtG[1] += vyEl * nSign * (dDistanceBetweenRopes - abs(dDist));
			}
			_PtG[0] += vyEl * vyEl.dotProduct(_PtG[1] - _PtG[0]);
		}
	}
	else{
		// do nothing
	}
}


double dRadiusRope = U(100);
PLine plLiftingLeft(vzEl);
plLiftingLeft.createCircle(_PtG[0], vzEl, dRadiusRope);
PLine plLiftingRight(vzEl);
plLiftingRight.createCircle(_PtG[1], vzEl, dRadiusRope);
dp.draw(plLiftingLeft);
dp.draw(plLiftingRight);

int arNBmType[] = {
	_kRafter,
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};

Beam bmLeft;
Beam bmRight;
Point3d arPtRafter[0];
for( int i=0;i<arBmVert.length();i++ ){
	Beam bm = arBmVert[i];
	if( arNBmType.find(bm.type()) == -1 )
		continue;
		
	Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	if( abs(vxEl.dotProduct(bm.ptCen() - ptLeft)) < U(30) )
		if( (vyEl.dotProduct(ptLeft - ptMin) * vyEl.dotProduct(ptLeft - ptMax)) < 0 )
			bmLeft = bm;
	if( abs(vxEl.dotProduct(bm.ptCen() - ptRight)) < U(30) )
		if( (vyEl.dotProduct(ptRight - ptMin) * vyEl.dotProduct(ptRight - ptMax)) < 0 )
			bmRight = bm;
	
	arPtRafter.append(bm.realBody().allVertices());
}

if( !(bmLeft.bIsValid() && bmRight.bIsValid()) ){
	reportNotice(TN("|Element| ") + el.number() + T(" |has no valid beams for the lifting|.") + TN("|Height was| ") + dHeightAboveCentroid + T("mm |above the centroid|"));
	return;
}

//Show dimension lines
if( bShowDimLines ){
	arPtRafter = lnElY.orderPoints(arPtRafter);
	
	Point3d ptRafterMin = arPtRafter[0];
	
	Point3d arPtDimLeft[] = {_PtG[0], ptRafterMin};
	DimLine dimLineLeft(ptLeft - vxEl * dOffsetDim, vyEl, -vxEl);
	Dim dimLeft(dimLineLeft, arPtDimLeft, "HIJSOOG <>", "<>", _kDimPar, _kDimNone);
	dp.draw(dimLeft);
	
	Point3d arPtDimRight[] = {_PtG[1], ptRafterMin};
	DimLine dimLineRight(ptRight + vxEl * dOffsetDim, vyEl, -vxEl);
	Dim dimRight(dimLineRight, arPtDimRight, "HIJSOOG <>", "<>", _kDimPar, _kDimNone);
	dp.draw(dimRight);
}

_Map.setInt("FirstRun", FALSE);

/*
//Body element
Body bdEl(plEl, vzEl * dElH, 1);
bdEl.vis(1);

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
	if( !bm.vecX().isParallelTo(el.vecY()) || !bm.envelopeBody().hasIntersection(bdEl) )continue;
	
	Beam arBmTConnection[] = bm.filterBeamsTConnection(arBm, U(10), TRUE);
	int bHasTConnectionWithTopPlate = FALSE;
	
	Beam bmTP;
	for( int j=0;j<arBmTConnection.length();j++ ){
		Beam bmTP = arBmTConnection[j];
		
		if( arNTypeTopPlate.find(bmTP.type()) != -1 ){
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

_PtG[0].vis(1);
_PtG[1].vis(1);

double dStrapHeight = U(200);
double dStrapWidth = U(50);
double dStrapThickness = U(8);

int arNLiftingIndex[0];
for( int i=0;i<_PtG.length();i++ ){
//	Body bd(_PtG[i], el.vecY(), el.vecX(), el.vecZ(), dStrapHeight, dStrapWidth, dStrapThickness, 0.75, 0, 0);
//	Drill drill(_PtG[i] + el.vecY() * 0.75 * dStrapHeight + el.vecZ() * 0.5 * dStrapThickness,_PtG[i] + el.vecY() * 0.75 * dStrapHeight - el.vecZ() * 0.5 * dStrapThickness,0.25 * dStrapWidth);
//	bd.addTool(drill);
//	dp.draw(bd);
	
	Beam bm = arBmStud[i];
	String sCutNPAngleStud = bm.strCutP()+">";
	if( bm.vecX().dotProduct(el.vecY()) < 0 ){
		sCutNPAngleStud = bm.strCutN()+">";
	}
	String sAngleStud = sCutNPAngleStud.token(1,">");
	double dAngleStud = sAngleStud.atof();
	
	if( abs(dAngleStud) > dEps ){
		_PtG[i] -= el.vecY() * bm.dD(el.vecX()) * tan(abs(dAngleStud));
	}
	
	double dBmW = bm.dD(el.vecX());
//	Drill drillStud( _PtG[i] - el.vecY() * dOffSet - el.vecX() * 0.51 * dBmW, _PtG[i] - el.vecY() * dOffSet + el.vecX() * 0.51 * dBmW, 0.5 * dDiam);
	Drill drillStud( _PtG[i] - el.vecY() * dOffSet - el.vecX() * dOffSet, _PtG[i] - el.vecY() * dOffSet + el.vecX() * dOffSet, 0.5 * dDiam);
	Body bdDrillStud = drillStud.cuttingBody();
	Point3d arPtStudCen[0];
	Point3d ptStudCen;
	Beam arBmVertical[0];
	Beam arBmNotVertical[0];
	for( int j=0;j<arBm.length();j++ ){
		Beam bm=arBm[j];
		//beam must be vertical
		if( !bm.vecX().isParallelTo(el.vecY()) ){
			arBmNotVertical.append(bm);
			continue;
		}
		else{
			arBmVertical.append(bm);
		}
		if( bdDrillStud.hasIntersection(bm.envelopeBody()) ){
			ptStudCen += bm.ptCen();ptStudCen.vis(3);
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
	
	Body bdDrill = drillStud.cuttingBody();
	for( int j=0;j<arBmVertical.length();j++ ){
		if( arNLiftingIndex.find(j) != -1 )continue;
		
		Beam bmVertical = arBmVertical[j];
		Map mapBeam = bmVertical.subMap("Lifting");
		mapBeam.setInt("LiftingBeam", FALSE);
		if( bmVertical.envelopeBody().hasIntersection(bdDrill) ){
			//add tool
			bmVertical.addTool(drillStud);
			if( bmVertical.module() == "" ){
				bmVertical.setGrade("Regel Lyft");
				bmVertical.setBeamCode(";;;;;;;;;Regel Lyft;;;;");
			}
			//bmVertical.setColor(4);
			mapBeam.setInt("LiftingBeam", TRUE);
			arNLiftingIndex.append(j);
		}
		bmVertical.setSubMap("Lifting", mapBeam);	
	}
	//int nNrOfStudsDrilled = drillStud.addMeToGenBeamsIntersect(arBmVertical);
	//bm.addTool(drillStud);
	
	Drill drillLeft( _PtG[i] - el.vecX() * dOffSet- el.vecY() * U(185), _PtG[i] - el.vecX() * dOffSet + el.vecY() * U(185), 0.5 * dDiam);
	int nNrOfDrillsLeft = drillLeft.addMeToGenBeamsIntersect(arBmNotVertical);
	
	Drill drillRight( _PtG[i] + el.vecX() * dOffSet- el.vecY() * U(185), _PtG[i] + el.vecX() * dOffSet + el.vecY() * U(185), 0.5 * dDiam);
	int nNrOfDrillsRight = drillRight.addMeToGenBeamsIntersect(arBmNotVertical);
	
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
