#Version 7
#BeginDescription
Version 1.7   24.01.2006   th@hsbCAD.de
   - Fuge für AW Außenecken hinzugefügt
Version 1.6   24.01.2006   th@hsbCAD.de
   - Fuge für AW Innenecken entfernt
Version 1.5   24.01.2006   th@hsbCAD.de
   - bugFix AW Innenecke
Version 1.4   24.01.2006   th@hsbCAD.de
   - bugFix Frästiefe AW
Version 1.3   24.01.2006   th@hsbCAD.de
   - es werden nur Ausblattungen mit einer Verschneidungstiefe > 1mm ausgeführt
Version 1.2   23.01.2006   th@hsbCAD.de
   - bugFix
Version 1.1   23.01.2006   th@hsbCAD.de
   - Spalt zwischen Koppler und Balken bei Innenwänden = 0
Version 1.0   23.12.2005   th@hsbCAD.de
   - erzeugt einen Baufritz Wandkoppler zwischen zwei Bauteilen
   - Einfügung erfolgt in der Regel über 'BF-Koppler Master', kann in Sonderfällen
     jedoch auch manuell erfolgen
   - zusätzlich relevante Bauteile werden automatisch erkannt (Bauteile müssen dem
     jeweiligen Element zugehörig sein)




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
	
	int nDebugMaster = false;
	/*int nArMaster[] = {FALSE,TRUE};
	PropInt nDebugMaster (10, nArMaster, T("Debug Master"));
	String sArMode[] = {T("Slave")  + " (A)",T("Master") + " (B)"};
	PropString sMode(3, sArMode, T("Mode"));
	int nMode = sArMode.find(sMode);*/

	String sArType[] = {T("Single"),T("Double")};
	PropString sType(2, sArType, T("Type"));
	int nType = sArType.find(sType);

	String sArVerAlign[] = {T("Bottom"),T("Side"),T("Top")};
	int arNVerAlign[] = {-1,0,1};
	PropString sVerAlign(1,sArVerAlign,T("Vertical alignment"),0);
	int nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];//
	
	PropDouble dAngle(0, 0, T("Rotation"));	
	PropDouble dBcOffset(1, 0, T("Height BeamCut (0=complete)"));		
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,252,T("Color"));

	double dLength, dHeight, dWidth, dGapBeam,dGapSideBeam , dGapSaw, dDrDepth, dDrDiam ;
	dLength = U(120);// length of connector
	dHeight = U(35);//height of
	dWidth = U(30);// width of
	dGapBeam = U(2);//additional gap between connector and beam0
	dGapSideBeam = U(10);//additional gap between connector and beam0
	dGapSaw = U(5);//gap of saw arround connector
	dDrDepth = U(35); // depth of drill starting from connector side
	dDrDiam = U(5);
	
	setExecutionLoops(2);

// bOnInsert
	if(_bOnInsert){
		showDialog();	
		//nMode = sArMode.find(sMode);
		nVerAlign = arNVerAlign[sArVerAlign.find(sVerAlign,0)];
		//if (nMode == 0){
			_Beam.append(getBeam(T("Select first beam")));
			Element elBm;
			elBm = _Beam[0].element();
			if (!elBm.bIsValid())
				_Element.append(getElement(T("Beam is not assigned to an element.") + " " + T("Select referenced element.")));
			
			_Beam.append(getBeam(T("Select second beam")));
			
			//
			String sMsg = 	T("select insertion point");
			if (nVerAlign == -1)//bottom
				sMsg = 	T("select insertion point at bottom side of first beam"); 
			else if (nVerAlign == 1)// top
				sMsg = 	T("select insertion point at top side of first beam"); 
			_Pt0 = getPoint(sMsg) - _ZW * nVerAlign * 0.5 * dHeight;
		/*}
		else{
			PrEntity ssE("\n" + T("Select a set of elements"),Element());
			Entity ents[0];
			while (ssE.go() && _Element.length() < 2){
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++)
					_Element.append((Element)ents[i]);
			}
		}*/
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(252);

_Beam[0].ptCen().vis(4);

// declare standards
	Element el[0];
	// slave mode
	//if (nMode == 0){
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
	/*}
	else
		el = _Element;*/

	if (el.length() < 2) {
		reportMessage("\n" + T("Requires 2 elements!") + " " + T("Tool will be deleted."));	
		//eraseInstance();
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
		nCType = 0;
		nSwapSelection = TRUE;
		ptMidC.setToAverage(ptCom1);
	}
	else if(nNum0 == 2 && nNum1 == 1){
		nCType = 0;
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
			nCType = 6;
		}
	}
