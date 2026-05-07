#Version 7
#BeginDescription
Version 2.5   05.12.2006   th@hsbCAD.de
   - Fehlermeldung Pultdach ergänzt
Version 2.4   22.11.2006   HemmeterM@LUXHAUS.de
  - Gruppenzuordnung geändert
Version 2.3   06.07.2006   th@hsbCAD.de
  - Stehbrett korrigiert
  - Genauigkeit Konterlattenpositionierung
Version 2.2   07.06.2006   HemmeterM@LuxHaus.de
  - Gruppenbezeichnung 01 DG abgeändert
Version 2.1   19.05.2006   th@hsbCAD.de
   - neues Profil 'Fasebrett' implementiert
Version 2.0   04.05.2006   th@hsbCAD.de
   - Stehbrett wird über Satellit 'LUX-Stehbrett' generiert (in dwg erforderlich)
Version 1.9  25.04.2006 HemmeterM@LuxHaus.de
   - Bezeichnung Konterlatten geändert
Version 1.8   31.03.2006   th@hsbCAD.de
   - zur Berechnung der Konterlatten werden Bauteile erkannt, die folgende
     Kriterien erfüllen:
     * Stabart = Sparren oder Blindsparren
     * Bauteilname enthält den Begriff 'Sparren'
   - Konterlatten werden bis zum First gestreckt, wenn der höchste Punkt
     des Sparrens zur Firstlinie einen Abstand < 100mm hat
Version 1.7   30.03.2006   th@hsbCAD.de
   - neue Eigenschaft 'Länge Ortgangtafel' definiert Ortgangtafeln
   - ist ein Wert größer 0 angegeben, so werden entsprechend große
     Ortgangtafeln erzeugt
   - benötigt das TSL 'LUX-Ortgangtafel' in der Zeichnung
Version 1.6   30.03.2006   th@hsbCAD.de
   - neue Option 'Höhe Dachverschalung' (Österreich)
   - Traufschalung für Gauben wird unterstützt
Version 1.5   24.03.2006   th@hsbCAD.de
   - Traufschalung und Konterlatten werden als einzelne Objekte gezeichnet
Version 1.4   02.02.2006   th@hsbCAD.de
   - Dialog ergänzt
Version 1.3   13.01.2006   th@hsbCAD.de
   - max Größe Ortgangtafel = 2460mm
   - Lage Stirnbrett korrigiert
   - Breite Stirnbrett parametrisch
Version 1.2   12.01.2006   th@hsbCAD.de
   - Lage Ortgangbrett korrigiert
   - Lage und Größe Ortgangtafeln visualisiert
Version 1.1   12.01.2006   th@hsbCAD.de
   - Firstabschnitt Schalung ergänzt
Version 1.0   16.12.2005   th@hsbCAD.de
    - erzeugt Konterlatten, Trauf- und Ortgangschalungschalung















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 5
#KeyWords sCBLabel
#BeginContents
// basics and props
	U(1,"mm");
	PropDouble dHeightSideBoard(2, U(80), "Breite Stirnbrett");

	PropDouble dHeightCB(0, U(40), "Höhe Konterlatte");
	PropDouble dWidthCB(1, U(60), "Breite Konterlatte");
	PropDouble dHeightDV(3, U(0), "Höhe Dachverschalung");

	PropDouble dBoardLength(4, U(0), T("Länge Ortgangtafel"));		
	String sArNY[] = { T("No"), T("Yes")};
	//PropString sShowProfile(1, sArNY, T("Show Profile"));
	//PropString sExplode(2, sArNY, T("Explode"));	
	int nShowProfile = TRUE;//= sArNY.find(sShowProfile);
	
	PropInt nColor (0,9,T("Color"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	
	String sProfileName[] = {"Fasebrett", "Fasebrett" };//"AF-NF-Brett", "NF-Brett"
	double dProfileWidthNetto[]  = {U(136), U(136)};
	
	double dWidthSideBoard = U(20);
	double dWallOffset = U(120);
	double dDBoard = U(18.5);

// on insert
	if (_bOnInsert){
		showDialog();

		ERoofPlane erp = getERoofPlane();
  		_Entity.append(erp);

		EntPLine pl = getEntPLine();
	  _Entity.append(pl);
		//return;

	}// end on insert

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);


// some ints
	int nExplode = true;//sArNY.find(sExplode);
	
	
// predefine Groups
	Group grCB("05 Dachstuhl\\03 Dachaufbau\\02 Untersichten");
	Group grUS("05 Dachstuhl\\03 Dachaufbau\\02 Untersichten");

// Pline definition
	// Automatic recorded v1.1  START
	Vector3d plPoly_VEC = Vector3d( 0, 0, U(1));
	PLine plPoly( plPoly_VEC);
	Point3d plPoly_PT = _Pt0 + Point3d( 0, U(-11.5), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(11.5), 0);
	plPoly.addVertex( plPoly_PT0);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(112), 0, 0);
	plPoly.addVertex( plPoly_PT1);
	Point3d plPoly_PT2 = plPoly_PT1 + Point3d( 0, U(-4.75), 0);
	plPoly.addVertex( plPoly_PT2);
	Point3d plPoly_PT3 = plPoly_PT2 + Point3d( U(7.5), 0, 0);
	plPoly.addVertex( plPoly_PT3);
	Point3d plPoly_PT4 = plPoly_PT3 + Point3d( 0, U(-6.5), 0);
	plPoly.addVertex( plPoly_PT4);
	Point3d plPoly_PT5 = plPoly_PT4 + Point3d( U(-17.5), 0, 0);
	plPoly.addVertex( plPoly_PT5);
	Point3d plPoly_PT6 = plPoly_PT5 + Point3d( U(-0.0048094716), 0, 0);
	plPoly.addVertex( plPoly_PT6);
	Point3d plPoly_PT7 = plPoly_PT6 + Point3d( U(0.0048094716), U(-0.25), 0);
	plPoly.addVertex( plPoly_PT7);
	Point3d plPoly_PT8 = plPoly_PT7 + Point3d( U(-1.9038059), U(-4.5961941), 0);
	plPoly.addVertex( plPoly_PT8);
	Point3d plPoly_PT9 = plPoly_PT8 + Point3d( U(-4.5961941), U(-1.9038059), 0);
	plPoly.addVertex( plPoly_PT9);
	Point3d plPoly_PT10 = plPoly_PT9 + Point3d( U(-89), 0, 0);
	plPoly.addVertex( plPoly_PT10);
	Point3d plPoly_PT11 = plPoly_PT10 + Point3d( U(-4.5961941), U(1.9038059), 0);
	plPoly.addVertex( plPoly_PT11);
	Point3d plPoly_PT12 = plPoly_PT11 + Point3d( U(-1.9038059), U(4.5961941), 0);
	plPoly.addVertex( plPoly_PT12);

	Vector3d plPoly3_VEC = Vector3d( 0, 0, U(1));
	PLine plPoly3( plPoly3_VEC);
	Point3d plPoly3_PT = _Pt0 + Point3d( 0, 0, 0);
	plPoly3.addVertex( plPoly3_PT);
	Point3d plPoly3_PT0 = plPoly3_PT + Point3d( U(111.99723), 0, 0);
	plPoly3.addVertex( plPoly3_PT0);
	Point3d plPoly3_PT1 = plPoly3_PT0 + Point3d( 0, U(-18), 0);
	plPoly3.addVertex( plPoly3_PT1);
	Point3d plPoly3_PT2 = plPoly3_PT1 + Point3d( U(-111.99723), 0, 0);
	plPoly3.addVertex( plPoly3_PT2);
	Point3d plPoly3_PT3 = plPoly3_PT2 + Point3d( 0, U(18), 0);
	plPoly3.addVertex( plPoly3_PT3);

	// DISTR
	Vector3d plPoly2_VEC = Vector3d( 0, 0, U(1));
	PLine plPoly2( plPoly2_VEC);
	Point3d plPoly2_PT = _Pt0 + Point3d( 0, U(-11.5), 0);
	plPoly2.addVertex( plPoly2_PT);
	Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(0.0048094716), U(0.25), 0);
	plPoly2.addVertex( plPoly2_PT0);
	Point3d plPoly2_PT1 = plPoly2_PT0 + Point3d( U(7.4951905), 0, 0);
	plPoly2.addVertex( plPoly2_PT1);
	Point3d plPoly2_PT2 = plPoly2_PT1 + Point3d( 0, U(6.5), 0);
	plPoly2.addVertex( plPoly2_PT2);
	Point3d plPoly2_PT3 = plPoly2_PT2 + Point3d( U(-7.5), 0, 0);
	plPoly2.addVertex( plPoly2_PT3);
	Point3d plPoly2_PT4 = plPoly2_PT3 + Point3d( 0, U(4.75), 0);
	plPoly2.addVertex( plPoly2_PT4);
	Point3d plPoly2_PT5 = plPoly2_PT4 + Point3d( U(107), 0, 0);
	plPoly2.addVertex( plPoly2_PT5);
	Point3d plPoly2_PT6 = plPoly2_PT5 + Point3d( 0, U(-4.75), 0);
	plPoly2.addVertex( plPoly2_PT6);
	Point3d plPoly2_PT7 = plPoly2_PT6 + Point3d( U(7.5), 0, 0);
	plPoly2.addVertex( plPoly2_PT7);
	Point3d plPoly2_PT8 = plPoly2_PT7 + Point3d( 0, U(-6.5), 0);
	plPoly2.addVertex( plPoly2_PT8);
	Point3d plPoly2_PT9 = plPoly2_PT8 + Point3d( U(-17.5), 0, 0);
	plPoly2.addVertex( plPoly2_PT9);
	Point3d plPoly2_PT10 = plPoly2_PT9 + Point3d( U(-0.0048094716), 0, 0);
	plPoly2.addVertex( plPoly2_PT10);
	Point3d plPoly2_PT11 = plPoly2_PT10 + Point3d( U(0.0048094716), U(-0.25), 0);
	plPoly2.addVertex( plPoly2_PT11);
	Point3d plPoly2_PT12 = plPoly2_PT11 + Point3d( U(-1.9038059), U(-4.5961941), 0);
	plPoly2.addVertex( plPoly2_PT12);
	Point3d plPoly2_PT13 = plPoly2_PT12 + Point3d( U(-4.5961941), U(-1.9038059), 0);
	plPoly2.addVertex( plPoly2_PT13);
	Point3d plPoly2_PT14 = plPoly2_PT13 + Point3d( U(-84), 0, 0);
	plPoly2.addVertex( plPoly2_PT14);
	Point3d plPoly2_PT15 = plPoly2_PT14 + Point3d( U(-4.5961941), U(1.9038059), 0);
	plPoly2.addVertex( plPoly2_PT15);
	Point3d plPoly2_PT16 = plPoly2_PT15 + Point3d( U(-1.9038059), U(4.5961941), 0);
	plPoly2.addVertex( plPoly2_PT16);
	
	Vector3d plPoly4_VEC = Vector3d( 0, 0, U(1));
	PLine plPoly4( plPoly4_VEC);
	Point3d plPoly4_PT = _Pt0 + Point3d( 0, U(-18), 0);
	plPoly4.addVertex( plPoly4_PT);
	Point3d plPoly4_PT0 = plPoly4_PT + Point3d( U(107), 0, 0);
	plPoly4.addVertex( plPoly4_PT0);
	Point3d plPoly4_PT1 = plPoly4_PT0 + Point3d( 0, U(18.004792), 0);
	plPoly4.addVertex( plPoly4_PT1);
	Point3d plPoly4_PT2 = plPoly4_PT1 + Point3d( U(-107), 0, 0);
	plPoly4.addVertex( plPoly4_PT2);
	Point3d plPoly4_PT3 = plPoly4_PT2 + Point3d( 0, U(-18.004792), 0);
	plPoly4.addVertex( plPoly4_PT3);		

	if (!nShowProfile){
		plPoly = plPoly3;
		plPoly2 = plPoly4;	
	}

