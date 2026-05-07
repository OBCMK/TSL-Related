#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
03.02.2010  -  version 1.0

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
/// Tsl to create a gate
/// </summary>

/// <insert>
/// Select a position.
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="03.02.2010"></version>

/// <history>
/// AS - 1.00 - 03.02.2010	- Pilot version
/// </hsitory>

double dEps = Unit(.01, "mm");

// executeMode:
// 0 = default
// 1 = data changed
// 2 = regenerate
int nExecuteMode = 0;
if( _Map.hasInt("ExecuteMode") ){
	nExecuteMode = _Map.getInt("ExecuteMode");
	_Map.removeAt("ExecuteMode", TRUE);
}

double dBaseHeight = U(0);

PropDouble dLengthGate(0, U(3000), T("|Gate length|"));
PropDouble dHeigthGate(1, U(1500), T("|Gate heigth|"));
PropDouble dHeightDifference(2, U(500),T("|Gate height difference|"));

PropDouble dLengthPost(3, U(1500), T("|Length post|"));
PropDouble dHeightPost(4, U(100), T("|Height/Width post|"));
double dWidthPost=dHeightPost;

double dHeigthBeam = 120;
double dWidthBeam = 80;

PropDouble dGapToPost(5, U(30), T("|Gap to post|"));
PropDouble dGapBetweenPanels(6, U(10), T("|Gap between panels|"));
PropDouble dGapAtBottom(7, U(50), T("|Gap at bottom|"));



PropDouble dLengthPart(8, U(1400), T("|Length part|"));
PropDouble dWidthPart(9, U(180), T("|Width part|"));
PropDouble dThicknessPart(10, U(18), T("|Thickness part|"));
PropDouble dMinimumGapBetweenParts(11, U(20), T("|Minimum gap between parts|"));

String arSAlignment[] = {T("|Left|"), T("|Centre|"), T("|Right|")};
int arNAlignment[] = {-1, 0, 1};
PropString sAlignment(0, arSAlignment, T("|Alignment|"),1);

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sAutoRecalc(1, arSYesNo, T("|Auto-recalc|"),1);

String arSPropNamesForRecalc[] = {
	T("|Gate length|"),
	T("|Gate heigth|"),
	
	T("|Length post|"),
	T("|Height post|"),
	T("|Width post|"),
	
	T("|Gap to post|"),
	T("|Gap between panels|"),
	T("|Gap at bottom|"),
	
	T("|Length part|"),
	T("|Width part|"),
	T("|Thickness part|"),
	T("|Minimum gap between parts|"),
	
	T("|Alignment|"),
	
	T("|Auto-recalc|")
};

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	_Pt0 = getPoint(T("|Select an insertion point|"));
}

int nAlignment = arNAlignment[arSAlignment.find(sAlignment,1)];
int bAutoRecalc = arNYesNo[arSYesNo.find(sAutoRecalc,1)];

Vector3d vx = _XW;
Vector3d vy = _YW;
if( _Map.hasVector3d("vx") ){
	vx = _Map.getVector3d("vx");
	vy = _Map.getVector3d("vy");
}
Vector3d vz = vx.crossProduct(vy);

// base plane for gate
Plane pnZ(_PtW + vz * dBaseHeight, vz);

// continue insert
if( _bOnInsert ){
	_PtG.setLength(2);
	_PtG[0] = _Pt0 + vy * .5 * dHeightPost - vx * (1 - nAlignment) * .5 * dLengthGate;
	_PtG[1] = _PtG[0] + vx * dLengthGate;
	
	_Map.setInt("ExecuteMode", 2);
	
	return;	
}

// construction is changed because one of the grippoints is moved....
if( _kNameLastChangedProp == "_PtG0" ||  _kNameLastChangedProp == "_PtG1" ){
	// make sure that points in _PtG are on same plane
	_PtG = pnZ.projectPoints(_PtG);

	// update the length and orientation based on the new grippoints
	vx = (_PtG[1] - _PtG[0]);
	dLengthGate.set(vx.length());
	vx.normalize();
	vy = vz.crossProduct(vx);
	vy.normalize();
	_Map.setVector3d("vx", vx);
	_Map.setVector3d("vy", vy);
	
	_Pt0 = _PtG[0] - vy * .5 * dHeightPost + vx * (1 - nAlignment) * .5 * dLengthGate;
	
	nExecuteMode = 1;
	if( bAutoRecalc )
		nExecuteMode = 2;
}

