#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@hsbcad.com)
23.03.2015  -  version 1.01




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
/// <summary>
/// This TSL creates a pocket in a panel.
/// </summary>

/// <insert>
/// Select a genbeam and a panel.
/// </insert>

/// <remark>
/// 
/// </remark>

/// <history>
/// AS - 1.00 - 25.02.2015	- Pilot version (FogBugzId 850).
/// AS - 1.01 - 23.03.2015	- Add thumb
/// </history>


// basics and props
double dEps = Unit(0.01,"mm");


// General properties
// The height of the finished floor.
PropDouble dGapSide(0, U(1), T("|Gap at the side|"));
dGapSide.setDescription(T("|Sets the gap which will be applied on each side.|"));
dGapSide.setCategory(T("|General settings|"));
PropDouble dGapBottom(1, U(1), T("|Gap at the bottom|"));
dGapBottom.setDescription(T("|Sets the gap which will be applied on bottom.|"));
dGapBottom.setCategory(T("|General settings|"));

// Set properties if inserted with an execute key
String arSCatalogNames[] = TslInst().getListOfCatalogNames("HSB_P-Pocket");
if (arSCatalogNames.find(_kExecuteKey) != -1) 
	setPropValuesFromCatalog(_kExecuteKey);

if (_bOnInsert) {
	if (insertCycleCount() > 1) {
		eraseInstance();
		return;
	}
	
	if (_kExecuteKey == "" || arSCatalogNames.find(_kExecuteKey) == -1)
		showDialog();
	
	_GenBeam.append(getGenBeam(T("|Select the beam or panel to create a pocket for.|")));
	
	Element elSelected = getElement(T("|Select a wall|"));
	if (elSelected.bIsKindOf(ElementWall())) {
		_Element.append(elSelected);
	}
	else {
		reportWarning(T("|Invalid element selected.|") + T(" |A wall is required.|"));
		_Element.append(getElement(T("|Select a wall|")));
	}
	
	return;
}

// Is there an element selected?
if (_Element.length() == 0) {
	reportWarning(T("|No element selected|"));
	eraseInstance();
	return;
}

// The selected element.
Element el = _Element[0];
if (!el.bIsKindOf(ElementWall())) {
	reportWarning(T("|Invalid element selected.|") + T(" |A wall is required.|"));
	eraseInstance();
	return;
}

// Assign the tsl to the element layer.
_ThisInst.assignToElementGroup(el, true, 0, 'E');

// Coordinate system of the element.
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Plane pnElZ(ptEl, vzEl);

_Pt0 = ptEl;

if (_GenBeam.length() > 0) {
	GenBeam gBm = _GenBeam[0];
	Vector3d vxGBm = gBm.vecX();
	Vector3d vyGBm = gBm.vecY();
	Vector3d vzGBm = gBm.vecZ();
	
	double dlGBm = gBm.solidLength();
	double dwGBm = gBm.solidWidth();
	double dhGBm = gBm.solidHeight();
	
	Vector3d vLine = vxGBm;
	if (abs(vzEl.dotProduct(vLine)) < dEps)
		vLine = gBm.vecD(vzEl);
	
	_Pt0 = Line(gBm.ptCen(), vLine).intersect(pnElZ,U(0));
	
	Point3d ptBmCut = _Pt0;
	Vector3d vxBmCut, vyBmCut, vzBmCut;
	double dlBmCut, dwBmCut, dhBmCut;
	
	vxBmCut = vLine;
	dlBmCut = U(500);
	
	if (vLine.dotProduct(vxGBm)) {
		vyBmCut = vyGBm;
		vzBmCut = vzGBm;
		
		dwBmCut = dwGBm;
		dhBmCut = dhGBm;
	}
	else if (vLine.dotProduct(vyGBm)) {
		vyBmCut = vzGBm;
		vzBmCut = vxGBm;
		
		dwBmCut = dhGBm;
		dhBmCut = dlGBm;
	}
	else {
		vyBmCut = vxGBm;
		vzBmCut = vyGBm;
		
		dwBmCut = dlGBm;
		dhBmCut = dwGBm;
	}
	
	ptBmCut -= vzBmCut * (0.5 * dhBmCut + dGapBottom);
	ptBmCut.vis(3);
	
	PLine plPocket(vzEl);
	Point3d ptA = ptBmCut + vyEl * 0.25 * dhBmCut;
	plPocket.addVertex(ptA + vxEl * .25 * dwBmCut + vyEl * .25 * dhBmCut);
	plPocket.addVertex(ptA + vxEl * .25 * dwBmCut);
	plPocket.addVertex(ptA - vxEl * .25 * dwBmCut);
	plPocket.addVertex(ptA - vxEl * .25 * dwBmCut + vyEl * .25 * dhBmCut);
	
	Display dpPocket(1);
	dpPocket.elemZone(el, 0, 'T');
	dpPocket.draw(plPocket);
	
	dhBmCut = U(1000);
	
	BeamCut bmCut(ptBmCut, vxBmCut, vyBmCut, vzBmCut, dlBmCut, dwBmCut + 2 * dGapSide, dhBmCut + dGapBottom, 0, 0, 1);
	int nBmCutApplied = bmCut.addMeToGenBeamsIntersect(el.genBeam());
}


#End
#BeginThumbnail


#End