#Version 7
#BeginDescription
Version 1.20    10.02.2006    th@hsb-systems.de
   - 50mm tiefe Fräsung im Übergangsbereich von vertikalen Installationen ergänzt
Version 1.19    10.02.2006    th@hsb-systems.de
   - neuer Typ 'E2w + Tel.' verfügbar
   - bei waagerechten Installationen wird nun eine zusätzliche Bohrung unterhalb
     der eigentlichen Bohrung angebracht. (Einführhilfe)
Version 1.18    23.11.2004    th@hsb-systems.de
   - Fräshöhen und Bemassung für Ober/Dachgeschosse korrigiert
Version 1.17    22.11.2004    th@hsb-systems.de
   - Frässeite für vertikale Bearbeitungen gewechselt
   - bei Fräserbreiten ungleich 30mm wird die Fräskontur als
     geschlossene Kontur erzeugt
   - Vorgabewerte geändert
Version 1.16    16.11.2004    th@hsb-systems.de
   - Sperrflächen und Basisbohrung für 'Aussensteckdose' ergänzt
Version 1.15    15.11.2004    th@hsb-systems.de
   - Typ Aussensteckdose ergänzt
   - vertikale Fräslinien berücksichtigen Abstand zur Basislinie
Version 1.14    28.09.2004    th@hsb-systems.de
   - neue Eigenschaft 'Breite Fräsung'
   - Bohrungen werden immer mit einer Zugabe von 2mm ausgeführt
   - vertikale Fräsungen werden um den halben Durchmesser vom Installationsmittelpunkt verlängert
   - Frästiefe wird nur beim Verändern der Lage erneut berechnet, ansonsten haben die Eingabe des
     Benutzer Gültigkeit
   - Bei Verwendung einer Fräsbreite größer 30 und ungleich 50mm wird ein geschlossener Polygonzug 
     für die Ausfräsung erzeugt
Version 1.13    23.08.2004    th@hsb-systems.de
   neue Eigenschaft 'Tiefe der Bohrungen an Schwelle'
Version 1.12    23.08.2004    th@hsb-systems.de
   - Frästiefe als Eigenschaft
   - die Fräsungen werden nicht mehr als geschlossener Polygonzug, sonder als Punkt zu Punkt Fräsung ausgeführt
Version 1.11    23.08.2004    th@hsb-systems.de
   - 5. Polygonpunkt für Fräsungen auf Startpunkt gesetzt
Version 1.10    19.08.2004    th@hsb-systems.de
   - Polygonpunkte für Fräsungen geändert
Version 1.09    16.08.2004    th@hsb-systems.de
   - Sperrflächen in allen relevanten Zonen
Version 1.08    16.08.2004    th@hsb-systems.de
   - Index für Bohrungen ist als Eigenschaft verfügbar
Version 1.07    16.08.2004    th@hsb-systems.de
   - Sperrflächen über Fräsungen und Bohrungen ergänzt
   - Frässeite korrigiert
   - Antennenbohrung mit waagerechter Ausrichtung korrigiert
Version 1.06    10.08.2004    th@hsb-systems.de
   - Ausrichtung auf links und rechts beschränkt
Version 1.05    10.08.2004    th@hsb-systems.de
   - Schwellenbohrung nun auch bei Antennen und bei doppelten Fräsungen
   - zweite vertikale Fräsung auch bei Mehrfachinstallationen, wenn untere 
     Installation waagerecht orientiert ist
Version 1.04    06.08.2004    th@hsb-systems.de
   - anwendbar für beide Iconseiten (unterschiedliche Parameter)
   - Bearbeitungen der Zone 0 werden in der korrespondierenden Zone ( 1 oder 6) ausgeführt
Version 1.03    04.08.2004    th@hsb-systems.de
   - Höhenausgleich ergänzt
   - Antennen und Telefondosen werden mit Solidfüllung in der Planansucht gezeichnet
Version 1.02    04.08.2004    th@hsb-systems.de
   beta2
Version 1.01    03.08.2004    th@hsb-systems.de
   beta
