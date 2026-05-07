#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
04.12.2009  -  version 1.1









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
/// This tsl takes care of the dimensioning of slabs
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="04.12.2009"></version>

/// <history>
/// 1.00 - 17.11.2009 - 	Pilot version
/// 1.01 - 04.12.2009 - 	set read direction after transformation
///						add filter for beamtypes and beamcodes
/// </hsitory>

// script uses mm
double dEps = Unit(.01,"mm");

// dimension style
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

// offset from elements
PropDouble dOffsetBeams(0, U(300), T("|Offset beam dimension|"));
PropDouble dOffsetOverall(1, U(600), T("|Offset overall dimension|"));
PropDouble dBetween(2, U(300), T("|Distance between dimension lines|"));

// used to set the display mode
String arSDisplayMode[] ={	
	T("|Delta perpendicular|"),
	T("|Delta parallel|"),
	T("|Cummulative perpendicular|"),
	T("|Cummalative parallel|"),
	T("|Both perpendicular|"),
	T("|Both parallel|"),
	T("|Delta parallel, Cummalative perpendicular|"),
	T("|Delta perpendicular, Cummalative parallel|")
};
PropString sDisplayMode(1,arSDisplayMode,T("|Display mode|"));
int arNDisplayModeMiddle[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int arNDisplayModeEnd[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};

// used to set the side of the text.
String sArDeltaOnTop[]={T("|Above|"),T("|Below|")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(2,sArDeltaOnTop,T("|Side of delta|"),0);

PropString sInvalidType(3, _BeamTypes, T("|Filter beamtype|"));
sInvalidType.setDescription(T("|Beamtype sheeting is always filted. This property can be used to add an extra invalid beamtype|"));

// filter beams with beamcode
PropString sFilterBC(4,"",T("Filter beams with beamcode"));

// set properties on creation if execute key is not empty
if( _bOnDbCreated && _kExecuteKey != "" )
	setPropValuesFromCatalog(_kExecuteKey);

// insert
if( _bOnInsert ){
	// only one run
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	// select viewport
	_Viewport.append(getViewport(T("|Select a viewport|")));
	
	// showdialog if 
	if (_kExecuteKey=="")
		showDialog();
	
	// insert done
	return;
}

// resolve properties
int nDisplayModeMiddle = arNDisplayModeMiddle[arSDisplayMode.find(sDisplayMode,0)];
int nDisplayModeEnd = arNDisplayModeEnd[arSDisplayMode.find(sDisplayMode,0)];
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];

int arNInvalidTypes[] = {
	_kSheeting
};
int nInvalidType = _BeamTypes.find(sInvalidType);
arNInvalidTypes.append(nInvalidType);

String arSInvalidCodes[0];
String sFBC = sFilterBC + ";";
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
	String sTokenBC = sFBC.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sFBC.find(sTokenBC,0);

	arSInvalidCodes.append(sTokenBC);
}

// check if there are entities selected.
if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

// get viewport
Viewport vp = _Viewport[0];
if( !vp.element().bIsValid() )return;

// transformation coordinate systems
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

// display
Display dp(-1);
double dVpScale = ps2ms.scale();
dp.dimStyle(sDimStyle, dVpScale);

// element set current in this viewport
Element elInVp = vp.element();
assignToElementFloorGroup(elInVp, TRUE, 0, 'D');

// all entities in this floorgroup
Group grpEl = elInVp.elementGroup();
Group grpFloor = grpEl.namePart(0) + "\\" + grpEl.namePart(1);
Entity arEnt[] = grpFloor.collectEntities(TRUE, ElementRoof(), _kAllSpaces);

// coordinate systems
CoordSys csElInVp = elInVp.coordSys();
CoordSys csWorld(_PtW, _XW, _YW, _ZW);
Vector3d vx = csWorld.vecX();
Vector3d vy = csWorld.vecY();
Vector3d vz = csWorld.vecZ();

// lines
Line lnX(_Pt0, vx);
Line lnY(_Pt0, vy);

