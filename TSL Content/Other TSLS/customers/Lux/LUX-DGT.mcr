#Version 8
#BeginDescription
/// Version 1.23   06.04.2010    th@hsbCAD.de
/// - neuer Kontextbefehl 'Seite wechseln', verbundene Objekte (GT, Bohrung etc) werden optional repositioniert










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 23
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Verschraubung zwischen zwei t-förmig aufstoßenden Wänden
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>


/// History
/// Version 1.23   06.04.2010    th@hsbCAD.de
/// - neuer Kontextbefehl 'Seite wechseln', verbundene Objekte (GT, Bohrung etc) werden optional repositioniert
/// Version 1.22   12.03.2010 AL
///     -Vorgaben für lange GT auf 287 mm geä.
/// Version 1.21   13.03.2008
///     -neue Aussewand - Wandtyp F - hinzu
/// Version 1.20   07.06.2007    th@hsbCAD.de
///     -Verschneidungspunkt der Giebelwand bezieht sich auf Position des Endstiels und nicht 
///      mehr auf die Wandhülle der Kniestockwand
/// Version 1.19   31.10.2006    th@hsbCAD.de
///    - bugFix Sperrflächen mit Elementen uneterschiedlicher Starthöhe
/// Version 1.18   02.08.2006    AL
///    - showDialog auf Vorgabe gestellt. Z.181
///    - Vorgaben "dDist" auf Null geä. Z.10 und "sDrill1" auf "ja" gestellt.
/// Version 1.17   13.01.2006    th@hsbCAD.de
///    - bugFix bei GT mit GKB
/// Version 1.16   13.01.2006    th@hsbCAD.de
///    - Breite Zone 2/-2 wird bei GKB Elementen übergeben
/// Version 1.15   15.12.2005    th@hsbCAD.de
///    - Reihenfolge Elementwahl unbedeutend
///    - Verwendung von LUX-GT
/// Version 1.14   09.12.2005    th@hsbCAD.de
///    - Sperrfläche in GKB Zone des durchlaufenden Elements
/// Version 1.13   04.11.2005    th@hsbCAD.de
///    - Anschlußstiel wird auch bei Neuberechnung korrekt gestreckt
/// Version 1.12   14.07.2005    th@hsbCAD.de
///    - optionale Sacklochbohrung
/// Version 1.11   06.07.2005   th@hsbCAD.de
///    - Anbohren als Ja/Nein Option
/// Version 1.10   06.07.2005   th@hsbCAD.de
///    - Vorgabe Durchmesser anbohren
/// Version 1.9   06.07.2005   th@hsbCAD.de
///    - bugFix Seite
/// Version 1.8   01.07.2005   th@hsbCAD.de
///    - optionales Ansenken erfolgt über Satelitten-TSL Lux-Bohrung
/// Version 1.8   30.06.2005   th@hsbCAD.de
///    - optionales Ansenken über Parameter 'Bohrtiefe Element 1', wenn 
///      der Wert > 0 ist
/// Version 1.7   30.06.2005   th@hsbCAD.de
///    - bugFix Seite
/// Version 1.6   15.04.2005   th@hsbCAD.de
///    - Verbindungen zwischen Elementen unterschiedlicher Z-Höhe zulässig
///      (Giebel - Kniestock)
///    - Verbindungserkennung auch bei 90° Ecken möglich
///    - Anwendung auch bei 'normalen' EG Elementen möglich
/// Version 1.5   02.12.2004   th@hsb-systems.de
///   - neue Option 'mit Bemassung', benötigt LUX-TSL-Modellbemassung
/// Version 1.4   08.10.2004   th@hsb-systems.de
///    - Anschlußstiel wird nur bei Giebelwänden gestreckt
/// Version 1.3   27.09.2004   th@hsb-systems.de
///    - Symboldarstellung verbessert
///    - Auswahl von 'geraden' Wänden (EG) wird unterstützt
/// Version 1.2   24.09.2004   th@hsb-systems.de
///    - Kontrolle über Master TSL möglich
/// Version 1.1   23.09.2004   th@hsb-systems.de
///    - Bohrung überarbeitetet
///    - GT wird eingefügt
/// 
/// Dieses TSL benötigt zur vollständigen Ausführung die TSLs:
/// LUX_Grifftasche Version 1.13
/// LUX-Balkenbohrung Version 1.2

