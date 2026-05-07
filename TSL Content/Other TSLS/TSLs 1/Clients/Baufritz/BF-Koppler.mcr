#Version 7
#BeginDescription
Version 0.8
PK groß
zwischenwandanschluß verbessert
Version 0.7
   - kniestock anschluß

Version 0.6
   - bugFix Aussenecke
   - Anschluß IW Kniestock oben
Version 0.5
   - PK klein und groß mit Füllholz
Version 0.4
   - PK klein  !!!Pfette muss Wand zugeordnet sein!!!
   - Bohrtiefe 50mm
Version 0.3
   - PK groß
   - Zwischenwand/Zwischenwand bei ungleicher Iconseite
Version 0.2
   - int/ext verbindung 25mm abstand
   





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
// basics and props
	U(1,"mm");
	
	//int nArMaster[] = {FALSE,TRUE};
	//PropInt nDebugMaster (10, nArMaster, T("Debug Master"));
	int nDebugMaster = false;
	String sArMode[] = {T("Slave") + " A",T("Master") + " (B)"};
	PropString sMode(1, sArMode, T("Mode"));
	int nMode = sArMode.find(sMode);
	PropDouble dMinSection(2, U(40), T("minimal Beam Section") + " (B)");	
	
	String sArVerAlign[] = {T("Bottom"),T("Side"),T("Top")};
	int arNVerAlign[] = {-1,0,1};
	PropString sVerAlign(2,sArVerAlign,T("Vertical alignment") +  " (A)",0);
	int nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];//

	PropDouble dAngle(0, 0, T("Rotation") + " (A)");
	PropDouble dBcOffset(1, 0, T("Height BeamCut (0=complete)") + " (A)");			
	String sArType[] = {T("Single"),T("Double")};
	PropString sType(3, sArType, T("Type") + " (A)");
	int nType = sArType.find(sType);
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle") + " (AB)");
	PropInt nColor (0,252,T("Color")+ " (AB)");

	double dLength, dHeight, dWidth, dGapBeam,dGapSideBeam, dGapSaw, dDrDepth, dDrDiam ;
	dLength = U(120);// length of connector
	dHeight = U(35);//height of
	dWidth = U(30);// width of
	dGapBeam = U(2);//additional gap between connector and beam0
	dGapSideBeam = U(3);//side gap
	dGapSaw = U(5);//gap of saw arround connector
	dDrDepth = U(50); // depth of drill starting from connector side
	dDrDiam = U(5);
	
// bOnInsert
	if(_bOnInsert){
		showDialog();	
		nMode = sArMode.find(sMode);
		nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];
		if (nMode == 0){
			_Beam.append(getBeam(T("Select first beam")));
			Element elBm;
			elBm = _Beam[0].element();
			if (!elBm.bIsValid())
				_Element.append(getElement(T("Beam is not assigned to an element.") + " " + T("Select referenced element.")));
			
			_Beam.append(getBeam(T("Select second beam")));
			String sMsg = 	T("select insertion point");
			if (nVerAlign == -1)//bottom
				sMsg = 	T("select insertion point at bottom side of first beam"); 
			else if (nVerAlign == 1)// top
				sMsg = 	T("select insertion point at top side of first beam"); 
			_Pt0 = getPoint(sMsg) - _ZW * nVerAlign * 0.5 * dHeight;
		}
		else{
			PrEntity ssE("\n" + T("Select a set of elements"),ElementWallSF());
			Entity ents[0];
			while (ssE.go() && _Element.length() < 2){
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++)
					_Element.append((Element)ents[i]);
			}
		}
		return;
	}




// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(252);


// declare standards
	Element el[0];
	
	// slave mode
	if (nMode == 0){
		for (int i = 0; i < _Beam.length(); i++){
			if (i > _Element.length()-1){ //do only if referenced element is not given by selection
				Element elBm = _Beam[i].element();
				if (el.find(elBm) < 0){
					el.append(elBm);
					_Element.append(elBm);	
				}
			}
			else // append the selected element
				el.append(_Element[i]);
		}
	}
	
	//master mode
	else
		el = _Element;

	if (el.length() < 2) {
		reportMessage("\n" + T("Requires 2 elements!") + " " + T("Tool will be deleted."));	
		eraseInstance();
		return;
	}

	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	PLine plOL[0];
	
	for(int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		plOL.append(el[i].plOutlineWall());	
		assignToElementGroup(el[i], FALSE, 0, 'E');		
	}
	
