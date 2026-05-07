#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
01.07.2010  -  version 1.12

















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 12
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Tsl to create nail lines on specific zones
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.12" date="01.07.2010"></version>

/// <history>
/// 1.00 - 16.03.2010 - 	Pilot version
/// 1.01 - 17.03.2010 - 	Bugfixes after first testrun; filter Headers, add first and last stud
/// 1.02 - 17.03.2010 - 	Add start and end stud nailing
/// 1.03 - 18.03.2010 - 	Another edge offset for intermediate lines
/// 1.04 - 18.03.2010 - 	Use sheet shapes for planeprofile of zone
/// 1.05 - 29.03.2010 - 	Remove old naillines based on zone instead of color
/// 1.06 - 27.05.2010 - 	Add different rules for KingStuds, SupportingBeams and correct rule for JackOverOpenings
/// 1.07 - 01.06.2010 - 	Add option to apply naillines on kingstuds; collect openings in a different way
/// 1.08 - 10.06.2010 - 	Add toolindex as a property
/// 1.09 - 10.06.2010 - 	Check if kingstud is not part of arBmStartEnd
/// 1.10 - 23.06.2010 - 	Add shrink distances as properties
/// 1.11 - 30.06.2010 - 	Remove shrink distances from top and bottom plates
/// 1.12 - 01.07.2010 - 	Only apply the shrink distances on regular studs and jacks
/// </hsitory>


double dEps(Unit(1,"mm"));

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};

PropDouble dPerimeterNailSpacing(0, U(100), T("|Perimeter nail spacing|"));
PropDouble dDistanceToSheetEdgePerimeter(1, U(100), T("|Distance to sheet edge for perimeter|"));
PropDouble dIntermediateNailSpacing(2, U(200), T("|Intermediate nail spacing|"));
PropDouble dDistanceToSheetEdgeIntermediate(3, U(200), T("|Distance to sheet edge for intermediate|"));
PropDouble dDistanceToOpeningTopEdge(11, U(10), T("|Distance to opening top edge|"));

PropDouble dMinimumDistanceTConnection(4, U(10), T("|Minimum distance to T-Connection|"));

String arSZnToNail[] = {
	T("|Zone 1|"),
	T("|Zone 6|"),
	T("|Zone 1 and 6|")
};
PropString sApplyNailingTo(0, arSZnToNail, T("|Apply nailing to|"),2);

PropInt nToolingIndex(0, 10, T("|Toolindex|"));

// apply nailing on king studs?
PropString sNailKingStuds(4, arSYesNo, T("|Apply nailing on King Studs|"));

// very top plate
String sBmCodeVeryTopPlate = "A";
PropString sNailVeryTopPlate(1, arSYesNo, T("|Apply Nailing on Very Top Plate|") + " (" + sBmCodeVeryTopPlate + ")",1);
PropDouble dSpacingVeryTopPlate(5, U(100), T("|Nail spacing on Very Top Plate|") + " (" + sBmCodeVeryTopPlate + ")");

// top plate
String sBmCodeTopPlate = "B";
PropString sNailTopPlate(2, arSYesNo, T("|Apply Nailing on Top Plate|") + " (" + sBmCodeTopPlate + ")",1);
PropDouble dSpacingTopPlate(6, U(100), T("|Nail spacing on Top Plate|") + " (" + sBmCodeTopPlate + ")");

// bottom plate
String sBmCodeBottomPlate = "C";
PropString sNailBottomPlate(3, arSYesNo, T("|Apply Nailing on Bottom Plate|") + " (" + sBmCodeBottomPlate + ")",1);
PropDouble dSpacingBottomPlate(7, U(100), T("|Nail spacing on Bottom Plate|") + " (" + sBmCodeBottomPlate + ")");

// opening
PropDouble dOffsetAboveOpening(8, U(5), T("|Offset nailing on header|"));
PropDouble dSpacingOpening(9, U(100), T("|Nail spacing around openings|"));

// nail lines with a length shorter than specified with this property will not be added.
PropDouble dMinLengthOfNailLine(10, U(150), T("|Minimum allowed length of nail line|"));