// basics and props
	U(1,"mm");
	double dEps=U(.1);
	
	//setExecutionLoops(2);

	double dArDiam[] = {U(16)};
	PropDouble dDiam ( 3, dArDiam, T("Drill Diameter"));
	PropDouble dDiamSink(11,U(0), T("Diameter") + " " + T("Sinkhole"));
	PropDouble dDepthSink(12,U(0), T("Depth") + " " + T("Sinkhole"));
	
	PropDouble dDist1 ( 4, U(250), T("Distance") + " 1");
	PropDouble dDist2 ( 5, U(0), T("Distance") + " 2");
	PropDouble dDist3 ( 6, U(0), T("Distance") + " 3");
	PropDouble dDist4 ( 7, U(0), T("Distance") + " 4");
	
	String sArNY[] = {T("No"), T("Yes")};
	PropString sDrill1(8, sArNY, T("Anbohren Element 1"),1);
	PropDouble dDiam1 ( 9, U(6), T("Diameter") + " " + T("Element") + " 1");
	PropDouble dDepth1 ( 10, U(50), T("Depth of drill") + " " + T("Element") + " 1");
	
	String sArSide[] = {T("Iconside"),T("Opposite Iconside")};
	PropString sSide ( 3, sArSide, T("Side") ,1);
		int nArOnIcon[] = {1, -1};
		int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
	PropString sHWNotes(4, "", T("Hardware Notes"));
	
	String sArKeepLink[] = { T("All"), T("GT"), T("Drill"), T("None")};
	PropString sKeepLink(5,sArKeepLink, T("Keep link to "),3);
	
	String sArVertAlign[] = {T("Bottom"), T("Middle"), T("Top")};
	PropString sVertAlign(2, sArVertAlign, T("Vertical Alignment"),1);
	
	String sArHorAlign[] = {T("Left"), T("Middle"), T("Right")};
	//PropString sHorAlign(1, sArHorAlign, T("Horizontal Alignment"),1);
	
	PropString sRabbet(0,sArNY,T("With")+" "+T("Rabbet"),1);
	
	PropDouble dHeight(1,U(137), T("Height"));
	PropDouble dWidth(0,U(287), T("Width"));
	PropDouble dAngle(2,U(0), T("Angle"));
	
	
	
	String sHWType[] = {T("Screw")};
	String sHWDesc[] = {T("Sechskantholzschraube")};
	String sHWModel[] = {""};
	String sHWMat[] = {T("verzinkt")};
	double dHWLength[] = {U(120)};
	double sHWDiam[] = {U(12)};
	
	//declare array of offsets
	double dArOffset[]={U(0),U(0),U(0),U(0),U(0),U(0),U(42),U(42)};
	String sElType[]={"A","B","C","F","I","J","K","L"};
	PropDouble dOffset ( 8, U(0), T("Offset from center"));
	
	PropString sInsertDim(6,sArNY,T("with Dimensioning"),1);

	PropString sDimStyle(7,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));
