#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
15.05.2009  -  version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This creates an electrical cabinet in a wall
/// </summary>

/// <insert>
/// Select an elements
/// </insert>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.00" date="15.05.2009"></version>

/// <history>
/// AS - 1.00 - 15.05.2009 - Pilot version
/// </history>

//Sizes
PropDouble dWidthCabinet(0, U(500), T("|Width of the cabinet|"));
PropDouble dStartHeightCabinet(1, U(500), T("|Start-height of the cabinet|"));

//Side
String arSSide[] = {T("|Back|"), T("|Front|")};
int arNSide[] = {-1, 1};
PropString sSide(0, arSSide, T("|Side|"),1);

//ElemSaw
PropInt nToolingIndexSaw(0,0,T("Tooling index saw"));

String arSSideRight[]= {T("Left"),T("Right")};
int arNSideRight[]={_kLeft, _kRight};
PropString sSideRight(1,arSSideRight,T("Side right"),0);

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString sTurn(2,arSTurn,T("Turning direction"),0);

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString sOShoot(3,arSOShoot,T("Overshoot"),0);

double dAdditionalDepth = 0;

//Holes
PropInt nToolingIndexDrill(1,0,T("Tooling index drill"));

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString sVacuum(7,arSVacuum,T("Vacuum"),1);

PropDouble dX1(2, U(0), T("|X - Box 1|"));
PropDouble dY1(3, U(0), T("|Y - Box 1|"));
PropDouble dDiam1(4, U(76), T("|Diameter - Box 1|"));

PropDouble dX2(5, U(0), T("|X - Box 2|"));
PropDouble dY2(6, U(0), T("|Y - Box 2|"));
PropDouble dDiam2(7, U(76), T("|Diameter - Box 2|"));

PropDouble dX3(8, U(0), T("|X - Box 3|"));
PropDouble dY3(9, U(0), T("|Y - Box 3|"));
PropDouble dDiam3(10, U(76), T("|Diameter - Box 3|"));

PropDouble dX4(11, U(0), T("|X - Box 4|"));
PropDouble dY4(12, U(0), T("|Y - Box 4|"));
PropDouble dDiam4(13, U(76), T("|Diameter - Box 4|"));

PropDouble dX5(14, U(0), T("|X - Box 5|"));
PropDouble dY5(15, U(0), T("|Y - Box 5|"));
PropDouble dDiam5(16, U(76), T("|Diameter - Box 5|"));

PropDouble dX6(17, U(0), T("|X - Box 6|"));
PropDouble dY6(18, U(0), T("|Y - Box 6|"));
PropDouble dDiam6(19, U(76), T("|Diameter - Box 6|"));

double dMaxDiamDrill = U(50);

//Load properties from catalog
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();

	_Element.append(getElement(T("|Select an element|")));
	_Pt0 = getPoint(T("|Select an insertion point|"));
	
	return;	
}

//Selected element
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
Element el = _Element[0];

//resolve properties
//Side: back/front
int nSide = arNSide[arSSide.find(sSide,1)];
int nSideRight = arNSideRight[arSSideRight.find(sSideRight,0)];
int nTurn = arNTurn[arSTurn.find(sTurn,0)];
int nOShoot = arNOShoot[arSOShoot.find(sOShoot,0)];
int nVacuum = arNVacuum[arSVacuum.find(sVacuum,1)];

//Zone thickness
double dZnThickness = el.zone(nSide).dH();
double dElThickness = el.zone(0).dH();
//CoordSys element
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Line element-X
Line lnX(ptEl, vxEl);

//Reposition _Pt0
_Pt0 = lnX.closestPointTo(_Pt0);
if( nSide == -1 )
	_Pt0 -= vzEl * dElThickness;

//Beams
Beam arBm[] = el.beam();

//Find Bottom plates
int arNValidBmTypeBP[] = {
	_kSFBottomPlate
};
//and studs...
int arNValidBmTypeStud[] = {
	_kStud
};
Beam arBmBP[0];
Beam arBmStud[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( arNValidBmTypeBP.find(bm.type()) != -1 )
		arBmBP.append(bm);
	if( arNValidBmTypeStud.find(bm.type()) != -1 && bm.beamCode().token(0) != "A" )
		arBmStud.append(bm);
}

//CoordSys cabinet
CoordSys csCabinet(_Pt0, vxEl * nSide, vyEl, vzEl * nSide);
Point3d ptCabinet = csCabinet.ptOrg();
Vector3d vxCabinet = csCabinet.vecX();
Vector3d vyCabinet = csCabinet.vecY();
Vector3d vzCabinet = csCabinet.vecZ();

//Extremes
Point3d ptLeft = ptCabinet - vxCabinet * .5 * dWidthCabinet;
Point3d ptRight = ptCabinet + vxCabinet * .5 * dWidthCabinet;
Point3d ptTop = ptCabinet + vyCabinet * dStartHeightCabinet;
Point3d ptBottom = el.profBrutto(nSide).closestPointTo(ptCabinet);
ptBottom += vzCabinet * vzCabinet.dotProduct(ptCabinet - ptBottom);
//Visualize 
ptLeft.vis();
ptRight.vis();
ptTop.vis();
ptBottom.vis();

