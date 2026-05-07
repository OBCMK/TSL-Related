#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
25.01.2010  -  version 1.12















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 12
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates an electrical object in a wall.
/// </summary>

/// <insert>
/// Select an element and a point
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.12" date="25.01.2010"></version>

/// <history>
/// 1.00 - 22.08.2005 - 	Pilot version
/// 1.01 - 19.05.2006 - 	Adjust drill in bottomrail
/// 1.02 - 23.05.2006 - 	Add option to show symbol in elevation view
/// 1.03 - 20.06.2006 - 	Enlarge milling in top and bottom plate. Translate tsl to English
/// 1.04 - 23.06.2006 - 	Option to add symbol or text in elevation view
/// 1.05 - 01.11.2006 - 	Option to visualize the cutout in the sheet
/// 1.06 - 08.11.2006 - 	Make symbol/text size a property
/// 1.07 - 06.12.2006 - 	Replace elemMill with elemDrill. Extend No Nail zone
/// 1.08 - 03.01.2008 - 	Add hatch
/// 1.09 - 21.01.2008 - 	Add pipe size
/// 1.10 - 08.01.2010 - 	Add Circle of box to map
/// 1.11 - 11.01.2010 - 	Add option for overlap boxes
/// 1.12 - 25.01.2010 - 	Change normal of circles for electrical boxes
/// </hsitory>

//Script uses mm
Unit (1,"mm");
double dEps = U(0.1);

String arSObject[0];
int arNNrOfBoxes[0];
String arSDescription[0];
arSObject.append(T("Outlet"));					arNNrOfBoxes.append(1);		arSDescription.append("A");
arSObject.append(T("Double outlet"));			arNNrOfBoxes.append(2);		arSDescription.append("B");
arSObject.append(T("Switch"));					arNNrOfBoxes.append(1);		arSDescription.append("C");
arSObject.append(T("Double switch"));			arNNrOfBoxes.append(2);		arSDescription.append("D");
arSObject.append(T("Double-pole switch"));		arNNrOfBoxes.append(1);		arSDescription.append("E");
arSObject.append(T("Pull switch"));				arNNrOfBoxes.append(1);		arSDescription.append("F");
arSObject.append(T("Double-pole pull switch"));	arNNrOfBoxes.append(1);		arSDescription.append("G");
arSObject.append(T("Light connection"));			arNNrOfBoxes.append(1);		arSDescription.append("H");
arSObject.append(T("Water"));					arNNrOfBoxes.append(1);		arSDescription.append("I");
arSObject.append(T("Ground"));					arNNrOfBoxes.append(1);		arSDescription.append("J");
arSObject.append(T("Additional open"));			arNNrOfBoxes.append(1);		arSDescription.append("K");
arSObject.append(T("Additional closed"));			arNNrOfBoxes.append(1);		arSDescription.append("L");

PropString sObject(0, arSObject, T("Electrical object"));
int nNrOfBoxes = arNNrOfBoxes[ arSObject.find(sObject,0) ];
PropDouble dBoxSize(0, U(72), T("Diamter of box"));
PropDouble dBoxOverlap(6, U(4), T("|Box overlap|"));
PropInt nBoxColor(0, 5, T("Color of box"));
PropInt nSymbolColor(1, 1, T("Color of symbol"));
String sDescription = arSDescription[arSObject.find(sObject,0)];

PropDouble dSymbolSize(1, U(50), T("Symbol/Text size"));

PropDouble dHeight(2, U(200), T("Height"));

String arSSide[] = { T("Front"), T("Back") };
int arNTrueFalse[] = { TRUE, FALSE };
int arNSide[] = { 1, -1 };
String arSHatch[] = { "SOLID", "ANSI31" };
PropString sSide(1, arSSide, T("Side"));
int nDirection = arNTrueFalse[ arSSide.find(sSide,0) ];
int nSide = arNSide[ arSSide.find(sSide,0) ];
Hatch hatch( arSHatch[ arSSide.find(sSide,0) ], 100);