// bOnInsert
	if (_bOnInsert)
	{
		String sMsgTxt;
		sMsgTxt = T("select 2 elements") + "," + T("<ESC> to cancel");
		int bDone = FALSE;	
		while (_Element.length()<=2) {
	   		PrEntity ssE(sMsgTxt,Element());
	    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++) 	_Element.append( (Element)ents[i]);
		
	    		}
	    		else {// no proper selection
					bDone = TRUE;
	    			break; // out of infinite while
				}
				if(_Element.length()==2) bDone = TRUE;
				if (bDone) break;
	    	}
	
	
		if (_Element.length()<=0) 
		{
			reportMessage (T("invalid selection! ") + scriptName() + T(" will be deleteted now."));
			eraseInstance();		
		}

	// use the el[] element reference further on
		Element el[0]; 
		for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
	
		CoordSys cs[0];
		for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());
	
		Point3d p0[0];
		Vector3d vx[0],vy[0],vz[0];
		for (int i=0; i<cs.length(); i++)  {
			p0.append(cs[i].ptOrg());
			vx.append(cs[i].vecX());
			vy.append(cs[i].vecY());
			vz.append(cs[i].vecZ());
		}

	//START find T-Connection________________________________________
	// get outline in planview of wall 0 and 1
		PLine pl0 = el[0].plOutlineWall();
		PLine pl1 = el[1].plOutlineWall();

	// project lower pline to z-level of higher pline
		if (p0[0].Z() < p0[1].Z())
			pl0.transformBy(vy[0] * vy[0].dotProduct(p0[0] - p0[1]));
	
		if (p0[0].Z() > p0[1].Z())
			pl1.transformBy(vy[0] * vy[0].dotProduct(p0[0] - p0[1]));
	
	// collect points of polyline 0
		Point3d pPl0[] = pl0.vertexPoints(TRUE);
		Point3d pPl1[] = pl1.vertexPoints(TRUE);		
			
			
	// collect the points of pl0 which are on pl1
		Point3d pCommon0[0];
		for (int i=0; i<pPl0.length(); i++)
			if (pl1.isOn(pPl0[i]))
				pCommon0.append(pPl0[i]);
	
	// collect the points of pl1 which are on pl0
		Point3d pCommon1[0];
		for (int i=0; i<pPl1.length(); i++)
			if (pl0.isOn(pPl1[i]))
				pCommon1.append(pPl1[i]);	
	
	// determine |-element
		Point3d pT,pU;
		int iEX[0];//Elementindex 0  = |-element
	
		if (pCommon0.length()==pCommon1.length()) {
			reportNotice("\n" + T("The connection could not be determined") + "\n" + T("Please check connection between element") + _Element0.number() + " " + T("and element") + " " + _Element1.number() + "!");
			eraseEntity();
			return;
		}
		else if (pCommon0.length()==2) {
			pT=pCommon0[0];
			pU=pCommon0[1];
			//p1=pntsCommon0[1];
			iEX.append(0);
			iEX.append(1);	
		}
		else if (pCommon1.length()==2) {
			pT=pCommon1[0];
			pU=pCommon1[1];
			//p1=pntsCommon1[1];
			iEX.append(1);
			iEX.append(0);
		}
		else if ((pCommon0.length()<2) && (pCommon1.length()<2)) {
			reportNotice("\n" + pCommon0.length() + " / " + pCommon1.length());
			
			reportNotice("\n" + T("No connection found.") + " " + T("Please check connection between element") + _Element[0].number() + T("and element") + " " + _Element[1].number() + "!");
			eraseEntity();
			return;
		}
	
		else{
			reportNotice("\nReturning now undocumented");
			eraseEntity();
			return;
		}
		// preset the offset from elementtype
		for (int i = 0; i < sElType.length(); i++)
			if (sElType[i] == el[iEX[0]].code())	
				dOffset.set(dArOffset[i]);
	
		showDialog(T("|_Default|")); 	
		//showDialog();
	
	// make sure distances are valid
		if (dDist1 < U(0.1) || dDist1 > U(12000))
			dDist1.set(0);
		if (dDist2 < U(0.1) || dDist2 > U(12000))
			dDist2.set(0);
		if (dDist3 < U(0.1) || dDist3 > U(12000))
			dDist3.set(0);
		if (dDist4 < U(0.1) || dDist4 > U(12000))
			dDist4.set(0);
	}
// end on insert_________________________________________________________________________________________		

// collect all distances in a array
	double dAllDists[] = {dDist1, dDist2, dDist3, dDist4};


// check if TSL is attached to 2 elements, if not, kill me
	if (_Element.length()<=0) {
		reportMessage (T("invalid selection! ") + scriptName() + T(" will be deleted now."));
		eraseInstance();
		return;
	}

// use the el[] element reference further on
	Element el[0]; 
	for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);

	CoordSys cs[0];
	for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());

	Point3d p0[0];
	Vector3d vx[0],vy[0],vz[0];
	for (int i=0; i<cs.length(); i++)  {
		p0.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
	}