//Create saw line
PLine plSaw(vzCabinet);
plSaw.addVertex(ptBottom + vxCabinet * vxCabinet.dotProduct(ptRight - ptBottom));
plSaw.addVertex(ptTop + vxCabinet * vxCabinet.dotProduct(ptRight - ptTop));
plSaw.addVertex(ptTop + vxCabinet * vxCabinet.dotProduct(ptLeft - ptTop));
plSaw.addVertex(ptBottom + vxCabinet * vxCabinet.dotProduct(ptLeft - ptBottom));
plSaw.vis(4);

//Create elemSaw and add it to the element
ElemSaw elSaw(nSide, plSaw, dZnThickness + dAdditionalDepth, nToolingIndexSaw, nSideRight, nTurn, nOShoot);
el.addTool(elSaw);
//Create no-nail zone
ElemNoNail elNoNail(nSide, plSaw);
el.addTool(elNoNail);

//Create the elemDrills
Point3d arPtDrill[0];
double arDDiamDrill[0];

if( dY1 > 0 ){
	arPtDrill.append(ptCabinet + vxCabinet * dX1 + vyCabinet * dY1);
	arDDiamDrill.append(dDiam1);
}
if( dY2 > 0 ){
	arPtDrill.append(ptCabinet + vxCabinet * dX2 + vyCabinet * dY2);
	arDDiamDrill.append(dDiam2);
}
if( dY3 > 0 ){
	arPtDrill.append(ptCabinet + vxCabinet * dX3 + vyCabinet * dY3);
	arDDiamDrill.append(dDiam3);
}
if( dY4 > 0 ){
	arPtDrill.append(ptCabinet + vxCabinet * dX4 + vyCabinet * dY4);
	arDDiamDrill.append(dDiam4);
}
if( dY5 > 0 ){
	arPtDrill.append(ptCabinet + vxCabinet * dX5 + vyCabinet * dY5);
	arDDiamDrill.append(dDiam5);
}
if( dY6 > 0 ){
	arPtDrill.append(ptCabinet + vxCabinet * dX6 + vyCabinet * dY6);
	arDDiamDrill.append(dDiam6);
}

for( int i=0;i<arPtDrill.length();i++ ){
	Point3d ptDrill = arPtDrill[i];
	double dDiamDrill = arDDiamDrill[i];
	
	//ElemDrill
	ElemDrill elDrill(nSide, ptDrill, vzCabinet, dZnThickness, dDiamDrill, nToolingIndexDrill );
	elDrill.setVacuum(nVacuum);
	el.addTool(elDrill);
	
	//Create no nail area's
	PLine plDrill(vzCabinet);
	LineSeg lnSegDrill(ptDrill - (.5 * dDiamDrill) * (vxCabinet + vyCabinet), ptDrill + (.5 * dDiamDrill) * (vxCabinet + vyCabinet));
	plDrill.createRectangle(lnSegDrill, vxCabinet, vyCabinet);
	ElemNoNail elNoNail(nSide, plDrill);
	el.addTool(elNoNail);
	
	//Also drill bottom-plates
	Point3d ptDrillBP = ptDrill - vzCabinet * .5 * dElThickness + vyCabinet * vyCabinet.dotProduct(ptEl - ptDrill);
	ptDrillBP.vis();
	double dDiamDrillBP = dDiamDrill;
	if( dDiamDrillBP > dMaxDiamDrill )
		dDiamDrillBP = dMaxDiamDrill;
	
	Drill drill(ptDrillBP, vyCabinet, U(110), .5 * dDiamDrillBP);
	int nNrOfBeamsDrilled = drill.addMeToGenBeamsIntersect(arBmBP);
}

//Remove intersecting studs only when beamcode is not equal to A
for( int i=0;i<arBmStud.length();i++ ){
	Beam bm = arBmStud[i];
	if( (vxCabinet.dotProduct(bm.ptCen() - ptLeft) * vxCabinet.dotProduct(bm.ptCen() - ptRight)) < 0 )
		bm.dbErase();	
}


//Create studs
//Create extra studs
String strScriptName = "GH-Stud"; // name of the script that is inserted by this tsl.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[] = {el};
Point3d lstPoints[1];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

Point3d ptStudLeft = ptLeft - vzCabinet * dElThickness + vyCabinet * dStartHeightCabinet;
ptStudLeft.vis();
Point3d ptStudRight = ptRight - vzCabinet * dElThickness + vyCabinet * dStartHeightCabinet;
Point3d arPtStud[] = {ptStudLeft, ptStudRight};

for( int i=0;i<arPtStud.length();i++ ){
	Point3d ptStudLocation = arPtStud[i];
	for( int j=-1;j<2;j+=2 ){
		Point3d ptStud = ptStudLocation + vxCabinet * j * .5 * el.dBeamHeight();
		lstPoints[0] = ptStud;
	
		//Create stud
		reportMessage(TN("|Stud created|"));
		TslInst tslStud;
		
		lstPropDouble.setLength(0);
		Map mapTsl;
		if( (i==0 && j==1) || (i==1 && j==-1) ){
			mapTsl.setDouble("Height", U(71));
			if( nSide == 1 )
				lstPropDouble.append(U(18));
		}
		tslStud.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
	}
}

#End
#BeginThumbnail

#End
