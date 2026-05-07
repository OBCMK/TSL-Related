#Version 7
#BeginDescription
Use to Mill around Window and Door Openings
Select an Element and Enter Properties for Milling
This will also place milling lines on the left and right of an element.















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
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
* Revised: Anno Sportel 041216
* Change:  First revision
*
* Revised: Mick Kelly	
* Change:  Added Mill Lines on Left and Right of Frame
*
* Revised: Anno Sportel 051024	
* Change: Select a set of elements instead of one element.
*
* Revised: Anno Sportel 051101	
* Change: Create a master and slaves.
*
* Revised: Anno Sportel 051101	
* Change: Correct error on milling lines at left and right side.
*              Add milling lines on top-left, top-right, bottom-left, bottom-right
*
* Revised: Anno Sportel 051213	
* Change: Correct error on milling lines at left and right side.
*              Set normal to PLines
*
* Revised: Anno Sportel 051213	
* Change: Adjust milling lines at left and right side of element. 
*              React on gap between sheeting.
*
* Revised: Anno Sportel 060517	
* Change: Add options to turn milling lines on and off.
*
* Revised: Anno Sportel 060824	
* Change: Only mill specified zone.
*
* Revised: Anno Sportel 061004	
* Change: Do not mill if there are no sheets in that zone
*
* Revised: David Tims 061128	
* Change: Check also for hsbId = 62 to identify sill plate.
*
* Revised: David Tims 061214	
* Change: Seperate properties now added for routing side of opening and edge.
*
* Revised: David Tims 070225	
* Change: Option to make milling follow openings in sheeting layer where sheet covers entire layer.
*		      Added depth properties to override automatic depth using zone depths.
*
* Revised: David Tims 070227	
* Change: Reversed direction of edge milling..
*
* Revised: David Tims 070305	
* Change: Changed to use the PlaneProfile of the sheet if there is only one for cutting around the edge.
*
* Revised: David Tims 070308	
* Change: Now ignores door openings when using the sheet profile for the edge milling..
*/

//Script uses inches.

Unit(1,"mm");
//int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
//int nPrec = 3; // precision (only used for beam length, others depend on hsb_settings)
int arNZone[] = { -5, -4, -3, -2, -1, 1, 2, 3, 4, 5};
PropInt nZone(0,arNZone,T("Zone"),5);

PropInt nToolingIndex(1,1,T("Tooling index"));

String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strOpeningSide(0,arSSide,T("Opening Side"),0);
int nOpeningSide = arNSide[arSSide.find(strOpeningSide,0)];
PropString strEdgeSide(12,arSSide,T("Edge Side"),0);
int nEdgeSide = arNSide[arSSide.find(strEdgeSide,0)];

PropDouble dOpeningDepth(4, U(0), T("Opening milling depth (0 = auto)"));
PropDouble dEdgeDepth(5, U(0), T("Edge milling depth (0 = auto)"));

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(1,arSTurn,T("Turning direction"),1);
int nTurn = arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(2,arSOShoot,T("Overshoot"));
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(3,arSVacuum,T("Vacuum"),1);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,0)];

PropDouble dOffsetOpeningTop(0, U(0), T("Opening milling offset  - Top"));
PropDouble dOffsetOpeningBottom(1, U(0), T("Opening milling offset  - Bottom"));
PropDouble dOffsetOpeningLeft(2, U(0), T("Opening milling offset  - Left"));
PropDouble dOffsetOpeningRight(3, U(0), T("Opening milling offset  - Right"));

String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {_kYes, _kNo};

PropString sMillingOnTop(4, arSYesNo, T("Milling on top"));
PropString sMillingOnTopLeft(5, arSYesNo, T("Milling on top-left"));
PropString sMillingOnLeft(6, arSYesNo, T("Milling on left"));
PropString sMillingOnBottomLeft(7, arSYesNo, T("Milling on bottom-left"));
PropString sMillingOnBottom(8, arSYesNo, T("Milling on bottom"));
PropString sMillingOnBottomRight(9, arSYesNo, T("Milling on bottom-right"));
PropString sMillingOnRight(10, arSYesNo, T("Milling on right"));
PropString sMillingOnTopRight(11, arSYesNo, T("Milling on top-right"));
PropString sSheetProfileMilling(13, arSYesNo, T("Mill sheet opening profile"));