// add triggers
	String sTrigger[] = {T("|Flip Side|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// trigger 0 flip side
	if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		if (nOnIcon==1)
			sSide.set(sArSide[1]);
		else
			sSide.set(sArSide[0]);		
		nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
		setExecutionLoops(2);
	}

//display in debug mode
	if (_bOnDebug){
		Display dpModel(nColor);
		dpModel.dimStyle(sDimStyle);
		dpModel.draw(scriptName() , _Pt0, _XW, _YW, 0,0,_kDeviceX);
	}

//START find T-Connection________________________________________
// get outline in planview of wall 0 and 1
	PLine pl0 = el[0].plOutlineWall();
	PLine pl1 = el[1].plOutlineWall();
	
// project lower pline to z-level of higher pline
	if (p0[0].Z() < p0[1].Z()) 
		pl0.transformBy(vy[0] * vy[0].dotProduct(p0[0] - p0[1]));
	if (p0[0].Z() > p0[1].Z()) 
		pl1.transformBy(vy[0] * vy[0].dotProduct(p0[0] - p0[1]));

		
// collect points of polyline 0
	Point3d pPl0[] = pl0.vertexPoints(TRUE);
	Point3d pPl1[] = pl1.vertexPoints(TRUE);

// collect the points of pl0 which are on pl1
	Point3d pCommon0[0];
	for (int i=0; i<pPl0.length(); i++) {
		if (pl1.isOn(pPl0[i])) {
			pCommon0.append(pPl0[i]);
			pPl0[i].vis(6);
			}
	}

// collect the points of pl1 which are on pl0
	Point3d pCommon1[0];
	for (int i=0; i<pPl1.length(); i++) {
		if (pl0.isOn(pPl1[i])) {
			pCommon1.append(pPl1[i]);		
			pPl1[i].vis(3);}
	}


// determine |-element
	Point3d pT,pU;
	int iEX[0];//Elementindex 0  = |-element

	if (pCommon0.length()==pCommon1.length()) {
		reportMessage("\n" + T("The connection could not be determined") + "\n" + T("Please check connection between element") + _Element0.number() + " " + T("and element") + " " + _Element1.number() + "!");
		eraseEntity();
		return;
	}
	else if (pCommon0.length()==2) {
		pT=pCommon0[0];
		pU=pCommon0[1];
		//p1=pntsCommon0[1];
		iEX.append(0);
		iEX.append(1);	
	}
	else if (pCommon1.length()==2) {
		pT=pCommon1[0];
		pU=pCommon1[1];
		//p1=pntsCommon1[1];
		iEX.append(1);
		iEX.append(0);
	}
	else if ((pCommon0.length()<2) && (pCommon1.length()<2)) {
		reportMessage("\n" + T("No connection found.") + " " + T("Please check connection between element") + _Element[0].number() + T("and element") + " " + _Element[1].number() + "!");
		eraseEntity();
		return;
	}
	else{
		reportMessage("\n" + T("Not documented error"));
		eraseEntity();
		return;
	}



	assignToElementGroup(el[iEX[0]],TRUE,0,'E');
	p0[iEX[0]].vis(0);
	p0[iEX[1]].vis(1);

// find coordSys at connection
	//pT.vis(8);
	//pU.vis(8);
	_Pt0 = (pT + pU) / 2;
	_Pt0.vis(2);
	Vector3d vxT, vyT, vzT;
	
	//vxT = (p0[iEX[1]] - p0[iEX[0]]);
	//vxT = vxT - vz[iEX[0]] * vz[iEX[0]].dotProduct(p0[iEX[1]] - p0[iEX[0]]);

	Point3d ptMid;
	ptMid.setToAverage(el[iEX[0]].plOutlineWall().vertexPoints(TRUE));
	int bIsRight = 1;
	if (vx[iEX[0]].dotProduct(pT - ptMid) < 0)
		bIsRight = -1;
	vxT = vx[iEX[0]] * bIsRight;
	
	vxT.normalize();
	vzT = vz[iEX[0]];
	vyT = vy[iEX[0]];

	vxT.vis(_Pt0,1);
	vyT.vis(_Pt0,3);
	vzT.vis(_Pt0,150);

// check if DGT connects at iconside of element1
	int bOnIcon1 = 1;
	if (vxT.isCodirectionalTo(vz[iEX[1]]))
		bOnIcon1 = -1;

// get the outline of outer zone 
	int nOuterZone;
	for (int i = 1 ; i < 6; i++){	
		if (el[iEX[0]].zone(nOnIcon * i).dH()> 0)
			nOuterZone = nOnIcon * i;
	}
	
// END of pointand vector analysis 
//_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/_/

// find outer zone of element 1
	int nZn1;
	for (int i = 1; i < 6; i++){
		int nZnIndex = i * bOnIcon1;
		if (el[iEX[1]].zone(nZnIndex).dH() > 0)
			nZn1++;
	}
	nZn1 = nZn1 + 5;// get the zoneindex in old syntax 1....10

// find selected diameter
	int f;
	for (int i = 0; i < dArDiam.length(); i++)
		if (dArDiam[i] == dDiam)
			f = i;




// determine amount of drills by counting the distances > 0
	int n; // number of drills
	for (int i = 0; i < dAllDists.length(); i++) 	
		if (dAllDists[i] > 0) n++;
	if(_bOnDebug) reportNotice("\n" + n + " drills found at " +_bOnDbCreated);

// determine side of mounting holes
	int nFlip = -1;
	int nZone = -1;
	if (sSide == sArSide[0]){
		nFlip = 1;
		nZone = 1;
	}


// display
	Display dp(0);
	Block blSymbol ("APfeil");	

// find T-beam of element 0
	Beam bm0[0], bm0V[0];
	bm0 = el[iEX[0]].beam();
	
	// continue only if there are any beams
	if (bm0.length() <= 0) 	{
		if (_bOnDebug) reportNotice("\nAmount of beams invalid = " + bm0.length());
		dp.draw(blSymbol , _Pt0, vxT, vzT, vyT);
		dp.textHeight(U(20));
		dp.draw(scriptName() , _Pt0 + vxT * U(20), vxT, vzT, 0,0,_kDeviceX);
		return;

	}
	bm0V = (-vxT).filterBeamsPerpendicularSort(bm0);
	

// find with T beam intersecting beams
	Beam bmRail[0];
	Point3d pTop[0];
	
	Point3d pRef;
	pRef = bm0V[0].ptCen();
	//Version 1.20   07.06.2007    th@hsbCAD.de
	Plane pn0(pRef + vxT * 0.5 * bm0V[0].dD(vxT), vxT);
	
	Body bdTopInter ( pRef , vyT, vzT, vxT, U(10000), U(1000), U(60),0,0,0);
	bdTopInter .vis(55);
		//if(_bOnDebug)bdTopInter.vis(2);	
		for (int i = 0 ; i< bm0.length(); i++)			
			//find intersection with temp body
			if (bdTopInter.hasIntersection(bm0[i].envelopeBody()) && !bm0[i].vecX().isParallelTo(vyT)){
					bmRail.append(bm0[i]);
					Line ln0 (bm0[i].ptCen() + bm0[i].vecD(vyT) * 0.5 * bm0[i].dD(vyT), bm0[i].vecX());
					pTop.append(ln0.intersect(pn0,0));
			}


// find the top beam and it's corresponding point	
	Beam bmTop;
	for (int i = 0 ; i< bmRail.length(); i++)
		if (bmRail[i].ptCen().Z() > bmTop.ptCen().Z()){
			bmTop = bmRail[i];
			bmTop.envelopeBody().vis(67);
	}
	pTop = Line(_Pt0,-vyT).orderPoints(pTop);
	if (_bOnDebug) for (int i = 0 ; i< pTop.length(); i++)	pTop[i].vis(i);
	

// now do tooling to top and t beam
	Cut ct1(pTop[0], -vyT);
	//add cut only if it is not a horizontal beam
	if (!vxT.isParallelTo(bmTop.vecX()))
		bmTop.addTool(ct1,1);

	Cut ct0(pTop[0], vyT);
	pTop[0].vis(3);
	//add cut only if it is not a gable wall
	if (!vxT.isParallelTo(bmTop.vecX())){
		//ct0.setMustCut(TRUE);
		bm0V[0].addTool(ct0,_kStretchOnToolChange);
	}

// drill T-Beams
	// Element 0
	Point3d pDr;
	double dBmThickness = bm0V[0].dD(vxT);
//side offset
	pDr = _Pt0 + vzT * nFlip * dOffset;
// move to inner surface of beam
	pDr = pDr - vxT * (vxT.dotProduct(_Pt0 - bm0V[0].ptCen() ) + 0.5 * dBmThickness);

// declare tsl props
	String strScriptName = "LUX-Balkenbohrung"; // name of the script
	Vector3d vecUcsX = vxT;
	Vector3d vecUcsY = vyT;
	Vector3d vecUcsZ = vzT;
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];

	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	//lstBeams.append(bm0V[0]);			
	lstPropDouble.append(dDiam);
	lstPropDouble.append(dBmThickness);
	lstPropDouble.append(dDiamSink);//Diameter Sinkhole
	lstPropDouble.append(dDepthSink);//Depth Sinkhole		

	lstElements.append(el[iEX[0]]);

	for (int i = 0; i < n; i++) 
	{
		if(_bOnDebug) reportNotice("\n inserting " + i + " with distance " + dAllDists[i]);
		lstPoints.setLength(0);
		pDr.transformBy(vyT * dAllDists[i]);
		//pDr.vis(i);		
		lstPoints.append(pDr);

		TslInst tslDrill;
		if (_bOnDbCreated)
		{
			tslDrill.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); // create new instance
			_Map.setEntity("DrillB"+i,tslDrill);
			// write map for new tsl
     		Map mapTSL;
     		mapTSL.setVector3d("vxT",vxT);
			mapTSL.setVector3d("vyT",vyT);
          	tslDrill.setMap(mapTSL); // transfer the map to the newly created one
    		tslDrill.setPtOrg(pDr);
		}
	// set Props of TSL on execution after bOnInsert
		if ( (sKeepLink == sArKeepLink[0] || sKeepLink == sArKeepLink[2]) && _Map.hasEntity("Drill" + i)) {
			Entity ent;
			ent = _Map.getEntity("DrillB"+i);
			tslDrill = (TslInst)ent;
			tslDrill.setPtOrg(pDr);
		}
	}// next i

	//Element 1
	if (sDrill1 == sArNY[1])
	{
		strScriptName = "LUX-Bohrung"; // name of the script
	//side offset
		pDr = _Pt0 + vzT * nFlip * dOffset;
	// move to inner surface of beam
		pDr = pDr - vxT * (vxT.dotProduct(_Pt0 - bm0V[0].ptCen() ) - 0.5 * dBmThickness);
		
		lstPropDouble.setLength(0);
		lstPropInt.setLength(0);
		lstPropString.setLength(0);
		lstElements.setLength(0);
	
		lstPropDouble.append(0);//Diameter Sinkhole
		lstPropDouble.append(0);//Depth Sinkhole
		lstPropDouble.append(dDiam1);//Diameter
		lstPropDouble.append(dDepth1);//Depth
		//lstPropInt.append(nZn1);//Zone
		//lstPropInt.append(0);//Zone Gegenseite
		lstPropInt.append(0);//Toolindex
		lstPropString.append(T("All"));//Drill in <All>, <Beams>, <Sheets>
		lstPropString.append(T("Against course"));//Turning Direction
		lstElements.append(el[iEX[1]]);

		for (int i = 0; i < n; i++) 
		{
			if(_bOnDebug) reportNotice("\n inserting " + i + " with distance " + dAllDists[i]);
			lstPoints.setLength(0);
			pDr.transformBy(vyT * dAllDists[i]);
			//pDr.vis(i);		
			lstPoints.append(pDr);
			pDr.vis(i);
	
			TslInst tslDrill;
			if (_bOnDbCreated)
			{
				tslDrill.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
					lstPropInt, lstPropDouble,lstPropString ); // create new instance
				_Map.setEntity("Drill"+i,tslDrill);
				// write map for new tsl
	     		Map mapTSL;
	     		mapTSL.setVector3d("vxT",vxT);
				mapTSL.setVector3d("vyT",vyT);
          	tslDrill.setMap(mapTSL); // transfer the map to the newly created one
	    		tslDrill.setPtOrg(pDr);
			}
		// set Props of TSL on execution after bOnInsert
			if ( (sKeepLink == sArKeepLink[0] || sKeepLink == sArKeepLink[2]) && _Map.hasEntity("Drill" + i)) 
			{
				Entity ent;
				ent = _Map.getEntity("Drill"+i);
				tslDrill = (TslInst)ent;
				tslDrill.setPtOrg(pDr);
			}
		}
	}//end if dDepth > 0