//  or the sizes, alignment, etc...  of the gate are changed in the properties
// NOTE: 	This only works if the properties are changed through the OPM,
// 			its not working if they are changed through the properties diaglog of the tsl.
//			In order to have that working we need to keep track of the changes in the properties through the _Map;
//			store the previous value and compare it with the current value
if( arSPropNamesForRecalc.find(_kNameLastChangedProp) != -1 ){
	_PtG[0] = _Pt0 + vy * .5 * dHeightPost - vx * (1 - nAlignment) * .5 * dLengthGate;
	_PtG[1] = _PtG[0] + vx * dLengthGate;
	
	nExecuteMode = 1;
	if( bAutoRecalc )
		nExecuteMode = 2;
}

// draw the outline of the gate
Point3d ptFrontLeft = _PtG[0] - vy * .5 * dHeightPost;
PLine plOutlineGate(vz);
plOutlineGate.addVertex(ptFrontLeft);
plOutlineGate.addVertex(ptFrontLeft + vx * dLengthGate);
plOutlineGate.addVertex(ptFrontLeft + vx * dLengthGate + vy * dHeightPost);
plOutlineGate.addVertex(ptFrontLeft + vy * dHeightPost);
plOutlineGate.close();
Display dpOutline(4);
dpOutline.draw(plOutlineGate);

// define the coordinate system of the gate
CoordSys csGate(ptFrontLeft, vx, vy, vz);

// add an option to the custom tsl menu. This option recalculates the gate
String sRecalc = T("Recalculate gate");
addRecalcTrigger(_kContext, sRecalc );
if( _kExecuteKey == sRecalc ){
	nExecuteMode = 2;
}