int nMillingOnTop = arNYesNo[arSYesNo.find(sMillingOnTop,0)];
int nMillingOnTopLeft = arNYesNo[arSYesNo.find(sMillingOnTopLeft,0)];
int nMillingOnLeft = arNYesNo[arSYesNo.find(sMillingOnLeft,0)];
int nMillingOnBottomLeft = arNYesNo[arSYesNo.find(sMillingOnBottomLeft,0)];
int nMillingOnBottom = arNYesNo[arSYesNo.find(sMillingOnBottom,0)];
int nMillingOnBottomRight = arNYesNo[arSYesNo.find(sMillingOnBottomRight,0)];
int nMillingOnRight = arNYesNo[arSYesNo.find(sMillingOnRight,0)];
int nMillingOnTopRight = arNYesNo[arSYesNo.find(sMillingOnTopRight,0)];
int nMillOpeningProfile = arNYesNo[arSYesNo.find(sSheetProfileMilling,0)];

//Insert done in script
if(_bOnInsert){
	_Element.append(getElement(T("Select an element")));

	//Showdialog
	showDialogOnce();
  
	//Return to drawing
	return;
}

//Check if there are elements selected.
if(_Element.length() == 0){eraseInstance(); return;}

//Assign selected element to el.
Element el = _Element[0];

//Place _Pt0 in origin of element
_Pt0 = el.ptOrg();

//Define a ccordsys of the element.
CoordSys csEl = el.coordSys();	
//Define a useful set of vectors.
Vector3d vX = csEl.vecX();vX.vis(_Pt0,1);
Vector3d vY = csEl.vecY();vY.vis(_Pt0,3);
Vector3d vZ = csEl.vecZ();vZ.vis(_Pt0,150);
//For debug only
if(_bOnDebug){
	//Take all beams and sheets from the element
	GenBeam arGBm[] = el.genBeam();
	Display dp(-1);
	for(int i=0; i<arGBm.length(); i++){
		Body bd = arGBm[i].realBody();
		dp.color(arGBm[i].color());
		dp.draw(bd);
	}
}