// set OutlineWall on same plane
	PLine plOLOffset[0];
	for(int i = 0; i < (el.length()); i++){	
		plOLOffset.append(plOL[i]);
		plOLOffset[i].transformBy((ptOrg[i] - ptOrg[0]).dotProduct(vy[0]) * vy[0]);
	}	

// get verteces of outlines
	Point3d pt0[0];
	pt0.append(plOL[0].vertexPoints(TRUE));
	Point3d pt1[0];
	pt1.append(plOL[1].vertexPoints(TRUE));

// points of element0 on pline of element1	
	Point3d ptCom0[0];
	for(int i = 0; i < pt0.length(); i++){
		if(plOL[1].isOn(pt0[i])) {
			ptCom0.append(pt0[i]);
			pt0[i].vis(1);
		}
	}
	
// points of element1 on pline of element0
	Point3d ptCom1[0];
	for(int i = 0; i < pt1.length(); i++){
		if(plOL[0].isOn(pt1[i])) {
			ptCom1.append(pt1[i]);
						pt1[i].vis(2);
		}
	}

// qty points on pline0
	int nNum0 = ptCom0.length();
	
// qty points on pline1
	int nNum1 = ptCom1.length();


// connection types and some varias
	int nSwapSelection = FALSE;
	int nCType;	
	int b0IsGableWall = FALSE;
	Point3d ptMidC;
	int bIsAW[0];
	bIsAW.append(FALSE);	
	bIsAW.append(FALSE);	
	
// perpendicular corner
	if(nNum0 == 1 && nNum1 == 2){
		nCType = 1;
		nSwapSelection = TRUE;
		ptMidC.setToAverage(ptCom1);
	}
	else if(nNum0 == 2 && nNum1 == 1){
		nCType = 1;
	}
// full T-Connection
	else if((nNum0 == 0 && nNum1 == 2) || (nNum0 == 2 && nNum1 == 0)){
		if (nNum0 == 0 && nNum1 == 2){
			ptMidC.setToAverage(ptCom1);
			nSwapSelection = TRUE;
		}
		else{
			ptMidC.setToAverage(ptCom0);				
		}
		//perp
		if (vx[0].isPerpendicularTo(vx[1])){
			nCType = 5;
		}
		//sloped
		else{
			nCType = 7;
		}
	}
// unknown Connection
	else{// if((nNum0 == 0 && nNum1 == 1) || (nNum0 == 1 && nNum1 == 0)){	
		reportNotice("\n" + T("Unknown connection.") + " " + T("Please check wall intersection between:") + "\n" +  el[0].number() + "/" + el[1].number() + "\n" +  T("Tool will be deleted."));
		//eraseInstance();
		//return;
	}
	
	ptMidC.vis(3);
			

// swap
	if (nSwapSelection){
		el.swap(0,1);
		vx.swap(0,1);
		vy.swap(0,1);
		vz.swap(0,1);
		ptOrg.swap(0,1);
		plOL.swap(0,1);
		plOLOffset.swap(0,1);		
	}
	



// vis
	for(int i = 0; i < el.length(); i++){
		vx[i].vis(ptOrg[i],i);
		vy[i].vis(ptOrg[i],3);
		vz[i].vis(ptOrg[i],150);
		if (nDebugMaster)
			plOL[i].vis(i);
	}


// define z-offset for interior / exterior connections
	String sArCodes[] = {"A", "B", "C"};
	String sCode0 = el[0].code();
	String sCode1 = el[1].code();
	if (sArCodes.find(sCode0) > -1)
		bIsAW[0] = TRUE;
	if (sArCodes.find(sCode1) > -1)
		bIsAW[1] = TRUE;
	
// elements average midpoint
	Point3d ptOL[] = el[0].plOutlineWall().vertexPoints(TRUE);
	Point3d ptMid;
	ptMid.setToAverage(ptOL);
	ptMid.vis(2);
	