PropDouble dDistEdgeSheetOnSheetJoint(12, U(13), T("|Distance to edge of sheet on sheet joint|"));
PropDouble dDistEdgeBeamOnSheetJoint(13, U(6), T("|Distance to edge of beam on sheet joint|"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();
		
		String strScriptName = "Unix-ElemNail"; // name of the script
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
			
		for( int e=0;e<arSelectedElement.length();e++ ){
			Element el = arSelectedElement[e];
			lstElements[0] = el;
			
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == strScriptName ){
					tsl.dbErase();
				}
			}
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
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

// resolve properties

// nail these zones
int arNZone[0];
int arNColorIndex[0];
int nailIndex = arSZnToNail.find(sApplyNailingTo,2);
if( nailIndex != 1 ){
	arNZone.append(1);
	arNColorIndex.append(1);
}
if( nailIndex > 0 ){
	arNZone.append(-1);
	arNColorIndex.append(5);
}

int nNailKingStud = arNYesNo[arSYesNo.find(sNailKingStuds)];
int nNailVeryTopPlate = arNYesNo[arSYesNo.find(sNailVeryTopPlate)];
int nNailTopPlate = arNYesNo[arSYesNo.find(sNailTopPlate)];
int nNailBottomPlate = arNYesNo[arSYesNo.find(sNailBottomPlate)];

// do not nail on beams with one of the following beamcodes
String arSBmCodeFilter[0];

// check if there is a valid element selected.
if( _Element.length()==0 ){
	eraseInstance();
	return;
}

// get element
Element el = _Element[0];
ElementWallSF elSF = (ElementWallSF)el;

Opening arOp[] = el.opening();

// create coordsys
CoordSys csEl = elSF.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
// set origin point
_Pt0 = csEl.ptOrg();

// lines for sorting points
Line lnX(_Pt0, vx);
Line lnY(_Pt0, vy);

// display
Display dp(-1);

// collect beams used for nailing
Beam arAllBeams[] = el.beam();

Beam arBmVeryTopPlate[0];
Beam arBmTopPlate[0];
Beam arBmBottomPlate[0];
Beam arBmSill[0];
Beam arBmJackOverOpening[0];
Beam arBmJackUnderOpening[0];
Beam arBmHeader[0];
Beam arBmSupporting[0];
Beam arBmKingStud[0];
// uncatagorized beams
Beam arBmOther[0];

// use dummy beams to create valid line segments. dummy beams are erased at the end of this tsl.
Beam arBmDummy[0];

Beam arBmVerticalSorted[] = vx.filterBeamsPerpendicularSort(arAllBeams);

Beam arBmStartEnd[0];

for( int i=0;i<arAllBeams.length();i++ ){
	Beam bm = arAllBeams[i];
	String sBmCode = bm.beamCode();
	int nBmType = bm.type();
	
	// beams to ignore
	if( arSBmCodeFilter.find(sBmCode.token(0)) != -1 )
		continue;
	
	// no nail studs
	String sNoNailCode = sBmCode.token(8);
	sNoNailCode.makeUpper();
	if( sNoNailCode == "NO" ){
		continue;
	}
	else if( sBmCode.token(0) == sBmCodeVeryTopPlate ){
		arBmVeryTopPlate.append(bm);
	}
	else if( sBmCode.token(0) == sBmCodeTopPlate ){
		arBmTopPlate.append(bm);
	}
	else if( sBmCode.token(0) == sBmCodeBottomPlate ){
		arBmBottomPlate.append(bm);
	}
	else if( nBmType == _kSill ){
		arBmSill.append(bm);
	}
	else if( nBmType == _kSFJackOverOpening ){
		arBmJackOverOpening.append(bm);
	}
	else if( nBmType == _kSFJackUnderOpening ){
		arBmJackUnderOpening.append(bm);
	}
	else if( nBmType == _kHeader ){
		arBmHeader.append(bm);
	}
	else if (nBmType == _kSFSupportingBeam ){
		arBmSupporting.append(bm);
	}
	else if ( nBmType == _kKingStud ){
		arBmKingStud.append(bm);
	}
	else{
		// uncategorized
		arBmOther.append(bm);
	}
}

//LineSeg used during development
LineSeg lnSegMinMax = elSF.segmentMinMax();
dp.draw(lnSegMinMax);

// remove all nailing lines of nZone with color nColorIndex
for( int i=0;i<arNZone.length();i++ ){
	// zone
	int nZone = arNZone[i];
	
	//remove old naillines
	NailLine nlOld[] = el.nailLine(nZone);
	for( int n=0; n<nlOld.length(); n++ ){
		NailLine nl = nlOld[n];
		if( nl.zoneIndex() == nZone ){
			nl.dbErase();
		}
	}
	
	// sheets
	Sheet arSh[] = el.sheet(nZone);	
	// color
	int nColorIndex = arNColorIndex[i];
	// profile of zone
	PlaneProfile ppZone(csEl);
	ppZone.unionWith(el.profBrutto(nZone));
	PlaneProfile ppOpeningZone(csEl);
	ppOpeningZone.unionWith(el.profBrutto(nZone));
	ppOpeningZone.subtractProfile(el.profNetto(nZone));
	//ppOpeningZone.vis(5);
	
	PLine arPlOpeningZone[] = ppOpeningZone.allRings();
	
//	for( int j=0;j<arSh.length();j++ )
//		ppZone.unionWith(arSh[j].profShape());
	ppZone.shrink(-U(10));
	ppZone.shrink(U(10));
//	PlaneProfile ppZone = el.profBrutto(nZone);
//	for( int j=0;j<arOp.length();j++ ){
//		ppZone.joinRing(arOp[j].plShape(), _kSubtract);
//	}
	ppZone.vis(1);
	PLine arPlZone[] = ppZone.allRings();
	int arBRingIsOpening[] = ppZone.ringIsOpening();
	
	//Side of zone
	int nSide = 1;
	if (nZone<0) nSide = -1;
	
	// get coordSys of the back of zone 1 or -1, the surface of the beams
	CoordSys csBeam = el.zone(nSide).coordSys();
	// get the coordSys of the back of the zone to nail
	CoordSys csSheet = el.zone(nZone).coordSys();
	
	Beam arBmOpening[0];
	for( int j=0;j<arPlOpeningZone.length();j++ ){	
		PLine plOp = arPlOpeningZone[j];
		PlaneProfile ppOp(csEl);
		ppOp.joinRing(plOp, _kAdd);
		Point3d arPtOpMid[] = ppOp.getGripEdgeMidPoints();
		Point3d arPtOpMidX[] = lnX.orderPoints(arPtOpMid);
		if( arPtOpMidX.length() < 2 )
			continue;
		double dWOp = vx.dotProduct(arPtOpMidX[arPtOpMidX.length() - 1] - arPtOpMidX[0]);
		
		Point3d arPtOpMidY[] = lnY.orderPoints(arPtOpMid);
		if( arPtOpMidY.length() < 2 )
			continue;
		
		Beam bmDummyHeader;
		bmDummyHeader.dbCreate(arPtOpMidY[arPtOpMidY.length() - 1], vx, vy, vz, dWOp, dOffsetAboveOpening * 2, U(10), 0, 1, -nSide);
		bmDummyHeader.setColor(1);
		bmDummyHeader.setType(_kDummyBeam);
		bmDummyHeader.setBeamCode("DUMMY");
		arBmDummy.append(bmDummyHeader);
		arBmOpening.append(bmDummyHeader);
		
		arBmOpening.append(arBmSill);		
	}		
	
	Point3d arPtSh[0];
	for( int j=0;j<arSh.length();j++ ){
		Sheet sh = arSh[j];
		arPtSh.append(sh.ptCen() - vx * .5 * sh.dD(vx));
		arPtSh.append(sh.ptCen());
		arPtSh.append(sh.ptCen() + vx * .5 * sh.dD(vx));
	}
	Point3d arPtShX[] = lnX.projectPoints(arPtSh);
	arPtShX = lnX.orderPoints(arPtShX, U(5));
	
	// beams to nail
	Beam arBmToNail[0];
	for( int j=0;j<arBmOther.length();j++ ){
		Beam bm = arBmOther[j];
		Point3d pt = bm.ptCen();

		int bIsBmToNail = false;
		
		for( int k=0;k<arPtShX.length();k++ ){
			Point3d ptSh = arPtShX[k];
			if( k==0 )
				ptSh += vx * .5 * el.dBeamHeight();
			if( k== arPtShX.length() - 1)
				ptSh -= vx * .5 * el.dBeamHeight();
				
			double dDist = vx.dotProduct(pt - ptSh);
			if( abs(dDist) <= (.51 * el.dBeamHeight()) ){
				bIsBmToNail = true;
				break;
			}
			if( dDist < 0 )
				break;			
		}
		
		if( bIsBmToNail )
			arBmToNail.append(bm);
	}
	
	if( arBmVerticalSorted.length() > 2 ){
		Beam bmStart = arBmVerticalSorted[0];
		Beam bmEnd = arBmVerticalSorted[arBmVerticalSorted.length() -1];
		
		if( arBmToNail.find(bmStart) == -1 )
			arBmStartEnd.append(bmStart);
		if( arBmToNail.find(bmEnd) == -1 )
			arBmStartEnd.append(bmEnd);		
	}
	
	//Plane beam
	Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
	
	double dTolDistPlaneBeam = U(3);
	double dShrinkDistBeam = dDistEdgeBeamOnSheetJoint;

	//Plane sheet
	Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
	double dTolDistPlaneSheet = U(3);
	double dShrinkDistSheet = dDistEdgeSheetOnSheetJoint;
	
	//Allow merge
	int bAllowSheetsToMerge = false;
	
	//Shrink naillines
	double dShrinkDistNailLine = dMinimumDistanceTConnection;
	
	double dSpacing = dIntermediateNailSpacing;
	
	// get all naillines and apply filters on these nailines
	LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
		arBmToNail, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
		arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
		bAllowSheetsToMerge, dShrinkDistNailLine
	);
	
	// now add nailing lines
	NailLine arNL[0];
	for (int n=0; n<arSeg.length(); n++) {
		Point3d ptStartNailLine = arSeg[n].ptStart();
		Point3d ptEndNailLine = arSeg[n].ptEnd();
		
		Vector3d vLine(ptEndNailLine - ptStartNailLine);
		vLine.normalize();
		
		for( int j=0;j<arPlZone.length();j++ ){
			int bRingIsOpening = arBRingIsOpening[j];
			if( bRingIsOpening )
				continue;
			
			PLine plZn = arPlZone[j];
			Point3d arPtIntersect[] = plZn.intersectPoints(ptStartNailLine, vLine);
			if( arPtIntersect.length() != 2 )
				continue;
			double dStart = vLine.dotProduct(ptStartNailLine - arPtIntersect[0]);
			if( dStart < dDistanceToSheetEdgeIntermediate )
				ptStartNailLine += vLine * (dDistanceToSheetEdgeIntermediate - dStart);
			double dEnd = vLine.dotProduct(arPtIntersect[1] - ptEndNailLine);
			if( dEnd < dDistanceToSheetEdgeIntermediate )
				ptEndNailLine -= vLine * (dDistanceToSheetEdgeIntermediate - dEnd);
		}
		
				
		if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )continue;
		
		// make ElemNail tool to be used in the construction of a nailing line
		ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
		// add the nailing line to the database
		ptStartNailLine.vis(1);
		ptEndNailLine.vis(3);
		NailLine nl;
		nl.dbCreate(el, enl);
		nl.setColor(nColorIndex); // set color of Nailing line
		arNL.append(nl);
	}	
	
	NailLine arNLPerimeter[] = NailLine().filterNailLinesCloseToSheetingEdge(arNL, arSh, U(40));
	for( int j=0;j<arNLPerimeter.length();j++ ){
		NailLine nl = arNLPerimeter[j];
		
		PLine path = nl.plPath();
		Point3d arPtPath[] = path.vertexPoints(true);
		if( arPtPath.length() < 2 )
			continue;
		Point3d ptPathStart = arPtPath[0];
		Point3d ptPathEnd = arPtPath[arPtPath.length() - 1];
		Vector3d vPath(ptPathEnd - ptPathStart);
		double pathLength = vPath.length();
		vPath.normalize();
		double dEdgeDifference = (dDistanceToSheetEdgePerimeter - dDistanceToSheetEdgeIntermediate);
		if( (pathLength - 2 * dEdgeDifference - dMinLengthOfNailLine ) > 0 ){
			nl.setPlPath(PLine(ptPathStart + vPath * dEdgeDifference, ptPathEnd - vPath * dEdgeDifference));
			nl.setSpacing(dPerimeterNailSpacing);
		}
		else{
			nl.dbErase();
		}		
	}
	
	// jacks
	Beam arBmJack[0];
	arBmJack.append(arBmJackOverOpening);
	arBmJack.append(arBmJackUnderOpening);
	// get all naillines and apply filters on these nailines
	arSeg = NailLine().calculateAllowedNailLineSegments(
		arBmJack, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
		arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
		bAllowSheetsToMerge, dShrinkDistNailLine
	);
	
	// now add nailing lines
	for (int n=0; n<arSeg.length(); n++) {
		Point3d ptStartNailLine = arSeg[n].ptStart();
		Point3d ptEndNailLine = arSeg[n].ptEnd();
		
		int bNailLineIsValid = true;
		for( int j=0;j<arBmSupporting.length();j++ ){
			Beam bmSupporting = arBmSupporting[j];
			
			if( abs(vx.dotProduct(bmSupporting.ptCen() - ptStartNailLine)) < U(5) ){
				bNailLineIsValid = false;
				break;
			}
		}
		
		if( !bNailLineIsValid )
			continue;
		
		LineSeg lnSeg(ptStartNailLine, ptEndNailLine);
		lnSeg.vis(n);
		
		Vector3d vLine(ptEndNailLine - ptStartNailLine);
		vLine.normalize();
		
		// first check with openings
		int bPtStartIsUpdated = false;
		int bPtEndIsUpdated = false;
		for( int j=0;j<arPlOpeningZone.length();j++ ){			
			PLine plZn = arPlOpeningZone[j];
			Point3d arPtIntersect[] = plZn.intersectPoints(ptStartNailLine, vLine);
			if( arPtIntersect.length() != 2 )
				continue;
			
			double dDistanceToEdge = dDistanceToSheetEdgePerimeter;
			if(  vy.dotProduct(ptStartNailLine - arPtIntersect[1]) > 0 && vy.dotProduct(ptEndNailLine - arPtIntersect[1]) > 0 )
				dDistanceToEdge = dDistanceToOpeningTopEdge;
			
			double dStart = vLine.dotProduct(ptStartNailLine - arPtIntersect[1]);
			if( dStart > 0 && dStart < dDistanceToEdge ){
				ptStartNailLine += vLine * (dDistanceToEdge - dStart);
				bPtStartIsUpdated = true;
			}
			double dEnd = vLine.dotProduct(arPtIntersect[0] - ptEndNailLine);
			if( dEnd > 0 ){
				ptEndNailLine -= vLine * (dDistanceToEdge - dEnd);
				bPtEndIsUpdated = true;
			}
		}
		// and after that with the outside ring
		for( int j=0;j<arPlZone.length();j++ ){
			int bRingIsOpening = arBRingIsOpening[j];
			if( bRingIsOpening )
				continue;
			
			PLine plZn = arPlZone[j]; plZn.vis(1);
			Point3d arPtIntersect[] = plZn.intersectPoints(ptStartNailLine, vLine);
			if( arPtIntersect.length() != 2 )
				continue;
			double dStart = vLine.dotProduct(ptStartNailLine - arPtIntersect[0]);
			if( !bPtStartIsUpdated && dStart > 0 && dStart < U(250) )
				ptStartNailLine += vLine * (dDistanceToSheetEdgePerimeter - dStart);
			double dEnd = vLine.dotProduct(arPtIntersect[1] - ptEndNailLine);
			if( !bPtEndIsUpdated && dEnd > 0 && dEnd < U(250) )
				ptEndNailLine -= vLine * (dDistanceToSheetEdgePerimeter - dEnd);
		}
			
		if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )
			continue;
		
		LineSeg lnSeg2(ptStartNailLine, ptEndNailLine);
		lnSeg2.vis(n);
		
		// make ElemNail tool to be used in the construction of a nailing line
		ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
		// add the nailing line to the database
		NailLine nl;
		nl.dbCreate(el, enl);
		nl.setColor(nColorIndex); // set color of Nailing line
	}
	
	dShrinkDistBeam = U(0);
	dShrinkDistSheet = U(0);
	
	// start end studs
	dSpacing = dPerimeterNailSpacing;
	// get all naillines and apply filters on these nailines
	arSeg = NailLine().calculateAllowedNailLineSegments(
		arBmStartEnd, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
		arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
		bAllowSheetsToMerge, dShrinkDistNailLine
	);
	
	// now add nailing lines
	for (int n=0; n<arSeg.length(); n++) {
		Point3d ptStartNailLine = arSeg[n].ptStart();
		Point3d ptEndNailLine = arSeg[n].ptEnd();
		
		if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )continue;
		
		// make ElemNail tool to be used in the construction of a nailing line
		ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
		// add the nailing line to the database
		NailLine nl;
		nl.dbCreate(el, enl);
		nl.setColor(nColorIndex); // set color of Nailing line
	}
		
	// opening
	dSpacing = dSpacingOpening;
	
	// get all naillines and apply filters on these nailines
	arSeg = NailLine().calculateAllowedNailLineSegments(
		arBmOpening, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
		arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
		bAllowSheetsToMerge, dShrinkDistNailLine
	);
	
	// now add nailing lines
	for (int n=0; n<arSeg.length(); n++) {
		Point3d ptStartNailLine = arSeg[n].ptStart();
		Point3d ptEndNailLine = arSeg[n].ptEnd();
				
		if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )continue;
		
		// make ElemNail tool to be used in the construction of a nailing line
		ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
		// add the nailing line to the database
		NailLine nl;
		nl.dbCreate(el, enl);
		nl.setColor(nColorIndex); // set color of Nailing line
	}
	
	// kingstuds
	if( nNailKingStud ){
		dSpacing = dIntermediateNailSpacing;
		
		Beam arBmTmp[0];
		for( int j=0;j<arBmKingStud.length();j++ ){
			Beam bm = arBmKingStud[j];
			if( arBmStartEnd.find(bm) != -1 )
				continue;
			arBmTmp.append(bm);
		}
		arBmKingStud = arBmTmp;
		
		arSeg = NailLine().calculateAllowedNailLineSegments(
			arBmKingStud, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
			arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
			bAllowSheetsToMerge, dShrinkDistNailLine
		);
		
		// now add nailing lines
		for (int n=0; n<arSeg.length(); n++) {
			Point3d ptStartNailLine = arSeg[n].ptStart();
			Point3d ptEndNailLine = arSeg[n].ptEnd();
			
			LineSeg lnSeg(ptStartNailLine, ptEndNailLine);
			lnSeg.vis(n);
			
			Vector3d vLine(ptEndNailLine - ptStartNailLine);
			vLine.normalize();
			
			for( int j=0;j<arPlZone.length();j++ ){
				int bRingIsOpening = arBRingIsOpening[j];
				if( bRingIsOpening )
					continue;
				
				PLine plZn = arPlZone[j];
				Point3d arPtIntersect[] = plZn.intersectPoints(ptStartNailLine, vLine);
				if( arPtIntersect.length() != 2 )
					continue;
				double dStart = vLine.dotProduct(ptStartNailLine - arPtIntersect[0]);
				if( dStart > 0 && dStart < U(500) )
					ptStartNailLine += vLine * (dDistanceToSheetEdgePerimeter - dStart);
				double dEnd = vLine.dotProduct(arPtIntersect[1] - ptEndNailLine);
				if( dEnd > 0 && dEnd < U(500) )
					ptEndNailLine -= vLine * (dDistanceToSheetEdgePerimeter - dEnd);
			}
				
			if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )
				continue;
			
			LineSeg lnSeg2(ptStartNailLine, ptEndNailLine);
			lnSeg2.vis(n);
			
			// make ElemNail tool to be used in the construction of a nailing line
			ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
			// add the nailing line to the database
			NailLine nl;
			nl.dbCreate(el, enl);
			nl.setColor(nColorIndex); // set color of Nailing line
		}
	}
	dSpacing = dSpacingOpening;

	// supporting beams
	arSeg = NailLine().calculateAllowedNailLineSegments(
		arBmSupporting, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
		arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
		bAllowSheetsToMerge, dShrinkDistNailLine
	);
	
	// now add nailing lines
	for (int n=0; n<arSeg.length(); n++) {
		Point3d ptStartNailLine = arSeg[n].ptStart();
		Point3d ptEndNailLine = arSeg[n].ptEnd();
		
		LineSeg lnSeg(ptStartNailLine, ptEndNailLine);
		lnSeg.vis(n);
		
		Vector3d vLine(ptEndNailLine - ptStartNailLine);
		vLine.normalize();
		
		for( int j=0;j<arPlZone.length();j++ ){
			int bRingIsOpening = arBRingIsOpening[j];
			if( bRingIsOpening )
				continue;
			
			PLine plZn = arPlZone[j];
			Point3d arPtIntersect[] = plZn.intersectPoints(ptStartNailLine, vLine);
			if( arPtIntersect.length() != 2 )
				continue;
			double dStart = vLine.dotProduct(ptStartNailLine - arPtIntersect[0]);
			if( dStart > 0 && dStart < U(1000) )
				ptStartNailLine += vLine * (dDistanceToSheetEdgePerimeter - dStart);
			double dEnd = vLine.dotProduct(arPtIntersect[1] - ptEndNailLine);
			if( dEnd > 0 && dEnd < U(1000) )
				ptEndNailLine -= vLine * (dDistanceToSheetEdgePerimeter - dEnd);
		}
			
		if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )
			continue;
		
		LineSeg lnSeg2(ptStartNailLine, ptEndNailLine);
		lnSeg2.vis(n);
		
		// make ElemNail tool to be used in the construction of a nailing line
		ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
		// add the nailing line to the database
		NailLine nl;
		nl.dbCreate(el, enl);
		nl.setColor(nColorIndex); // set color of Nailing line
	}
	
	// very top plate
	if( nNailVeryTopPlate ){
		dSpacing = dSpacingVeryTopPlate;
		
		// get all naillines and apply filters on these nailines
		LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
			arBmVeryTopPlate, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
			arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
			bAllowSheetsToMerge, dShrinkDistNailLine
		);
		
		// now add nailing lines
		for (int n=0; n<arSeg.length(); n++) {
			Point3d ptStartNailLine = arSeg[n].ptStart();
			Point3d ptEndNailLine = arSeg[n].ptEnd();
			
			if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )continue;
			
			// make ElemNail tool to be used in the construction of a nailing line
			ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
			// add the nailing line to the database
			NailLine nl;
			nl.dbCreate(el, enl);
			nl.setColor(nColorIndex); // set color of Nailing line
		}	
	}
	
	// top plate
	if( nNailTopPlate ){
		dSpacing = dSpacingTopPlate;
		
		// get all naillines and apply filters on these nailines
		LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
			arBmTopPlate, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
			arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
			bAllowSheetsToMerge, dShrinkDistNailLine
		);
		
		// now add nailing lines
		for (int n=0; n<arSeg.length(); n++) {
			Point3d ptStartNailLine = arSeg[n].ptStart();
			Point3d ptEndNailLine = arSeg[n].ptEnd();
					
			if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )continue;
			
			// make ElemNail tool to be used in the construction of a nailing line
			ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
			// add the nailing line to the database
			NailLine nl;
			nl.dbCreate(el, enl);
			nl.setColor(nColorIndex); // set color of Nailing line
		}
	}
	
	// bottom plate
	if( nNailBottomPlate ){
		dSpacing = dSpacingBottomPlate;
		
		// get all naillines and apply filters on these nailines
		LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
			arBmBottomPlate, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
			arSh, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
			bAllowSheetsToMerge, dShrinkDistNailLine
		);
		
		// now add nailing lines
		for (int n=0; n<arSeg.length(); n++) {
			Point3d ptStartNailLine = arSeg[n].ptStart();
			Point3d ptEndNailLine = arSeg[n].ptEnd();
					
			if( Vector3d(ptEndNailLine - ptStartNailLine).length() < dMinLengthOfNailLine )continue;
			
			// make ElemNail tool to be used in the construction of a nailing line
			ElemNail enl(nZone, ptStartNailLine, ptEndNailLine, dSpacing, nToolingIndex);
			// add the nailing line to the database
			NailLine nl;
			nl.dbCreate(el, enl);
			nl.setColor(nColorIndex); // set color of Nailing line
		}	
	}
}

for( int i=0;i<arBmDummy.length();i++ ){
	Beam bmDummy = arBmDummy[i];
	bmDummy.dbErase();
}

eraseInstance();














#End
#BeginThumbnail























#End
