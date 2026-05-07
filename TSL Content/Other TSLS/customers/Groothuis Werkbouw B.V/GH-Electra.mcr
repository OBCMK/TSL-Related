#Version 8
#BeginDescription
Deze tsl plaatst electra in een wand element

		--------------------------------------------------------------------------------
			Version: 	1.4
			Date: 	07.03.2008
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel
* date: 22.08.2005 
* version 1.0: First version
* date: 15.06.2007
* version 1.1: Mill all zones at ones
* date: 12.10.2007
* version 1.2: Set height of beamcut as a fixed value (3000) instead of a calculation. This was causing problems on dwg open
* date: 25.10.2007
* version 1.3: Replace elemMill with elemDrill
* date: 07.03.2008
* version 1.4: Add option to set the centre spacing between the boxes
*
*/

//Script uses mm
Unit (1,"mm");
double dEps = U(0.1);

String arSObject[0];
int arNNrOfBoxes[0];
arSObject.append(T("Stopcontact"));				arNNrOfBoxes.append(1);
arSObject.append(T("Stopcontact Dubbel"));		arNNrOfBoxes.append(2);
arSObject.append(T("Schakelaar"));				arNNrOfBoxes.append(1);
arSObject.append(T("Schakelaar Dubbel"));		arNNrOfBoxes.append(2);
arSObject.append(T("Schakelaar Hotel"));			arNNrOfBoxes.append(1);
arSObject.append(T("Trek Schakelaar"));			arNNrOfBoxes.append(1);
arSObject.append(T("Trek Schakelaar Hotel"));		arNNrOfBoxes.append(1);
arSObject.append(T("Lichtpunt"));				arNNrOfBoxes.append(1);
arSObject.append(T("Water"));					arNNrOfBoxes.append(1);
arSObject.append(T("Aardedoos"));				arNNrOfBoxes.append(1);
arSObject.append(T("Overig Open"));				arNNrOfBoxes.append(1);
arSObject.append(T("Overig Dicht"));				arNNrOfBoxes.append(1);
PropString sObject(0, arSObject, T("Electra object"));
int nNrOfBoxes = arNNrOfBoxes[ arSObject.find(sObject,0) ];
PropDouble dBoxSize(0, U(76), T("Box size"));
PropDouble dBoxCentreSpacing(5, U(71), T("Box centre spacing"));
PropInt nBoxColor(0, 5, T("Box color"));
PropInt nSymbolColor(1, 3, T("Symbol color"));

PropDouble dHeight(1, U(200), T("Height"));

String arSSide[] = { T("Front"), T("Back") };
int arNTrueFalse[] = { TRUE, FALSE };
int arNSide[] = { 1, -1 };
PropString sSide(1, arSSide, T("Side"));
int nDirection = arNTrueFalse[ arSSide.find(sSide,0) ];
int nSide = arNSide[ arSSide.find(sSide,0) ];

String arSConduit[] = { T("Top"), T("Bottom"), T("Top & bottom"), T("None") };
int arNConduit[] = { 0, 1, 2, 3 };
PropString sConduit(2, arSConduit, T("Direction conduit"));
int nConduit = arNConduit[ arSConduit.find(sConduit) ];

PropInt nConduitColor(2, 5, T("Conduit color"));

String arSYesNo[] = { T("Yes"), T("No") };
PropString sDrill(3, arSYesNo, T("Apply milling for conduit"));
int bDrill = arNTrueFalse[ arSYesNo.find(sDrill,0) ];

PropDouble dConduit(2, U(15), T("Diameter conduit"));
PropDouble dDrillWidth(3, U(16), T("Width drill"));
PropDouble dDrillDepth(4, U(16), T("Depth drill"));

PropString sDescription(4, "", T("Description"));

PropString sNoNail(5, arSYesNo, T("Apply no nail zones"), 1);
int bNoNail = arNTrueFalse[ arSYesNo.find(sNoNail, 1) ];

//-------------------------------------------------------------------
//Properties for milling
PropString sMill(6, arSYesNo, T("Apply milling for electrical box"), 1);
int bMill = arNTrueFalse[ arSYesNo.find(sMill, 1) ];

PropInt nToolingIndex(3,0,T("Tooling index"));
if( !bMill )nToolingIndex.setReadOnly(TRUE);

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString sVacuum(7,arSVacuum,T("Vacuum"),1);
int nVacuum = arNVacuum[arSVacuum.find(sVacuum,1)];
if( !bMill )sVacuum.setReadOnly(TRUE);
//-------------------------------------------------------------------