// get ExtrProfiles
	// collect list of extrusion profiles
	ExtrProfile epList[] = ExtrProfile().getAllEntries();
	ExtrProfile ep0, ep1;	
	for (int e=0; e<epList.length(); e++) {
		if (epList[e].entryName() == "Fasebrett")
		{//NF Anfang
			ep0 = epList[e];	
			ep1 = epList[e];	
		}
		//else if (epList[e].entryName() == "Fasebrett")//NF
		//	ep1 = epList[e];	
	}

// get plines from ep's
	PlaneProfile ppEp0, ppEp1;
	if (ep0.bIsValid())
	{
		ppEp0 = ep0.planeProfile();
		PLine plEp0[] = ppEp0.allRings();
		if (plEp0.length() > 0) plPoly = plEp0[0];
	}
	if (ep1.bIsValid())
	{
		ppEp1 = ep1.planeProfile();
		PLine plEp1[] = ppEp1.allRings();
		if (plEp1.length() > 0) plPoly2 = plEp1[0];
	}
		
	
// get erp and pl from entity	
	PLine pl;
	ERoofPlane erp;
	for (int i=0; i<_Entity.length(); i++) {
		Entity ent= _Entity[i];
		if (ent.bIsKindOf(EntPLine())){
  			EntPLine epl = (EntPLine)ent;
  			pl = epl.getPLine();
		}
		else if (ent.bIsKindOf(ERoofPlane()))
  			erp = (ERoofPlane)ent;	
	}
	
// stop execution on missing ents
	if (_Entity.length() < 2){
		eraseInstance();
		return;
	}


// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();	
	//cs.vis(3);


		
// projected vector
	Vector3d vyN = vy.crossProduct(_ZW).crossProduct(_ZW);
	vyN.vis(_Pt0,3);
	
// roofangle
	double dRoofAngle = 90 - vy.angleTo(_ZW);
	
// project pl to roof
	Point3d ptOL[] = pl.vertexPoints(TRUE);
	pl.projectPointsToPlane(Plane(ptOrg,vz), _ZW);

// mid pointof roof
	Point3d ptErp[] = erp.plEnvelope().vertexPoints(TRUE);
	Point3d ptMidRoof;	
	ptMidRoof.setToAverage(ptErp);
	ptMidRoof.vis(1)	;
	
// collect left and right ortgang points
	Point3d ptErpSorted[0];
	ptErpSorted = ptErp;
	ptErpSorted= Line(_Pt0, vx).orderPoints(ptErpSorted);
	Point3d ptLeft[0], ptRight[0];
	ptLeft.append(ptErpSorted[0]);
	ptRight.append(ptErpSorted[ptErpSorted.length()-1]);	

	for (int i = 0; i < ptErpSorted.length(); i++){
		if (abs(vy.dotProduct(ptErpSorted[i] - ptLeft[0])) > U(1) && abs(vx.dotProduct(ptErpSorted[i] - ptLeft[0])) < U(1))
			ptLeft.append(ptErpSorted[i]);
		if (abs(vy.dotProduct(ptErpSorted[i] - ptRight[0])) > U(1) && abs(vx.dotProduct(ptErpSorted[i] - ptRight[0])) < U(1))
			ptRight.append(ptErpSorted[i]);
	}
	
	
	//second points could not be found
	for (int i = 0; i < ptErp.length(); i++)
	{
		int n,m;
		if (Vector3d(ptErp[i] - ptRight[0]).length() <= U(0.1) &&
			ptRight.length() < 2)
		{
			n = i-1;		if (n < 0) 						n = ptErp.length()-1;
			m = i +1;	if (m == ptErp.length()) 	m = 0;	
			double dDist1 = abs(vy.dotProduct(ptRight[0]-ptErp[n]));
			double dDist2 = abs(vy.dotProduct(ptRight[0]-ptErp[m]));
			if (dDist1 > dDist2)		ptRight.append(ptErp[n]);
			else							ptRight.append(ptErp[m]);		
		}
		if (Vector3d(ptErp[i] - ptLeft[0]).length() <= U(0.1) &&
			ptLeft.length() < 2)
		{
			n = i-1;		if (n < 0) 						n = ptErp.length()-1;
			m = i +1;	if (m == ptErp.length()) 	m = 0;	
			double dDist1 = abs(vy.dotProduct(ptLeft[0]-ptErp[n]));
			double dDist2 = abs(vy.dotProduct(ptLeft[0]-ptErp[m]));
			if (dDist1 > dDist2)		ptLeft.append(ptErp[n]);
			else							ptLeft.append(ptErp[m]);		
		}
		
	}


		
	ptLeft =Line(_Pt0, vy).orderPoints(ptLeft );	
	ptRight=Line(_Pt0, vy).orderPoints(ptRight);	
	

	//transform points to plane of lath
	/*ptLeft[0].transformBy(vz * ( -U(10)));//dHeightLath + dHeightCB +
	ptRight[0].transformBy(vz * ( -U(10)));//dHeightLath + dHeightCB +

	ptLeft[1].transformBy(_ZW * ( -U(10))/(sin(90-dRoofAngle)));//dHeightLath + dHeightCB +
	ptRight[1].transformBy(_ZW * (-U(10))/(sin(90-dRoofAngle)));//	dHeightLath + dHeightCB + 
	*/	
		
	for (int i = 0; i < ptLeft.length(); i++)		
		ptLeft[i].vis(5);
	for (int i = 0; i < ptRight.length(); i++)		
		ptRight[i].vis(3);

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

	lstPropString.append(sDimStyle);
		
	Map mapTsl;
	mapTsl.setEntity("erp",erp);


		