// insert GT
	Point3d pIns = _Pt0;	
//side offset
	pIns = _Pt0 + vzT * nFlip * dOffset;
// move to inner surface of beam
	pIns = pIns - vxT * (vxT.dotProduct(_Pt0 - bm0V[0].ptCen() ) + 0.5 * dBmThickness);

	// declare tsl props
	strScriptName = "LUX-GT"; // name of the script
	lstPoints.setLength(0);
	lstPropDouble.setLength(0);
	lstPropString.setLength(0);
	lstPropInt.setLength(0);
	lstElements.setLength(0);

	lstElements.append(el[iEX[0]]);
	lstPropInt.append(abs(nOuterZone));
	lstPropDouble.append(dWidth);				// GT Width
	lstPropDouble.append(dHeight);			// GT Height
	lstPropDouble.append(dAngle);				// Rotation
	lstPropDouble.append(U(10));		// Rabbet width	
	lstPropDouble.append(U(8));		// Rabbet depth
	if (el[iEX[0]].zone(nZone * 2).dH() > 0)
		lstPropDouble.append(U(51));		//Width Milling Zone 2/-2
	else
		lstPropDouble.append(U(0));		//Width Milling Zone 2/-2		
	
	lstPropString.append(sRabbet);			
	if (vxT.isCodirectionalTo(vx[iEX[0]]))
  		lstPropString.append(sArHorAlign[0]);	
	else
  		lstPropString.append(sArHorAlign[2]);	
	lstPropString.append(sVertAlign);
	lstPropString.append(sSide);
	
	vecUcsX = vx[iEX[0]];
	vecUcsY = vy[iEX[0]];

	for (int i = 0; i < n; i++) 
	{
		lstPoints.setLength(0);
		pIns.transformBy(vyT * dAllDists[i]);			
		lstPoints.append(pIns);

		// create tsl GT
		TslInst tslGT;
  		if (_bOnDbCreated){ // create GT's only on insert
			tslGT.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
    			lstPropInt, lstPropDouble,lstPropString ); // create new instance
			_Map.setEntity("GT"+i,tslGT);
		}

	// set Props of TSL on execution after bOnInsert
		if ((sKeepLink == sArKeepLink[0] || sKeepLink == sArKeepLink[1]) &&_Map.hasEntity("GT" + i)) 
		{		
			Entity ent;
			ent = _Map.getEntity("GT"+i);		
			
			if (ent.bIsValid() && ent.bIsKindOf(TslInst()))
			{
				tslGT = (TslInst)ent;				
				tslGT.setPropString(3,sSide);
				tslGT.setPtOrg(pIns);
			}
		}
	}//next i