if (nMillOpeningProfile == FALSE){
	//Get all the openings of the element.
	Opening arOp[] = el.opening();
	//Loop over all those openings
	for(int i =0; i<arOp.length();i++){
		//Assign current opening to op
		Opening op = arOp[i];
		//Cast op to OpeningSF and assign it to opSf
		OpeningSF opSf = (OpeningSF)op;

		//Get the shape of the opening as a poly line
		PLine plOp = opSf.plShape();
		//Get the points of this poly line
		Point3d arPtOp[] = plOp.vertexPoints(TRUE);  
	
		//Calculate the center pointof the opening
		Point3d ptOpCen;
		for(int j=0;j<arPtOp.length();j++){
			Point3d pt = arPtOp[j];
			ptOpCen = ptOpCen + pt;
		}
		ptOpCen = ptOpCen/arPtOp.length();
		ptOpCen.vis(5);
		//calculate the left and right point of the opening.
		Point3d ptLeft = ptOpCen - vX * 0.5 * opSf.width();
		Point3d ptRight = ptOpCen + vX * 0.5 * opSf.width();

		//Find the sill which belongs to this opening.
		//Get all the beams of this element.
		Beam arBm[] = el.beam();
		//Create a new beam, nothing assigned to it yet.
		Beam bmSill;
		//Loop over all beams
		for(int j=0;j<arBm.length();j++){
			//Assign the current beam to bm.
			Beam bm = arBm[j];
			//Continue if the current beam is NOT a sill.
			if(bm.type() != _kSill && bm.hsbId() !="62")continue;
  	 
			//Check if the sill belongs to this element.
			double d1 = vX.dotProduct(bm.ptCen() - ptLeft);
			double d2 = vX.dotProduct(bm.ptCen() - ptRight);    
			if( (d1 * d2) < 0 ){
				bmSill = bm;
			}
		}

		//Default gap is set to 0.
		double dGapB = 0;
		//If there is a sill: calculate the gap on the bottom.
		if( bmSill.bIsValid() ){
			dGapB = vY.dotProduct((ptOpCen - vY * 0.5 * opSf.height()) - (bmSill.ptCen() + vY * 0.5 * bmSill.dW()));
		}

		//Total width of the opening, gaps included.
		double dOpW = opSf.width() + 2 * opSf.dGapSide();

		//Calculate the vertexpoints of the opening, all gaps included.
		Point3d ptLL = ptOpCen - vX * (0.5 * dOpW + dOffsetOpeningLeft) - vY * (0.5 * opSf.height() + dGapB + dOffsetOpeningBottom);
		Point3d ptLR = ptOpCen + vX * (0.5 * dOpW + dOffsetOpeningRight) - vY * (0.5 * opSf.height() + dGapB + dOffsetOpeningBottom);
		Point3d ptUR = ptOpCen + vX * (0.5 * dOpW + dOffsetOpeningRight) + vY * (0.5 * opSf.height() + opSf.dGapTop() + dOffsetOpeningTop);
		Point3d ptUL = ptOpCen - vX * (0.5 * dOpW + dOffsetOpeningLeft) + vY * (0.5 * opSf.height() + opSf.dGapTop() + dOffsetOpeningTop);
		
		double nVerticalLength = abs(vY.dotProduct(ptUL - ptLL));
		double nHorizontalLength = abs(vX.dotProduct(ptLR - ptLL));
		
		// Get a list of the points on the sheet edge lines.
		Sheet sheets[] = el.sheet(nZone);
		Line lnSheetEdges[0];
		for(int s = 0; s < sheets.length(); s++){
			// Find points on left and right edges of the sheeting.
			// Assumption here is that the sheeting is rectangular.
			Sheet sh = sheets[s];
			Point3d ptLeft = sh.ptCen() - vX * sh.solidWidth()/2;
			Point3d ptRight = sh.ptCen() + vX * sh.solidWidth()/2;
			// See if either of these points are inside the opening and if so add to list.
			if ((vX.dotProduct(ptLeft - ptLL) * vX.dotProduct(ptLR - ptLeft)) > 0){
				lnSheetEdges.append(Line(ptLeft, vY));
			} 
			if ((vX.dotProduct(ptRight - ptLL) * vX.dotProduct(ptLR - ptRight)) > 0){
				lnSheetEdges.append(Line(ptRight, vY));
			} 
		}
		
		Point3d ptMillingPoints[0];
		
		// Edge of window is always 2 segments.
		// Edge of door is always 3 segments.
		double nEdgeLength;
//		if (!bmSill.bIsValid()){
		if (op.openingType() == _kDoor){
			nEdgeLength = (nVerticalLength - 200) / 3;
		}
		else {
			nEdgeLength = (nVerticalLength - 50) / 2;
		}
		double nTopLength = (nHorizontalLength - 100) / 3;
	
		// Array of the milling lines to be created.
		PLine plMillLines[0];
		
		// Upper left segment.
		PLine plUL(vZ);
		plUL.addVertex(ptUL - vY*nEdgeLength);
		plUL.addVertex(ptUL);
		plUL.addVertex(ptUL + vX*nTopLength);
		Point3d ptMiddleLeftPoint = ptUL + vX*nTopLength;
		// See if we have sheet intersections.
		// We assume that a milling line will be intersected by only one sheet edge.
		for(int p = 0; p < lnSheetEdges.length(); p++){
			Point3d ptIntersectPoints[] = plUL.intersectPoints(lnSheetEdges[p]);
			if (ptIntersectPoints.length() > 0){
				ptMiddleLeftPoint = ptIntersectPoints[0];
				plUL = PLine(vZ);
				plUL.addVertex(ptUL - vY*nEdgeLength);
				plUL.addVertex(ptUL);
				plUL.addVertex(ptMiddleLeftPoint - vX*50);
				break;	
			}
		}
		
		// Top Right Segment
		PLine plUR(vZ);
		plUR.addVertex(ptUR - vX*nTopLength);
		plUR.addVertex(ptUR);
		plUR.addVertex(ptUR - vY*nEdgeLength);
		// See if we have sheet intersections.
		// We assume that a milling line will be intersected by only one sheet edge.
		Point3d ptMiddleRightPoint = ptUR - vX*nTopLength;
		for(int p = 0; p < lnSheetEdges.length(); p++){
			Point3d ptIntersectPoints[] = plUR.intersectPoints(lnSheetEdges[p]);
			if (ptIntersectPoints.length() > 0){
				ptMiddleRightPoint = ptIntersectPoints[0];
				plUR = PLine(vZ);
				plUR.addVertex(ptMiddleRightPoint);
				plUR.addVertex(ptUR);
				plUR.addVertex(ptUR - vY*nEdgeLength);
				break;
			}
		}
		
		// Top Middle segment.
		PLine plTM(vZ);
		plTM.addVertex(ptMiddleLeftPoint + vX*50);
		plTM.addVertex(ptMiddleRightPoint - vX*50);
		
		// Middle segment if required.
		PLine plMR;
//		if (!bmSill.bIsValid()){
		if (op.openingType() == _kDoor){
			plMR = PLine(vZ);
			plMR.addVertex(ptUR - vY*(nEdgeLength+50));
			plMR.addVertex(ptUR - vY*((2*nEdgeLength)+50));
		}
		
		// Lower Right Edge.
		PLine plLR(vZ);
		Point3d ptMiddleLowerRightPoint = ptMiddleRightPoint.projectPoint(Plane(ptLR, vY),0);
		Point3d ptMiddleLowerLeftPoint = ptMiddleLeftPoint.projectPoint(Plane(ptLR, vY),0);
		if (op.openingType() == _kDoor){
			plLR.addVertex(ptLR + vY*(nEdgeLength+100));
			plLR.addVertex(ptLR + vY*100);
		}
		else {
			plLR.addVertex(ptLR + vY*nEdgeLength);
			plLR.addVertex(ptLR);
			plLR.addVertex(ptMiddleLowerRightPoint + vX*50);
		}
		
		// Bottom Middle segment.
		PLine plBM(vZ);
		plBM.addVertex(ptMiddleLowerRightPoint - vX*50);
		plBM.addVertex(ptMiddleLowerLeftPoint + vX*50);		

		// Lower left segments.
		PLine plLL(vZ);
		if (op.openingType() == _kWindow){
			plLL.addVertex(ptMiddleLowerLeftPoint - vX*50);
			plLL.addVertex(ptLL);
			plLL.addVertex(ptLL + vY*nEdgeLength);
		}
		else {
			plLL.addVertex(ptLL + vY*100);
			plLL.addVertex(ptLL + vY*(nEdgeLength+100));
		}

		// Middle segment if required.
		PLine plML;
		if (op.openingType() == _kDoor){
		       plML = PLine(vZ);
			plML.addVertex(ptLL + vY*(nEdgeLength+150));
			plML.addVertex(ptLL + vY*((2*nEdgeLength)+150));
		}

		// Build array of PLines for milling in the correct order.
		if (op.openingType() == _kDoor){
			plMillLines.append(plLL);
		}
		plMillLines.append(plML);
		plMillLines.append(plUL);
		plMillLines.append(plTM);
		plMillLines.append(plUR);
		plMillLines.append(plMR);
		plMillLines.append(plLR);
		plMillLines.append(plBM);
		if (op.openingType() == _kWindow){
			plMillLines.append(plLL);
		}
		
		//Create a poly line with those vertex points.
		//Create Pline with a normal.
//		PLine plMill(vZ);
//		plMill.addVertex(ptLL);
//		plMill.addVertex(ptUL);
//		plMill.addVertex(ptUR);
//		plMill.addVertex(ptLR);
//		if (bmSill.bIsValid() == TRUE){
			//Close the poly line.
//			plMill.close();
//		}
//		plMill.vis(5);
 	 
//		double dDepth = el.zone(nZone).dH();
		double dDepth = dOpeningDepth;
		if (dOpeningDepth == 0){ 
			dDepth = el.zone(nZone).dH();
		}

		if( dDepth > 0 ){
			for(int l = plMillLines.length()-1; l >=0 ; l--){
				PLine plMill = plMillLines[l];
				plMill.reverse();
				ElemMill millOp(nZone, plMill, dDepth, nToolingIndex, nOpeningSide, nTurn, nOShoot);
				millOp.setVacuum(nVacuum);
				el.addTool(millOp);
			}
		}
	}
}	
else {
	// **********************************************************************************************
	// **********************************************************************************************
	// **********************************************************************************************

	// Find PLines of openings in a sheeting layer containing only one sheet.
	Sheet arSheets[] = el.sheet(nZone);
	Sheet sh=  arSheets[0];
	PLine env = sh.plEnvelope(sh.ptCen());
	Point3d arPoints[] = env.vertexPoints(false);
	PLine arPLines[0];
	int bNewPLine = TRUE;
	PLine plCurrent;
	Vector3d vSheetY = sh.vecY();
	Vector3d vSheetX = sh.vecX();
	for(int i = 0; i < arPoints.length()-1; i++){
		// Assume that points that are not on the left or right hand edge of the envelope are part of a non-closed opening.
		Point3d pt1 =arPoints[i];
		Point3d pt2 = arPoints[i+1];
		double dDistance1 = abs(vSheetY.dotProduct(pt1 - sh.ptCen()));
		double dDistance2 = abs(vSheetY.dotProduct(pt2 - sh.ptCen()));
		double dDistance3 = abs(vSheetX.dotProduct(pt1 - sh.ptCen()));
		double dDistance4 = abs(vSheetX.dotProduct(pt2 - sh.ptCen()));
		if ((dDistance1 < sh.solidWidth()/2 && dDistance3 < sh.solidLength()/2) ||
		     (dDistance2 < sh.solidWidth()/2 && dDistance4 < sh.solidLength()/2)){
			if (bNewPLine == TRUE){
				bNewPLine = FALSE;
				plCurrent = PLine(vZ);
			}
			plCurrent.addVertex(pt1);
			plCurrent.addVertex(pt2);
		}
		else {
			if (bNewPLine == FALSE){
				arPLines.append(plCurrent);
			}
			bNewPLine = TRUE;
		}
	}

	// Add closed opening PLines.
	// Make closed polylines start in the middle of one of the lines.
	PLine plOpns[] = sh.plOpenings();
	for (int o=0; o<plOpns.length(); o++) {
		// Break first line segment into two and rebuild polyline.
		Point3d arPt[] = plOpns[o].vertexPoints(FALSE);
		PLine plTemp(arPt[0], arPt[1]);
		PLine plNew(vZ);
		plNew.addVertex(plTemp.ptMid());
		// Now add remaining points to PLine.
		for(int i = 1; i < arPt.length(); i++){
			plNew.addVertex(arPt[i]);	
		}
		plNew.close();
 	 	arPLines.append(plNew);
	}
	for(int i = 0; i < arPLines.length(); i++){
		PLine plMill = arPLines[i];
		double dDepth = dOpeningDepth;
		if (dOpeningDepth == 0){ 
			dDepth = el.zone(nZone).dH();
		}
		if( dDepth > 0 ){
			ElemMill millOp(nZone, plMill, dDepth, nToolingIndex, nOpeningSide, nTurn, nOShoot);
			millOp.setVacuum(nVacuum);
			el.addTool(millOp);
		}
	}

	// **********************************************************************************************
	// **********************************************************************************************
	// **********************************************************************************************
}

