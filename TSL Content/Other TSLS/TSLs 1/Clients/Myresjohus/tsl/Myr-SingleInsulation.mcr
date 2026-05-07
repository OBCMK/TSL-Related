#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
02.10.2009  -  version 1.10








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 10
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Draw the single insulation between two studs. Aslo adds CDT information to the wall
/// </summary>

/// <insert>
/// Inserted by the MYR-Insulation tsl. Its also possible to insert it manually
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.10" date="02.10.2009"></version>

/// <history>
/// AS - 1.00 - 22.08.2006 -	Pilot version
/// AS - 1.01 - 23.08.2006 -	Assign to zone 10 of the element
/// AS - 1.02 - 23.08.2006 -	Implement insert in this tsl
/// AS - 1.03 - 09.10.2008 -	Insulation erased if its not the full height
/// AS - 1.04 - 23.10.2008 -	Bug-fix on previous change; Align insulation to centre of element
/// AS - 1.05 - 24.10.2008 -	Both beams must touch bottom- and top plate
/// AS - 1.06 - 24.02.2009 -	Add PLines used for hatching in layout
/// AS - 1.07 - 20.05.2009 -	Store state in dwg, no recalc at dwg-in
/// AS - 1.08 - 28.09.2009 -	Add a material to the elemItem -> exported to database
/// AS - 1.09 - 30.09.2009 -	Change insulation name
/// AS - 1.10 - 02.10.2009 -	Draw hatch in display representation, with option to show the hatch or not
/// </history>

String sVersion = _ThisInst.version();

PropInt nColor(0,3,T("Color"));
PropInt nColorHatch(1, 3, T("|Color hatch|"));

String arSMaterial[] = {
	"Isolering240"
};
PropString sMaterial(0, arSMaterial, T("|Material|"));

PropString sDispRepHatch(1, _ThisInst.dispRepNames() , T("Show hatch in display representation"));
String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sShowHatch(2, arSYesNo, T("|Show hatch|"));


if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	_Beam.append(getBeam(T("Select beam on the left")));
	_Beam.append(getBeam(T("Select beam on the right")));
	
	showDialog();
	return;
}

int nShowHatch = arNYesNo[arSYesNo.find(sShowHatch,0)];

if( _Element.length() == 0 )return;
Element el = _Element[0];
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl=el.vecX();
Vector3d vyEl=el.vecY();
Vector3d vzEl=el.vecZ();

// displays
Display dp(nColor);
Display dpHatch(nColorHatch);
dpHatch.showInDispRep(sDispRepHatch);


if( _Beam.length() != 2 ) return;
Beam bmPrev = _Beam[0];
Beam bmThis = _Beam[1];

Body  bdBmPrev = bmPrev.realBody();
Body  bdBmThis = bmThis.realBody();
	
Point3d ptLeft = bmPrev.ptCen() + vxEl * .5 * bmPrev.dD(vxEl);
Point3d ptRight = bmThis.ptCen() - vxEl * .5 * bmThis.dD(vxEl);

Point3d ptTL = ptLeft + vyEl * .5 * bdBmPrev.lengthInDirection(vyEl);
Point3d ptBL = ptLeft - vyEl * .5 * bdBmPrev.lengthInDirection(vyEl);
Point3d ptBR = ptRight - vyEl * .5 * bdBmThis.lengthInDirection(vyEl);
Point3d ptTR = ptRight + vyEl * .5 * bdBmThis.lengthInDirection(vyEl);

Beam arBm[] = el.beam();
Beam arBmIntersectTL[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptTL, vyEl);
Beam arBmIntersectTR[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptTR, vyEl);
Beam arBmIntersectBL[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptBL, -vyEl);
Beam arBmIntersectBR[] = Beam().filterBeamsHalfLineIntersectSort(arBm, ptBR, -vyEl);

if( (arBmIntersectTL.length() * arBmIntersectTL.length() * arBmIntersectTL.length() * arBmIntersectTL.length()) == 0 ){
	reportWarning(TN("|No intersecting beams found on all four corners!|"));
	return;
}

Beam bmTL = arBmIntersectTL[0];
Beam bmTR = arBmIntersectTR[0];
Beam bmBL = arBmIntersectBL[0];
Beam bmBR = arBmIntersectBR[0];

int arNTopPlate[] = {
	_kSFTopPlate
};
int arNBottomPlate[] = {
	_kSFBottomPlate
};
int bTopPlateFound = FALSE;
if( arNTopPlate.find(bmTL.type()) != -1 && arNTopPlate.find(bmTR.type()) != -1 ){
	bTopPlateFound = TRUE;
}
if( !bTopPlateFound ){
	reportMessage(T("|No top plate found. Insulation is not the full height!|"));
	eraseInstance();
}
int bBottomPlateFound = FALSE;
if( arNBottomPlate.find(bmBL.type()) != -1 && arNBottomPlate.find(bmBR.type()) != -1 ){
	bBottomPlateFound = TRUE;
}
if( !bBottomPlateFound ){
	reportMessage(T("|No bottom plate found. Insulation is not the full height!|"));
	eraseInstance();
}