//send dim tsl on insert
	if (_bOnDbCreated && sInsertDim == sArNY[1]) 
	{
	// declare tsl props
		String strScriptName = "LUX-TSL-Modellbemassung"; // name of the script
		Vector3d vecUcsX = vxT;
		Vector3d vecUcsY = vyT;
		Vector3d vecUcsZ = vzT;
		Beam lstBeams[0];
		Element lstElements[0];
		Point3d lstPoints[0];
	
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		lstElements.append(el[iEX[0]]);
		lstPoints.append(_Pt0 + vxT * U(500));
		lstPropString.append("LUX-Balkenbohrung");
		lstPropString.append(T("vertical"));
		lstPropInt.append(_kDimDelta);
		lstPropString.append(T("HSB25"));

		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
    		lstPropInt, lstPropDouble,lstPropString ); // create new instance
	}

	if (bm0.length() <= 0) 
		dp.draw(scriptName() , _Pt0 + vxT * U(20), vxT, vzT, 0,0,_kDeviceX);
	else
	{
		pDr = pDr - vxT * U(120) - vzT * - nFlip * U(120);
		dp.draw(blSymbol , pDr , vxT, vzT, vyT);
		PLine plAPfeil(vx[iEX[0]]);
		plAPfeil.addVertex(pDr);
		plAPfeil.addVertex(pDr- vxT * U(91) - vy[iEX[0]] * U(19.5));
		plAPfeil.addVertex(pDr- vxT * U(91) - vy[iEX[0]] * U(1.3));
		plAPfeil.addVertex(pDr- vxT * U(221) - vy[iEX[0]] * U(1.3));
		plAPfeil.addVertex(pDr- vxT * U(221) + vy[iEX[0]] * U(1.3));
		plAPfeil.addVertex(pDr- vxT * U(91) + vy[iEX[0]] * U(1.3));
		plAPfeil.addVertex(pDr- vxT * U(91) + vy[iEX[0]] * U(19.5));
		plAPfeil.addVertex(pDr);
		dp.draw(plAPfeil);
	}