ElemZone elZn = el.zone(nZone);
String sCode = elZn.code();
double dGapZn = 0;
if( sCode == "HSB-PL03" ){
	if( elZn.hasVar("gap") ){
		dGapZn = U(elZn.dVar("gap"), "mm");
	}
}
	
PlaneProfile pProf(csEl);
Sheet arSH[] = el.sheet(nZone);
Vector3d vSheetY;
Vector3d vSheetX;

if (arSH.length() == 1){
	pProf.unionWith(arSH[0].profShape());
	vSheetY = arSH[0].vecY();
	vSheetX = arSH[0].vecX();
}
else {
	pProf.unionWith(el.profBrutto(nZone));
}
PLine arPlPProf[] = pProf.allRings();
int arBPlIsOpening[] = pProf.ringIsOpening();
	
PLine arPlMill[0];
for(int j=0;j<arPlPProf.length();j++){
	if( arBPlIsOpening[j] )continue;
	
	PLine pl = arPlPProf[j];
	pl.vis(j);
			
	Point3d arPt[0];
	arPt.append( pl.vertexPoints(FALSE) );
		
	for(int k=0;k<(arPt.length()-1);k++){
		Point3d ptThis = arPt[k];
		Point3d ptNext = arPt[k+1];
		
		// If we are dealing with a one-sheet-layer then ignore points on the inside of the sheet.		
		if (arSH.length() ==1){
			double dDistance1 = abs(vSheetY.dotProduct(ptThis - arSH[0].ptCen()));
			double dDistance2 = abs(vSheetY.dotProduct(ptNext - arSH[0].ptCen()));
			double dDistance3 = abs(vSheetX.dotProduct(ptThis - arSH[0].ptCen()));
			double dDistance4 = abs(vSheetX.dotProduct(ptNext - arSH[0].ptCen()));
			if ((dDistance1 < arSH[0].solidWidth()/2 && dDistance3 < arSH[0].solidLength()/2) ||
			     (dDistance2 < arSH[0].solidWidth()/2 && dDistance4 < arSH[0].solidLength()/2)){
				continue;
			}
		}
		
		Vector3d vLine = ptThis - ptNext;
		vLine.normalize();
		vLine.vis(ptNext,1);
		Vector3d vPerp = vZ.crossProduct(vLine);
		vPerp.normalize();
				
		double dVpX = vX.dotProduct(vPerp);
		double dLineX = vX.dotProduct(vLine);

		if( abs(dVpX - 1) < U(0.001) ){
			//Vertical right
			if( nMillingOnRight ){
				ptThis = ptThis - vX * 0.5 * dGapZn;
				ptNext = ptNext - vX * 0.5 * dGapZn;
				arPlMill.append( PLine(ptThis, ptNext) );
			}
		}
		else if( abs(dVpX +1) < U(0.001) ){
			//Vertical left
			if( nMillingOnLeft ){
				ptThis = ptThis + vX * 0.5 * dGapZn;
				ptNext = ptNext + vX * 0.5 * dGapZn;
				arPlMill.append( PLine(ptThis, ptNext) );
			}
		}
		else if( abs(dVpX) < U(0.001) ){
			if( vLine.isCodirectionalTo(vX) ){
				//Horizontal top
				if( nMillingOnTop ){
					arPlMill.append( PLine(ptThis, ptNext) );
				}
			}
			else{
				//Horizontal bottom
				if( nMillingOnBottom ){
					arPlMill.append( PLine(ptThis, ptNext) );
				}
			}
		}
		else if( dVpX > 0 && dVpX < 1 ){
			//Right
			if( dLineX > 0 ){
				//Right top
				if( nMillingOnTopRight ){
					arPlMill.append( PLine(ptThis, ptNext) );
				}
			}
			else{
				//Right bottom
				if( nMillingOnBottomRight ){
					arPlMill.append( PLine(ptThis, ptNext) );
				}
			}
		}
		else if( dVpX < 0 && dVpX > -1 ){
			//Left
			if( dLineX > 0 ){
				//Left top
				if( nMillingOnTopLeft ){
					arPlMill.append( PLine(ptThis, ptNext) );
				}
			}
			else{
				//Left bottom
				if( nMillingOnBottomLeft ){
					arPlMill.append( PLine(ptThis, ptNext) );
				}
			}
		}
	}
}
//double dDepth = el.zone(nZone).dH();
double dDepth = dEdgeDepth;
if (dEdgeDepth == 0){ 
	dDepth = el.zone(nZone).dH();
}
if( dDepth > 0 ){
	for( int j=0;j<arPlMill.length();j++ ){
		PLine plMill = arPlMill[j];
		plMill.setNormal(vZ);
		plMill.reverse();
		ElemMill elemMill(nZone, plMill, dDepth, nToolingIndex, nEdgeSide, nTurn, nOShoot);
		elemMill.setVacuum(nVacuum);
		el.addTool(elemMill);
	}
}

assignToElementGroup(el,TRUE,nZone,'E');



















#End
#BeginThumbnail












#End