int arNZoneIndex[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZoneIndex(2, arNZoneIndex, T("Assign to zone"),6);

String arSConduit[] = { T("Top"), T("Bottom"), T("Top & bottom"), T("None") };
int arNConduit[] = { 0, 1, 2, 3 };
PropString sConduit(2, arSConduit, T("Direction of conduit"));
int nConduit = arNConduit[ arSConduit.find(sConduit) ];

PropInt nConduitColor(3, 5, T("Color of conduit"));

String arSYesNo[] = { T("Yes"), T("No") };
PropString sDrill(3, arSYesNo, T("Mill conduit"));
int bDrill = arNTrueFalse[ arSYesNo.find(sDrill, 0) ];

String arSPipeSize[] = {"3/4", "5/8"};
PropString sPipeSize(4, arSPipeSize, T("Pipe size"));
PropDouble dConduit(3, U(19), T("Diameter of conduit"));
PropDouble dDrillWidth(4, U(20), T("Width mill"));
PropDouble dDrillDepth(5, U(20), T("Depth mill"));

PropString sOverruleDescription(5, "", T("Overrule description"));

PropString sNoNail(6, arSYesNo, T("Add no nailing zones"), 1);
int bNoNail = arNTrueFalse[ arSYesNo.find(sNoNail, 1) ];

String arSShowInElevationView[] = {T("Symbol"), T("Description"), T("None")};
int arNShowInElevationView[] = {0, 1, 2};
PropString sShowInElevationView(7, arSShowInElevationView, T("Show in elevation view"));
int nShowInElevationView= arNShowInElevationView[arSShowInElevationView.find(sShowInElevationView,0)];
int bShowSymbolInElevation = FALSE;
if( nShowInElevationView == 0 ){
	bShowSymbolInElevation = TRUE;
}
int bShowDescriptionInElevation = FALSE;
if( nShowInElevationView == 1 ){
	bShowDescriptionInElevation = TRUE;
}

//-------------------------------------------------------------------
//Properties for drilling
PropString sShCutOut(8, arSYesNo, T("Show cut out in sheeting"), 0);
int bShowShCutOut = arNTrueFalse[ arSYesNo.find(sShCutOut, 0) ];

PropString sDrillBox(9, arSYesNo, T("Mill sheeting at position of box"), 1);
int bDrillBox = arNTrueFalse[ arSYesNo.find(sDrillBox, 1) ];

PropInt nToolingIndex(4,0,T("Tooling index"));
if( !bDrillBox )nToolingIndex.setReadOnly(TRUE);

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString sVacuum(10,arSVacuum,T("Vacuum"));
int nVacuum = arNVacuum[arSVacuum.find(sVacuum,0)];
if( !bDrillBox )sVacuum.setReadOnly(TRUE);
//-------------------------------------------------------------------

//Insert
if (_bOnInsert) {
	//Select element
	Element el;
	int i=0;
	while( !((ElementWall)el).bIsValid() ){
		reportMessage(T("Select a wallelement"));
		el = getElement(T("Select a wallelement"));
	}
	_Element.append(el);
	
	//Select insertion point
	_Pt0 = getPoint(T("Pick an insertion point"));

	//Fill in properties
	showDialogOnce();
	//showDialog("_Default");
	return;
}

//Check if there is an element selected
if( _Element.length()==0 ){ eraseInstance(); return; }
//Assign selected element to el.
Element el = _Element[0];

assignToElementGroup(el, TRUE, nZoneIndex, 'T');

//Usefull set of vectors.
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Project insertion point to front of wall outline.
_Pt0 = _Pt0.projectPoint(Plane(el.ptOrg(), vy),0);
_Pt0 = _Pt0.projectPoint(Plane(el.ptOrg(), vz),0);
if( nSide == -1 ){//Back
	_Pt0 = _Pt0 - vz * el.zone(0).dH();
}

_PtG.setLength(0);
_PtG.append(_Pt0 + vy * dHeight);

//Insertion point
Point3d ptInsert = _Pt0 + vy * dHeight;

//Array of beams
Beam arBm[] = el.beam();
if( arBm.length() == 0 )return;

//Array of sheets
Sheet arSh[] = el.sheet();


//Draw box(es)
Map mapElectra;
Display dpBox(nBoxColor);
Point3d ptFirstBox = ptInsert - vx * (nNrOfBoxes - 1) * 0.5 * (dBoxSize - dBoxOverlap);
for( int i=0;i<nNrOfBoxes;i++ ){
	Point3d ptBox = ptFirstBox + vx * (dBoxSize - dBoxOverlap) * i;
	
	PLine plBox(vz);
	plBox.createCircle(ptBox, vz, 0.5 * dBoxSize);
	PlaneProfile ppBox(plBox);
	dpBox.draw(ppBox, hatch);
	
	Map mapObject;
	mapObject.setPoint3d("ptCen", ptBox);
	mapObject.setPLine("plBox", plBox);
	mapElectra.appendMap("Object", mapObject);

	if( bShowShCutOut ){
		SolidSubtract ssSh(Body(plBox, vz*U(1000),0));
		for( int j=0;j<arSh.length();j++ ){
			Sheet sh = arSh[j];
			if( sh.myZoneIndex() * nSide > 0 ){
				sh.addTool(ssSh);
			}
		}
	}

	//Mill the sheeting
	if( bDrillBox ){
		for( int j=nSide;abs(j)<6;j=j+nSide ){
			int nZoneIndex = j;
			double dDepth = el.zone(nZoneIndex).dH();
		
			if( dDepth == 0 )continue;
			
			ElemDrill elDrill( nZoneIndex, ptBox, -vz * nSide, dDepth, dBoxSize, nToolingIndex);
			elDrill.setVacuum(nVacuum);
			el.addTool(elDrill);
		}
	}
}
_Map.setMap("Electra", mapElectra);

//Draw conduit & drill beams
Point3d ptTop;
Point3d ptBottom;
int bPtTopSet = FALSE;
int bPtBottomSet = FALSE;
double dPtTop;
double dPtBottom;
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.vecX().isPerpendicularTo(vx) )continue;
	Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
	Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
	if( (vx.dotProduct(ptInsert - ptBmMin) * vx.dotProduct(ptInsert - ptBmMax)) > 0 )continue;

	Vector3d vBm;
	if( vx.dotProduct(bm.vecX()) > 0 ){
		vBm = vz.crossProduct(bm.vecX());
	}
	else{
		vBm = vz.crossProduct(-bm.vecX());
	}
	Line lnBmTop(bm.ptCen() + vBm * 0.5 * bm.dD(vBm), bm.vecX());
	Line lnBmBottom(bm.ptCen() - vBm * 0.5 * bm.dD(vBm), bm.vecX());
			
	Point3d ptBmTop = lnBmTop.intersect(Plane(ptInsert, vx),0);
	double dDistTop = vy.dotProduct(ptBmTop - ptInsert);
	
	Point3d ptBmBottom = lnBmBottom.intersect(Plane(ptInsert, vx),0);
	double dDistBottom = vy.dotProduct(ptBmBottom - ptInsert);
	
	if( !bPtTopSet ){
		bPtTopSet = TRUE;
		dPtTop = dDistTop;
	}
	else{
		if( (dDistTop - dPtTop) > dEps ){
			dPtTop = dDistTop;
		}
	}
	if( !bPtBottomSet ){
		bPtBottomSet = TRUE;
		dPtBottom = dDistBottom;
	}
	else{
		if( (dPtBottom - dDistBottom) > dEps ){
			dPtBottom = dDistBottom;
		}
	}
}
ptTop = ptInsert + vy * dPtTop;
ptBottom = ptInsert + vy * dPtBottom;