// output hardware
	setCompareKey(sHWType[f] + sHWDesc[f] + sHWModel[f] + dHWLength[f] + sHWDiam[f] + sHWMat[f] + sHWNotes);
	Hardware( sHWType[f], sHWDesc[f], sHWModel[f], dHWLength[f], sHWDiam[f], n, sHWMat[f], sHWNotes);

// create nonail area on el1 if gkb exists
	Element el1 = _Element[iEX[1]];
	
// rewrite common points as they might be swapped
	// get outline in planview of wall 0 and 1
	pl0 = el[iEX[0]].plOutlineWall();
	pl1 = el[iEX[1]].plOutlineWall();

// project lower pline to z-level of higher pline
	if (el[iEX[0]].ptOrg().Z() < el[iEX[1]].ptOrg().Z())
		pl0.transformBy(vy[0] * vy[0].dotProduct(p0[0] - p0[1]));
	else if (el[iEX[0]].ptOrg().Z() > el[iEX[1]].ptOrg().Z())
		pl1.transformBy(vy[0] * vy[0].dotProduct(p0[0] - p0[1]));

// collect points of polyline 0
	pPl0 = pl0.vertexPoints(TRUE);
	pPl1 = pl1.vertexPoints(TRUE);	
		
	pCommon0.setLength(0);
	for (int i=0; i<pPl0.length(); i++)
		if (pl1.isOn(pPl0[i]))
			pCommon0.append(pPl0[i]);
	pCommon1.setLength(0);
	for (int i=0; i<pPl1.length(); i++)
		if (pl0.isOn(pPl1[i]))
			pCommon1.append(pPl1[i]);			