// create side board		
	// cutside boardrs at ridge
	Cut ctSideBoard(ptLeft[1], - vyN);
	if (nExplode)
	{
		String sArCut[] = {T("winkelrecht"),T("lotrecht") };
		String sArLCR[] = {T("Left"),T("Center"),T("Right")};	
		lstPropString.append("NH");
		lstPropString.append("K");		
		lstPropString.append("Stehbrett");
		lstPropString.append(sArLCR[2]);		
		lstPropString.append(sArCut[0]);			
		lstPropString.append(sArCut[1]);	

		lstPropDouble.append(U(10));		
		lstPropDouble.append(dHeightSideBoard);
		
		lstPropInt.append(9);	// color
						
		for (int i = 0; i < 2; i++)
		{
			lstPoints.setLength(0);	
			if (i == 0) // left
			{	
				//reportNotice("\n"+ptLeft[0] + "    " + ptLeft[1]);							
				lstPoints.append(ptLeft[0]);
				lstPoints.append(ptLeft[1]);			
			}
			else
			{			
				lstPoints.append(ptRight[0]);
				lstPoints.append(ptRight[1]);			

			}	
			
			tsl.dbCreate("LUX-Stehbrett", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
									lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
			lstPropString[4]=sArLCR[0];	
			lstPoints.setLength(0);					
			/*PLine plSideBoard(vx);
			Point3d ptRef[0];

			plSideBoard.addVertex(ptRef[0]);
			plSideBoard.addVertex(ptRef[1]);
			plSideBoard.addVertex(ptRef[1] + _ZW * (dHeightSideBoard * tan (dRoofAngle)/sin(dRoofAngle)));
			plSideBoard.addVertex(ptRef[0] + vz * dHeightSideBoard);				
			
			plSideBoard.setNormal(-nFlipDir * vx);								
			plSideBoard.close();		
			plSideBoard.vis(i);		
			Sheet sh;
			sh.dbCreate((ptRef[0] + ptRef[1])/2, vy, vz, nFlipDir  * vx, 1,1,dWidthSideBoard,0,1,1);
			sh.joinRing(plSideBoard,_kAdd);
			sh.setColor(nColor);
			sh.setMaterial("NH");
			sh.setName("Stehbrett");	
			sh.setLabel("K");	
			grUS.addEntity(sh,TRUE);// add to group untersicht
			*/
			
								
		}// next i
						
	}
	else
	{

		Body bdLeftBoard(ptLeft[0],  vy, vx, vz, Vector3d(ptLeft[1] - ptLeft[0]).length(), dWidthSideBoard, dHeightSideBoard,1,1,1);
		Body bdRightBoard(ptRight[0],  vy, vx, vz, Vector3d(ptRight[1] - ptRight[0]).length(), dWidthSideBoard, dHeightSideBoard,1,-1,1);	
		bdLeftBoard.addTool(ctSideBoard);
		bdRightBoard.addTool(ctSideBoard);	
		dp.draw(bdLeftBoard);
		dp.draw(bdRightBoard);
	}

	
// create pp's
	PlaneProfile ppErp(erp.plEnvelope());
	PlaneProfile ppPl(pl);
	PlaneProfile pp;
	pp = ppErp;
	pp.subtractProfile(ppPl);
	
	// inner profile, used for counterbatten calculation
	PlaneProfile ppIn = ppErp;
	ppIn.subtractProfile(pp);
	ppIn.shrink(-U(50));
	ppIn.transformBy(vy * U(100));
	ppIn.vis(1);



// collect rafters of roofplane
	ToolEnt tent = (ToolEnt)erp;
	Beam bmAll[0], bmRafter[0];
	if (tent.bIsValid()){
		bmAll = tent.beam();	
	}
	
// calc counterbattens on rafters
	PlaneProfile ppCounterBatten(cs),ppCounterBattenEave(cs);	
	for (int i = 0; i < bmAll.length(); i++)
	{
		String sBmName = bmAll[i].name();
		sBmName.makeUpper();	
		String sFind = T("Rafter");
		sFind .makeUpper();
		if ((bmAll[i].type() == _kRafter || bmAll[i].type() == _kHiddenRafter) && sBmName.find(sFind,0)>-1){
			bmRafter.append(bmAll[i]);
			//PlaneProfilele ppTemp = ;
			ppCounterBatten.unionWith(PlaneProfile(bmAll[i].realBody().extractContactFaceInPlane(Plane(ptOrg, vz), U(1))));			
		}
	}
	ppCounterBattenEave = ppCounterBatten;	
	ppCounterBatten.intersectWith(ppIn);
	
	ppIn.transformBy(-vy * U(50));
	ppCounterBattenEave.subtractProfile(ppIn);
	ppCounterBatten.vis(6);
	ppCounterBattenEave.vis(2);
	

// create counterbattens
	PLine plCB[0];
	plCB = ppCounterBatten.allRings();
	int nIsOp[0];
	nIsOp = ppCounterBatten.ringIsOpening();
	for (int i = 0; i < plCB.length(); i++){
		if (!nIsOp[i]){
			PlaneProfile ppCB(plCB[i]);
			LineSeg ls = ppCB.extentInDir(vx);
			double dCBLength = abs(vy.dotProduct(ls.ptStart() - ls.ptEnd()));
			
			if (nExplode)
			{
				Beam bm;
				bm.dbCreate(ls.ptMid() + vz * dHeightDV, vy, vx, vz, dCBLength, dWidthCB,dHeightCB, 0, 0,1 );
				bm.setMaterial("NH");
				bm.setName("Konterlatte");
				String sCBLabel;
				sCBLabel.formatUnit(dWidthCB,2,0);
				bm.setLabel("L" + sCBLabel);	
				bm.setColor(72);
				
				// check if counterbatten end is closed to ridge, if so stretchto ridge
				Point3d ptRefBm = ls.ptMid() - vz * vz.dotProduct(ls.ptMid() - ptOrg);
				Point3d ptPlIntersect[0];
				ptPlIntersect = erp.plEnvelope().intersectPoints(ptRefBm, -vy);
				if (ptPlIntersect.length() > 0)
				{
					if (vy.dotProduct(ptPlIntersect[0] - (ptRefBm + vy * 0.5 * dCBLength)) < U(100))	
						bm.addToolStatic(ctSideBoard,1);	
				}
				grCB.addEntity(bm,TRUE);// add to groupcounterbatten	
							
			}
			else
			{
				
				Point3d ptRefBm = ls.ptMid() - vz * vz.dotProduct(ls.ptMid() - ptOrg);
				Point3d ptPlIntersect[0];
				ptPlIntersect = erp.plEnvelope().intersectPoints(ptRefBm, vy);
				ptPlIntersect[1].vis(3);
								
				PLine plTmp(vz);
				plTmp.addVertex(ls.ptMid() - 0.5 * vx * dWidthCB - 0.5 * vy * dCBLength);
				plTmp.addVertex(ls.ptMid() - 0.5 * vx * dWidthCB + 0.5 * vy * dCBLength);		
				plTmp.addVertex(ls.ptMid() + 0.5 * vx * dWidthCB + 0.5 * vy * dCBLength);
				plTmp.addVertex(ls.ptMid() + 0.5 * vx * dWidthCB - 0.5 * vy * dCBLength);	
				plTmp.close();				
				Body bdCB(plTmp, vz * dHeightCB, 1);
				bdCB.vis(172);
				dp.color(72);
				if (!_bOnDebug)
					dp.draw(bdCB);
			}
		}// end if nIsOp	
	}

	
	plCB = ppCounterBattenEave.allRings();
	nIsOp = ppCounterBattenEave.ringIsOpening();
	for (int i = 0; i < plCB.length(); i++){
		if (!nIsOp[i]){
			PlaneProfile ppCB(plCB[i]);
			LineSeg ls = ppCB.extentInDir(vx);
			double dCBLength = abs(vy.dotProduct(ls.ptStart() - ls.ptEnd()));
			if (nExplode)
			{
				Beam bm;
				if (dHeightCB - dDBoard> 0)
				{
					bm.dbCreate(ls.ptMid()+ vz * dDBoard, vy, vx, vz, dCBLength, U(48),dHeightCB -dDBoard+ dHeightDV, 0, 0,1 );
					bm.setMaterial("NH");
					bm.setName("Konterlatte");
					String sCBLabel;
					sCBLabel.formatUnit(dWidthCB,2,0);
					bm.setLabel("L48");	
					bm.setColor(72);
					grCB.addEntity(bm,TRUE);// add to groupcounterbatten		
				}		
						
			}
			else
			{
				PLine plTmp(vz);
				plTmp.addVertex(ls.ptMid() - 0.5 * vx * dWidthCB - 0.5 * vy * dCBLength);
				plTmp.addVertex(ls.ptMid() - 0.5 * vx * dWidthCB + 0.5 * vy * dCBLength);		
				plTmp.addVertex(ls.ptMid() + 0.5 * vx * dWidthCB + 0.5 * vy * dCBLength);
				plTmp.addVertex(ls.ptMid() + 0.5 * vx * dWidthCB - 0.5 * vy * dCBLength);	
				plTmp.close();				
				Body bdCB(plTmp, vz * (dHeightCB - U(18)), 1);
				bdCB.transformBy(vz * U(18));
				bdCB.vis(173);
				dp.color(72);
				if (!_bOnDebug)
					dp.draw(bdCB);
			}
		}// end if nIsOp	
	}



	
// declare pp of boardpanels
	PlaneProfile ppBoardPanelContour(cs);
	PlaneProfile ppT(cs);
	
// declare Board elements
	Body bdEl[0];


// set tsl props
	lstPropInt.setLength(0);
	lstPropDouble.setLength(0);
	lstPropString.setLength(0);
	lstPoints.setLength(0);
	lstPoints.setLength(1);	
			
	lstPropInt.append(92);	
	lstPropString.append(sDimStyle);
	
// get rings
	PLine plEave[] = pp.allRings();
	// each eave area
	for (int i=0; i<plEave.length(); i++){


		// filter potentioal ref points on eave pline
		Point3d ptRefPl[0];
		Point3d ptPl[] = plEave[i].vertexPoints(FALSE);
		for (int p=0; p<ptPl.length()-1; p++){
			Point3d ptMid = (ptPl[p] + ptPl[p+1])/2;	
			if (ppErp.pointInProfile(ptMid) == _kPointInProfile)
				ptRefPl.append(ptMid);
		}
		
		// sort points of plEave
		ptPl = Line(_Pt0, vy).orderPoints(ptPl);
		
		
		plEave[i].vis(i);
		
		// filter potentioal ref points on roofplane
		Point3d ptRefErp[0];
		Point3d ptErp[] = erp.plEnvelope().vertexPoints(FALSE);
		for (int p=0; p<ptErp.length()-1; p++){
			Point3d ptMid = (ptErp[p] + ptErp[p+1])/2;	
			ptMid.vis(p);
			PlaneProfile ppEave(plEave[i]);
			ppEave.vis(3);
			if (ppEave.pointInProfile(ptMid) == _kPointOnRing){
				ptRefErp.append(ptMid);
			}
		}
		
		// get width of part area
		Point3d ptPl2[] = Line(ptOrg,vx).orderPoints(plEave[i].vertexPoints(TRUE));
		double dEaveWidth = abs(vx.dotProduct(ptPl2[0] - ptPl2[ptPl2.length()-1]));
		
				
		// sort potential refpoints and take closest
		ptRefPl = Line(ptOrg,-vyN).orderPoints(ptRefPl);
		if (ptRefPl.length() > 0)
			ptRefPl[0].vis(3);

		// sort potential refpoints and take closest
		ptErp= Line(ptOrg,-vyN).orderPoints(ptRefErp);
		if (ptErp.length() < 1)
			continue;
			
		ptErp[0].vis(2);

					
		Point3d ptStart = ptErp[0];
		double dMinDist;
		if (ptRefPl.length() > 0 && ptErp.length() > 0)
			dMinDist = vy.dotProduct(ptRefPl[0]-ptErp[0]);
		else
		{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect user input.") + "\n" + 
		"Es handelt sich vermutlich um ein Pultdach." + "\n" + 
		"Bitte zeichnen Sie die Grundrißlinie im Firstbereich über" + "\n" + 
		"diesen hinaus und wenden Sie das TSL erneut an." + "\n" +
		"Die Schalungsbretter im Firstbereich sind anschließend" + "\n" +
		"manuell zu verbinden oder zu strecken" + "\n" +
	"*****************************************************************");
			continue;
		}
		double dMaxDist;
		if (ptPl.length() > 0)
			dMaxDist = vy.dotProduct(ptPl[ptPl.length()-1]-ptPl[0]);
		else
			continue;
		int nNumBoards = (dMaxDist-dProfileWidthNetto[0]) / dProfileWidthNetto[1] + 1;
		int nNumEaveBoards = (dMinDist-dProfileWidthNetto[0]) / dProfileWidthNetto[1] + 1;// + 0.99


		
		Line lnEave(ptStart, vx);

		CoordSys cs;
		cs.setToAlignCoordSys(_Pt0, _XW, _YW,_ZW, ptStart, vy,vz,vx);
		plPoly.transformBy(cs);
		plPoly2.transformBy(cs);
		plPoly.transformBy(vz * dDBoard);//U(18)
		plPoly2.transformBy(vz * dDBoard);

		
		Point3d ptBmCen = ptStart;	
		
		
		Map mapLeft, mapRight;
		
	//loop over number of boards from eave to ridge	
		for (int n = 0; n <= nNumBoards ; n++){

			int bIsLeft, bIsRight;
			
			// collect intersection points on both sides of board			
			Point3d ptIntA[0];
			Point3d ptIntB[0];
			ptIntA = plEave[i].intersectPoints(lnEave);
			
			if (n==0)			
				lnEave.transformBy(vy * dProfileWidthNetto[0]);					
			else
				lnEave.transformBy(vy * dProfileWidthNetto[1]);	
			ptIntB = plEave[i].intersectPoints(lnEave);	
	
			if (ptIntA.length() < 1)
				continue;
			
			//loop over intersectionpoint couples
			for (int m = 0 ; m < ptIntA.length(); m++){					
				Point3d ptLast = ptBmCen; 	// cache the last point		

				// check if board has left and/or right edge to roof
				if (vx.dotProduct(ptMidRoof - ptIntA[m]) > 0)
					bIsLeft = TRUE;
				else
					bIsLeft = FALSE;
				if (vx.dotProduct(ptMidRoof - ptIntA[m+1]) < 0)
					bIsRight = TRUE;		
				else		
					bIsRight = FALSE;
					
				// check max length on eave and ridge side of board
				double dDistA, dDistB;
				dDistA = vx.dotProduct(ptIntA[m+1] - ptIntA[m] ); 
				if (ptIntB.length() < 1)
					dDistB = dDistA;
				else
					dDistB = vx.dotProduct(ptIntB[m+1] - ptIntB[m] ); 
			
				// calculate beam length
				double dBmLength;
				if (dDistA < dDistB){
					ptBmCen = (ptIntB[m+1] + ptIntB[m])/2 - vy * vy.dotProduct(ptIntB[m] - ptIntA[m]);
					dBmLength = dDistB; 
				}
				else{
					ptBmCen = (ptIntA[m+1] + ptIntA[m])/2  ;									
					dBmLength = dDistA; 
				}	
			
				// subtract width of sideboard(s) and wall offset if applicable
				dBmLength = dBmLength - dWidthSideBoard * (bIsLeft + bIsRight);
				if (n > nNumEaveBoards)
					dBmLength = dBmLength + dWallOffset;

				// transform polyline from last location
				plPoly.transformBy(ptBmCen - ptLast);	
				plPoly2.transformBy(ptBmCen - ptLast);	
				
				
				if (nExplode)
				{
					Beam bm;					
					if (n==0)
					{
						bm.dbCreate(ptBmCen, vx, vy, vz, dBmLength , U(146),dDBoard, 0, 1,1 );
						if (ep0.bIsValid())	bm.setExtrProfile(ep0.entryName());	
					}
					else
					{
						bm.dbCreate(ptBmCen, vx, vy, vz, dBmLength , U(146),dDBoard, 0, 1,1 );
						if (ep1.bIsValid())	bm.setExtrProfile(ep1.entryName());	
					}					
					bm.setMaterial("NH");
					bm.setName("NF");
					bm.setLabel("NF");
					Entity ent;
				// set color for traufe
					if (bIsRight && bIsLeft)		
						bm.setColor(31);	
						
				// do for left side ortgang			
					else if (bIsLeft)
					{
						bm.setColor(31);
						
						//do only if has at least one board and board length defined
						if (mapLeft.hasEntity("bm0") && dBoardLength > 0)
						{
							ent = mapLeft.getEntity("bm0");
							Beam bm0 = (Beam)ent;
							// calcthe board length
							double dMyBoardLength = U(57) + vy.dotProduct(ptBmCen - (bm0.ptCen() - vy * 0.5 * bm0.dD(vy)));	
							
							// do only if max length exceeds orlast board reached	
							if (dMyBoardLength > dBoardLength || n == nNumBoards)
							{
								// append it if it the last board
								if (n == nNumBoards)
									mapLeft.setEntity("bm" + mapLeft.length(), bm);	
									
								// now create a board, append all boards from map
								lstBeams.setLength(0);
								for (int b = 0; b < mapLeft.length(); b++)
								{
									ent = mapLeft.getEntity("bm" + b);
									lstBeams.append((Beam)ent);
								}
								tsl.dbCreate("LUX-Ortgangtafel", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
									lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
								
								// reset map
								mapLeft = Map();
							}				
						}// endIf has entity bm0
						mapLeft.setEntity("bm" + mapLeft.length(), bm);
					}
					else//(bIsRight)
					{
						bm.setColor(31);
						
						//do only if has at least one board and board length defined
						if (mapRight.hasEntity("bm0") && dBoardLength > 0)
						{
							ent = mapRight.getEntity("bm0");
							Beam bm0 = (Beam)ent;
							// calcthe board length
							double dMyBoardLength = U(57) + vy.dotProduct(ptBmCen - (bm0.ptCen() - vy * 0.5 * bm0.dD(vy)));	
							
							// do only if max length exceeds orlast board reached	
							if (dMyBoardLength > dBoardLength || n == nNumBoards)
							{
								// append it if it the last board
								if (n == nNumBoards)
									mapRight.setEntity("bm" + mapRight.length(), bm);	
									
								// now create a board, append all boards from map
								lstBeams.setLength(0);
								for (int b = 0; b < mapRight.length(); b++)
								{
									ent = mapRight.getEntity("bm" + b);
									lstBeams.append((Beam)ent);
								}
								tsl.dbCreate("LUX-Ortgangtafel", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
									lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
								
								// reset map
								mapRight = Map();
							}				
						}// endIf has entity bm0
						mapRight.setEntity("bm" + mapRight.length(), bm);
					}
					
					
					// relocate body dependent from sideboard and wall offset
					bm.transformBy(0.5 * vx * dWidthSideBoard * (bIsLeft - bIsRight));
					// additional action if it is a ortgang board
					if (n > nNumEaveBoards)
						bm.transformBy(0.5 * vx * dWallOffset * (bIsLeft - bIsRight));
						
					if (n == nNumBoards)
						bm.addToolStatic(ctSideBoard);
					grUS.addEntity(bm,TRUE);// add to Untersicht		
					m++;
					ppBoardPanelContour.unionWith(bm.envelopeBody().extractContactFaceInPlane(Plane(ptOrg, -vz),U(10)));
				}
				// create body
				else
				{			
					Body bd;
					if (n==0)	bd = Body(plPoly, vx * dBmLength, 0);
					else			bd = Body(plPoly2, vx * dBmLength, 0);
					
					// relocate body dependent from sideboard and wall offset
					bd.transformBy(0.5 * vx * dWidthSideBoard * (bIsLeft - bIsRight));
				
					// cut at ridge
					bd.addTool(ctSideBoard);
								
					// additional action if it is a ortgang board
					if (n > nNumEaveBoards)
						bd.transformBy(0.5 * vx * dWallOffset * (bIsLeft - bIsRight));

					
					// display board			
					if (n<=nNumEaveBoards)		dp.color(31);
					else								dp.color(31);							
					if (!_bOnDebug)				dp.draw(bd);
				
					//always point couples to be checked	
					m++;
					ppBoardPanelContour.unionWith(bd.extractContactFaceInPlane(Plane(ptOrg, -vz),U(10)));
				}// end body display

			}// next m														
		}//next n board
		
		// bring polylines back to origin
		cs.setToAlignCoordSys(ptBmCen, vy,vz,vx, _Pt0 - _YW * U(18), _XW, _YW,_ZW);
		plPoly.transformBy(cs);
		plPoly2.transformBy(cs);
		
	
		//calculate boardpanel contour
		double dMaxPBC = U(2460);
		Point3d ptBPC = ptErp[0] + vy * (dProfileWidthNetto[0] + (nNumEaveBoards)*dProfileWidthNetto[1]);
		ptBPC.vis(2);
		//ppBoardPanelContour.joinRing(plEave[i],FALSE);
		PLine plSub(ptBPC  + vx * 0.6 * dEaveWidth , ptBPC  - vx * 0.6 * dEaveWidth , 
					   ptBPC  - vx * 0.6 * dEaveWidth  - vy * dMaxPBC, ptBPC  + vx * 0.6 * dEaveWidth - vy * dMaxPBC);
		plSub.close();

		ppBoardPanelContour.joinRing(plSub,TRUE);
		LineSeg lsBPC = ppBoardPanelContour.extentInDir(vy);
		double dLengthBPC = abs(vy.dotProduct(lsBPC.ptStart() - lsBPC.ptEnd()));
		int nNumBoardPanels = dLengthBPC / dMaxPBC + 0.99;
		// stamp boardPanels from it
		dp.color(78);
		
		PLine plPBC[] = ppBoardPanelContour.allRings();
		for (int q = 0; q < ppBoardPanelContour.numRings(); q++){
			for (int p = 0; p < nNumBoardPanels ; p++){
				plSub.transformBy(vy * dMaxPBC);
				PlaneProfile ppSub(plSub);
				ppSub.intersectWith(PlaneProfile(plPBC[q]));
				if (ppSub.area() > U(1000)){
					LineSeg lsSub = ppSub.extentInDir(vy);
					String sDx, sDy;
					sDx.formatUnit(abs(vx.dotProduct(lsSub.ptStart()-lsSub.ptEnd())),2,0);
					sDy.formatUnit(abs(vy.dotProduct(lsSub.ptStart()-lsSub.ptEnd())),2,0);
					dp.draw(sDy + " x " + sDx, lsSub.ptMid(), _XW, _YW, 0,0);				
					dp.draw(PLine(lsSub.ptStart(), lsSub.ptEnd()));	
					dp.draw(ppSub);
				}// endif
			}// next p
			plSub.transformBy(-vy * nNumBoardPanels  * dMaxPBC);
		}// next q
		
	}// next i: looping over every ring of projected area
	
	//dp.draw(scriptName(), _Pt0, vx, vy, 0,0,_kDeviceX);


	ppBoardPanelContour.vis(2);


	if (nExplode)
	{
		eraseInstance();
		return;
	}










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
M"`&:`<T#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`"'@9-`#1R=QX'8
M'_/^?QI7ZL?D1RR8&3^`K!MR96Q716E?^9K1(0D\@/R(?D'IWK0D6"(8WN.!
MTS6<Y6T0T@D<N?8=*E*PQ\2?Q-^%*3Z(:&2/O/'0=*<580BC)YZ?SIL`8')/
M4>M"8#:8$L#.&^7IWI-VU`?-)@\?>_E4J[=QWL$=P>C<_P"?\_XUIS-;A9/R
M+`<$XZ'T/^?Y52=R6FAU,04`(2!U(%`$4ES&@'.2?2E<!JW&0.!D]^U3S!U)
M=I/WF)]AQ_\`7_6J'?L-=0H&!BF#;9&<*"1@&IDDUJ',R(*6.3^=9WL'Q#P,
M#`J2DK"T##.#_/VHM<5[!0,8PP<BFC)JPX'(S2-$[BT#%V93+-M'>M%"VK);
M(1"-Q).1[CK0Y=$2E<EZ=*S+2L%`P)"]:-Q-V&I)YF<=J;C82=Q2,C%(;5Q@
MX)XYK6+,T+5C*DG^L;ZF@"P3A%)]!T^E9M78`L9?E^!_=I-VV&D3!2>%&?:H
MW*V%)"\+AF]>P_S_`)]*O2)-V]A.^3R3U-0W<:5@H*&'Y6XI[F3T8\8&"<,W
M4`'@?6GHBKWV`Y)RQR:3=QI6"D4(2%ZG%-1;%<8T@Y`R15J`FQA<GI@5=D2:
M-,`H`*`&??)'\(Z^_P#G_/>D/8;(^`?05E*5W9#2L56)D?IR>@II6T`69A$O
MEIU(^8UHE8DAC52WSMA:'>V@$\S_`,`Z5DEU98D4>\Y/042=A(=,_P#".G>E
M%=1LA]2>@JQ#1(&X/RXZ?Y_S^%6E8D>'*\=12<;C3'E-W*X!]/\`/^?I4:K<
M9(<0IQU_G4?$Q[$!.3DUH(4_+D=^]+<!T;LHQC<OH>E,";SL8V9^C<__`%_U
MJK@-:9SWQ]*+A883U[YZT`,D7>O\J`&Q-QM8\CL:F2ZD,NP/N7:>HJHL$),X
M&`.6]*'*P$.,\M^59.5RE'N.I%@3CDG%`",>G;^?^?U^E.W]?U_7J2V,)[=!
MZ"F2.0\8I,J+'$9&*0VKC%.&P:K<S3LR0D#Z^E791*;N-Z_>_*LW)L:CW%I%
M!0`QY`@IJ-R6^Q'M+\OP/2M4B20<=*=E:P#ZQ:LRQKCO0B9+J)6R=Q%23_6-
M]33`N1C*CZ+_`"J)[#0\+E=Q.%]:S42F["%LC"C:OZFFY6T1-FPZ=*DJU@H&
M)D9QWHL]Q`1D8H!JZ&J=N0:JUR(NPAE]!5J"'<>A)0'O6<EJ4MALJY7/<54'
M9V$T0UJ2%`&G0`4`-;D[1QQR?2@:TU$8X&T5E.5M$-+J5)7WG`Z"E%6!DB1L
MD991ER./:M4A,J8)//US3$/#[%X&"1@>N/\`/^-2U=CV"(.QVJ>.^>@HDTEJ
M"1*TGEJ%.`2.,5FHJ6H[V(P"<8YS5/0"22U9D&UN1R1ZFJ2L)E1E*G##!JA"
MJY`Z97^5`%U1L3<W''2L)2YG9%I6(FR[9(Q5)6$"C!SUIV`7`%,`I@'-`!Q0
M`9H`4#UH`@E4HVX<?XT]]!,E5NC*<<=CTK/9D$B@`<?G4,TBD+04(3B@0S<>
MO?\`E_GU_P#U51+8F<]:`?<*"0&3]T@8[]:/4:)>V:DT&N,C--$274$/YT,(
MCJ18=.30+8B:0GY%Z_I5J/4ENX*F.3RWK6B0AU,`H`53VJ)QOJ-,=619&1M;
M':KBS)Z,JR?ZQOJ:U&7(B%4$@GA<#\*F5K:@..6.6.3Z=A63E<I1[A2*"FDV
M(C9QCKCVZ_\`UO\`/X5:AW$V,W#.0/SJ[$DRMN7-8M6=BT(X[T(F2ZD+#!K9
M.Y*)H_\`5K64MS1;#J@9!(FT\=#TK>,KHAJPVJ$:=`#6.!@?>/2@:0AP@P.I
MJ)2Y4/<K32?P@_6LXKJQL9&K%P0.`:M;B+(8BM"1<(V<@9/7CK2`BEM@Q+*V
M"?6C1(",@P@X!`'?U/\`A_GZQ;F*V("2QR3DFK2L2`8J<J2/I3`G2[9>'&[W
MH`DDVS`DYP0,>H__`%\4`"X"A0..W%)ZZ#LT,8G.":FR0Q/H*8!SWH`.*`#Z
M4`%`!Q0`<T`'XT`(0",8XH`C3*/L/?I0U?4EHF0X.*R818I;T/\`G_/^30D6
MV,ID!0(0L%Y)IVN5TL`0N1NX']WN?\_YYH]`2)0JJ,G''0>G^?\`.*I*VK!L
M7))YX%1*5QQ"I*&$;3Q3W,FK,4N%&?YT6N7S$$CGN"`?;DUHHV)%@.=W8>E5
M8"6F`4`%`!0`X'(]ZQDK,M,&&1BI0FKE69,'</QK:+Z$(L1D!.3CA?Y425T4
M@,JCIS4J'<?,,,K'IQ5**0KC"2>IJA!0`4`.C;:WL>M3)70T[$]8E$3KVJDS
M-Z,6(\%3U%.:ZEQ9(*@H1EW*133L[B97(P<'M6Y!IT`,Y5BQ&0?3M2;MJ5HU
M8@DF^7(.2:QLV]1VL0`%C@<DU8B[''Y<>._>J2L)C*H0'K0`9VC)/2L7.[T*
ML.#`]>*U)(WMHWY7Y3[4P*[V\B'ID>HH`>D83D\M0-*XXGG'4^GI]:ENPUY!
M@XY//^?\_2HYM1K05OF&>XK3<G;09S2&'XT`%`!S0`<4`'TH`/K0`<4``]J`
M&3)E,^G/^-"$$;[EZ_,.M3)69+''\34@)\Q[`?7FGH,:>6VC+$]B>!3\P)(X
ML8/4XZ^GT_S_`(4:R&29`.%ZT[J.PKW$`YR3DUFW<I*PM(H*`$(R,4$M7&H!
MO&X?3/:M(LA$5UV_WC_2M!B6_P#%^%`$U`"8'H*`$V+_`'1^5`#J``'!I-70
M(?6!H,D7(/H>M-,SDK:C6XCQZ8'Z5LG<".F`4`%`!0`4`%`$L39&T]1TK*<;
M:E)CR,C%0@DKD7W6##M6BU5B$[$H((!'>LVK.QH+2&-:,.<YQ^%6I6$U<N5L
M0%`%>2W!^Y@>U0T]T4G86.$Q'</F/Y?Y_P`\TTNH73)-P/!X/H:H5B.@0=ZR
MG+HBDB"5]QP.@I15ALGK8@,X[T`-9R>IX'Z4AI=QG7IQZG%0Y6*%`Q6;=P%H
M&)NPW\ZT@Q/41EP?8U3)&\4AA]*8!CU-`!Q0`<T`&/>@`XH`.:`%X`ST!-`$
M#9BDR.A[?TI[Z$LE^AR/6LB=A,,_'W5_4T]$4E<E5%5>F!Z?X_Y_.FEU8[V%
M)+=.!ZTG+HA)7`<#`J"TK!0,0L!183=AJ;W((^Z.Y[_Y_P#U5HH=R;L>1BLV
MK:%#7'?\Z:(DNI!<<JOU.?TK6+N)!;]&_#^M4,E(/K0`TJ3_`!?S_P`:`%"X
M[_SH`=0`4`*I[5G./4I,=68R)P<$5I%F>S(ZT&%`!0`4`%`!0``D'(ZT-7`L
M*=R@U@U9EH:X[T)D2742,X;;V/2JEJKCBR2H+"@"U709A0`4`%`",`5((R*`
MV*^,=/RI/R*O?<CDD)7&"IS@UBHV95K[#$4LV!5DDY(45H3N-)]?R[FE<K;^
MOZ_R#&>N/I6;EV'ZBU`PH`:26.`./\]?\_UJXQ);'J@&>]:)6%<3'!4_@:`?
M<C/!QBD,.:`"@`^@H`.:`#B@`^E`!]:`%&.G:@!KKO7!H`CB)!,9'-*2ZDM$
MZ-C@C/I4II"3%QDY;\JERN4H]Q:184`,:3'X]/7_`#_GO34;DMBK&3S)^7^-
M:J-B26J`0C-1*-T-,;]:R*(I$R"I_.J3,VK,C@!&X'@Y%;#'L2.F?\_A0`BE
MO?\`S^%`#QWH`6@`H`*`%5P^<=0<&L)*S+3N*PR/I20I*Y`PQ6T7<A"50PH`
M*`"@`H`*`'QMM;!Z&HFKH:9,?0UD4U<B=>U7%F>S'HVX<]1UJ9*S-$[CJ0RU
M709A0`4`%`"'H:`(:`&NH;.:EQN.XG`X44TK#U>XW)SQ^?I2;L'D*!CZUDW<
M8M(8A./<TTKB$"EL'/T/^?\`Z]:*(FR0#``':K)%H`:PR..HZ4#0UN1N'XTF
M&V@SZU(PXI@'-`!CUH`*`#F@`H`/I0`HZ@GM0!%,F1N'XTT)CD;<N>XZUFU8
MEDH.14,T3N&0.M`7L,^9SA>W!/8?Y_PS5J)+=R1$"].3ZGK6HA]`!0`4`-8=
MZQFK,I,:PR/>I025R/@9[$]ZUB^A"&^8<\$?I_C5C';B>@]_\\T`.H`*`"@`
MH`@W^5.W<$\BIDKH:=BR#D`CN,UB6,=?R-4F9M69$1@UL`4`%`!0`4`%`!0!
M-$V5P>HK&:LRDQS#(^E2@DKD6=K!OSK3=6(3)JS-2U709A0`4`%`"'H:`("<
M4`,9N,DX'K_G^=*Y5K;B8SUR!GIFH<NPQ0`!@<"LQBT`-).=HZ_Y_P`_Y!JH
MQN)L<J?WNM:I6);'4Q"T`%`!0`T_*<]C2*W1&R[32`3/H*`#F@`XH`/I0`8]
M:`#B@`Y[4``X-`!U&/RH`A_U4G^R?\_I0]42T3`XY!X-9B3LQ/O<N=J^G<U<
M8C)P`!@#`JP%H`*`"@`H`2DU?0!IZU@U8L8X[CO33(DK:D>.>AZ?WC6R=Q(=
MCZ_F:8Q<?YS0`M`!0`4`5IO]:?P_E0!9A.8E]<?UK*:MJ4F/(R,5`VKD+K^8
MK2+,]AE:#"@`H`*`"@`H`525.12:OH!.""`1TK!JVA8UU[]C33(DK#5?9P1D
M=JMQYM1IE^M!!0`4`(2`.:`(GDSPM`TKD1/KR?2I;&M-@`YR>36;E<=A:D8A
M('U]*+`)RYXSM]:TC'N2V2``=*T)%H`*`"@`H`*`$(R.:`V&XR"#U%(I]R/G
MTI`'XT`'%`!S0`<4`&?2@`YH`.*`%%`#73<F":`&1,?N$?=I274ABL.]$7T!
M%D=*L8M`!0`4`%`!0!"7"N`?XF/]*B:OJ-,?[&LBFKD9X.#5IF>S%K484`%`
M!0`4`5IO]:?P_E0!-&2(01V7_P!FI-7`E!##(K%JS+$<9&>]")DNI"PP:V3N
M2A*8PH`*`"@`H`*`)HE<`Y4XK.:ZC3'GD8K,IJY'T.,#\15IF6Q>K4H*`&LX
M7ZT`0,Y8_P">*5QV[C.3TX![]S4N5BA0,#`K)NX"T#&EO3\_\_Y^O2FE<0J+
MD9;UR*U2L2V250@H`*`"@`H`*`"@`H`:P[]Q0-=AK#/S#I28#.*D8?A0`?6F
M`<4`'-`!CU-`!Q0`<T``X_&@"*9<'>.#WIH3'@AUR!QZ5FU9DLG4Y4&M$[C'
M4P"@`H`*`"@"K<CY2>X;^?\`^J@!T#[TP3EAZUC)69:9(PR/<5*)DA@K6+Z$
MH6K&%`!0`4`5IO\`6G\/Y4`3)_J!_N_UH`(FP<$\&HFKH:9-619&Z_D:J+,F
MK,BK884``!)P!F@"1;>1NV/K0!,MH/XFS]*`)EB1.BB@!V*5@(9%VMGL:RDK
M,M,C(!J;B<;ENN@DB>4#H?QH#<A9N3G.?0=?\_K2;*V_K^K_`-;B8SR?7@>E
M9N78=AU0,"<4`,R6.,?KQ_GV_GVM1)N2*N.3U-:)"N.IB"@`H`*`"@`H`*`"
M@`H`*`&$8.#T-(K=#&&TXI`)S0`8H`/H*`#F@`XH`,^E`!]:`#I0`=L8H`A!
M\N0J3\M#5T2T3H=K8/>IB[$DU:%!0`4`%`!0!6NONG_>'\C0!%`Q60G&>.:3
M5U8:=BW6!8QQ@Y'>FF925F%;)W&%,`H`*`*TW^M/X?RH`F3_`%`_W?ZT`,H`
MFC;<,'J*QDK,M,<1D8J0:NB,1[W`S@^]:Q9FB=;5`/FR:L9,J*O10*`'4`%`
M!0`4`(PW#!I-75AK0K$8.*P+'/(6X%=!"1'DG[I[=?2I;L/T%`Q]:R;N,6D,
M0G''?_/^<?\`ZZ:5Q"*I8Y;.,?Y^G^?K6BC8ELD``Z"K$+0`4`%`!0`4`%`!
M0`4`%`!0`4`(1D8H!#",C_:%(K89]:D`X%`!SVI@'U-`!0`<T`&*`#/H*`%!
M(H`9(@9>O(Z4"&QL6&UL97C_`#]*F2ZDLL1MD8/4546"'U0PH`*`"@"M=?=/
M^\/Y&@"*#[_X4`65]/RK.:ZE)CB,C%9C:N1]#@U<78SV%K484`%`%:;_`%I_
M#^5`$\2EH0%&3M_K0`];5C]X@4`3+;HO3KZTI*ZL`QA@D5AL6,8?Q#K33)DN
MI9C<.N>_<5LG<0^F`4`%`!0`4`%`#'C#'.<5$HW&G8K#D#C`ZTG(H=68PH`;
MDGA?\_X?YZ=:I1%<<BX`)'/7Z5JE8FX^F(*`"@`H`*`"@`H`*`"@!`03C/.<
M4`+0`4`%`!0`UAR"*!KL,<<Y[&I8(;0,.:`#B@`^@H`/K0`<4`'/:@`Q0``C
MI0!%*"CAQQSSBGOH)DBMT9:SV9.Q.#D9%:K48M`!0`4`5KK[I_WA_(T`16_W
MS]*`+%`#P<C-825F6G<:XR,T(F2ZC16L7T)0M4,*`*TW^M/X?RH`M6?\'^Z?
MYF@"Y0`4`1RKN&1U%1-7U&F0UD6(C>7)U^4]:N+,FK,M=:U&+0`4`%`!0`4`
M%`%6N<T$)Q0`@!<]L#O_`)[^_P#*M%$ELD50O2M"1:`"@`H`*`"@`H`*`"@`
MH`*`*MQ]QO\`?_QH`C2:1!P<J/6@"PERC<'*GWZ4`2@@C(((]10`M`!0`S`!
MVGH:13UU&$$'%(`(I`)Q3`.:`"@`H`.:`#B@`S[4`##<,&@")28WV,3CM_G^
M=#5U<EHGC.#M-3%B1+6@PH`*`*UU]T_[P_D:`(K?[Y^E`%B@`!P:4E=#3L/K
M`L8PP>.E4F9-685JG<84P*TW^M/X?RH`M6?\'^Z?YF@"Y0`4`%`$$B[3GL:Q
MDK,M.Y&1D5(FKDEO)D;#U'2M8OH0B>K&%`!0`4`%`!0!3+=`._?_`#_^K^58
M*-R[BJG=OQ'^-:I6);)*H04`%`!0`4`%`!0`4`%`!0`4`%`%6X^XW^__`(T`
M-A_X]YO^`_SH`C"[B!TS0`[;+$<KG\*`)$NNSKGW%`%A65URIR*`%(R*!IV&
M,,CW'6DPV&<4AA]*`#'K0`<4`'/:@`^IH`*`#F@`Q[T`-E3<G'4=*!"1OO7G
MJ.M3)69++"-N'N*J+N"'50PH`K77W3_O#^1H`;8_Z_\``T`7GA5NG!H`A:)E
M]Q0`BGM6<UU*3`C(Q68VKC!QQ6D69(6M"BM-_K3^'\J`+5G_``?[I_F:`+E`
M!0`4`(PW#!I-75AK0K$8.#6!8UL@AA33,Y+J6D8.H85LG<!U,`H`*`"@`H`K
M!0/<^M)*P7'4P"@`H`*`"@`H`*`"@`H`*`"@`H`*`*MQ]QO]_P#QH`;#_P`>
M\W_`?YT`-3[Z_44`6:`&-$C=1@^HH`=;#$;#T8_TH`FH`:>#G\Z0UKH,8!3Q
MT-)C0WGZ4@#\:8!GVH`.:`#B@`^@H`.>]`!Q0`M`$#KY;AP!C/2GOH)HF4X(
M8="*S6C(V)@<CBM2A:`*UU]T_P"\/Y&@!+'_`(^/P-`&C0`4`,:-6[8/M0!$
MZ[3BL&K.Q:U(W'>A$R74:*UB[DHKS?ZT_A_*J&6K/^#_`'3_`#-`%R@`H`*`
M"@".5<C(ZUG-=2DR&LQA$WER8/0U<69[,M5J,*`"@`H`*`(*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@"K<?<;_?_`,:`&P_\>\W_``'^=`#4^^OU%`%F@`H`
M+?[K_P"^:`):`$H`:1U7\J0_,C(/>D,.*`#GM0`?4T`'%`!S0`?C0`?04`'-
M``R[E(]J`(HCM)1N.>*4EU):+$;?PG\*(OH)$E6,K77W3_O#^1H`2Q_X^/P-
M`&C0`4`%`#77<N*F2NAIV*_3@UB41D;35)F;T8TVSRR%APIQS6PRW#"(@.<D
M#%`$M`!0`4`%`!0!7D7:WM6$E9EIC&&1[TD*2N2P2;EVGJ/Y5M%]"$350PH`
M*`"@""@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`JW'W&_W_\`&@!L/_'O-_P'
M^=`#4^^OU%`%F@`H`+?[K_[YH`EH`*`$(R.*!H8PR-WYTF&V@RD,.:0!Q3`,
M^E`!]:`#B@`H`,>M`"YH`BE3/S*.130AR/O&?XAUJ&K$LG5MPJT[@B"Z^Z?]
MX?R-,8EC_P`?'X&@#1H`*`"@`H`AE7^(?C64XVU*3(B,C'?M4`U<=;R8.P]#
MTK6+Z$(LU8PH`*`"@`H`*`&NNX8J9*Z&G8KG@UB6-Y1@RU29G)6+:L&4$=#6
MR=P%H`*`"@""@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`JW'W&_W_`/&@!L/_
M`![S?\!_G0`U/OK]10!9H`*`"W^Z_P#OF@"6@`H`*`&G@Y['K2'NB-@0>.E(
M8GUH`*`#F@`Q[T`'%`!S0`<4`%`!]:`(3^ZDSCY31:Z$R=3M;VJ$[$;#+K[I
M^H_D:U*%LHW$NXJ0,8YH`OT`%`!0`4`(1D8-#5P*[KM;%8-6=BQCC!W"A$27
M4LQ/O3/<=:V3N)#Z8PH`*`"@`H`*`(I5_B%9374I,B(R,5`VKA`Y1]IZ&M(L
MSV+5:#"@`H`@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*MQ]QO\`?_QH`;#_
M`,>\W_`?YT`-3[Z_44`6:`"@`M_NO_OF@"6@`H`*`&O]PT!L-^\",\BD5YC,
M8I`'X4`'-`!Q0`?2@`QZT`'%`!S0`=J`$<!QSWH`CB)!*-U[4I+J0T6[<J25
M(Y]:(OH")P`!@#`%6,6@`H`*`"@`H`9(NY?>HE&XTR"LBAJ-Y4F>W>KB^IGL
MRWUK48M`!0`4`%`!0`E`$#KM;':L&K,M$;C(SW%")DNI/#)O7!^\*UB[DHEJ
MAA0!!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`5K@?(_L0?\`/YT`-@!-O-CV
MH`CZ4`:#0_W30!$RE>HH`2W^Z_\`OF@"6@`H`*`&R?<-`%97VW#KZL:!KL3.
M`1N'>DP\AO-2,*8!0`<T`'%`!]!0`<T`'%`!F@".93@,.HIH3'HV0''7^M9M
M69++J,'4,*T3N,=3`*`"@`H`*`"@"&5<'([UC-6929$PR/>I025R2W?^`_A6
ML7T(1/5C"@`H`*`"@`H`:Z[E]ZF4;H:=BOTK$L:"8W##I519DU9EL$,,@Y!K
M88M`$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!7GZ2?0?TH`CMNLO_7,T`,H
M`U:``@'K0!5BZR?]=#0!)0`4`%`#9/N&@"C+_K7_`-XT`7%X5<G.Y03_`)_"
MD5NO0:P(.":0"<4@#Z4`'U-,`XH`.:`"@`H`.30`'&`#0!"#Y4F/X3WH:NB6
M687V/[&IB[$[%NM"@H`*`"@`H`*`$(R,&DU?0"NP*G%8-6T+&-\K!A33(DK%
MF-PZ`_G6R=P'TP"@`H`*`"@`H`AE7^(5E-6U*3(B,C%0-JXZ"3!V'OT]JUBS
M-%FK&04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%>?I)]!_2@".VZR_\`7,T`
M,H`U:`"@"LBE6D!_OD_G@T`/H`*`"@!LGW#0!1E_UK_[QH`OPJ&4`_\`/-?Z
MT`M!K+G(/WA2*V(_I2`.:`#B@`SZ"@`YH`.*`#Z4`'UH`.*`&R)O7W[4`-B;
M(V'[P_7_`/52DNI#+D$FY=IZC^5.+Z`B:J&%`!0`4`%`!0`R5=RY[BHFKZC3
M(",C!K(IJXD3>7)ST/6KBS/9ENM1A0`4`%`!0`4`(1D8-)JX%=EVG%8M698Q
MA_$.HH3)DNI8B?>F>XZULG<E$9.&P>#V![TQBT`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`5Y^DGT']*`([7K+_US-`#*`-6@`H`K9_TB8?3^5`#Z`"@`H`;)]PT
M`49?]:_^\:`+\*Y"\D$1KT_'\*`%D5\AL`^I''Z?Y^E`UV(G'<=#4L8WZT`'
M%`!S0`4`%`!S0`<4`'TH`4>]`$,JE&WJ<'O1OHQ,E1\8=:C9DO0NJP901T-:
MIW&+0`4`%`!0`4`%`$$JX.1T-8R5F6F1,,C/I21,EU)K=\C:>HK6+Z$HFJAA
M0`4`%`!0`4`,D7<ON*B:NAID%9%D9!!XJD9-6+K*&&&`(]#6PR,P@#Y#CV/(
MH`:05SN&`._:@!`<C(H`6@`H`*`"@`H`*`"@`H`*`"@"O/TD^@_I0!';=9?^
MN9H`90!JT`%`%8?\?,W_``'^5`#Z`"@`H`;)]PT`49?]:_U-`&A!T'_7-?ZT
M`34`0.NUBO\`">E(K?4A(P<&D`?04`%`!Q0`?2@`^M`!Q0`<]J`#\:``@$$$
M9H`A3,<FPG@^O\Z'JB6BU`^U]IZ&IBQ(M5H,*`"@`H`*`"@!&&X8-)JZL-.Q
M7(*G!K`L8<HX9:I,R:LRTC!U!%:IW&.I@%`!0`4`%`!0!!*F#D=#6,E9EIC/
MP!J0+5=!`4`%`##$N#M^7/<4`,*,/?Z4`-'2@!:`"@`H`*`"@`H`*`"@"O/T
MD^@_I0!';=9?^N9H`M+%'&,.@'N>1^?^./:@"Q0`4`5A_P`?,W_`?Y4`/H`*
M`"@!&^Z?I0!1G_UI^@_D*`+MJ24BS_=;^8H`L4`-==ZX[]C0-.Q789'3D=:0
M;#.:0PQ[T`'%`!S0`4`'X4`'-`!Q0`9]*`&R)N7W'2A`)&^]?<>O>IDNI#+D
M,F]<'[PJHNX(EJAA0`4`%`!0`4`1RID9'45G./4I,A(R,5F-JX0OL;:W0_I6
MD69[%JM!A0`4`%`!0`4`(1D$4FKJP%=AM)%8;&A9KH,PH`*`"@`H`:RAAS0`
MPQD=#F@!O/<8H`*`"@`H`*`"@`H`KS])/H/Z4`1VW67_`*YF@#2H`9Y8'W/E
M^G3\O\GWH`-S+]X9'JO^'7\L_A0!`I!N)B/]G^5`$E`!0`4`(WW3]*`*,_\`
MK3]!_(4`6[9@L<1.?NMT&>XH`GRYZ*%]V_P'^-`!L)^\['V''\N?UH`9(@3#
M*`!W`I#6NA$XP?8TF,:!GIS2`/I3`,>M`!Q0`<T`'XT`'%`!S0`N*`('!CDW
MCUI[Z"9.C[6#KT-9[,C8N`AAD'(-:E"T`%`!0`4`%`!0!7D7:WL:PDK,M.Y&
MX[T(F2ZD\#[UP3\PK6+N2B6J&%`!0`4`%`!0!&^PGYCS[5+BF-.Q)5""@`H`
M*`"@`H`*`$(##!&10`TQ^E`#"I'44`)0`4`%`!0!7GZ2?0?TH`CMNLO_`%S-
M`&E0`4`%`%8?\?,W_`?Y4`/H`*`"@!&^Z?I0!1G_`-:?H/Y"@"Y:?<B_W6_F
M*`+-`!0`V4D1.1U"F@"NOS(`W<9%(KS&'@XQ2`*0!3`/I0`<T`'%`!]!0`?6
M@`H`"-RD4`11L5;RV_#ZT25]266[=\'83QVI18D6*L84`%`!0`4`%`#67<N*
M4E=#3L5SP:P+&@F-P15)F35F6U(901T-;#%H`2@!K2HHY-`%=[U1]T9-`$#W
M3M[4`1D2/R0Q_"@#6H`*`"@`H`*`"@`H`*`"@`H`:4!]J`(RA%`"4`%`$$X)
M63`/0?TH`JH[(V5)!]J`+,-YCAQCW'3\O\/RH`MI*L@RIS].W]:`'@@C(Y%`
M%8?\?,W_``'^5`#Z`"@`H`1ONGZ4`49_]:?H/Y"@"Y:?<B_W6_F*`+-`!0`R
M;_4R?[I_E0!"@S$G^Z/Y4#3$;D9'7O28#,>M(8<4`'/:@`QZF@`H`.30`8H`
M/PH`7ZC]:`(IDR-PZTT)CHWWKG^(=:B2LR67(GWIGN.M6G<$24QA0`4`%`!0
M`4`12K_$/QK.:ZE)D)&1BLP:N+'+Y8(;H/TK6+(0U[W^X*L97:>1^_Y4`-V.
M3EN/=O\`.:`%V*.I)^G%`#A@?=`%`!]:`-.@`H`*`"@`H`*`"@`H`*`"@`H`
M*`&,JDY-`#=A[<B@!O(ZT`1R0))SC!]10!6DMG7[OS#VZ_E0!$"5.5)!]10!
M8CO'!^<!O?H?_K_3]:`)(7\R25AGG'6@":@`H`*`$;[I^E`%&?\`UI^@_D*`
M+EI]R+_=;^8H`LT`%`#)O]3)_NG^5`$4?^J3_='\J``\'/8]:0]R-EVFD,3/
MH*0!S3`.*`#/H*`#GO0`<4`'/:@`_&@`R*`(C^[D#=%/84]Q,GC?8P/)4_K6
M:=F3L6^M:C%H`*`"@!I91U(H`B>ZC7C/-`%=[QB,*,4`/C<.@8?C]:P:L[%K
M4''>A$274@,:@]"?Y5LG<2`''3CZ4QA0`4`%`!0!IT`%`!0`4`%`!0`4`%`!
M0`4`%`!0`T_UH`.OJ?I0`C*&&'`(H`C\LC[K9]FZ_G_GZT`#`KUH`:\:2#YA
M^-`%9[5ARA!'H:`'6@*[P00>.#^-`%F@`H`*`$;[I^E`%&?_`%I^@_D*`+EI
M]R+_`'6_F*`+-`!0`R;_`%,G^Z?Y4`11_P"J3_='\J`%H`;C(VGJ.E(I]R/F
MD`8]:`#B@`YH`*`#Z4`'-`!0`?A0`CJ'7!XH`CB)!\L]>U*2ZDM%RW?C8>W2
MB+Z"1(TB*,EA5C(7O$'W>:`*\EV[<#@4`19DD]2/TH`!'ZD#Z<T`."J.@S]3
M0`]'VGVJ9*Z&G8G_`)5B41.O:K3,]F1UJ,*`"@`H`*`-.@`H`*`"@`H`*`"@
M`H`*`"@`H`0\"@!._;B@`_,_2@`Z>@H`,>V?K0`?CF@",Q8^Z=GL1D?Y_''M
M0`%649(_+F@!*`"@`H`*`$;[I^E`%&?_`%I^@_D*`+EI]R+_`'6_F*`+-`!0
M`R;_`%,G^Z?Y4`11_P"J3_='\J`'4`-89&1U%`T-89`8=*3'Y#.*D`SZ"F`?
M6@`XH`.:`#'K0`<4`'-`!^-`$<JY&Y>HIH3'*V\!AU[U#5F2R)E<MU)`Z9-6
MG<8!!W;/T_S_`$I@+\HZ`?CS0`I.<Y.?K0`E`!^5`!^5`$T3@@*2,CI[UE.-
MM2DQ[#(]ZA!)7('7OQ[UK%]"$-Q]/RJQAW[4`)CZ4`*/PH`U*`"@`H`*`"@`
MH`*`"@`H`*`"@!#Z4`)[\?4T`'7U/Z4`'3T'TH`/PS]:`#\?RH`,=^!]>:`#
MZ9H`8Z!CDDJ?8_TH`0(W.<'W'^?ZT`)0`4`(WW3]*`*,_P#K3]!_(4`20W.Q
M55AP,X(Z\_Y^GUH`N).'^[AO7'4?@>WO^E`#U=7^Z<XZ^U`"3?ZF3_=/\J`(
MH_\`5)_NC^5`#J`"@!I&#ST-(K=$;#:<4@$YI`&*8!^%`!S0`<4`'TH`*`#B
M@`/(]L4`0C]U)S]T_P"?TIO5$M$C#(_E4)V)V&5H4%`!0`4`)0`M``"0<CK0
MU<"PI##(K!JSL6-<<Y]:$R)*VI"1@ULG<`I@)0`M`&G0`4`%`!0`4`%`!0`4
M`%`!0`4`-;O]*`#IT`'UH`.OJ?TH`.GH*`#\"?K0`9]_RH`/KC\:`#KZG]*`
M#IW`^E`!]`?K0`A`88//TX_6@!GEL#@,"/?@_P#U_P!/QH`0C'!%`$<D*2<]
M#ZB@"N]LZ_=^84`0\J>X(_2@"9;IQC>-X'3L1^-`$IN-T3*KY&",/P>GKT/\
MZ`)8_P#5)_NC^5`#J`"@!",\&@-AA!(Q_$*13&?4T@#BD`<]J8!]30`<4`'-
M`!]30`9]*`#F@!LJ;@?7M0(;$V5VL>1T%*2ZDL&'>G%]`0E4,*`"@`H`*`"@
M!\;[3@]#42C<:9-[&LBFKD3+VJXLSV(ZU&!&.O'UH`3<GJ3]!0!J4`%`!0`4
M`%`!0`4`%`!0`4`%`#?ZF@`]\?B:`#KZGZ4`'3T'ZF@`Q[9^M`!^/X"@`Z=@
M/K0`?F:`#IZ"@`Z]L_6@`SGO^5`!CUP/K0`<_7ZT`1&,K]UL>S<_K_CF@`VL
M!R,4`-9$?[R@T`0/:\9C.?8T`5W1D.&&*`+\?^J3_='\J`'4`%`!0`UAW'44
MAKL,<#[W8TF`WZ4##F@`XH`,^@H`/K0`<4`&30`8]:`%&!0!#*I5MZ\'VIKL
M)CP0ZY'0]JSV9+&$8.*T3N,*8!0`4`%`"4`+@GIF@"19%5<.PR.*S<-="DQ/
M-$C``=N]#C9$O49+N'*D@>U5%]!(AJAA0!LT`%`!0`4`%`!0`4`%`!0`4`(>
ME`"=^.U`!^&/K0`?F:`#IZ"@`Z]B?K0`9]_RH`.G.,?4T`'7U-`!T]!0`8]L
M_6@`^I_*@`Z=@/K0`=?7^5`!T]!]*``#TXH`8R!CD$@^W(_S]/SH`:%?N`?<
M=_\`/^30`'I@B@`^G2@`H`*`"@`H`9C!P>A_2D5OJ,((.,4@$^II`'%,`YH`
M/QH`*`#F@`XH`,^@H`",CF@"%#Y;E6/RG_.:&KHEDC+^8J8NPD,K084``!-`
M"$J.K?ES_P#6H`0R#LOYT`-+L>">/2@!M`#D;:ZD#.#TI-75@+)'Y'\*RLQ-
M$8A4=236ERDAXC&.%'X__7H`OU0@H`*`"@`H`*`"@`H`*`"@!",T`)@_WOTH
M`-I'?-`!AO44`&&_V:`$PW?!H`7#>V/:@!.1T'^?SH`/F[C]:`#YNR@4`'/=
M?S-`!D__`*J`#..BT`&?4,:`#/MB@`S^/U-`!N]3^5`!N'TH`:P5CWR>XX__
M`%T`-V..F&'KT/\`G\OI0`=\>E`!0`4`%`"$9&*!IV8QAN'N*0;#.*0P_"@`
M^M`!Q0`?2@`QZT`'%`!S0`?C0`V5-Z\#GM0(2)MR8[K2DNI+$?"\G/X4XNX(
MC,A[`#]:H8TL6ZG-`"4`*`3T!-`#Q"QZD"E<=AZPKWR31<+$@&.`,4AAQWH`
M:#@\U)*T'<U11>JB0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@!*`#`]!0`;1Z"@")HF!RK`^Q_Q_\`K&@!O/<$'T-`
M"T`%`#3P=P_&@:[#&`4\#@U+!#>:0PX]:8!GVH`.:`#B@`H`.:`#B@`R?2@"
M*0%'#K^-&ZL(>0KJ">AJ-4R7H0^6V2`.G>M+C'+#_>./I1<=B18E[+D^](!P
M''H*!AQCWH`,T`'-`!Q0`AY'%)B8`YZF@$R_5B"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`C:+/*L1
M[=1_C^M`#,,,[EP!WSQ_C^E`!0`S&/E[=J13[_>1D'O2`.*`"@`QZT`'%`!S
M0`?C0`4`'-`"$`@@]Z`%50!A1Q2:N)H`03@\4($^@O'84QB9)H`,>M`!Q0`<
MT`'XT`%`!S0`UA4LAJQH5H,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&-&"#C*D]Q0!$Z2`=`
MWN/\/\"30-.PQQD;O3K28#/I2&'-(`XI@&?04`'UH`.*`"@`QZT`&?QH`,DT
M`(P[]ZEDM=1013*0<TP#B@`SZ"@`H`.*`#Z4`'UH`.*`+U42%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`0RKM._L>#0/?0A8$'CI4C&X]:0!Q3`.:`#ZF@`H`.:`"@`^E
M`!S0`<4`)T/'2I)V8M44'%`!S0`?C0`4`'-`!0`4`7JHD*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`0@$$'H:`*S+CY#U'0^M(KS(\8ZT@#/I0`<T`'%`!]!0`?4T`'%`
M!S0`?C0`4`&,C%)B:N(/>A`F+]*8PYH`.*`#Z4`&/6@`XH`,F@"]5$A0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0!'*NY<@?,.E`T5W`^\!]:3`;S2&'XT`%`!S0`4`&
M?:@`YH`.*`#Z4`'UH`0\<BDR7W%Y/2@H,4P#B@`YH`*`"@`Y-`%ZJ)"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`@D7:V?X3VI#W(6!!P:0Q,4@#/I3`,>M`!Q0`4
M`%`!0`<F@`H`,^U(!.AQ21*T%JB@S0``$G@9-`$BP.3SQ18-"18%&,DFG8+D
MBJJ_=`%,5[CJ!!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(RAEP:`*S*>5/WE_6D
M41\4@#]*0!3`/I0`8H`.*`#/I0`?6@`XH`*`$;ISZXJ0<29(&(^;`JD@T1*(
M4'8GGO3L*X\``8`P/:F+<6@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@"*9<@,.JTAKL0..<CH:3&-QZT`'%`!0`4`'%`!0`Y8V;H/QH`D6W_O'\J=@
MNB00H!C&?K19"YF`A4,&Y)'2I4;`V258@H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`KNFUL?PM2'N0D8.#2&%(`Y-,!ZPNW;'UHL&A(MN/
MXCGZ4[!<E5%7&%''>G85V.H$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`UU#K@T#3L0F)VQP!CWJ7<:L-\F3HO![DU*NQMKH
M6%4*H`[5:5B&[CJ8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
9%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#_V0!0
`











#End