ptTop.vis();
ptBottom.vis();

Display dpConduit(nConduitColor);
PLine plConduitTop(ptInsert + vy * 0.5 * dBoxSize, ptTop);
PLine plConduitBottom(ptInsert - vy * 0.5 * dBoxSize, _Pt0);

double dDrillHeightTop = vy.dotProduct(ptTop - (ptInsert + vy * 0.5 * dBoxSize));
BeamCut bmCutTop(ptInsert + vy * 0.5 * dBoxSize - vz * dDrillDepth * nSide, vx, vy, vz, dDrillWidth, 1.1*dDrillHeightTop, U(500), 0, 1, nSide);
double dDrillHeightBottom = vy.dotProduct((ptInsert - vy * 0.5 * dBoxSize) - ptBottom);
BeamCut bmCutBottom(ptInsert - vy * 0.5 * dBoxSize - vz * dDrillDepth * nSide, vx, vy, vz, dDrillWidth, 1.1*dDrillHeightBottom, U(500), 0, -1, nSide);

Display dpText(-1);
dpText.textHeight(.25 * dSymbolSize);
if( nConduit == 0 ){//Top
	dpConduit.draw(plConduitTop);
	if( bDrill ) bmCutTop.addMeToGenBeamsIntersect(arBm);
	
	//Draw pipe diameter
	dpText.draw(sPipeSize, ptTop, vx, vy, 0, 3);
}
else if( nConduit == 1 ){//Bottom
	dpConduit.draw(plConduitBottom);
	if( bDrill ) bmCutBottom.addMeToGenBeamsIntersect(arBm);
	
	//Draw pipe diameter
	dpText.draw(sPipeSize, _Pt0, vx, vy, 0, -3);
}
else if( nConduit == 2 ){//Top & bottom
	dpConduit.draw(plConduitTop);
	dpConduit.draw(plConduitBottom);
	if( bDrill ) bmCutTop.addMeToGenBeamsIntersect(arBm);
	if( bDrill ) bmCutBottom.addMeToGenBeamsIntersect(arBm);
	
	//Draw pipe diameter
	dpText.draw(sPipeSize, ptTop, vx, vy, 0, 3);
	dpText.draw(sPipeSize, _Pt0, vx, vy, 0, -3);
}
else{//None
}