// act depending of the value of the execute mode
if( nExecuteMode == 1 ){
	Display dpConstructionChanged(1);
	dpConstructionChanged.draw(PLine(_PtG[0], _PtG[1] + vz * dLengthPost));
	dpConstructionChanged.draw(PLine(_PtG[1], _PtG[0] + vz * dLengthPost));
	
}
else if( nExecuteMode == 2 ){
	
	Map mapPosts;
	// clear the posts which were created before the gate was changed.
	if( _Map.hasMap("Posts") ){
		mapPosts = _Map.getMap("Posts");
		for( int i=0;i<mapPosts.length();i++ ){
			if( mapPosts.keyAt(i) == "Post" && mapPosts.hasEntity("Post") ){
				Entity entPost = mapPosts.getEntity(i);
				entPost.dbErase();
			}
		}
		mapPosts = Map();
	}
	Map mapParts;
	// clear the parts which were created before the gate was changed.
	if( _Map.hasMap("Parts") ){
		mapParts = _Map.getMap("Parts");
		for( int i=0;i<mapParts.length();i++ ){
			if( mapParts.keyAt(i) == "Part" && mapParts.hasEntity("Part") ){
				Entity entPart = mapParts.getEntity(i);
				entPart.dbErase();
			}
		}
		mapParts = Map();
	}
	
	_Beam.setLength(0);
	
	// create left post
	Beam postLeft;
	postLeft.dbCreate(_PtG[0], vz, vx, -vy, dLengthPost, dWidthPost, dHeightPost, 1, -1, 0);
	postLeft.setColor(32);
	mapPosts.appendEntity("Post", postLeft);
	_Beam.append(postLeft);
	
	// create left panel
	double dLengthPanelLeft = .5 * (dLengthGate - 2 * (dWidthPost + dGapToPost) - dGapBetweenPanels) - dWidthPart;
	int nNrOfPartsLeft = int(dLengthPanelLeft / (dWidthPart + dMinimumGapBetweenParts));
	double dGapBetweenPartsLeft = dLengthPanelLeft / nNrOfPartsLeft - dWidthPart;
	nNrOfPartsLeft++;
	Point3d ptStartDistributionLeft = _PtG[0] + vx * (dWidthPost + dGapToPost) + vz * dGapAtBottom;
	for( int i=0;i<nNrOfPartsLeft;i++ ){
		Point3d ptPart = ptStartDistributionLeft + vx * i * (dWidthPart + dGapBetweenPartsLeft);
		Beam bmPart;
		bmPart.dbCreate(ptPart, vz, vx, -vy, dLengthPart, dWidthPart, dThicknessPart, 1, 1, 0);
		bmPart.setColor(32);
		mapParts.appendEntity("Part", bmPart);
		_Beam.append(bmPart);
	}
	
	// create right post
	Beam postRight;
	postRight.dbCreate(_PtG[1], vz, vx, -vy, dLengthPost, dWidthPost, dHeightPost, 1, 1, 0);
	postRight.setColor(32);
	mapPosts.appendEntity("Post", postRight);
	_Beam.append(postRight);

	
	// create right panel
	double dLengthPanelRight = .5 * (dLengthGate - 2 * (dWidthPost + dGapToPost) - dGapBetweenPanels) - dWidthPart;
	int nNrOfPartsRight = int(dLengthPanelRight / (dWidthPart + dMinimumGapBetweenParts));
	double dGapBetweenPartsRight = dLengthPanelRight / nNrOfPartsRight - dWidthPart;
	nNrOfPartsRight++;
	Point3d ptStartDistributionRight = _PtG[1] - vx * (dWidthPost + dGapToPost) + vz * dGapAtBottom;
	for( int i=0;i<nNrOfPartsRight;i++ ){
		Point3d ptPart = ptStartDistributionRight - vx * i * (dWidthPart + dGapBetweenPartsRight);
		Beam bmPart;
		bmPart.dbCreate(ptPart, vz, vx, -vy, dLengthPart, dWidthPart, dThicknessPart, 1, -1, 0);
		bmPart.setColor(32);
		mapParts.appendEntity("Part", bmPart);
		_Beam.append(bmPart);

	}
	
	//frame left

      double dLdoor = dLengthGate/2-dGapBetweenPanels/2-dGapToPost;
	double dLdoorBeam = dLdoor-dHeigthBeam *2;
	
	Point3d pL1 =_PtG[0]+vz*dGapAtBottom+vx*dGapToPost;
	Point3d pL2 = pL1+vz*dHeigthGate;
	Point3d pL3 = pL2+vx*dLdoor ;
	Point3d pL4 = pL1+vx*dLdoor ;
      Point3d pLM = pL1+vz*dHeigthGate/2;

	Point3d piL1 =pL1+vx*dHeigthBeam ;
	Point3d piL2 = pL2+vx*dHeigthBeam ;
	Point3d piL3 = pL3-vx*dHeigthBeam ;
	Point3d piL4 = pL4-vx*dHeigthBeam ;
      Point3d piLM = piL1+vz*dHeigthGate/2;
	
	PLine plGateLeft(vy);
	plGateLeft.addVertex(pL1);
	plGateLeft.addVertex(pL2);
	plGateLeft.addVertex(pL3);
	plGateLeft.addVertex(pL4);
	plGateLeft.close();
	
	dpOutline.draw(plGateLeft);
	
	Point3d pR1 =_PtG[1]+vz*dGapAtBottom-vx*dGapToPost;
	Point3d pR2 = pR1+vz*dHeigthGate;
	Point3d pR3 = pR2-vx*dLdoor ;
	Point3d pR4 = pR1-vx*dLdoor ;
      Point3d pRM = pR1+vz*dHeigthGate/2;

	Point3d piR1 =pR1-vx*dHeigthBeam ;
	Point3d piR2 = pR2-vx*dHeigthBeam ;
	Point3d piR3 = pR3+vx*dHeigthBeam ;
	Point3d piR4 = pR4+vx*dHeigthBeam ;
      Point3d piRM = piR1+vz*dHeigthGate/2;
	
	PLine plGateRight(vy);
	plGateRight.addVertex(pR1);
	plGateRight.addVertex(pR2);
	plGateRight.addVertex(pR3);
	plGateRight.addVertex(pR4);
	plGateRight.close();
	
	dpOutline.draw(plGateRight);
	
	
	Beam BmBottomLeft;
	
	BmBottomLeft.dbCreate(piL1 ,vx,vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam ,1,1,1);
	BmBottomLeft.setColor(3);
	mapParts.appendEntity("Part",BmBottomLeft);
	_Beam.append(BmBottomLeft);
	
	Beam BmBottomR;
	
	BmBottomR.dbCreate(piR1 ,-vx,vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam ,1,1,1);
	BmBottomR.setColor(3);
	mapParts.appendEntity("Part",BmBottomR);
	_Beam.append(BmBottomR);
	
	
	Beam BmMidLeft;
	
	BmMidLeft.dbCreate(piLM ,vx,vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam,1,1,0);
	BmMidLeft.setColor(3);
	mapParts.appendEntity("Part",BmMidLeft);
	_Beam.append(BmMidLeft);
	
	Beam BmMidR;
	
	BmMidR.dbCreate(piRM ,-vx,vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam,1,1,0);
	BmMidR.setColor(3);
	mapParts.appendEntity("Part",BmMidR);
	_Beam.append(BmMidR);

	
	Beam BmVerticalLeft1;
	
	BmVerticalLeft1.dbCreate(pL1 ,vz,vy,vx,dHeigthGate,dWidthBeam ,dHeigthBeam,1,1,1);
	BmVerticalLeft1.setColor(3);
	mapParts.appendEntity("Part",BmVerticalLeft1);
	_Beam.append(BmVerticalLeft1);
	
	Beam BmVerticalR1;
	
	BmVerticalR1.dbCreate(pR1 ,vz,vy,vx,dHeigthGate,dWidthBeam ,dHeigthBeam,1,1,-1);
	BmVerticalR1.setColor(3);
	mapParts.appendEntity("Part",BmVerticalR1);
	_Beam.append(BmVerticalR1);
	
	Beam BmVerticalLeft2;

	BmVerticalLeft2.dbCreate(pL4 ,vz,vy,vx,dHeigthGate-dHeightDifference,dWidthBeam ,dHeigthBeam,1,1,-1);
	BmVerticalLeft2.setColor(3);
	mapParts.appendEntity("Part",BmVerticalLeft2);
	_Beam.append(BmVerticalLeft2);
	
	Beam BmVerticalR2;

	BmVerticalR2.dbCreate(pR4 ,vz,vy,vx,dHeigthGate-dHeightDifference,dWidthBeam ,dHeigthBeam,1,1,1);
	BmVerticalR2.setColor(3);
	mapParts.appendEntity("Part",BmVerticalR2);
	_Beam.append(BmVerticalLeft2);
	
	if (dHeightDifference==0){
		
			
		Beam BmTopLeft;
	
		BmTopLeft.dbCreate(piL2 ,vx,vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam,1,1,-1);
		BmTopLeft.setColor(3);
		mapParts.appendEntity("Part",BmTopLeft);
		_Beam.append(BmTopLeft);
			
		Beam BmTopR;
	
		BmTopR.dbCreate(piR2 ,-vx,vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam,1,1,-1);
		BmTopR.setColor(3);
		mapParts.appendEntity("Part",BmTopR);
		_Beam.append(BmTopR);
	}
	else{
		double A = dHeightDifference/2;
		double B = dLdoorBeam /2;
		double Alfa = atan(B/A);
		double Beta = 90-Alfa;
		double dRad = B/sin(2*Beta);
		
		Point3d pt1 = _PtG[0];
		Point3d pt2 = pt1+vx*B+vz*A;
		Point3d pt3 = pt1 + vx *B*2 +vz*A*2;
		
		PLine PlBase(vy);
		PlBase.addVertex(pt1);
		PlBase.addVertex(pt2,dRad,_kCWise);
		PlBase.addVertex(pt3,dRad,_kCCWise);
		
		dpOutline.draw(PlBase);
		
		PLine PlClose(vy);
		PlClose.addVertex(pt1+vz*dHeigthBeam );
		PlClose.addVertex(pt2+vz*dHeigthBeam ,dRad,_kCWise);
		PlClose.addVertex(pt3+vz*dHeigthBeam ,dRad,_kCCWise);
		
		dpOutline.draw(PlClose);
		
		int CurveNumber=0;
		
		for( int i=1;i<8;i++ ){
			CurvedStyle CurveTest("CurveGate"+i);
			Entity arBm[] =CurveTest.getReferencesToMe();
			if (arBm.length()==0){
				CurveTest.dbErase();
				CurveNumber= i	;
			}
		}
		String CurveName = "CurveGate"+CurveNumber;
		
		CurvedStyle CurveBeamStyle(CurveName) ;
		CurveBeamStyle.dbCreate(PlBase,PlClose,vx,pt1,dWidthBeam );
		
		if (CurveBeamStyle.bIsValid()){
			reportMessage("/n curve OK");
		}
		else {
			reportMessage("/n curve not OK");
			
		}
		
		
		_Map.setString("CurveName",CurveName);
		
	
		Beam BmCurveBeamL;
		Point3d ptCurveBeamL = piL2-vz*dHeightDifference/2;
	
		
		BmCurveBeamL.dbCreate(ptCurveBeamL ,vx,-vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam ,1,-1,-1);
		BmCurveBeamL.setCurvedStyle(CurveName );
	
		BmCurveBeamL.setColor(1);
		
		mapParts.appendEntity("Part",BmCurveBeamL);
		
		_Beam.append(BmCurveBeamL);
	
	
		Beam BmCurveBeamR;
		Point3d ptCurveBeamR = piR2-vz*dHeightDifference/2;
	
		
		BmCurveBeamR.dbCreate(ptCurveBeamR ,-vx,-vy,vz,dLdoorBeam ,dWidthBeam ,dHeigthBeam ,1,-1,-1);
		BmCurveBeamR.setCurvedStyle(CurveName );
	
		BmCurveBeamR.setColor(1);
		
		mapParts.appendEntity("Part",BmCurveBeamR);
		
		_Beam.append(BmCurveBeamR);
		
		
	}
	
	
	_Map.setMap("Posts", mapPosts);
	_Map.setMap("Parts", mapParts);
	
	// reset the execution mode to its default
	nExecuteMode = 0;
}
#End
#BeginThumbnail

#End