double dElBmWidth = el.dBeamWidth();
Plane pnEl(el.ptOrg() - vzEl * .5 * dElBmWidth, vzEl);
PLine plFoamBLtoTR(ptBL, ptTR);
plFoamBLtoTR.projectPointsToPlane(pnEl, vzEl);
PLine plFoamBRtoTL(ptBR, ptTL);
plFoamBRtoTL.projectPointsToPlane(pnEl, vzEl);
dp.draw(plFoamBLtoTR);
dp.draw(plFoamBRtoTL);

_Pt0 = ptBL;

double dWFoam = vxEl.dotProduct(ptBR - ptBL);
double dHFoam = vyEl.dotProduct(ptTL - ptBL);

Map mapFoam;
mapFoam.setString("Version", sVersion);
mapFoam.setDouble("DX",dWFoam);
mapFoam.setDouble("DY",dHFoam);
mapFoam.setString("MATERIAL", sMaterial);

ElemItem ItemFoam(0,"INSULATION",ptBL,vxEl,mapFoam);
ItemFoam.setShow(_kNo);
el.addTool(ItemFoam);

//Create PLines for hatching in layout
PLine plFoamSide(vxEl);
plFoamSide.addVertex(_Pt0 + vzEl * .5 * dElBmWidth);
plFoamSide.addVertex(_Pt0 - vzEl * .5 * dElBmWidth);
plFoamSide.addVertex(_Pt0 - vzEl * .5 * dElBmWidth + vyEl * dHFoam);
plFoamSide.addVertex(_Pt0 + vzEl * .5 * dElBmWidth +vyEl * dHFoam);
plFoamSide.close();
//dp.draw(plFoamSide);
_Map.setPLine("SIDE", plFoamSide);

PLine plFoamTop(vyEl);
plFoamTop.addVertex(_Pt0 + vzEl * .5 * dElBmWidth);
plFoamTop.addVertex(_Pt0 - vzEl * .5 * dElBmWidth);
plFoamTop.addVertex(_Pt0 - vzEl * .5 * dElBmWidth + vxEl * dWFoam);
plFoamTop.addVertex(_Pt0 + vzEl * .5 * dElBmWidth +vxEl * dWFoam);
plFoamTop.close();
//dp.draw(plFoamTop);
_Map.setPLine("TOP", plFoamTop);

if( nShowHatch ){
	// draw hatch
	PLine plHatch = plFoamTop;
	
	Vector3d vxHatch = vxEl;
	Vector3d vyHatch = -vzEl;
	Line lnXHatch(ptEl, vxHatch);
	Line lnYHatch(ptEl, vyHatch);
	 
	Point3d arPtHatch[] = plHatch.vertexPoints(TRUE);
	Point3d arPtHatchX[] = lnXHatch.orderPoints(arPtHatch);
	Point3d arPtHatchY[] = lnYHatch.orderPoints(arPtHatch);
	Point3d ptBLHatch = arPtHatchX[0] + vyHatch * vyHatch.dotProduct(arPtHatchY[0] - arPtHatchX[0]);
	Point3d ptTRHatch = arPtHatchX[arPtHatchX.length() -1] + vyHatch * vyHatch.dotProduct(arPtHatchY[arPtHatchY.length() -1] - arPtHatchX[arPtHatchX.length() -1]);
	double dHInsulation = vyHatch.dotProduct(ptTRHatch - ptBLHatch);
	double dLInsulation = vxHatch.dotProduct(ptTRHatch - ptBLHatch);
	double dRadiusHatch = .125 * dHInsulation;
	PLine plSingleInsulation(_ZW);
	plSingleInsulation.addVertex(ptBLHatch);
	plSingleInsulation.addVertex(ptBLHatch + vxHatch * .125 * dHInsulation + vyHatch * .125 * dHInsulation, dRadiusHatch, _kCCWise);
	plSingleInsulation.addVertex(ptBLHatch + vxHatch * .125 * dHInsulation + vyHatch * .875 * dHInsulation);
	plSingleInsulation.addVertex(ptBLHatch + vxHatch * .250 * dHInsulation + vyHatch * dHInsulation, dRadiusHatch, _kCWise);
	//		plSingleInsulation.addVertex(ptBLHatch + vxHatch * .375 * dHInsulation + vyHatch * .125 * dHInsulation);
	//		plSingleInsulation.addVertex(ptBLHatch + vxHatch * .500 * dHInsulation, dRadiusHatch, _kCCWise);
	
	double dNrOfLoops = dLInsulation/(.25*dHInsulation);
	int nNrOfLoops = dNrOfLoops;
	
	double dFirstTransformation = (dLInsulation - (nNrOfLoops * .25 * dHInsulation))/2;
	plSingleInsulation.transformBy(vxHatch * dFirstTransformation);
	
	for( int j=0;j<nNrOfLoops;j++ ){
		dpHatch.draw(plSingleInsulation);
		
		// coordinate system to swap
		CoordSys csSwap;
		csSwap.setToRotation(180, vxHatch, ptBLHatch + vyHatch * .5 * dHInsulation);		
		// move to next location
		plSingleInsulation.transformBy(vxHatch * .25 * dHInsulation);
		// swap the pline
		plSingleInsulation.transformBy(csSwap);
	}	
}	

assignToElementGroup(el, TRUE, -5, 'Z');








#End
#BeginThumbnail









#End