// approx location of pt0 for master mode
	if (nMode)
		_Pt0 = Line(ptMid,vx[0]).intersect(Plane(ptOrg[1], vz[1]),0);	
	_Pt0.vis(5);
	
// check if connection is on left side
	int bIsLeft[el.length()];
	for(int i = 0; i < el.length(); i++){
		Vector3d vxToCorner = vx[0];
		if (vx[0].dotProduct(_Pt0 - ptMid) < 0)
			vxToCorner = -vxToCorner ;		
		if(vx[i].isCodirectionalTo(vxToCorner)){
			bIsLeft[i] = FALSE;
		}
		else{
			bIsLeft[i] = TRUE;
		}
	}
	

// Vectors of connection
	Vector3d vxC, vyC, vzC;
	vxC = vx[0];
	if (vx[0].dotProduct(_Pt0 - ptMid) < 0)
		vxC = -vxC;
	vyC = vy[0];
	vzC = vxC.crossProduct(vyC);


// check iconside of element 1
	int nOnIcon = -1;
	if (vxC.dotProduct(vz[1]) < 0)
		nOnIcon =  1;
		
// change corner type and move_Pt0
	if (nCType == 1 && nOnIcon == -1){
		nCType = 2;
		_Pt0 = _Pt0 - vz[1] * el[1].zone(0).dH();
	}
	else if (nCType == 5 && nOnIcon == -1){
		nCType = 6;
		_Pt0 = _Pt0 - vz[1] * el[1].zone(0).dH();
	}		



// transformation
	/*CoordSys csRot;
	csRot.setToRotation(dAngle, vy[0], _Pt0);
	vxC.transformBy(csRot);
	vyC.transformBy(csRot);
	vzC.transformBy(csRot);	*/
			
	vxC.vis(_Pt0,1);
	vyC.vis(_Pt0,3);
	vzC.vis(_Pt0,150);

// collect all Beams from elements
	Beam bm0[] = el[0].beam();
	Beam bm1[] = el[1].beam();


// declare tsl props
	TslInst tsl;

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;

	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		
	lstPropDouble.append(dAngle);
	lstPropDouble.append(0);				//		dBcOffset
		
	lstPropString.append(sDimStyle);		//0	Dimstyle		
	lstPropString.append(sArMode[0]);	//1	Mode
	lstPropString.append(sVerAlign);		//2	Vertical alignment		
	lstPropString.append(sArType[0]);	//3	Type
		
	lstPropInt.append(nColor );			//0	Color

	

// filter valid beams of elements
	Point3d ptRef = _Pt0;
	int bCreateLeftNoggin, bCreateRightNoggin;
	Body bdInt(ptRef - vxC * 0.5 * dWidth, vzC, vxC, vyC,U(1), dDrDepth * 2 + dWidth, U(20000),0 ,0 ,0 );	
	bdInt.vis(2);
		
	Beam bmC0[0],bmC1[0], bmV0[0], bmV1[0], bmH0[0], bmTmp[0];
	bmC0 = bdInt.filterGenBeamsIntersect(bm0);
	bmC1 = bdInt.filterGenBeamsIntersect(bm1);

	
// check which element is higher at _Pt0	
	Body bd0;
	double dMaxH[2];// max height at intersection point
	Beam bmMax[0];
	bmMax = bmC0;
	for (int k = 0; k < 2 ; k++)	{
		for (int i = 0; i < bmMax.length() ; i++)	{
			bd0 = bdInt;
			bd0.intersectWith(bmMax[i].envelopeBody());
			Point3d ptExtr[] = bd0.extremeVertices(-vyC);
			if (vyC.dotProduct(ptExtr[k] - ptOrg[k]) > dMaxH[k])
				dMaxH[k] = vyC.dotProduct(ptExtr[k] - ptOrg[k]);
		}	// next i
		bmMax = bmC1;
	}// next k
	
// use higher element for PK check
	int nGableEl = 0;
	if (dMaxH[0] < dMaxH[1])
		nGableEl = 1;

	