//only for T-connections	
	if (el1.zone(-2).dH() > 0 && pCommon1.length() < 2 && pCommon0.length() > 1)
	{
		PLine plNN(el1.coordSys().vecZ());
		plNN.addVertex(pCommon0[0]);
		plNN.addVertex(pCommon0[1]);
		plNN.addVertex(pCommon0[1] + el1.coordSys().vecY() * el1.coordSys().vecY().dotProduct(pTop[0]-pCommon0[0]));
		plNN.addVertex(pCommon0[0] + el1.coordSys().vecY() * el1.coordSys().vecY().dotProduct(pTop[0]-pCommon0[0]));
		plNN.close();					
		ElemNoNail elemNN(	-2,plNN);
		el1.addTool(elemNN);
		
		//publish nonail area to map (needed for LUX-Nageln auf Platten)
		_Map.setPLine("plNN", plNN);
		_Map.setVector3d("vNN", el1.coordSys().vecZ());	
	}
	
/* debug display
	if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Beam bm[0];
			bm = _Element[k].beam();
			Sheet sh[0];
			sh = _Element[k].sheet(1);

			dp.color(40+k);
			for (int i = 0; i < sh.length(); i++) 
				dp.draw(sh[i].realBody());
			dp.color(32);
			for (int i = 0; i < bm.length(); i++) 
				dp.draw(bm[i].realBody());
		}
	}
*/









#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`#&;'`ZUG*=M$-(83W-8MW+(GDSPO3UJE'N!'5#"@`H`*`"
M@`H`*`&/(!P.35)$MD1.3DU9(E`!0`H&?I0`OTI`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`#SUJ2C3K0@*`"@`H`*`"@`H`*`"@`H`*`"@`H`0G%#=@&,V>!T
MK&4[Z(I(8S!1S6:5RB%G+>P]*M*PQM,`H`*`"@`H`*``D`9-,")Y,\#@521#
M9'5""@`H`7&.O7TI#'$Y`^E`,2@04`%`!0`4`%`!0`4`%`!0`4`%`!0`#DT`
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
/`4`%`!0`4`%`!0`4`/_9
`




















#End