// unknown Connection
	else{// if((nNum0 == 0 && nNum1 == 1) || (nNum0 == 1 && nNum1 == 0)){	
		;//reportNotice("\n" + T("Unknown connection.") + " " + T("Please check wall intersection.") + "\n" +  T("Tool will be deleted."));
		//eraseInstance();
		//return;
	}
	
	ptMidC.vis(3);
			
// else if(nNum0 == 2 && vx[0].isPerpendicularTo(vx[1]) && nNum1 == 1) 
		//nCType = 0;	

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
		
// change gap to beam on interior wall connections
	if(!bIsAW[0] && !bIsAW[1])
		dGapBeam = 0;

// change gap to beam on ext wall connections if connection type 0(inter. corner)
	if(nCType==0 && nOnIcon == -1)
		dGapBeam = 0;
		
// transformation
	CoordSys csRot;
	csRot.setToRotation(dAngle, vy[0], _Pt0);
	vxC.transformBy(csRot);
	vyC.transformBy(csRot);
	vzC.transformBy(csRot);	
			
	vxC.vis(_Pt0,1);
	vyC.vis(_Pt0,3);
	vzC.vis(_Pt0,150);		


// the connector
	Body bdKoppler(_Pt0, vzC, vxC, vyC, dLength* (nType +1), dWidth, dHeight,0 ,-1 ,0 );
	

// collect all Beams from elements
	Beam bm0[] = el[0].beam();
	Beam bm1[] = el[1].beam();
	
// filter beams
	//DRILLS
	Body bdDrill(_Pt0 - vxC * 0.5 * dWidth, vxC, vyC, vzC, dWidth + 2 * dDrDepth, dDrDiam,dLength* (nType +1) ,0,0,0);	bdDrill.vis(3);
	Beam bmDrill[0], bmTmp[0];
	bm0.append(_Beam[0]);	
	bmTmp = bdDrill.filterGenBeamsIntersect(bm0);
	bmDrill = bdDrill.filterGenBeamsIntersect(bm1);

	bmDrill.append(bmTmp);	
	if(nDebugMaster)
		for (int i = 0; i < bmDrill.length() ; i++)	
			;//bmDrill[i].realBody().vis(2);	

	//MILLS
	double dMillGap;
	int nDir = nVerAlign;
	if (nVerAlign == 0){
		dMillGap = U(15);
		nDir = 1;
	}
	Point3d ptMill = _Pt0 - vyC * nDir * (0.5 * dHeight +  dMillGap + dGapSideBeam); 
	double dMillWidth = dLength* (nType +1) + 2 * dGapSideBeam;


	if (dBcOffset == 0)
		ptMill.setZ(_Beam[0].ptCen().Z() - nDir * 0.5 * _Beam[0].dD(vyC));
	else
		ptMill = ptMill - nDir * vyC * (dBcOffset - dGapSideBeam);
	Body bdMill(ptMill , vxC, vyC, vzC, dWidth, U(2000), dMillWidth * 1.1,-1,nDir ,0);bdMill.vis(11);
		
	ptMill.vis(3);
	BeamCut bc(ptMill , vxC, vyC, vzC, dWidth + dGapBeam, U(2000), dMillWidth  ,-1,nDir ,0);// 24.01.2006 th
	bc.cuttingBody().vis(1);		
	
	Beam bmMill[0];
	bmTmp = bdMill.filterGenBeamsIntersect(bm0);	
	bmMill= bdMill.filterGenBeamsIntersect(bm1);
	bmMill.append(bmTmp);	
	if(nDebugMaster)
		for (int i = 0; i < bmMill.length() ; i++)	
			bmMill[i].realBody().vis(3);

	//CUTS
	Point3d ptCut = _Pt0 - vxC * dWidth;// + vyC * nVerAlign * (0.5 * dHeight);	
	Body bdCut(ptCut  , vxC, vyC, vzC, dDrDepth, U(2000), U(1000) ,-1,nVerAlign,0);//bdCut.vis(30);	
	Beam bmCut[0];
	bmCut= bdCut.filterGenBeamsIntersect(bm0);
	bmCut= vyC.filterBeamsPerpendicular(bmCut);	
	//bmCut.append(_Beam[0]);
	_Beam.append(bmCut);

	/*if(nDebugMaster)
		for (int i = 0; i < bmCut.length() ; i++)	
				bmCut[i].realBody().vis(i);*/