// find relevant tsl's linked to element 1
	String sTSLtoCheck[] = {"BF-Pfettenklotz"};
	String sPKType[] = {T("klein"),T("groß"), T("First"), T("Firstrahmen")};
	int nPKType;
	//check attached tsl's
	int nFound[0];
	TslInst tslList[] = el[nGableEl].tslInstAttached();
	for (int j = 0; j < sTSLtoCheck.length(); j++){
		for (int i = 0; i < tslList.length(); i++) {
			String sTSLName = tslList[i].scriptName();
			sTSLName.makeUpper();
			String sTSLNameToCheck = sTSLtoCheck[j];
			sTSLNameToCheck.makeUpper();
			if (sTSLName == sTSLNameToCheck){
				nFound.append(i);
			}
		}// next j
	}// next i		
	
	// find relevant tsl and it's entities
	Beam bmPK;
	int bIsPKConnection = FALSE;
	Point3d ptLoc;
	for (int i = 0; i < nFound.length(); i++) {
		ptLoc = tslList[nFound[i]].ptOrg();
		ptLoc = ptLoc - vy[1] * vy[1].dotProduct(ptLoc - ptRef);
		ptLoc.vis(4);
		//check if tsl origin is within radius of element thickness
		if (Vector3d(ptLoc - ptRef).length() < el[0].zone(0).dH()){
			Beam bmAllPK[] = tslList[nFound[i]].beam();
			if (bmAllPK.length() > 0){
				bmPK = bmAllPK[0];
				bIsPKConnection = TRUE;	
				nPKType = sPKType.find(tslList[nFound[i]].propString(0));
				break;
			}
		}		
	}
	
	
// find top beams of elements--------------------------------------------------------------top beams
	Beam bmTop0, bmTop1;
	
	// find top beam element 0
	Body bdTop0(_Pt0, vyC, vxC, vzC, U(10000), U(1000), el[0].dBeamWidth(), 1,-1,0);
	//bdTop0.vis(2);
	bmTmp = bdTop0.filterGenBeamsIntersect(bm0);
	double dMaxZBd;
	for (int b=0; b<bmTmp.length(); b++){
		Body bd = bmTmp[b].envelopeBody();
		bd.intersectWith(bdTop0);
		if (vyC.dotProduct(bd.ptCen() - ptOrg[0]) > dMaxZBd){
			dMaxZBd = vyC.dotProduct(bd.ptCen() - ptOrg[0]);
			bmTop0 = bmTmp[b];
		}
	}
				
	// find top beam element 1
	Body bdTop1(_Pt0, vyC, vxC, vzC, U(10000), U(1000), el[0].dBeamWidth(), 1,1,0);
	//bdTop1.vis(2);
	bmTmp = bdTop1.filterGenBeamsIntersect(bm1);
	dMaxZBd = 0;
	for (int b=0; b<bmTmp.length(); b++){
		Body bd = bmTmp[b].envelopeBody();
		bd.intersectWith(bdTop1);
		if (vyC.dotProduct(bd.ptCen() - ptOrg[1]) > dMaxZBd &&
			bmTmp[b].dH() >= dMinSection && bmTmp[b].dW() >= dMinSection){
			dMaxZBd = vyC.dotProduct(bd.ptCen() - ptOrg[1]);
			bmTop1 = bmTmp[b];
		}
	}


// ------------------------------------------------------------------------------------------------end top beams
	