Version 1.0    03.08.2004    th@hsb-systems.de
   initial version










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 20
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	//int nArNum[] = {0,1,2,3,4,5};
	//PropInt nNum(0,nArNum,T("number of boxes"),1);
	
	//String sArAlign[] = {T("vertical"), T("horizontal")};
	//PropString sAlign (0,sArAlign,"Alignment");
	
	String sArType[] = {"","E1", "E2s", "E3s", "E4s", "E5s", "E2w", "E3w", "E4w", "E5w", "E2w + Tel.", "E2w + Ant./Tel.", "E3w Ant./Tel.", "E4w + Ant./Tel.", "E5w + Ant./Tel.", T("Light outlet"), T("Outlet outside")};

	int nNumDrills[] = {0,1,2,3,4,5,2,3,4,5,2,2,3,4,5,1,1};
	String sArHorSide[] = { T("Left"),  T("Right")};
	//"Steckdose","Ausschalter","Serienschalter","Wechselschalter",
		//"Kreuzschalter","Taster","Telefon","Antenne","Leuchte allgemein",
		//"Raumthermostat","Jalousiemotor-Schalter","Jalousie-Motor",
		//"Ausschalter beleuchtet","Dimmer","Taster beleuchet"};
	PropString sType1 (1,sArType,T("Installation") + " 1");
	PropDouble dHeight1 (1,0,T("Height") + " 1");
	PropString sHorSide1 (6,sArHorSide,T("Horizontal Alignment") + " 1");

	PropString sType2 (2,sArType,T("Installation") + " 2");
	PropDouble dHeight2 (2,0,T("Height") + " 2");
	PropString sHorSide2 (7,sArHorSide,T("Horizontal Alignment") + " 2");

	PropString sType3 (3,sArType,T("Installation") + " 3");
	PropDouble dHeight3 (3,0,T("Height") + " 3");
	PropString sHorSide3 (8,sArHorSide,T("Horizontal Alignment") + " 3");

	PropString sType4 (4,sArType,T("Installation") + " 4");
	PropDouble dHeight4 (4,0,T("Height") + " 4");
	PropString sHorSide4 (9,sArHorSide,T("Horizontal Alignment") + " 4");

	PropString sType5 (5,sArType,T("Installation") + " 5");
	PropDouble dHeight5 (5,0,T("Height") + " 5");
	PropString sHorSide5 (10,sArHorSide,T("Horizontal Alignment") + " 5");
	

	PropDouble dTxtHeight (10,U(50),T("Textheight"));
	PropDouble dHeightOffset (11,U(30),T("Height Offset"));
	PropInt nNumBaslineDrills(0,2,T("Number baseHeight drills"));
	PropDouble dOffsetBaselineDrill(12,U(77),T("Offset baseline"));
	PropDouble dDepthDrillInside (13,U(28),T("Depth of base drills"));
	PropDouble dMillDepth(14,U(30),T("Depth of milling"));
	PropDouble dMillWidth(15,U(40),T("Width of milling"));

	PropDouble dDiamOutsideOutlet(16,U(40),T("Diameter Outside Outlet"));
	//new release: dOffsetBaselineDrill.setDescription(T("offset from baseline to center of base drill"));
	
	String sAllTypes[] = {sType1, sType2, sType3, sType4, sType5};
	double dAllHeights[] = {dHeight1  , dHeight2  , dHeight3  , dHeight4  , dHeight5 };
	String sAllHorSides[] = {sHorSide1, sHorSide2, sHorSide3, sHorSide4, sHorSide5};

	//String sArMillSide[] = {T("Both"), T("Bottom"), T("Top"), T("None")};
	//PropString sMillSide(11,sArMillSide,"Milling",1);
	
	String sArDim[] = {"BEM10","BEM15","BEM20","BEM25","BEM33","BEM50"};
	PropString sDim(12,sArDim,T("Dimstyle"),3);
	//PropString sExtraText(13,"",T("Extratext"));
	
	//String sArTextAlign[] = {T("Left"),T("Middle"),T("Right")};
	//PropString sTextAlign(9,sArTextAlign,T("Textalignment"),2);

	String sArNY[] = {T("No"), T("Yes")};


	String sArInteriorWalls[] = {"I", "K"};
	double dAxis = U(71);// axis offset between two installations
	double dPlanScale = 0.4;

	PropInt nToolingIndexDr(1, 1, T("Toolingindex") + " " + T("Drills"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		CoordSys cs = _Element[0].coordSys();
		Element el = _Element[0];
		_Pt0 = getPoint(T("Select insertion point"));
		_Pt0.setZ(cs.ptOrg().Z());

	// grip for refdim
		_PtG.append(getPoint(T("Select reference for dimension")));

	// check if interior wall
		int nIsInteriorWall;
		for (int i = 0; i < sArInteriorWalls.length(); i++)	
			if (_Element[0].code() == sArInteriorWalls[i])
				nIsInteriorWall = TRUE;

	// check icon side
		int nSide = 1; // assuming iconside
		if (cs.vecZ().dotProduct(_Pt0 - cs.ptOrg()) < 0) 
			nSide = -1;

		if (nSide == -1 && !nIsInteriorWall) dMillDepth.set(U(30));

	// find zones
		dDepthDrillInside.set(el.zone(0).dH() + U(2));
		int nZn, nZnInside;
		double dDepthDrill;
		for (int i = 1; i < 6; i++){
		// find max inner zone
			if(el.zone(i).dH() > 0){ 
				nZnInside = i;
				dDepthDrillInside.set(dDepthDrillInside + el.zone(nZnInside).dH()); 
			}
		// find max installationside zone
			if(el.zone(i * nSide).dH() > 0){
				nZn = i * nSide;
				dDepthDrill = dDepthDrill  + el.zone(nZn).dH() + U(2); 
			}
		}// next i


	showDialog();
	// installation grips
		_PtG.append(_Pt0 + cs.vecY() * dHeight1);
		_PtG.append(_Pt0 + cs.vecY() * dHeight2);
		_PtG.append(_Pt0 + cs.vecY() * dHeight3);
		_PtG.append(_Pt0 + cs.vecY() * dHeight4);
		_PtG.append(_Pt0 + cs.vecY() * dHeight5);

	// grip for planview text and symbol
		_PtG.append(_Pt0 + cs.vecZ() * nSide * U(200));

	// move refdim grip to height of fisrt installation
		_PtG[0].setZ(_PtG[1].Z());



	}




// declare standards,
	if (_Element.length() <=0) return;

	Element el; 
	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	el = _Element[0];
	cs = _Element[0].coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	double dElemD = el.dPosZOutlineFront() - el.dPosZOutlineBack();


// get some ints from the string props
	int nType[0];
	for (int i = 0; i < sAllTypes.length(); i++)
		for (int j = 0; j < sArType.length(); j++)
			if (sAllTypes[i] == sArType[j])
				nType.append(j);

	int nHorSide[0];
	Vector3d vXX[0];
	for (int i = 0; i < sAllTypes.length(); i++)
			if (sAllHorSides[i] == sArHorSide[0]){
				nHorSide.append(-1);
				vXX.append(- vx);
			}
			else{
				nHorSide.append(1);
				vXX.append(vx);
			}


//	int nMillSide;
//	for (int i = 0; i < sArMillSide.length(); i++)
//		if (sArMillSide[i] == sMillSide)
//			nMillSide = i;

	int nIsInteriorWall;
	for (int i = 0; i < sArInteriorWalls.length(); i++)	
		if (el.code() == sArInteriorWalls[i])
			nIsInteriorWall = TRUE;
				


// find side of installation
	PLine plOL = el.plOutlineWall();
	_Pt0 = plOL.closestPointTo(_Pt0);
	int nSide = 1; // assuming iconside
	if (vz.dotProduct(_Pt0 - p0) < 0) 
		nSide = -1;
	_Pt0.vis(nSide);
	Vector3d vzE = -nSide * vz;


// reset dDepthDrillInside if insertion point has been moved
	if (_kNameLastChangedProp == "_Pt0") dDepthDrillInside.set(el.zone(0).dH() + U(2));

// find zones
	int nZn, nZnInside;
	double dDepthDrill;
	for (int i = 1; i < 6; i++){
		// find max inner zone
			if(el.zone(i).dH() > 0){ 
				nZnInside = i;
				
				if (_kNameLastChangedProp == "_Pt0"){
					reportMessage("\n" + scriptName() + ": " + el.number() + " " + T("Insertion point has been moved") + ". " + T("Depth of base drills") + " " + T("will be changed") + ".");
					dDepthDrillInside.set(dDepthDrillInside + el.zone(nZnInside).dH()); 
				}
			}
		// find max installationside zone
			if(el.zone(i * nSide).dH() > 0){
				nZn = i * nSide;
				dDepthDrill = dDepthDrill  + el.zone(nZn).dH() + U(2); 
			}
	}// next i
	int nZn0 = nSide;


// bring all grips to plane of pt0
	for(int i = 0; i < _PtG.length()-1; i++)
		_PtG[i] = _PtG[i] - vz * vz.dotProduct( _PtG[i] - _Pt0);
	_PtG[6] = _PtG[6] - vy * vy.dotProduct( _PtG[6] - _Pt0);

	
// declare installation points
	Point3d pX[0];
	for (int i = 0; i < sAllTypes.length(); i++)
		if( nType[i] != 0)
			pX.append(_Pt0 + vy * dAllHeights[i]);

// set display
	Display dpDim(6);
	dpDim.elemZone(el,0,'D');
	

	dpDim.dimStyle(sDim);
	dpDim.textHeight(dTxtHeight);

	// draw dim
		DimLine dl0 (_PtG[0], vx,  vy);
		Dim dim0 (dl0,"<>","<>",_kDimDelta);
		dim0.append(_PtG[0]);
		Point3d pPt0Dim = _Pt0;
		pPt0Dim.setZ(_PtG[0].Z());
		dim0.append(pPt0Dim);
		dpDim.draw(dim0);

// set some values , vectors and booleans
	Point3d pInsert[0];
	Point3d pPlan[0];
			
	Vector3d vxDir[0];
	Vector3d vxPlanDir[0];
	double dInstWidth[0];
	double dPlanZOffset[0];

	double dVertOffset;
	double dMaxMillHeight;




	for (int i = 0; i < pX.length(); i++){
		Vector3d vAlignDir = vx;
		if 	(nType[i] > 0 && nType[i] < 6) {
			vxDir.append(vy);
			vxPlanDir.append(-vzE);
			pPlan.append(_PtG[6] - vzE * (i * dAxis * dPlanScale) );// + (nNumDrills[nType[i]] - 1) * dAxis * dPlanScale)) ;
			dPlanZOffset.append((nNumDrills[nType[i]]) * dAxis * dPlanScale);
			dInstWidth.append(0);
			if (nType[i] == 1) pInsert.append(pX[i]);
			else pInsert.append(pX[i] + vy * dAxis);
		}
		else{
			dPlanZOffset.append(dAxis * dPlanScale);
			dInstWidth.append((nNumDrills[nType[i]] -1) * dAxis);
			vxPlanDir.append(-vXX[i]);
			//if(nHorSide[i] == -1){
				pInsert.append(pX[i] + vXX[i] * (nNumDrills[nType[i]] - 1) * dAxis);
				vxDir.append(vXX[i] );			
				pPlan.append(_PtG[6] - i * vzE * dAxis * dPlanScale - vXX[i] * (nNumDrills[nType[i]] - 1) * dAxis * dPlanScale) ;
			//}		
			/*else if(nHorSide[i] == 0){
				pInsert.append(pX[i] - vx * (nNumDrills[nType[i]] - 1)/2 * dAxis);
				vxDir.append(vx );
				pPlan.append(_PtG[6] - i * vzE * dAxis * dPlanScale - vx * (nNumDrills[nType[i]] - 1)/2 * dAxis * dPlanScale) ;
			}	
			else if(nHorSide[i] == 1){
				pInsert.append(pX[i]);
				vxDir.append(vx );
				pPlan.append(_PtG[6] - i * vzE * dAxis * dPlanScale) ;
			}*/
		}
	}

	// set weinmann booleans
		int nDoDoubleMill;
		int nDoPhoneMill;
		int nDoDrill = TRUE;
		int nDoHorConnection[0];
		int nDoPhoneDrill;

		if(nType[0] > 9 && nType[0] < 15){
			nDoPhoneMill = TRUE;
			nDoPhoneDrill = TRUE;
		}
		if(nType[0] > 5 && nType[0] < 17 && nNumDrills[nType[0]] > 1)
		  	nDoDoubleMill = TRUE;		
		if (nSide == -1)
			nDoDrill = FALSE;

	// set max mill height
		for (int i = 0; i < pInsert.length(); i++) {
			pInsert[i].vis(i);
			pX[i].vis(i+3);
			if (dMaxMillHeight < pInsert[i].Z() - _Pt0.Z()) 
				dMaxMillHeight = pInsert[i].Z() - _Pt0.Z();		
		}
	

	PLine plPlanGuideLine;
	plPlanGuideLine.addVertex(_Pt0);


	ElemDrill elDr;
	ElemDrill elDr2;

	ElemNoNail elNoNailDr;

// loop over all installation points
	for (int i = 0; i < pX.length(); i++){
		
		
		
	
	// do weinmann drills at baseline for inner zone
		double dBaseDrillDiam = U(30);
		Point3d pBaseDrill = _Pt0 + vy * dOffsetBaselineDrill - vXX[0] * (nNumBaslineDrills -1)/2 * dBaseDrillDiam;
	

	
	// move baseline to interior side if inst on outside
			if (nSide == -1)
				pBaseDrill = pBaseDrill + vzE * dElemD;

		// create elemdrill at base
			// no nail for drill
				PLine plNoNailDr(vz);
				plNoNailDr.addVertex(pBaseDrill - (vx + vy) * dBaseDrillDiam/2);
				plNoNailDr.addVertex(pBaseDrill - (vx - vy) * dBaseDrillDiam/2);
				plNoNailDr.addVertex(pBaseDrill + (vx + vy) * dBaseDrillDiam/2);
				plNoNailDr.addVertex(pBaseDrill + (vx - vy) * dBaseDrillDiam/2);
				plNoNailDr.close();
				// loop over zones	
					ElemNoNail elNoNailDr(nZnInside,plNoNailDr);
					for (int k = abs(nZnInside); k > abs(nZn0); k--){
						elNoNailDr = ElemNoNail (k,plNoNailDr);
						for (int j = 0; j < nNumBaslineDrills ; j++){	
							el.addTool(elNoNailDr);
							elNoNailDr.transformBy(vXX[0] * dInstWidth[i] );
							el.addTool(elNoNailDr);
							elNoNailDr.transformBy(-vXX[0] * dInstWidth[i] );
							elNoNailDr.transformBy(vXX[0] * dBaseDrillDiam  );	
						}//next j
					}//next k

			// drills
				elDr = ElemDrill (nZnInside, pBaseDrill  , -vz, dDepthDrillInside  , dBaseDrillDiam,nToolingIndexDr);
				for (int j = 0; j < nNumBaslineDrills ; j++){	
					el.addTool(elDr);
					if (nDoDoubleMill || (nType[0] > 5 && nType[0] < 17)){
						elDr.transformBy(vXX[0] * dInstWidth[i] );	
						el.addTool(elDr);
						elDr.transformBy(-vXX[0] * dInstWidth[i] );
					}
					elDr.transformBy(vXX[0] * dBaseDrillDiam );
				}

		//installation with phone/antenna________________________________________________________________________________________________
			if (nDoPhoneMill){	
			// do drills
				pBaseDrill = _Pt0 + vy * dOffsetBaselineDrill;
				if (nSide == -1)
					pBaseDrill = pBaseDrill + vzE * dElemD;
				elDr = ElemDrill (nZnInside, pBaseDrill  , -vz, dDepthDrillInside  , dBaseDrillDiam,nToolingIndexDr);
				elDr.transformBy(vXX[0] * (U(150)+ dInstWidth[0]) );
				el.addTool(elDr);
				
				if (nType[0] != 10) // not E2W+Tel
				{
					elDr.transformBy(vXX[0] * (U(91)));
					el.addTool(elDr);
				}
				
			// noNail for phone drill
				// loop over zones of inside without zone 1 or-1
				for (int k = abs(nZnInside); k > abs(nZn0); k--){
					elNoNailDr = ElemNoNail (k,plNoNailDr);
					elNoNailDr.transformBy(vXX[0] * (U(150)+ dInstWidth[0] + (nNumBaslineDrills-1) * dBaseDrillDiam/2) );
					el.addTool(elNoNailDr);
					if (nType[0] != 10) // not E2W+Tel
					{					
						elNoNailDr.transformBy(vXX[0] * (U(91)));
						el.addTool(elNoNailDr);
					}
				}//next k
			}// EndIf nDoPhoneMill
		//END installation with phone/antenna


		// do weinmann drills________________________________________________________________________________________________
			if (nDoDrill) {
				vxDir[i].vis(pInsert[i],3);
				
				// createextra mounting mill on vertical installations
				if(nType[i] < 6 && nType[i]>0)
				{
					PLine plMontMill(vzE);
					plMontMill.addVertex(pInsert[i] - vx * 0.5 * dMillWidth);
					plMontMill.addVertex(pInsert[i] + vx * 0.5 * dMillWidth);
					plMontMill.addVertex(pInsert[i] + vx * 0.5 * dMillWidth- vy * nNumDrills[nType[i]] * dAxis);
					plMontMill.addVertex(pInsert[i] - vx * 0.5 * dMillWidth - vy * nNumDrills[nType[i]] * dAxis);
					plMontMill.close();
					ElemMill elMontMill(nZn0 , plMontMill, dMillDepth + U(20), 101 , _kRight * nSide, _kTurnAgainstCourse, _kNoOverShoot);
					el.addTool(elMontMill);
					plMontMill.vis(2);
				}
				
				
 			// do weinmann drills in zone 0
				elDr = ElemDrill (nZn0, pInsert[i] + vzE * dDepthDrill , vzE, U(50), U(80),nToolingIndexDr);
				for (int j = 0; j < nNumDrills[nType[i]]; j++){	
					el.addTool(elDr);	
					elDr.transformBy(-vxDir[i] * dAxis);
				}


			// do weinmann drills for outer zone
				if (nSide == 1){
					elDr2 = ElemDrill(nZn, pInsert[i] , vzE, dDepthDrill , U(68),nToolingIndexDr);
					for (int j = 0; j < nNumDrills[nType[i]]; j++){	
						el.addTool(elDr2);	
						elDr2.transformBy(-vxDir[i] * dAxis);
					}
				}

			// no nail for drill
				PLine plNoNailDr(vz);
				plNoNailDr.addVertex(pInsert[i] - (vx + vy) * dAxis/2);
				plNoNailDr.addVertex(pInsert[i] - (vx - vy) * dAxis/2);
				plNoNailDr.addVertex(pInsert[i] + (vx + vy) * dAxis/2);
				plNoNailDr.addVertex(pInsert[i] + (vx - vy) * dAxis/2);
				plNoNailDr.close();

				for (int k = abs(nZn); k > abs(nZn0); k--){
					elNoNailDr= ElemNoNail(k * nSide, plNoNailDr);
					for (int j = 0; j < nNumDrills[nType[i]]; j++){
						el.addTool(elNoNailDr);	
						elNoNailDr.transformBy(-vxDir[i] * dAxis);					
					}// next j
				}//next k

			}
			
		// do weinmann phone drills in zone 0_________________________________________________________________________________
			if (nDoPhoneDrill && i == 0){
			// no nail for drill
				PLine plNoNailDr(vz);
				plNoNailDr.addVertex(pInsert[i] - (vx + vy) * dAxis/2);
				plNoNailDr.addVertex(pInsert[i] - (vx - vy) * dAxis/2);
				plNoNailDr.addVertex(pInsert[i] + (vx + vy) * dAxis/2);
				plNoNailDr.addVertex(pInsert[i] + (vx - vy) * dAxis/2);
				plNoNailDr.close();

			// loop over zones	
				for (int k = abs(nZn); k > abs(nZn0); k--){
					elNoNailDr= ElemNoNail(k * nSide, plNoNailDr);
					elNoNailDr.transformBy(vXX[0] * ( U(150)));
					el.addTool(elNoNailDr);
				
					if (nType[0] != 10) // not E2W+Tel
					{
						elNoNailDr.transformBy(vXX[0] * (U(91)));
						el.addTool(elNoNailDr);		
					}		
				}//next k

				elDr = ElemDrill (nZn0, pInsert[0] + vzE * dDepthDrill , vzE, U(50), U(80),nToolingIndexDr);
				elDr2 = ElemDrill(nZn, pInsert[0] , vzE, dDepthDrill , U(68),nToolingIndexDr);
				elDr.transformBy(vXX[0] * ( U(150)));//dInstWidth[0] +
				elDr2.transformBy(vXX[0] * ( U(150)));//dInstWidth[0] +
				el.addTool(elDr);
				el.addTool(elDr2);
				
				if (nType[0] != 10) // not E2W+Tel
				{
					elDr.transformBy(vXX[0] * (U(91)));
					elDr2.transformBy(vXX[0] * (U(91)));
					el.addTool(elDr);
					el.addTool(elDr2);
				}
			}


		// GRAPHICS	----------------------------------------------------------------------------------------------------------
		// draw guideline and height in element view
			int nTextAlign = 1;
			if (vXX[i].dotProduct(_PtG[i+1] - pX[pX.length() -1]) < 0) nTextAlign = -1;
			PLine plGuideLine(vz);
			plGuideLine.addVertex(pX[i]);
			plGuideLine.addVertex(_PtG[i+1] );	
			plGuideLine.addVertex(_PtG[i+1] + vXX[i] * dTxtHeight * 3);
			dpDim.draw(plGuideLine);	
			dpDim.draw(dAllHeights[i]- dHeightOffset, _PtG[i+1] + nTextAlign  * vXX[i] * U(15) + vy * U(15), vx, vy, nTextAlign ,1);

		// draw height plan view		
			plPlanGuideLine.addVertex(_PtG[6] - vzE * (i *  dAxis * dPlanScale + dVertOffset));// + dPlanZOffset[i]));
			dpDim.draw(plPlanGuideLine);
			int nTxtSide = -nHorSide[i];
			pPlan[i] = pPlan[i] - dVertOffset * vzE  ;
			dpDim.draw(dAllHeights[i] - dHeightOffset, pPlan[i]+  (vXX[i] + vzE) * dAxis * dPlanScale , nSide * vx, vzE, nSide * nHorSide[i], 0);
			pPlan[i].vis(i);
			PLine pl0;
			pl0.createCircle(pPlan[i] + vXX[i] * dInstWidth[i], vy, U(34) * dPlanScale );//
			for (int j = 0; j < nNumDrills[nType[i]]; j++){
				dpDim.draw(pl0);
				pl0.transformBy(vxPlanDir[i]  * dAxis * dPlanScale );	

			}

		// draw phone and antenna
			if (nDoPhoneMill && i == 0){
				if (nHorSide[0] == -1)
					pl0.transformBy(-vxPlanDir[0]  * ((nNumDrills[nType[0]] +1)* dAxis + U(150)) * dPlanScale );
				else
					pl0.transformBy(vxPlanDir[0]  * U(150) * dPlanScale );	
				PlaneProfile pp0(pl0);
				dpDim.draw(pp0,_kDrawFilled);
				if (nType[0] != 10) // not E2W+Tel
					{
					pp0.transformBy(vxPlanDir[0]  * U(91) * dPlanScale );			
					dpDim.draw(pp0,_kDrawFilled);
					}
			}

		// add vertical offset to planpoint
			dVertOffset = dVertOffset + dPlanZOffset[i];

		// END GRAPHICS	----------------------------------------------------------------------------------------------------------


		// do horizontal connection mill if desired
			if ((!nDoDoubleMill && (nType[i] > 5 && nType[i] < 15) ||
					i > 0 && (nType[i] > 5 && nType[i] < 15)) ){
				double dMillWidth = U(30);
				int nToolIndex = 101;
				PLine plNoNailHor(vz);
				plNoNailHor.addVertex( pX[i]  + vy  * dMillWidth /2);
				plNoNailHor.addVertex( pX[i] + vy  * dMillWidth /2 + vXX[i]  * (dInstWidth[i] + dMillWidth) );
				PLine plMillHor = plNoNailHor;
				plNoNailHor.addVertex( pX[i] - vy  * dMillWidth /2 + vXX[i] * (dInstWidth[i] + dMillWidth) );
				plNoNailHor.addVertex( pX[i] - vy  * dMillWidth /2);
				plNoNailHor.addVertex( pX[i] + vy  * (dMillWidth /2));
				
				// if milling width extends standard make closed polygon of it
				if (dMillWidth > U(30) && dMillWidth != U(50))
					plMillHor = plNoNailHor;


				ElemMill elMillHor(abs(nZn0) , plMillHor, dMillDepth + U(20), nToolIndex , _kRight * nSide, _kTurnAgainstCourse, _kNoOverShoot);
				el.addTool(elMillHor);

			// loop over zones	
				for (int k = abs(nZn); k > abs(nZn0); k--){
					ElemNoNail elNoNail(k * nSide,plNoNailHor);	
					el.addTool(elNoNail);			
				}//next k
			}
		
	}// end loop over pX_________________________________________________________________________________________________________


	// do vertical weinmann mill
		/*double dMillWidth = U(50);
		int nToolIndex = 115;
		if (pX.length() == 1 && (nType[0] > 5 && nType[0] < 14) ){
			dMillWidth = U(30);
			nToolIndex = 101;
		}*/
		int nToolIndex = 5;
		if (dMillWidth <= 30) nToolIndex = 1;

	
		Point3d pMillVer;
		pMillVer = _Pt0;
		//if (nHorSide[0] == 0) pMillVer = pMillVer - vx * 0.5 * dInstWidth[0];
		//else if (nHorSide[0] == -1) pMillVer = pMillVer - vx  * dInstWidth[0];

		Point3d ptExtraDrill = pMillVer  + vy * (dMaxMillHeight -  U(45));
		// relocate to zone
		ptExtraDrill = ptExtraDrill - vzE * vzE.dotProduct(ptExtraDrill - el.zone(nZn0).ptOrg() );
		ptExtraDrill.vis(3);
		
		PLine plNoNailMill(vz);
		plNoNailMill.addVertex(pMillVer  - vx * dMillWidth /2);
		plNoNailMill.addVertex(pMillVer  - vx * dMillWidth /2 + vy * (dMaxMillHeight));
		plNoNailMill.addVertex(pMillVer  + vx * dMillWidth /2 + vy * dMaxMillHeight);
		plNoNailMill.addVertex(pMillVer  + vx * dMillWidth /2);
		plNoNailMill.addVertex(pMillVer  - vx * (dMillWidth /2));	

		PLine plMill(vzE);
		plMill.addVertex(pMillVer  - vx * dMillWidth /2 + vy * dHeightOffset);
		plMill.addVertex(pMillVer  - vx * dMillWidth /2 + vy * (dMaxMillHeight + U(34)));

		// if milling width extends standard make closed polygon of it
			if (dMillWidth > U(30)){//TH/Sten: Änderung 22.11.03  && dMillWidth != U(50)){
				plMill.addVertex(pMillVer  + vx * dMillWidth /2 + vy * (dMaxMillHeight + U(34)));
				plMill.addVertex(pMillVer  + vx * dMillWidth /2 + vy * dHeightOffset);
				plMill.addVertex(pMillVer  - vx * (dMillWidth /2) + vy * dHeightOffset);	
			}
			
			//plMill.vis(1);
		
		ElemMill elMill(abs(nZn0) , plMill, dMillDepth, nToolIndex , _kLeft * nSide, _kTurnAgainstCourse, _kNoOverShoot);
		el.addTool(elMill);
		ElemDrill elDrExtra(nZn0, ptExtraDrill, vzE, U(50) ,U(68) ,nToolingIndexDr);
		if (nType[0] > 5 && nType[0] < 15)// add only for horiz.
			el.addTool(elDrExtra);
		
		if (nDoDoubleMill && pX.length() == 1){

			elDrExtra.transformBy(vxDir[0] * dInstWidth[0] );
			el.addTool(elDrExtra);
			
			elMill.transformBy(vxDir[0] * dInstWidth[0] );
			el.addTool(elMill);
		}

		// noNail Areas for all zones without 1 or -1	
			for (int k = abs(nZn); k > abs(nZn0); k--){
				ElemNoNail elNoNail(k * nSide,plNoNailMill);	
				el.addTool(elNoNail);
				if (nDoDoubleMill && pX.length() == 1){
					elNoNail.transformBy(vXX[0] * dInstWidth[0] );
					el.addTool(elNoNail);
				}			
			}//next k




	// tooling for horizontal installations+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
		if(nType[0] > 5 && nType[0] < 15){
			PLine plMill2(vzE);
			PLine plNoNailMill2(vz);

			plMill2.addVertex(pMillVer  - vx * dMillWidth /2 + vy * dHeightOffset);
			plMill2.addVertex(pMillVer  - vx * dMillWidth /2 + vy * dAllHeights[0]);	

			plNoNailMill2.addVertex(pMillVer  - vx * dMillWidth /2);
			plNoNailMill2.addVertex(pMillVer  - vx * dMillWidth /2 + vy * dAllHeights[0]);	
			plNoNailMill2.addVertex(pMillVer  + vx * dMillWidth /2 + vy * dAllHeights[0]);
			plNoNailMill2.addVertex(pMillVer  + vx * dMillWidth /2);
			plNoNailMill2.addVertex(pMillVer  - vx * (dMillWidth /2));	

			// if milling width extends standard make closed polygon of it
				if (dMillWidth > U(30)){//TH/Sten: Änderung 22.11.03  && dMillWidth != U(50))
					//plMill2 = plNoNailMill2;
					plMill2.addVertex(pMillVer  + vx * dMillWidth /2 + vy * dAllHeights[0]);
					plMill2.addVertex(pMillVer  + vx * dMillWidth /2 + vy * dHeightOffset);	
					plMill2.addVertex(pMillVer  - vx * (dMillWidth /2)+ vy * dHeightOffset);	
				}

			ElemMill elMill2(nZn0 , plMill2, dMillDepth, nToolIndex , _kRight * nSide, _kTurnAgainstCourse, _kNoOverShoot);
			elMill2.transformBy(vXX[0] * dInstWidth[0] );
//			el.addTool(elMill2);

		// noNail Areas for all zones without 1 or -1	
			for (int k = abs(nZn); k > abs(nZn0); k--){
				ElemNoNail elNoNail(k * nSide,plNoNailMill2);
				elNoNail.transformBy(vXX[0] * dInstWidth[0] );
				el.addTool(elNoNail);			
			}//next k

			if (nDoPhoneMill){
				ElemMill elMillPhone(abs(nZn0) , plMill2, dMillDepth, nToolIndex , _kLeft * nSide, _kTurnAgainstCourse, _kNoOverShoot);
				elMillPhone.transformBy( vXX[0] * (dInstWidth[0] + U(150)));
				el.addTool(elMillPhone);
				
				elDrExtra.transformBy( vXX[0] * U(150));
				el.addTool(elDrExtra);				
				
				if (nType[0] != 10) // not E2W+Tel
				{
					elMillPhone.transformBy( vXX[0] * U(91));
					el.addTool(elMillPhone);
					elDrExtra.transformBy( vXX[0] * U(91));
					el.addTool(elDrExtra);			
				}
				
				// noNail Areas for all zones without 1 or -1	
				for (int k = abs(nZn); k > abs(nZn0); k--){
					ElemNoNail elNoNail(k * nSide,plNoNailMill2);
					elNoNail.transformBy( vXX[0] * (dInstWidth[0] + U(150)));
					el.addTool(elNoNail);
					
					if (nType[0] != 10) // not E2W+Tel
					{
						elNoNail.transformBy( vXX[0] * U(91));
						el.addTool(elNoNail);	
					}	
				}//next k
			}		
		}

	// do horizontal weinmann mill
		if (nDoDoubleMill) {
			double dPhoneWidth;

			PLine plMillHor(vz);
			Point3d pMillHor = pMillVer + vy * dMaxMillHeight - vxDir[0] * dMillWidth /2;
			PLine plNoNailHor(vz);
			if (nType[0] > 5 && nType[0] < 15){
				if(nDoPhoneMill)
					if (nType[0] != 10)
						dPhoneWidth = U(150) + U(91);
					else
						dPhoneWidth = U(150);
				pMillHor.setZ(pX[0].Z());
			}

			
			plNoNailHor.addVertex( pMillHor  + vy  * dMillWidth /2);
			plNoNailHor.addVertex( pMillHor + vy  * dMillWidth /2 + vXX[0] * (dInstWidth[0] + dMillWidth + dPhoneWidth) );
			plMillHor = plNoNailHor;
			plNoNailHor.addVertex( pMillHor - vy  * dMillWidth /2 + vXX[0] * (dInstWidth[0] + dMillWidth + dPhoneWidth) );
			plNoNailHor.addVertex( pMillHor  - vy  * dMillWidth /2);
			plNoNailHor.addVertex( pMillHor  + vy  * (dMillWidth /2));
			ElemMill elMillHor(abs(nZn0) , plMillHor, dMillDepth + U(20), nToolIndex , _kRight * nHorSide[0], _kTurnAgainstCourse, _kNoOverShoot); 
			el.addTool(elMillHor);

		// noNail Areas for all zones without 1 or -1	
			for (int k = abs(nZn); k > abs(nZn0); k--){
				ElemNoNail elNoNail(k * nSide,plNoNailHor);	
				el.addTool(elNoNail);			
			}//next k
		}


	// do toolings for outside outlet 
		if (nType[0] == 16) {
			Point3d ptOutlet = pInsert[0] - vzE * vzE.dotProduct(pInsert[0] - p0);
			elDr = ElemDrill (1, ptOutlet  , -vzE,  U(80),dDiamOutsideOutlet,nToolingIndexDr);	
			el.addTool(elDr);

			PLine plNoNail(vz);
			plNoNail.addVertex(ptOutlet   - vx * (U(70))/2 + vy * U(35) );
			plNoNail.addVertex(ptOutlet   - vx * (U(70))/2 - vy * U(35) );
			plNoNail.addVertex(ptOutlet   - vx * (dMillWidth )/2 - vy * U(35) );
			plNoNail.addVertex(ptOutlet   - vx * dMillWidth /2 - vy * dAllHeights[0]);
			plNoNail.addVertex(ptOutlet   + vx * dMillWidth /2 - vy * dAllHeights[0]);
			plNoNail.addVertex(ptOutlet   + vx * dMillWidth /2 - vy * U(35));
			plNoNail.addVertex(ptOutlet   + vx * (U(70))/2 - vy * U(35) );
			plNoNail.addVertex(ptOutlet   + vx * (U(70))/2 + vy * U(35));
			plNoNail.close();
			// noNail Areas for all zones without  1	
				for (int k = 2; k < 6; k++){
					ElemNoNail elNoNail(k,plNoNail);	
					if (el.zone(k).dH() > 0)
						el.addTool(elNoNail);
				}
		}

	assignToElementGroup(el,TRUE, 0, 'E');









#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#LH+#0L)3LT,#1"/SM&691@65%16;:"B6N4U[WBW]2]
MT,SN____[OS__\S0____________YO____________\!/T)"64Y9KF!@KO_U
MT/7_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`4$!70,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`-&@`H`;(XC0L>@H!NQ!:7!E+*W4<BDG<F+N6:904`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`5[FX\IT4?4_2DW8ENQ7NYQ*0J'Y14MDR=RN
MC%&#+U%(2T+LEX`R;>G\7%5S%\Q:!!`(Z&J*%H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`2@`H`*`$)H`,_6@!"<#B@!?SH`*`#)H`3)H`4$T`(&SZT`&:`#/UH
M`-U`"`F@!<F@!<\4`&>*`%H`6@`H`*`"@`H`1CM4D`G'84`9+%GD.<EB:S,M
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
H!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'__V0``
`










#End