//Apply No Nail zones
if( bNoNail ){
	PLine plNoNail(vz);
	
	Point3d pt01 = ptTop - (vx - vy) * .75 * dDrillWidth;
	Point3d pt02 = _PtG[0] - vx * .75 * dDrillWidth + vy * .75 * dBoxSize;
	Point3d pt03 = _PtG[0] - vx * dBoxSize * (.75 + (nNrOfBoxes - 1)) + vy * .75 * dBoxSize;
	Point3d pt04 = _PtG[0] - vx * dBoxSize * (.75 + (nNrOfBoxes - 1)) - vy * .75 * dBoxSize;
	Point3d pt05 = _PtG[0] - vx * .75 * dDrillWidth - vy * .75 * dBoxSize;
	Point3d pt06 = ptBottom - (vx + vy) * .75 * dDrillWidth;
	Point3d pt07 = ptBottom + (vx - vy) * .75 * dDrillWidth;
	Point3d pt08 = _PtG[0] + vx * .75 * dDrillWidth - vy * .75 * dBoxSize;
	Point3d pt09 = _PtG[0] + vx * dBoxSize * (.75 + (nNrOfBoxes - 1)) - vy * .75 * dBoxSize;
	Point3d pt10 = _PtG[0] + vx * dBoxSize * (.75 + (nNrOfBoxes - 1)) + vy * .75 * dBoxSize;
	Point3d pt11 = _PtG[0] + vx * .75 * dDrillWidth + vy * .75 * dBoxSize;
	Point3d pt12 = ptTop + (vx + vy) * .75 * dDrillWidth;
	if( nConduit == 0 ){//Top
		plNoNail.addVertex(pt01);
		plNoNail.addVertex(pt02);
		plNoNail.addVertex(pt03);
		plNoNail.addVertex(pt04);
		plNoNail.addVertex(pt09);
		plNoNail.addVertex(pt10);
		plNoNail.addVertex(pt11);
		plNoNail.addVertex(pt12);
	}
	else if( nConduit == 1 ){//Bottom
		plNoNail.addVertex(pt03);
		plNoNail.addVertex(pt04);
		plNoNail.addVertex(pt05);
		plNoNail.addVertex(pt06);
		plNoNail.addVertex(pt07);
		plNoNail.addVertex(pt08);
		plNoNail.addVertex(pt09);
		plNoNail.addVertex(pt10);
	}
	else if( nConduit == 2 ){//Top & Bottom
		plNoNail.addVertex(pt01);
		plNoNail.addVertex(pt02);
		plNoNail.addVertex(pt03);
		plNoNail.addVertex(pt04);
		plNoNail.addVertex(pt05);
		plNoNail.addVertex(pt06);
		plNoNail.addVertex(pt07);
		plNoNail.addVertex(pt08);
		plNoNail.addVertex(pt09);
		plNoNail.addVertex(pt10);
		plNoNail.addVertex(pt11);
		plNoNail.addVertex(pt12);
	}
	else if( nConduit ==3 ){//None
		plNoNail.addVertex(pt03);
		plNoNail.addVertex(pt04);
		plNoNail.addVertex(pt09);
		plNoNail.addVertex(pt10);
	}
	
	
	plNoNail.close();
	
	//Apply no nail zones
	for( int k=nSide;abs(k)<6;k=k+nSide ){
		int nZoneIndex = k;
		
		ElemNoNail elNoNail(nZoneIndex,plNoNail);
		el.addTool(elNoNail);
	}				
}