// connection analysis and clone creation	---------------------------------------------------------------------//
	bmTmp = vyC.filterBeamsPerpendicularSort(bmC0);
	for (int i=0; i<bmTmp.length(); i++)
		if (bmTmp[i].dH() >= dMinSection && bmTmp[i].dW() >= dMinSection)
			bmH0.append(bmTmp[i]);
	bmTmp.setLength(0);
	
	if(nDebugMaster)	for (int i = 0; i < bmH0.length() ; i++)	
		bmH0[i].realBody().vis(i);	
		
		
	// search sloped beam in element 0	--------------------------------------sloped
	Beam bmS;
	for (int i=0; i<bmC0.length(); i++)	
		if (!bmC0[i].vecX().isParallelTo(vyC) && !bmC0[i].vecX().isParallelTo(vxC)){
			bmS = bmC0[i];
			break;// assume that there is only one sloped beam
		}

	// sloped and interior connection
	if (bmS.bIsValid() && nCType == 5){
		int bCloneTSL = false;
		lstBeams.setLength(0);
		lstPoints.setLength(0);	
		lstPropString[2] = sArVerAlign[2];// vertical allignment is always top
				
		bmS.realBody().vis(6);
		Body bd(_Pt0, vxC, vzC, vyC, U(1000), dLength, U(20000),0,0,0);
		bmTmp = bd.filterGenBeamsIntersect(bm1);
		Beam bmPlate1;
		// find connecting beam in element 1	
		bmTmp= (-vyC).filterBeamsPerpendicularSort(bmTmp);
		for (int i = 0; i < bmTmp.length() ; i++)
			if (bmTmp[i].dH() >= dMinSection && bmTmp[i].dW() >= dMinSection){
				bmPlate1 = bmTmp[i];
				break;// assuming the highest valid one
			}// end if
			
		bmV1 = vx[1].filterBeamsPerpendicularSort(bm1);	
		
		if (bmPlate1.bIsValid() && bmV1.length() > 0){// valid connector
			Point3d ptIns  = Line(bmS.ptCen(),bmS.vecX()).intersect(Plane(ptOrg[1], vz[1]),0);
			ptIns = ptIns - vyC * (vyC.dotProduct(ptIns - bmPlate1.ptCen()) - 0.5 * bmPlate1.dD(vyC));
			ptIns.vis(2);
			bmPlate1.realBody().vis(79);	
			
			Beam bmL, bmR;
			bmL = bmV1[0];
			bmR = bmV1[0];
			for (int i = 0; i < bmV1.length() ; i++){
				double dDistRef = vx[1].dotProduct(bmV1[i].ptCen() - _Pt0);
				double dDistL = vx[1].dotProduct(bmL.ptCen() - _Pt0); 
				double dDistR = vx[1].dotProduct(bmR.ptCen() - _Pt0);
				if (dDistRef < 0 && dDistL < dDistRef)
					bmL = bmV1[i];
				if (dDistRef > 0 && dDistR < 0)
					bmR = bmV1[i];
					
			}

			// create extra beam in element 0
			bmV0 = (-vxC).filterBeamsPerpendicularSort(bm0);	
			if (bmV0.length() > 0){// valid connector
				Point3d ptExtra = bmV0[0].ptCen();
				double dHeightStud = bmV0[0].dD(vxC);
				double dWidthStud = bmV0[0].dD(vzC);
				ptExtra = ptExtra - vxC * dHeightStud  - vyC * (vyC.dotProduct(ptExtra - bmPlate1.ptCen()) + 0.5 * bmPlate1.dD(vyC));
				ptExtra.vis(2);

				if (!nDebugMaster){
					bCloneTSL = TRUE;														
					// create extrabeam
					Beam bm;	
					bm.dbCreate(ptExtra, vyC, vxC, vzC,U(100),dHeightStud ,dWidthStud ,1,0,0);
					bm.assignToElementGroup(el[0],TRUE, 0, 'Z');
					bm.setColor(1);
					bm.setMaterial(bmV0[0].material());  
					bm.setGrade(bmV0[0].grade());
					bm.stretchDynamicTo(bmTop0); 	
					lstBeams.append(bm);												
				}// end if debugmaster	
							
			}// end if  extra beam in element 0
							
			// create Noggin	
			if (bmL.bIsValid() && bmR.bIsValid() && bmR!=bmL && !nDebugMaster){
				Beam bm;
				bm.dbCreate(ptIns, vx[1], vxC, vy[1], U(100), el[1].dBeamWidth() , el[1].dBeamHeight(),0,1,-1);
				ElemZone ez = el[1].zone(0);
				bm.setMaterial(ez.material());
				bm.setColor(1);
				bm.stretchDynamicTo(bmL);
				bm.stretchDynamicTo(bmR);																				
				bm.assignToElementGroup(el[1], TRUE, 0, 'Z');
				bm.setName("Kniestock-Füllholz");
				lstBeams.append(bm);
			}	
			else{
				Body bdDebug(ptIns, vx[1], vxC, vy[1], U(100), el[1].dBeamWidth() , el[1].dBeamHeight(),0,1,-1);
				bdDebug.vis(3);	
			}
			
			ptIns = ptIns - vyC * U(25);
			if (bIsAW[0] == FALSE && bIsAW[1] == TRUE)
				ptIns.transformBy(-vxC * U(25));//offset insertion point for int/ext t-connection
							
			ptIns.vis(1);	
			lstPoints.append(ptIns);

			if (bCloneTSL){
				if (el[0].dBeamWidth() < 2 * dLength)
					lstPropString[3] = sArType[0];	
				else
					lstPropString[3] = sArType[1];
				tsl.dbCreate("BF-Koppler Beta", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString );
			}
							
			// create extra stud in element 0

			
		}// end if valid connector
		
	}//----------------------------------------------------------------------------------end sloped
				
	// start horizontal beams found------------------------------------------------start horizontal beams found
	if (bmH0.length() > 0){
		
		// loop twice bot/top
		int nBm = 0;
		for (int k=0; k<2; k++){				// first run will do bottom connection
			lstBeams.setLength(0);				// second run will only be executed if two horizontals found
			lstPoints.setLength(0);	
			double dZH0 = vy[0].dotProduct(bmH0[nBm].ptCen() - ptOrg[0]);
			int nOrientation;
			if (dZH0 < U(1000)) nOrientation = -1;
			else nOrientation = 1;
				
			// find connecting beam in element 1	
			bdInt = Body(bmH0[nBm].ptCen(), vxC, vyC, vzC, 
				bmH0[nBm].dL() + 2 * dDrDepth + dWidth, bmH0[nBm].dD(vyC), bmH0[nBm].dD(vzC), 0,0,0);
			//bdInt.vis(k);
			Beam bmH1[0];
			bmC1 = bdInt.filterGenBeamsIntersect(bm1);
			bmH1 = vyC.filterBeamsPerpendicularSort(bmC1);
			
			// --------------------------------------------------------------------create noggin for IW/AW T-connection
			if (bmH1.length() < 1 && nCType == 5){				
				bmV1 = vx[1].filterBeamsPerpendicularSort(bm1);				
				Beam bmL, bmR;
				bmL = bmV1[0];
				bmR = bmV1[0];
				for (int i = 0; i < bmV1.length() ; i++){
					double dDistRef = vx[1].dotProduct(bmV1[i].ptCen() - _Pt0);
					double dDistL = vx[1].dotProduct(bmL.ptCen() - _Pt0); 
					double dDistR = vx[1].dotProduct(bmR.ptCen() - _Pt0);
					if (dDistRef < 0 && dDistL < dDistRef)
						bmL = bmV1[i];
					if (dDistRef > 0 && dDistR < 0)
						bmR = bmV1[i];	
				}
					
				Point3d ptIns = _Pt0 + vy[0] * (vy[0].dotProduct(bmH0[nBm].ptCen() - _Pt0) + 0.5 * bmH0[nBm].dD(vy[0])) ;
				ptIns.vis(3);
				
				// check if element0 extension would intersect top1 beam; if true replace stretchToBeams
				if (bmTop1.bIsValid()){
					Body bdInt2(ptIns, vxC, vzC, vyC, U(1500), dLength, dHeight,0,0,-1);		
					if (bdInt2.intersectWith(bmTop1.envelopeBody())){
						Point3d  ptIntExt[0];
						ptIntExt = bdInt2.extremeVertices(-bmTop1.vecX());
						
						// extreme 0 is left
						if (vzC.dotProduct(ptIntExt[1]-ptIntExt[0]) > 0){	
							if (vyC.dotProduct(ptIntExt[1]-ptIntExt[0]) > 0)	
								bmL = bmTop1;
							else
								bmR = bmTop1;	
						}
						else{
							if (vyC.dotProduct(ptIntExt[1]-ptIntExt[0]) > 0)	
								bmR = bmTop1;	
							else
								bmL = bmTop1;							
						}
					}
				}// end if bmTop1.valid
				
					
			// create Noggin	
				if (bmL.bIsValid() && bmR.bIsValid() && bmR!=bmL && !nDebugMaster){
					Beam bm;
					bm.dbCreate(ptIns, vx[1], vxC, vy[1], U(100), el[1].dBeamWidth() , el[1].dBeamHeight(),0,1,-1);
					ElemZone ez = el[1].zone(0);
					bm.setMaterial(ez.material());
					bm.setColor(1);
					bm.stretchDynamicTo(bmL);
					bm.stretchDynamicTo(bmR);																				
					bm.assignToElementGroup(el[1], TRUE, 0, 'Z');
					bm.setName("Füllholz");
					bmH1.append(bm);
				}
				else						
					continue;
			}//-----------------------------------------------------------------------end noggin
				
			if(nDebugMaster)
				;//for (int i = 0; i < bmC1.length() ; i++)	bmC1[i].realBody().vis(i);	
				
			Point3d ptIns;
			ptIns = _Pt0;
			ptIns.setZ(bmH0[nBm].ptCen().Z());
			if (bmH0[nBm].dD(vyC) > U(50))
				ptIns.transformBy(vyC * 0.5 * (bmH0[nBm].dD(vyC) - dHeight));
			
			
			if (bIsAW[0] == FALSE && bIsAW[1] == TRUE)
				ptIns.transformBy(-vxC * U(25));//offset insertion point for int/ext t-connection
			else if (bIsAW[0] == FALSE && bIsAW[1] == FALSE)
				ptIns.transformBy(vxC * 0.5 * dWidth);			
			else if (bIsAW[0] == TRUE && bIsAW[1] == TRUE && nCType == 2)
				ptIns.transformBy(vxC * 0.5 * dWidth);	
			ptIns.vis(k);
			
			// send the tsl...	
			if (bmH0[nBm].dD(vzC) < 2 * dLength)
				lstPropString[3] = sArType[0];	
			else
				lstPropString[3] = sArType[1];				
			lstBeams.append(bmH0[nBm]);
			lstBeams.append(bmH1[0]);
			lstPoints.append(ptIns);
			
			bmH0[k].ptCen().vis(nBm);
			if (k==0)
				lstPropString[2] = sArVerAlign[0];	
			else if (k==1)
				lstPropString[2] = sArVerAlign[2];	

			if (!nDebugMaster){				
				tsl.dbCreate("BF-Koppler Beta", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
						lstPropInt, lstPropDouble,lstPropString ); 	
				// reset list of beams and insertion point
				lstBeams.setLength(0);
				lstPoints.setLength(0);		
			}
			if (bmH0.length() > 1)
				nBm = bmH0.length()-1;
			else
				k=2;
		}// next k
	}

	// ----------------------------------------------------------------------------------PK connection found
	if (bIsPKConnection){
		// reset list of beams and insertion point
		lstBeams.setLength(0);
		lstPoints.setLength(0);		
		
		int bCloneTSL = FALSE;
		Point3d ptIns = bmPK.ptCen();
		lstPropString[2] = sArVerAlign[2];// vertical allignment is always top on PK
		lstBeams.append(bmPK);
		Body bdPK;

//START PK SMALL --------------------------------------------------------------------------------------START PK SMALL				
		if (nPKType == 0){//------------------------ PK small
			ptIns = ptIns - vxC * (vxC.dotProduct(ptIns - _Pt0) - 0.5 * el[1].dBeamWidth())
				  	  + vzC * (vzC.dotProduct(ptLoc - ptIns ) + 0.5 * bmPK.dD(vzC)) + vyC * (0.5 * bmPK.dD(vyC) - U(25)); 

			// Rotation	
			if (bIsLeft[1] == 1)
				lstPropDouble[0] = -90;
			else
				lstPropDouble[0] = 90;	
			CoordSys	csRot;
			csRot.setToRotation(lstPropDouble[0], vyC, ptIns);
			
			Vector3d vxB = vxC;				
			vxB.transformBy(csRot);
			bdPK = Body(ptIns, vxB, vxB.crossProduct(vyC), vyC, 2 * dDrDepth, dLength, dHeight,1,0,0);
			bmV1= bdPK.filterGenBeamsIntersect(bm1);
			bmV1 = vxB.filterBeamsPerpendicularSort(bmV1);
			
			// send tsl
			if (bmV1.length() > 0){	
				lstBeams.append(bmV1[0]);
				if (el[1].dBeamWidth() < 2 * dLength)
					lstPropString[3] = sArType[0];	
				else
					lstPropString[3] = sArType[1];				
				lstPoints.append(ptIns);
				lstPropDouble[1] = 0;	
				
				if (!nDebugMaster){
					 bCloneTSL = TRUE;
	
					// create extrabeam
					Beam bm;
					bm = bmV1[0].dbCopy();
					bm.transformBy(vxB * bmV1[0].dD(vxB));
					bm.stretchDynamicTo(bmTop1);
				}// end if debugmaster
			}	
			bmPK.envelopeBody().vis(0);
			ptIns .vis(3);	
		}
//START PK BIG-----------------------------------------------------------------------------------------START PK BIG
		else if (nPKType == 1){
			if (el[0].dBeamWidth() < 2 * dLength)
				lstPropString[3] = sArType[0];	
			else
				lstPropString[3] = sArType[1];		
		
		// find first vertical stud
			bmV0.setLength(0);
			for (int i = 0; i < bmC0.length();i++)
				if (vyC.dotProduct((bmC0[i].ptCen() + 0.5 * vyC * bmC0[i].dL()) - bmPK.ptCen()) < 0 || 
					 vyC.dotProduct((bmC0[i].ptCen() - 0.5 * vyC * bmC0[i].dL()) - bmPK.ptCen()) < 0)
						bmV0.append(bmC0[i]);
			bmV0 = vyC.filterBeamsParallel(bmV0);		
			bmV0 = vzC.filterBeamsPerpendicularSort(bmV0);
		
			ptIns = ptIns - vxC * (vxC.dotProduct(ptIns - _Pt0) - 0.5 * dWidth)
						  	  + vzC * vzC.dotProduct(_Pt0 - ptIns) + vyC * (0.5 * bmPK.dD(vyC) - U(25)); 
			
			// project ptIns on first stud if found and send tsl
			if (bmV0.length() > 0){
				bmV0[0].realBody().vis(2);
				double dHeightStud = bmV0[0].dD(vxC);
				double dWidthStud = bmV0[0].dD(vzC);
				ptIns = ptIns - vxC * (vxC.dotProduct(ptIns - bmV0[0].ptCen()) - 0.5 * (dHeightStud  + dWidth) - dGapBeam);	
				lstBeams.append(bmV0[0]);			
				lstPoints.append(ptIns);
				lstPropDouble[1] = dGapSideBeam;	
				
				Point3d ptExtra;
				ptExtra = bmV0[0].ptCen();
				ptExtra = ptExtra - vxC * dHeightStud  - vyC * (vyC.dotProduct(ptExtra - bmPK.ptCen()) + 0.5 * bmPK.dD(vyC));
				ptExtra.vis(2);					
				if (!nDebugMaster){
					bCloneTSL = TRUE;	
													
					// create extrabeam
					Beam bm;	
					bm.dbCreate(ptExtra, vyC, vxC, vzC,U(100),dHeightStud ,dWidthStud ,1,0,0);
					bm.assignToElementGroup(el[0],TRUE, 0, 'Z');
					bm.setColor(1);
					bm.setMaterial(bmV0[0].material());  
					bm.setGrade(bmV0[0].grade());
					bm.stretchDynamicTo(bmTop0); 	
													
				}// end if debugmaster											
			}
			
		bmPK.envelopeBody().vis(1);
		ptIns.vis(1);	
					
		}// endif PK big ------------
		
		
		if (bCloneTSL){
			bCloneTSL = TRUE;					
			tsl.dbCreate("BF-Koppler Beta", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); 	
			
		}// end clone it	
			
	}// -------------------------------------------------------------------------------------end if PK
	
// Display
	Display dp(nColor);
	dp.textHeight(U(50));
	dp.draw(scriptName() + " " + nCType, _Pt0, _XW, _YW, 0,0,_kDeviceX);
	
// erase me
	if (!nDebugMaster){
		eraseInstance();
		return;
	}	





#End
#BeginThumbnail

#End