// apply tooling
	// the drills
	Point3d ptDr0 =_Pt0 + vzC * (U(20) - 0.5 * (nType+1) * dLength) ; ptDr0.vis(3);
	Drill dr(ptDr0 - vxC * (dWidth + dDrDepth), ptDr0 + vxC * dDrDepth, dDrDiam /2);
	for (int i = 0; i <= nType; i++){
		for (int d = 0; d < 3;d++){	
			dr.addMeToGenBeamsIntersect(bmDrill);
			bdKoppler.addTool(dr);		
			dr.transformBy(vzC * U(40));
		}//next d
		//dp.draw(bdKoppler);
	}
	
	// the beamcut
	for (int i = 0; i < bmMill.length(); i++)
	{
		if (_Beam.find(bmMill[i])<0)
			_Beam.append(bmMill[i]);
		Point3d ptExtrBm[] = bmMill[i].realBody().extremeVertices(vxC);
		if (ptExtrBm.length()<1)
			continue;
		double dDist1 = vxC.dotProduct(ptExtrBm[0]-ptMill);
		double dDist2 = vxC.dotProduct(ptExtrBm[1]-ptMill);
		if (dDist1 < U(-1) || dDist1 < U(-1))
		{
			ptExtrBm[0].vis(i);
			ptExtrBm[1].vis(i);	
			bmMill[i].addTool(bc);
			//bmMill[i].realBody().vis(i);
			//reportNotice("\nmilling " + i + " of " + bmMill.length());
		}
	}
	//	bc.addMeToGenBeamsIntersect(bmMill);	
	
	// the cut
	ptCut = _Pt0 - vxC * (dWidth + dGapBeam);
	// add cuts only for angle!= 90°
	if (abs(dAngle)!= 90 && abs(dAngle)!= 270){
		Cut ct(ptCut, vxC);
		for (int i = 0; i < bmCut.length(); i++){
			bmCut[i].addTool(ct,_kStretchOnToolChange);
			bmCut[i].realBody().vis(i);
		}
	}	
	

