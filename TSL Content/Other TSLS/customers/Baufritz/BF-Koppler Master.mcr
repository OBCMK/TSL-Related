#Version 7
#BeginDescription
Version 1.2   24.01.2006   th@hsbCAD.de
   - Vorbereitung Instawand
Version 1.1   23.01.2006   th@hsbCAD.de
   - Korrektur Einfügepunkt bei bestimmten Verbindungen
   - bei nicht erkannten Bauteilen tritt kein fehler mehr auf
   - Füllholz in Kniestockwänden wird gegen schrägen OG gestreckt
Version 1.0   23.12.2005   th@hsbCAD.de
   - fügt Baufritz-Wandkoppler zwischen zwei Elementen ein
   - benötigt 'BF-Koppler Slave'
   - die Eigenschaften der eingefügten Koppler können frei manipuliert werden



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	int nDebugMaster = false;
	//int nArMaster[] = {FALSE,TRUE};
	//PropInt nDebugMaster (10, nArMaster, T("Debug Master"));
	//String sArMode[] = {T("Slave") + " (A)",T("Master") + " (B)"};
	//PropString sMode(1, sArMode, T("Mode"));
	//int nMode = sArMode.find(sMode);
	PropDouble dMinSection(1, U(40), T("minimal Beam Section") + " (B)");	
	
	String sArVerAlign[] = {T("Bottom"),T("Side"),T("Top")};
	int arNVerAlign[] = {-1,0,1};
	PropString sVerAlign(2,sArVerAlign,T("Vertical alignment") +  " (A)",0);
	int nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];//

	PropDouble dAngle(0, 0, T("Rotation") + " (A)");	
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
		//showDialog();	
		//nMode = sArMode.find(sMode);
		/*if (nMode == 0){
			_Beam.append(getBeam(T("Select first beam")));
			Element elBm;
			elBm = _Beam[0].element();
			if (!elBm.bIsValid())
				_Element.append(getElement(T("Beam is not assigned to an element.") + " " + T("Select referenced element.")));
			
			_Beam.append(getBeam(T("Select second beam")));
			String sMsg = 	T("select insertion point");
			if (nVerAlign == -1)//bottom
				sMsg = 	T("select insertion point at bottom side of first beam"); 
			if (nVerAlign == 1)// top
				sMsg = 	T("select insertion point at top side of first beam"); 
			_Pt0 = getPoint(sMsg) - _ZW * nVerAlign * 0.5 * _Beam[0].dD(_ZW);
		}
		else{*/
			PrEntity ssE("\n" + T("Select 2 elements"),ElementWallSF());
			Entity ents[0];
			while (ssE.go() && _Element.length() < 2){
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++)
					_Element.append((Element)ents[i]);
				if(_Element.length() == 2)
					break; 
			}
		//}
		return;
	}




// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(252);


// declare standards
	Element el[0];
	/* slave mode
	if (nMode == 0){
		for (int i = 0; i < _Beam.length(); i++){
			if (i > _Element.length()-1){ //do only if referenced element is not given by selection
				Element elBm = _Beam[i].element();
				if (el.find(elBm) < 0)
					el.append(elBm);
			}
			else // append the selected element
				el.append(_Element[i]);
		}
	}
	else*/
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

// check for installation wall type
	int bIsInsta = FALSE;
	if (sCode0 == "L")
		bIsInsta = TRUE;
		
// elements average midpoint
	Point3d ptOL[] = el[0].plOutlineWall().vertexPoints(TRUE);
	Point3d ptMid;
	ptMid.setToAverage(ptOL);
	ptMid.vis(2);
	
// approx location of pt0 for master mode
	//if (nMode)
	Point3d ptRefMid = ptOrg[0] - 0.5 * vz[0] * el[0].dBeamWidth();
	ptRefMid.vis(1);
	_Pt0 = Line(ptRefMid,vx[0]).intersect(Plane(ptOrg[1], vz[1]),0);	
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
	//lstPropString.append(sArMode[0]);	//1	Mode
	lstPropString.append(sVerAlign);		//1	Vertical alignment		
	lstPropString.append(sArType[0]);	//2	Type
		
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
		if (!bmC0[i].vecX().isParallelTo(vyC) && 
			 !bmC0[i].vecX().isParallelTo(vxC) &&
			 !bmC0[i].vecX().isParallelTo(vzC)){
			bmS = bmC0[i];
			bmS.ptCen().vis(3);
			break;// assume that there is only one sloped beam
		}

	// sloped and interior connection
	if (bmS.bIsValid() && nCType == 5){
		int bCloneTSL = false;
		lstBeams.setLength(0);
		lstPoints.setLength(0);	
		lstPropString[1] = sArVerAlign[1];// vertical allignment is always top
				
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
					bm.stretchDynamicTo(bmS);//23.01.2006 th bmTop0); 	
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
					lstPropString[2] = sArType[0];	
				else
					lstPropString[2] = sArType[1];
				tsl.dbCreate("BF-Koppler Slave", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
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
				lstPropString[2] = sArType[0];	
			else
				lstPropString[2] = sArType[1];				
			lstBeams.append(bmH0[nBm]);
			
			if (bmH1.length() < 1)
				continue;
			lstBeams.append(bmH1[0]);
			lstPoints.append(ptIns);
			
			bmH0[k].ptCen().vis(nBm);
			if (k==0)
				lstPropString[1] = sArVerAlign[0];	
			else if (k==1)
				lstPropString[1] = sArVerAlign[2];	

			if (!nDebugMaster){				
				tsl.dbCreate("BF-Koppler Slave", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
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
		lstPropString[1] = sArVerAlign[1];// vertical allignment is always top on PK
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
					lstPropString[2] = sArType[0];	
				else
					lstPropString[2] = sArType[1];				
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
				lstPropString[2] = sArType[0];	
			else
				lstPropString[2] = sArType[1];		
		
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
			tsl.dbCreate("BF-Koppler Slave", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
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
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
*^%&4MV4ZHD__V0``
`



#End