//Insert
if (_bOnInsert) {
	//Select element
	Element el;
	int i=0;
	while( !((Element)el).bIsValid() ){
		reportMessage(T("Select an element not a roofplane!"));
		el = getElement(T("Select an element"));
	}
	_Element.append(el);
	
	//Select insertion point
	_Pt0 = getPoint(T("Pick an insertion point"));

	//Fill in properties
	showDialogOnce();
	return;
}

//Check if there is an element selected
if( _Element.length()==0 ){ eraseInstance(); return; }
//Assign selected element to el.
Element el = _Element[0];

assignToElementGroup(el, TRUE, 0, 'T');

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
//Insertion point
Point3d ptInsert = _Pt0 + vy * dHeight;

//Array of beams
Beam arBm[] = el.beam();

//Draw box(es)
Display dpBox(nBoxColor);
Point3d ptFirstBox = ptInsert - vx * (nNrOfBoxes - 1) * 0.5 * dBoxSize;
for( int i=0;i<nNrOfBoxes;i++ ){
	Point3d ptBox = ptFirstBox + vx * dBoxCentreSpacing * i;
	
	PLine plBox(vz * nSide);
	plBox.createCircle(ptBox, vz * nSide, 0.5 * dBoxSize);
	dpBox.draw(plBox);

	if( bMill ){
		//Mill the sheeting
		double dDepth = 0;
		int nZoneIndex;
		for( int j=nSide;abs(j)<6;j=j+nSide ){
			double dDZone = el.zone(j).dH();
			dDepth += dDZone;
			if( dDZone>0 ){
				nZoneIndex = j;
			}
		}
		if( dDepth > 0 ){
			ElemDrill elDrill(nZoneIndex,ptBox,vz * -nSide, dDepth+U(6), dBoxSize, nToolingIndex );
			elDrill.setVacuum(nVacuum);
			el.addTool(elDrill);
		}		
	}
}

//Draw conduit & drill beams
Point3d ptTop;
int bPtTopSet = FALSE;
double dPtTop;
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
	Line lnBm(bm.ptCen() + vBm * 0.5 * bm.dD(vBm), bm.vecX());
			
	Point3d ptBm = lnBm.intersect(Plane(ptInsert, vx),0);
	double dDist = vy.dotProduct(ptBm - ptInsert);
	
	if( !bPtTopSet ){
		bPtTopSet = TRUE;
		dPtTop = dDist;
	}
	else{
		if( (dDist - dPtTop) > dEps ){
			dPtTop = dDist;
		}
	}
}
ptTop = ptInsert + vy * dPtTop;

Display dpConduit(nConduitColor);
PLine plConduitTop(ptInsert + vy * 0.5 * dBoxSize, ptTop);
PLine plConduitBottom(ptInsert - vy * 0.5 * dBoxSize, _Pt0);

double dDrillHeightTop = U(3000);//vy.dotProduct(ptTop - (ptInsert + vy * 0.5 * dBoxSize));
BeamCut bmCutTop(ptInsert + vy * 0.5 * dBoxSize - vz * dDrillDepth * nSide, vx, vy, vz, dDrillWidth, dDrillHeightTop, 2 * dDrillDepth, 0, 1, nSide);
double dDrillHeightBottom = U(3000);//vy.dotProduct((ptInsert - vy * 0.5 * dBoxSize) - _Pt0);
BeamCut bmCutBottom(ptInsert - vy * 0.5 * dBoxSize - vz * dDrillDepth * nSide, vx, vy, vz, dDrillWidth, dDrillHeightBottom, 2 * dDrillDepth, 0, -1, nSide);

if( nConduit == 0 ){//Top
	dpConduit.draw(plConduitTop);
	if( bDrill ) bmCutTop.addMeToGenBeamsIntersect(arBm);
}
else if( nConduit == 1 ){//Bottom
	dpConduit.draw(plConduitBottom);
	if( bDrill ) bmCutBottom.addMeToGenBeamsIntersect(arBm);
}
else if( nConduit == 2 ){//Top & bottom
	dpConduit.draw(plConduitTop);
	dpConduit.draw(plConduitBottom);
	if( bDrill ) bmCutTop.addMeToGenBeamsIntersect(arBm);
	if( bDrill ) bmCutBottom.addMeToGenBeamsIntersect(arBm);
}
else{//None
}

