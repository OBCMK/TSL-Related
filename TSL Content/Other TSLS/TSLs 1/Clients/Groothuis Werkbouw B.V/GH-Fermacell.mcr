#Version 7
#BeginDescription
Deze tsl plaatst los/vast fermacell tussen de aangegeven punten

		--------------------------------------------------------------------------------
			Version: 	1.2
			Date: 	22.04.2009
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a piece of loose-provide fermacell between two selected points. It also adds extra studs at the split locations
/// </summary>

/// <insert>
/// Select an element and and two insertion points.
/// </insert>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.02" date="22.04.2009"></version>

/// <history>
/// AS - 1.00 - 14.04.2009 - Pilot version
/// AS - 1.01 - 15.04.2009 - Add saw lines
/// AS - 1.02 - 22.04.2009 - Shrink sheet profile before checking intersection
/// </history>

String arSSide[] = {T("|Front|"), T("|Back|")};
int arNSide[] = {1, -1};
PropString sSide(0, arSSide, T("|Side|"));

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSSideRight[]= {T("Left"),T("Right")};
int arNSideRight[]={_kLeft, _kRight};
PropString sSideRight(1,arSSideRight,T("Side right"),0);

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString sTurn(2,arSTurn,T("Turning direction"),0);

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString sOShoot(3,arSOShoot,T("Overshoot"),0);