// find all the valid elements and create planeprofile of floor
ElementRoof arEl[0];
Beam arBm[0];
PlaneProfile ppFloor(csElInVp);
for( int i=0;i<arEnt.length();i++ ){
	ElementRoof elRf = (ElementRoof)arEnt[i];
	if( !elRf.bIsValid() )
		continue;
	
	// add element
	arEl.append(elRf);
	// add beams
	Beam arBmRf[0];
	Beam arBmTmp[] = elRf.beam();
	for( int j=0;j<arBmTmp.length();j++ ){
		Beam bm = arBmTmp[j];
		// filter beams
		// beamtype
		if( arNInvalidTypes.find(bm.type()) != -1 )
			continue;
		// beamcode
		if( arSInvalidCodes.find(bm.beamCode().token(0)) != -1 )
			continue;		
		
		// valid beam
		arBmRf.append(bm);
	}
	
	arBm.append(arBmRf);
	
	// update floor outline
	ppFloor.joinRing(elRf.plEnvelope(), _kAdd);
}
// get vertical and horizontal beams
Beam arBmVertical[] = vx.filterBeamsPerpendicularSort(arBm);
Beam arBmHorizontal[] = vy.filterBeamsPerpendicularSort(arBm);

// de-shrink
ppFloor.shrink(U(-10));
// shrink
ppFloor.shrink(U(10));
ppFloor.vis();

// vertex points
Point3d arPtFloor[] = ppFloor.getGripVertexPoints();
Point3d arPtFloorX[] = lnX.orderPoints(arPtFloor);
Point3d arPtFloorY[] = lnY.orderPoints(arPtFloor);
if( arPtFloorX.length() ==0 || arPtFloorY.length() ==0 ){
	reportMessage(T("|Not enough sorted points found for outline of floorplan!"));
	return;
}
Point3d ptBL = arPtFloorX[0];
ptBL += vy * vy.dotProduct(arPtFloorY[0] - ptBL);
ptBL.vis(1);
Point3d ptTR = arPtFloorX[arPtFloorX.length() - 1];
ptTR += vy * vy.dotProduct(arPtFloorY[arPtFloorY.length() - 1] - ptTR);
ptTR.vis(1);

// add last points again, used to analyze the corners
if( arPtFloor.length() < 3 ){
	reportMessage(T("|Not enough points found for outline of floorplan!"));
	return;
}
arPtFloor.append(arPtFloor[0]);
arPtFloor.append(arPtFloor[1]);

// points for overall dimension lines
Point3d arPtLeft[0];
Point3d arPtBottom[0];
Point3d arPtRight[0];
Point3d arPtTop[0];