// SHEET TOOLINGS (do only for exterior/exterior
	if (bIsAW[0] == TRUE && bIsAW[1] == TRUE){
	// collect ppGlobals
		Element elToUse = el[1];
		Vector3d vzToUse = vz[1];
		Sheet shGlobal[0];
	
		PlaneProfile ppGlobal[5];
		for (int i = 1 ; i < 6; i++){	
			Sheet shZn[0];
			shZn = elToUse.sheet(nOnIcon * i);
			_Sheet.append(shZn);
			for(int s = 0; s < shZn.length(); s++){
				// only add sheets of ez
				ElemZone ez = elToUse.zone(nOnIcon * i);
				if (shZn[s].material() == ez.material()){
					PlaneProfile ppSh = shZn[s].profShape();	
					ppSh.shrink(-U(5));
					if (ppGlobal[i-1].area() < U(100))
						ppGlobal[i-1]= ppSh;
					else
						ppGlobal[i-1].unionWith(ppSh);
				}
			}// next s
			ppGlobal[i-1].shrink(U(5));		
			//ppGlobal[i-1].vis(i);
		}// next i	
		
		// get biggest ring
		PLine plGlobal[0], plZone[5];
		for (int z = 0 ; z < 5; z++){	
			plGlobal = ppGlobal[z].allRings();
			for(int i = 0; i < plGlobal.length(); i++)
				if (plGlobal[i].area() > plZone[z].area())
					plZone[z] = plGlobal[i];
			if (plZone[z].area() < U(1))
				plZone[z] = elToUse.plEnvelope(elToUse.zone(z+nOnIcon).ptOrg());	
		}

	// the planeprofile
		double dBcHeight = U(1000);
		PLine pl(vxC);
		pl.addVertex(_Pt0 - vzC * (0.5 * dLength * (nType +1) + dGapSaw ) - vyC * (dBcHeight + dGapSaw ));
		pl.addVertex(_Pt0 - vzC * (0.5 * dLength * (nType +1) + dGapSaw ) + vyC * (dBcHeight + dGapSaw ));	
		pl.addVertex(_Pt0 + vzC * (0.5 * dLength * (nType +1) + dGapSaw ) + vyC * (dBcHeight  + dGapSaw ));		
		pl.addVertex(_Pt0 + vzC * (0.5 * dLength * (nType +1) + dGapSaw ) - vyC * (dBcHeight + dGapSaw ));
		pl.close();
		pl.transformBy(vyC * nDir * (dBcHeight - 0.5 * dHeight));
		pl.vis(3);
	
	// declare predefines for tsl function 'calculate valid tooling area'
		int nAllToolingIndex[] = {1,1,1,1,1};// element tooling index for zone
		int nOShoot[] = {_kOverShoot,_kOverShoot,_kOverShoot,_kOverShoot,_kOverShoot};// element overshoot for zone	
		int bAddTool[5];// flag if tool needs to be generated
		for (int z = 0 ; z < 5; z++){
			int nZn = (z+1) * nOnIcon;
			double dMyDist = vxC.dotProduct(_Pt0 - el[1].zone(nZn).ptOrg());
			// add tool only for intersecting zones and if zone exists
			if (dMyDist >= - U(0.01) && el[1].zone(nZn).dH() > 0)
				bAddTool[z] = TRUE;
			else
				bAddTool[z] = FALSE;		
		}
	
	
	// calculate valid tooling area
		for (int z = 0 ; z < 5; z++){
			PLine plMill = pl;
			int nZn = (z+1) * nOnIcon;
			double dDepthZone = elToUse.zone(nZn).dH();
			if (dDepthZone > 0 && bAddTool[z]){
				PlaneProfile ppMill(plMill);
				ppMill.intersectWith(ppGlobal[z]);
				//ppMill.vis(z);	
			// get biggest ring	
				PLine plPPMill[0];
				plPPMill = ppMill.allRings();
				double dMillArea;
				for(int i = 0; i < plPPMill.length(); i++)
					if (plPPMill[i].area() > dMillArea){
						plMill= plPPMill[i];
						dMillArea = plMill.area();
					}
				//plMill.vis(z+3);
					
			// find starting segment
				Point3d ptMill[] = plMill.vertexPoints(FALSE);	
				LineSeg lsMill[0];
				int nStartSeg;// will be 0 if milling area is not intersecting
				for(int p = 0; p < ptMill.length()-1; p++){
					if (ppGlobal[z].pointInProfile(ptMill[p]) == _kPointOnRing &&
						 ppGlobal[z].pointInProfile((ptMill[p]+ptMill[p+1])/2) == _kPointInProfile)
					nStartSeg = p;	
				}
			
			// reset pline
				plMill = PLine();
		
			// Parameters used for peninsula elemtooling	
				int bMillAsPeninsula= false;
				double dPeninsulaOffset = 0;
		
			// loop over all points
				for(int p = 0; p < ptMill.length()-1; p++){
					int n,m;
					n = (p + nStartSeg) % (ptMill.length()-1);
					m = (p + nStartSeg + 1) % (ptMill.length()-1);
					ptMill[n].vis(z);
					int nOnRing0, nOnRing1;
					nOnRing0 = ppGlobal[z].pointInProfile(ptMill[n]);
					nOnRing1 = ppGlobal[z].pointInProfile(ptMill[m]);	
					
					if ((nOnRing0 == _kPointOnRing || nOnRing0 == _kPointInProfile) && nOnRing1 == _kPointInProfile){
						if (bMillAsPeninsula) {
							Vector3d vxMill = ptMill[m]-ptMill[n];
							vxMill.normalize();
							plMill.addVertex(	ptMill[n] + vxMill * dPeninsulaOffset);
						}
						else
							plMill.addVertex(	ptMill[n]);
						plMill.addVertex(	ptMill[m]);	
					}				
					else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointInProfile)
						plMill.addVertex(	ptMill[m]);	
					else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointOnRing )
						plMill.addVertex(	ptMill[m]);
				}
		
				plMill.setNormal(vzToUse * nOnIcon);
				plMill.vis(1);	
				vzToUse.vis(_Pt0, 1);
				//reportNotice("\nz:" + z + " nZn: " + nZn);
				ElemSaw elSaw(nZn, plMill, dDepthZone , nAllToolingIndex[z], _kRight, _kTurnAgainstCourse, nOShoot[z]);
				elSaw.setVacuum(TRUE);
				elToUse.addTool(elSaw);						
			}// end if zone depth
		}//next for

	// BeamCut Sheet
		BeamCut bcSh(_Pt0 , vxC, vyC, vzC, dWidth, dBcHeight, dLength * (nType +1)  + 2 * dGapSaw, -1,nDir, 0);
		bcSh.transformBy(-vyC * nDir * (0.5 * dHeight + dGapSaw));
		//bcSh.cuttingBody().vis(7);
		bcSh.addMeToGenBeamsIntersect(_Sheet);

	}//end if ext/ext

// Display
	Display dp(nColor);	
	dp.draw(bdKoppler);










#End
#BeginThumbnail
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
&!0`4`?_9
`




#End