PropDouble dAdditionalDepth(1, -U(.5), T("Additional depth"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	Element el = getElement(T("|Select an element|"));
	Point3d ptLeft = getPoint(T("|Select first point|"));
	Point3d ptRight = getPoint(T("|Select second point|"));
	//Swap points if needed
	if( el.vecX().dotProduct(ptLeft - ptRight) > 0 ){
		Point3d ptTmp = ptLeft;	ptLeft = ptRight;	ptRight = ptTmp;
	}
	
	_Element.setLength(0);
	_Element.append(el);
	
	_Pt0 = (ptLeft + ptRight)/2;
	_Map.setPoint3d("PtLeft", ptLeft, _kAbsolute);
	_Map.setPoint3d("PtRight", ptRight, _kAbsolute);
		
	if (_kExecuteKey=="")
		showDialog();
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//resolve properties
int nSide = arNSide[arSSide.find(sSide,0)];
int nSideRight = arNSideRight[arSSideRight.find(sSideRight,0)];
int nTurn = arNTurn[arSTurn.find(sTurn,0)];
int nOShoot = arNOShoot[arSOShoot.find(sOShoot,0)];

//Selected element
Element el = _Element[0];

//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Line through ptEl in vxEl direction
Line lnElX(ptEl, vxEl);
//Line through ptEl in vyEl direction
Line lnElY(ptEl, vyEl);
Line lnElInverseY(ptEl, -vyEl);

//Get ptLeft and ptRight
Point3d ptLeft = _Map.getPoint3d("PtLeft");
Point3d ptRight = _Map.getPoint3d("PtRight");

//Project left and right onto this line
ptLeft = lnElX.closestPointTo(ptLeft);
ptRight = lnElX.closestPointTo(ptRight);
//Always put _Pt0 between those two points
_Pt0 = (ptLeft + ptRight)/2;

//Find fermacell
Sheet arSh[] = el.sheet();
Sheet arShFermacell[0];
int nZoneFermacell;
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	int nZoneIndex = sh.myZoneIndex();
	String sMaterial = sh.material();
	sMaterial.makeLower();
	
	if( sMaterial == "fermacell" && ((nZoneIndex < 0 && nSide < 0) || (nZoneIndex > 0 && nSide > 0)) ){
		nZoneFermacell = nZoneIndex;
		arShFermacell.append(sh);
	}
}

//Planeprofile of zone with fermacell
PlaneProfile ppZone = el.profNetto(nZoneFermacell);
PLine arPlZone[] = ppZone.allRings();
if( arPlZone.length() == 0 )
	return;
PLine plZone = arPlZone[0];

//Create area
PLine plArea(vzEl);
plArea.createRectangle(LineSeg(ptLeft, ptRight + vyEl * U(5000)), vxEl, vyEl);
PlaneProfile ppArea(csEl);
ppArea.joinRing(plArea, _kAdd);

//Area for new sheet
PlaneProfile ppFermacell = ppZone;
int bHasIntersection = ppFermacell.intersectWith(ppArea);

//Draw area for fermacell
Display dp(3);
dp.draw(ppFermacell);

//Split existing sheeting at that location
for( int i=0;i<arShFermacell.length();i++ ){
	Sheet sh = arShFermacell[i];
	Body bdSh = sh.realBody();
	PlaneProfile ppSh = bdSh.extractContactFaceInPlane(Plane(ptEl, vzEl), U(1000));
	ppSh.shrink(U(2));
	
	if( ppSh.pointInProfile(ptLeft + vyEl * U(200)) == _kPointInProfile ){
		Sheet arShSplitted[] = sh.dbSplit(Plane(ptLeft, vxEl), 0);
		arShFermacell.append(arShSplitted);

		//Check all sheets again
		i=-1;
		continue;
	}
	
	if( ppSh.pointInProfile(ptRight + vyEl * U(200)) == _kPointInProfile ){
		Sheet arShSplitted[] = sh.dbSplit(Plane(ptRight, vxEl), 0);
		arShFermacell.append(arShSplitted);
				
		//Add ElemSaw
		
		
		//Check all sheets again
		i=-1;
		continue;
	}		
}

//Create no nail zone
PLine arPlFermacell[] = ppFermacell.allRings();
int arBRingIsOpening[] = ppFermacell.ringIsOpening();
for( int i=0;i<arPlFermacell.length();i++ ){
	PLine plFermacell = arPlFermacell[i];
	int bIsOpening = arBRingIsOpening[i];
	
	if( bIsOpening )
		continue;
	
	ElemNoNail elNoNail(nZoneFermacell, plFermacell);
	el.addTool(elNoNail);
}


//Create extra studs
String strScriptName = "GH-Stud"; // name of the script that is inserted by this tsl.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[] = {el};
Point3d lstPoints[1];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[] = {"A"};

Point3d arPtSplit[] = {ptLeft, ptRight};
for( int i=0;i<arPtSplit.length();i++ ){
	Point3d ptSplit = arPtSplit[i];
	for( int j=-1;j<2;j+=2 ){
		Point3d ptStud = ptSplit + vxEl * j * .5 * el.dBeamHeight();
		lstPoints[0] = ptStud;
	
		//Create stud
		reportMessage(TN("|Stud created|"));
		TslInst tslStud;
		tslStud.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
}

//Add ElemSaw
//Left
Point3d arPtElSawLeft[] = plZone.intersectPoints(Line(ptLeft, vyEl));
arPtElSawLeft = lnElY.orderPoints(arPtElSawLeft);
PLine plLeft(vzEl);
for( int i=0;i<arPtElSawLeft.length();i++ )
	plLeft.addVertex(arPtElSawLeft[i]);

ElemSaw elSawLeft(nZoneFermacell, plLeft, el.zone(nZoneFermacell).dH() + dAdditionalDepth, nToolingIndex, nSideRight, nTurn, nOShoot);
el.addTool(elSawLeft);

//Right
Point3d arPtElSawRight[] = plZone.intersectPoints(Line(ptRight, vyEl));
arPtElSawRight = lnElInverseY.orderPoints(arPtElSawRight);
PLine plRight(vzEl);
for( int i=0;i<arPtElSawRight.length();i++ )
	plRight.addVertex(arPtElSawRight[i]);

ElemSaw elSawRight(nZoneFermacell, plRight, el.zone(nZoneFermacell).dH() + dAdditionalDepth, nToolingIndex, nSideRight, nTurn, nOShoot);
el.addTool(elSawRight);


#End
#BeginThumbnail


#End