// create dimension lines for first 3 beams at corners
for( int i=0;i<(arPtFloor.length() - 2);i++ ){
	Point3d ptA = arPtFloor[i];
	Point3d ptB = arPtFloor[i+1];
	Point3d ptC = arPtFloor[i+2];
	
	// vectors to and from corner
	Vector3d vBA(ptB-ptA);
	vBA.normalize();
	Vector3d vCB(ptC-ptB);
	vCB.normalize();
	
	// check if its in inside or outside corner
	Vector3d vResult = vBA.crossProduct(vCB);
	if( vResult.dotProduct(vz)<0 )// inside corner: skip
		continue;
	
	// point used to find intersections
	Point3d ptIntersect = ptB + vCB * U(75) - vBA * U(75);
	ptIntersect.vis();
	
	// Horizontal or vertical
	int bBAIsHorizontal = FALSE;
	Beam arBmBA[0];
	arBmBA.append(arBmHorizontal);
	Beam arBmCB[0];
	arBmCB.append(arBmVertical);
	if( abs(vBA.dotProduct(vx)) > .9 ){
		bBAIsHorizontal = TRUE;
		arBmBA = arBmVertical;
		arBmCB = arBmHorizontal;
	}
	
	// dimline for BA	
	// find first 3 beams
	Vector3d vOffsetBA = vBA.crossProduct(vz);
	Beam arBmIntersectBA[] = Beam().filterBeamsHalfLineIntersectSort(arBmBA, ptIntersect, -vBA);
	Beam arBmDimBA[0];
	if( arBmIntersectBA.length() < 3 )
		arBmDimBA = arBmIntersectBA;
	else
		for( int j=0;j<3;j++ )
			arBmDimBA.append(arBmIntersectBA[j]);
	// vectors
	Vector3d vDimX = vBA;
	if( vDimX.dotProduct(vx+vy) < 0 )
		vDimX *= -1;
	Vector3d vDimY = vz.crossProduct(vDimX);
	// dimline	
	DimLine dimLine(ptB + vOffsetBA * dOffsetBeams, vDimX, vDimY);
	// dimpoints
	Point3d arPtDim[] = {ptB};
	arPtDim.append(dimLine.collectDimPoints(arBmDimBA, _kCenter));
	// dim
 	Dim dim(dimLine, arPtDim, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
	dim.transformBy(ms2ps);
	dim.setReadDirection(-_XW+_YW);
	dp.draw(dim);
	
	// dimline for CB	
	// find first 3 beams
	Vector3d vOffsetCB = vCB.crossProduct(vz);
	Beam arBmIntersectCB[] = Beam().filterBeamsHalfLineIntersectSort(arBmCB, ptIntersect, vCB);
	Beam arBmDimCB[0];
	if( arBmIntersectCB.length() < 3 )
		arBmDimCB = arBmIntersectCB;
	else
		for( int j=0;j<3;j++ )
			arBmDimCB.append(arBmIntersectCB[j]);
	// vectors
	vDimX = vCB;
	if( vDimX.dotProduct(vx+vy) < 0 )
		vDimX *= -1;
	vDimY = vz.crossProduct(vDimX);
	// dimline	
	dimLine = DimLine(ptB + vOffsetCB * dOffsetBeams, vDimX, vDimY);
	// dimpoints
	arPtDim.setLength(0);
	arPtDim.append(ptB);
	arPtDim.append(dimLine.collectDimPoints(arBmDimCB, _kCenter));
	// dim
 	dim = Dim(dimLine, arPtDim, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
	dim.transformBy(ms2ps);
	dim.setReadDirection(-_XW+_YW);
	dp.draw(dim);
	
	// add points to overall dimension
	//BA
	if( vOffsetBA.dotProduct(vx) > U(.9) ){
		arPtRight.append(ptA);
		arPtRight.append(ptB);
	}
	else if( vOffsetBA.dotProduct(-vx) > U(.9) ){
		arPtLeft.append(ptA);
		arPtLeft.append(ptB);
	}
	else if( vOffsetBA.dotProduct(vy) > U(.9) ){
		arPtTop.append(ptA);
		arPtTop.append(ptB);
	}
	else if( vOffsetBA.dotProduct(-vy) > U(.9) ){
		arPtBottom.append(ptA);
		arPtBottom.append(ptB);
	}
	
	//CB
	if( vOffsetCB.dotProduct(vx) > U(.9) ){
		arPtRight.append(ptC);
		arPtRight.append(ptB);
	}
	else if( vOffsetCB.dotProduct(-vx) > U(.9) ){
		arPtLeft.append(ptC);
		arPtLeft.append(ptB);
	}
	else if( vOffsetCB.dotProduct(vy) > U(.9) ){
		arPtTop.append(ptC);
		arPtTop.append(ptB);
	}
	else if( vOffsetCB.dotProduct(-vy) > U(.9) ){
		arPtBottom.append(ptC);
		arPtBottom.append(ptB);
	}
}

// lines for projection and sorting
Line lnLeft(ptBL, vy);
Line lnBottom(ptBL, vx);
Line lnRight(ptTR, vy);
Line lnTop(ptTR, vx);
// project and order points
arPtLeft = lnLeft.projectPoints(arPtLeft);
arPtLeft = lnLeft.orderPoints(arPtLeft, U(1));
arPtBottom = lnBottom.projectPoints(arPtBottom);
arPtBottom = lnBottom.orderPoints(arPtBottom, U(1));
arPtRight = lnRight.projectPoints(arPtRight);
arPtRight = lnRight.orderPoints(arPtRight, U(1));
arPtTop = lnTop.projectPoints(arPtTop);
arPtTop = lnTop.orderPoints(arPtTop, U(1));

// create dimline(s) left
if( arPtLeft.length() > 1 ){
	double dBetw = 0;
	if( arPtLeft.length() > 2 ){
		DimLine dimLine(ptBL - vx * dOffsetOverall, vy, -vx);
		Dim dim(dimLine, arPtLeft, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
		dim.transformBy(ms2ps);
		dim.setReadDirection(-_XW+_YW);
		dp.draw(dim);
		
		dBetw = dBetween;
	}
	
	DimLine dimLine(ptBL - vx * (dOffsetOverall + dBetw), vy, -vx);
	Point3d arPtDim[] = {
		arPtLeft[0],
		arPtLeft[arPtLeft.length() - 1]
	};
	Dim dim(dimLine, arPtDim, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
	dim.transformBy(ms2ps);
	dim.setReadDirection(-_XW+_YW);
	dp.draw(dim);
}

// create dimline(s) bottom
if( arPtBottom.length() > 1 ){
	double dBetw = 0;
	if( arPtBottom.length() > 2 ){
		DimLine dimLine(ptBL - vy * dOffsetOverall, vx, vy);
		Dim dim(dimLine, arPtBottom, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
		dim.transformBy(ms2ps);
		dim.setReadDirection(-_XW+_YW);
		dp.draw(dim);
		
		dBetw = dBetween;
	}
	
	DimLine dimLine(ptBL - vy * (dOffsetOverall + dBetw), vx, vy);
	Point3d arPtDim[] = {
		arPtBottom[0],
		arPtBottom[arPtBottom.length() - 1]
	};
	Dim dim(dimLine, arPtDim, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
	dim.transformBy(ms2ps);
	dim.setReadDirection(-_XW+_YW);
	dp.draw(dim);
}

// create dimline(s) right
if( arPtRight.length() > 1 ){
	double dBetw = 0;
	if( arPtRight.length() > 2 ){
		DimLine dimLine(ptTR + vx * dOffsetOverall, vy, -vx);
		Dim dim(dimLine, arPtRight, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
		dim.transformBy(ms2ps);
		dim.setReadDirection(-_XW+_YW);
		dp.draw(dim);
		
		dBetw = dBetween;
	}
	
	DimLine dimLine(ptTR + vx * (dOffsetOverall + dBetw), vy, -vx);
	Point3d arPtDim[] = {
		arPtRight[0],
		arPtRight[arPtRight.length() - 1]
	};
	Dim dim(dimLine, arPtDim, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
	dim.transformBy(ms2ps);
	dim.setReadDirection(-_XW+_YW);
	dp.draw(dim);
}

// create dimline(s) top
if( arPtTop.length() > 1 ){
	double dBetw = 0;
	if( arPtTop.length() > 2 ){
		DimLine dimLine(ptTR + vy * dOffsetOverall, vx, vy);
		Dim dim(dimLine, arPtTop, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
		dim.transformBy(ms2ps);
		dim.setReadDirection(-_XW+_YW);
		dp.draw(dim);
		
		dBetw = dBetween;
	}
	
	DimLine dimLine(ptTR + vy * (dOffsetOverall + dBetw), vx, vy);
	Point3d arPtDim[] = {
		arPtTop[0],
		arPtTop[arPtTop.length() - 1]
	};
	Dim dim(dimLine, arPtDim, "<>", "<>", nDisplayModeMiddle, nDisplayModeEnd);
	dim.transformBy(ms2ps);
	dim.setReadDirection(-_XW+_YW);
	dp.draw(dim);
}


#End
#BeginThumbnail


#End