CoordSys csPlan( _Pt0, -vx, vz, vy );
CoordSys csElevation = csPlan;
csElevation.setToAlignCoordSys( _Pt0, -vx, vz, vy, ptInsert + (vx * (nNrOfBoxes/2+1)+vy)*dSymbolSize, vx, vy, vz);

//Draw symbol
String arSDefaultObject[] = {
	T("Water"),
	T("Ground"),
	T("Additional open"),
	T("Additional closed")	
};
double dOutlineWall = el.dPosZOutlineFront();
if( nSide == -1 ){
	dOutlineWall = abs(el.dPosZOutlineBack()) - el.zone(0).dH();
}
Display dpSymbol(nSymbolColor);

dpSymbol.textHeight(dSymbolSize);
if( sObject == T("Outlet") ){
	Point3d ptSymbol = _Pt0 + vz * dOutlineWall * nSide;
	Point3d ptA = ptSymbol + vz * 2.5 * dSymbolSize* nSide;
	Point3d ptB = ptA -  vx * dSymbolSize;
	Point3d ptC = ptA + vx * dSymbolSize;
	Point3d ptD = ptB + vz * dSymbolSize * nSide;
	Point3d ptE = ptC + vz * dSymbolSize * nSide;

	PLine plA(ptSymbol,ptA);
	PLine plB(ptB,ptC);
	PLine plC(vy);
	plC.addVertex(ptD); 
	plC.addVertex(ptE, dSymbolSize,nDirection); 

	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	dpSymbol.draw(plC);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		plC.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
		dpSymbol.draw(plC);
	}
}
else if( sObject == T("Double outlet") ){
	Point3d ptSymbol = _Pt0 + vz * dOutlineWall * nSide;
	Point3d ptA = ptSymbol + vz * 2.5 * dSymbolSize* nSide;
	Point3d ptB = ptA -  vx * dSymbolSize;
	Point3d ptC = ptA + vx * dSymbolSize;
	Point3d ptD = ptB + vz * dSymbolSize * nSide;
	Point3d ptE = ptC + vz * dSymbolSize * nSide;
	Point3d ptF = ptD + vz * dSymbolSize * nSide;
	Point3d ptG = ptE + vz * dSymbolSize * nSide;	
	
	PLine plA(ptSymbol,ptA);
	PLine plB(ptB,ptC);
	PLine plC(vy);
	plC.addVertex(ptD); 
	plC.addVertex(ptE, dSymbolSize,nDirection); 
	PLine plD(vy);
	plD.addVertex(ptF); 
	plD.addVertex(ptG, dSymbolSize,nDirection); 
	
	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	dpSymbol.draw(plC);
	dpSymbol.draw(plD);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		plC.transformBy(csElevation);
		plD.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
		dpSymbol.draw(plC);
		dpSymbol.draw(plD);
	}
}
else if( sObject == T("Switch") ){
	Point3d ptSymbol = _Pt0 + vz * (dOutlineWall + dSymbolSize) * nSide;
	Point3d ptA = ptSymbol + vz * dSymbolSize * nSide;
	Point3d ptB = ptA + (vz * 2 + vx * 0.5) * dSymbolSize * nSide;
	Point3d ptC = ptB - (vz * 0.25 - vx) * dSymbolSize * nSide;
	
	PLine plA(vy);
	plA.createCircle(ptSymbol, vy, dSymbolSize);
	PLine plB(ptA,ptB);
	plB.addVertex(ptC);

	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
	}
}
else if( sObject == T("Double switch") ){
	Point3d ptSymbol = _Pt0 + vz * (dOutlineWall + dSymbolSize) * nSide;
	Point3d ptA = ptSymbol + vz * dSymbolSize * nSide;
	Point3d ptB = ptA + (vz * 2 + vx * 0.5) * dSymbolSize * nSide;
	Point3d ptC = ptB - (vz * 0.25 - vx) * dSymbolSize * nSide;
	Point3d ptD = ptA + (vz * 2 - vx * 0.5) * dSymbolSize * nSide;
	Point3d ptE = ptD - (vz * 0.25 + vx) * dSymbolSize * nSide;
	
	PLine plA(vy);
	plA.createCircle(ptSymbol, vy, dSymbolSize);
	PLine plB(ptC,ptB,ptA,ptD);
	plB.addVertex(ptE);

	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
	}

}
else if( sObject == T("Double-pole switch") ){
	Point3d ptSymbol = _Pt0 + vz * (dOutlineWall + dSymbolSize) * nSide;
	Point3d ptA = ptSymbol + vz * dSymbolSize * nSide;
	Point3d ptB = ptA + (vz * 2 + vx * 0.5) * dSymbolSize * nSide;
	Point3d ptC = ptB - (vz * 0.25 - vx) * dSymbolSize * nSide;
	Point3d ptD = ptSymbol - vz * dSymbolSize * nSide;
	Point3d ptE = ptD - (vz * 2 + vx * 0.5) * dSymbolSize * nSide;
	Point3d ptF = ptE + (vz * 0.25 - vx) * dSymbolSize * nSide;
	
	PLine plA(vy);
	plA.createCircle(ptSymbol, vy, dSymbolSize);
	PLine plB(ptA,ptB);
	plB.addVertex(ptC);
	PLine plC(ptD,ptE);
	plC.addVertex(ptF);
	
	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	dpSymbol.draw(plC);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		plC.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
		dpSymbol.draw(plC);
	}

}
else if( sObject == T("Pull switch") ){
	Point3d ptSymbol = _Pt0 + vz * (dOutlineWall + dSymbolSize) * nSide;
	Point3d ptA = ptSymbol + vz * dSymbolSize * nSide;
	Point3d ptB = ptA + (vz * 2 + vx * 0.5) * dSymbolSize * nSide;
	Point3d ptC = ptB - (vz * 0.25 - vx) * dSymbolSize * nSide;
	Point3d ptD = ptA + (vx + vz * 0.5) * dSymbolSize * nSide;
	Point3d ptE = ptA + (vx * 1.25 + vz * 0.25) * dSymbolSize * nSide;
	Point3d ptF = ptA + (vx * 0.75 + vz * 0.25) * dSymbolSize * nSide;
			
	PLine plA(vy);
	plA.createCircle(ptSymbol, vy, dSymbolSize);
	PLine plB(ptA,ptB);
	plB.addVertex(ptC);
	PLine plC(ptB,ptD);
	PLine plD(ptE,ptD);
	plD.addVertex(ptF);

	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	dpSymbol.draw(plC);
	dpSymbol.draw(plD);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		plC.transformBy(csElevation);
		plD.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
		dpSymbol.draw(plC);
		dpSymbol.draw(plD);
	}

}
else if( sObject == T("Double-pole pull switch") ){
	Point3d ptSymbol = _Pt0 + vz * (dOutlineWall + dSymbolSize) * nSide;
	Point3d ptA = ptSymbol + vz * dSymbolSize * nSide;
	Point3d ptB = ptA + (vz * 2 + vx * 0.5) * dSymbolSize * nSide;
	Point3d ptC = ptB - (vz * 0.25 - vx) * dSymbolSize * nSide;
	Point3d ptD = ptSymbol - vz * dSymbolSize * nSide;
	Point3d ptE = ptD - (vz * 2 + vx * 0.5) * dSymbolSize * nSide;
	Point3d ptF = ptE + (vz * 0.25 - vx) * dSymbolSize * nSide;
	Point3d ptG = ptA + (vx + vz * 0.5) * dSymbolSize * nSide;
	Point3d ptH = ptA + (vx * 1.25 + vz * 0.25) * dSymbolSize * nSide;
	Point3d ptI = ptA + (vx * 0.75 + vz * 0.25) * dSymbolSize * nSide;
	
	PLine plA(vy);
	plA.createCircle(ptSymbol, vy, dSymbolSize);
	PLine plB(ptA,ptB);
	plB.addVertex(ptC);
	PLine plC(ptD,ptE);
	plC.addVertex(ptF);
	PLine plD(ptB,ptG);
	PLine plE(ptH,ptG);
	plE.addVertex(ptI);

	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	dpSymbol.draw(plC);
	dpSymbol.draw(plD);
	dpSymbol.draw(plE);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		plC.transformBy(csElevation);
		plD.transformBy(csElevation);
		plE.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
		dpSymbol.draw(plC);
		dpSymbol.draw(plD);
		dpSymbol.draw(plE);
	}

}
else if( sObject == T("Light connection") ){
	Point3d ptSymbol = _Pt0 + vz * dOutlineWall * nSide;
	Point3d ptA = ptSymbol + vz * 3.5 * dSymbolSize* nSide;
	Point3d ptB = ptA - (vx -vz) * dSymbolSize * nSide;
	Point3d ptC = ptA + (vx - vz) * dSymbolSize * nSide;
	Point3d ptD = ptA + (vx +vz) * dSymbolSize * nSide;
	Point3d ptE = ptA - (vx + vz) * dSymbolSize * nSide;

	PLine plA(ptSymbol,ptA);
	PLine plB(ptB,ptC);
	PLine plC(ptD,ptE);

	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	dpSymbol.draw(plC);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		plC.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
		dpSymbol.draw(plC);
	}
}
else if( arSDefaultObject.find(sObject) != -1 ){
	Point3d ptSymbol = _Pt0 + vz * dOutlineWall * nSide;
	Point3d ptA = ptSymbol + vz * 2.5 * dSymbolSize* nSide;
	Point3d ptB = ptA + vz * dSymbolSize * nSide;
	
	PLine plA(ptSymbol,ptA);
	PLine plB(vy);
	plB.createCircle(ptB, vy, dSymbolSize);

	dpSymbol.draw(plA);
	dpSymbol.draw(plB);
	String sCharacter;
	if( sObject == T("Water") ){
		sCharacter = "W";
	}
	else if( sObject == T("Ground") ){
		sCharacter = "A";
	}
	else{
		sCharacter = "";
	}
	dpSymbol.draw(sCharacter, ptB, vz * nSide, vx * nSide, 0, 0);
	
	if( bShowSymbolInElevation ){
		plA.transformBy(csElevation);
		plB.transformBy(csElevation);
		dpSymbol.draw(plA);
		dpSymbol.draw(plB);
		
		Point3d ptBTransformed = ptB;
		ptBTransformed.transformBy(csElevation);
		dpSymbol.draw(sCharacter, ptBTransformed, vx, vy, 0, 0);
	}

}

Point3d ptText = _Pt0 + vz * (dOutlineWall + 5 * dSymbolSize) * nSide;
String sHeight;
sHeight.formatUnit(dHeight, 2, 0);
dpSymbol.draw(sHeight, ptText, vz * nSide, vx * nSide, 1, -1.5);
if( sOverruleDescription != "" ){
	sDescription = sOverruleDescription;
}

dpSymbol.draw(sDescription, ptText, vz * nSide, vx * nSide, 1, 1.5);

if( bShowDescriptionInElevation ){
	ptText = ptInsert + vz * dOutlineWall * nSide + (vx * (nNrOfBoxes/2+1)+vy)*dSymbolSize;
	dpSymbol.draw(sDescription, ptText, vx, vy, 1, 1);
}















#End
#BeginThumbnail
















#End