//Draw symbol
String arSDefaultObject[] = {
	T("Water"),
	T("Aardedoos"),
	T("Overig Open"),
	T("Overig Dicht")	
};
double dOutlineWall = el.dPosZOutlineFront();
if( nSide == -1 ){
	dOutlineWall = abs(el.dPosZOutlineBack()) - el.zone(0).dH();
}
Display dpSymbol(nSymbolColor);
double dSymbolSize = U(25);
dpSymbol.textHeight(dSymbolSize);
if( sObject == T("Stopcontact") ){
	Point3d ptSymbol = _Pt0 + vz * dOutlineWall * nSide;
	Point3d ptA = ptSymbol + vz * 2.5 * dSymbolSize* nSide;
	Point3d ptB = ptSymbol -  vx * dSymbolSize;
	Point3d ptC = ptSymbol + vx * dSymbolSize;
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
}
else if( sObject == T("Stopcontact Dubbel") ){
	Point3d ptSymbol = _Pt0 + vz * dOutlineWall * nSide;
	Point3d ptA = ptSymbol + vz * 2.5 * dSymbolSize* nSide;
	Point3d ptB = ptSymbol -  vx * dSymbolSize;
	Point3d ptC = ptSymbol + vx * dSymbolSize;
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
}
else if( sObject == T("Schakelaar") ){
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
}
else if( sObject == T("Schakelaar Dubbel") ){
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
}
else if( sObject == T("Schakelaar Hotel") ){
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
}
else if( sObject == T("Trek Schakelaar") ){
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
}
else if( sObject == T("Trek Schakelaar Hotel") ){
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
}
else if( sObject == T("Lichtpunt") ){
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
	else if( sObject == T("Aardedoos") ){
		sCharacter = "A";
	}
	else{
		sCharacter = "";
	}
	dpSymbol.draw(sCharacter, ptB, vz * nSide, vx * nSide, 0, 0);
}

Point3d ptText = _Pt0 + vz * (dOutlineWall + 5 * dSymbolSize) * nSide;
String sHeight;
sHeight.formatUnit(dHeight, 2, 0);
dpSymbol.draw(sHeight, ptText, vz * nSide, vx * nSide, 1, -1.5);
if( sDescription != "" ){
	dpSymbol.draw(sDescription, ptText, vz * nSide, vx * nSide, 1, 1.5);
}


//Apply No Nail zones
if( bNoNail ){
	
	Body bdCutTop(ptInsert + vy * 0.5 * dBoxSize - vz * dDrillDepth * nSide, vx, vy, vz, dDrillWidth, dDrillHeightTop, 2 * dDrillDepth, 0, 1, nSide);
	Body bdCutBottom(ptInsert - vy * 0.5 * dBoxSize - vz * dDrillDepth * nSide, vx, vy, vz, dDrillWidth, dDrillHeightBottom, 2 * dDrillDepth, 0, -1, nSide);
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		Body bdBm = bm.envelopeBody();
		Body bdNoNail = bdBm;
			
		int bIntersectTop = bdNoNail.intersectWith(bdCutTop);
		if( (nConduit == 0 || nConduit == 2) && bIntersectTop ){
			PlaneProfile ppNoNail = bdNoNail.extractContactFaceInPlane(Plane(el.ptOrg(), vz),U(1000));
			PLine arPlNoNail[] = ppNoNail.allRings();
			for( int j=0;j<arPlNoNail.length();j++ ){
				PLine plNoNail = arPlNoNail[j];
			
				//Apply no nail zones
				for( int k=nSide;abs(k)<6;k=k+nSide ){
					int nZoneIndex = k;
			
					ElemNoNail elNoNail(nZoneIndex,plNoNail);
					el.addTool(elNoNail);
				}			
			}
		}
		
		bdNoNail = bdBm;
		int bIntersectBottom = bdNoNail.intersectWith(bdCutBottom);
		if((nConduit == 1 || nConduit == 2) && bIntersectBottom ){
			PlaneProfile ppNoNail = bdNoNail.extractContactFaceInPlane(Plane(el.ptOrg(), vz),U(1000));
			PLine arPlNoNail[] = ppNoNail.allRings();
			for( int j=0;j<arPlNoNail.length();j++ ){
				PLine plNoNail = arPlNoNail[j];
			
				//Apply no nail zones
				for( int k=nSide;abs(k)<6;k=k+nSide ){
					int nZoneIndex = k;
			
					ElemNoNail elNoNail(nZoneIndex,plNoNail);
					el.addTool(elNoNail);
				}			
			}
		}
	}
}




#End
#BeginThumbnail






#End
