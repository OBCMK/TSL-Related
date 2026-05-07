#Version 8
#BeginDescription
version value="2.7" date=27may2020" author="frank.alberts@hsbcad.com"
Darstellung Elementansicht/Modell differenziert
bugfix Elementabhängikeit, Eigenschaften kategorisiert (erfordert mindestens Version 19.1.31)

DACH
   erzeugt Elektroinstallationen
EN
   creates electrical installations














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 7
#KeyWords 
#BeginContents
/// History
///<version value="2.7" date="27may2020" author="frank.alberts@hsbcad.com"> Updated old properties for compatibility with hsbViewTag</version>
///<version value="2.6" date=07jan2018" author="thorsten.huck@hsbcad.com"> Darstellung Elementansicht/Modell differenziert</version>
///<version  value="2.5" date="26jan15" author="th@hsbCAD.de"> bugfix Elementabhängikeit, Eigenschaften kategorisiert (erfordert mindestens Version 19.1.31)</version>
///<version  value="2.4" date="18nov13" author="th@hsbCAD.de"> Installationsausgabe an Excel wird unterstützt</version>
///<version  value="2.3" date="15nov13" author="th@hsbCAD.de"> katalogbasierter Aufruf mit Dialogunterdrückung implementiert </version>
///<version  value="2.2" date="14jun13" author="th@hsbCAD.de"> Werkzeugindex veröffentlicht </version>
///<version  value="2.1" date="13jun13" author="th@hsbCAD.de"> bugfix </version>
///<version  value="2.0" date="25sep12" author="th@hsbCAD.de"> new options 'installation offset' and 'shape' to enable slotted and rectangular toolings as well as 'vimar' installations</version>

/// Version 1.9    30.04.2012   th@hsbCAD.de
/// bugfix Seitenzuordnung
/// Version 1.8    19.04.2012   th@hsbCAD.de
/// DE: Die Farbe der Instanz wird in Abhängigkeit der Elementseite gesteuert: Iconseite = 3, Gegenseite = 4.
/// Diese Farbeinstellungen können bei der Layoutbemassung als Filterkriterium verwendet werden um eine 
/// seitenabhängige Bemassung zu definieren
/// Version 1.7    13.11.2007   th@hsbCAD.de
/// DE   - bugFix keine Fräsung
/// EN   - bugFix Milling = none
/// Version 1.6    01.08.2007   th@hsbCAD.de
/// DE   Achsmaß der Installation zur Verwendung mit 'hsbCAD Layout-Bemassung' veröffentlicht
///      - neue Option 'keine CNC Bearbeitung' 
/// EN   axis of installtion published for dim tsl's in layout
///    - new option 'no cnc'
/// Version 1.5    19.01.2007   th@hsbcad.de
///    - bugFix
/// Version 1.4    10.08.2005   th@hsbcad.de
///    - Korrektur Bohrungsdurchmesser
/// Version 1.3    21.07.2005   hs@hsbcad.de
///    - neue Option 'W+P Bearbeitung' läßt die Auswahl der Maschinenbearbeitung zu
/// Version 1.2    18.07.2005   hs@hsbcad.de
///    - Sperrflächen bei Option 'Kabelführung versetzen' und 'Fräsung oben/beide'
///      ergänzt
/// Version 1.1    16.07.2005   hs@hsbcad.de
///    -Sperrflächen für den Bereich der Steckdosen und der Fräsung ergänzt
/// Version 1.0    13.07.2005   th@hsb-systems.de
///    - neue Eigenschaft 'Darstellung in Zone xx'
///    - W+P Fräsung der Dosen
///    - abgeleitet von "hsbElektro Typ 2"

// standards
	U(1,"mm");
	double dEps=U(.1);

// categories
	String sCategoryTooling= T("|Tooling|");	
	String sCategoryWirechase = T("|Wirechase|");
	String sCategoryInstallation = T("|Installation|");
	
// list of installtion types == blocknames
	/*String sInstList[]={"","Steckdose", "Ausschalter", "Wechselschalter", "Serienschalter", "Kreuzschalter", 
		"Ausschalter + Orientierungslicht", "Ausschalter + Kontrolllicht", "Taster", "Klingeltaster", "Rolloschalter",
		"Telefon", "Antenne", "CAT5", "Twin", "Lautsprecher", 
		"Herdanschluss", "Geschirrspüler", "Waschmaschine", "Raumthermostat","Rollo",
		"Haustüröffner", "Fensterkontakt",
		"Wandauslass", "Sprechanlage", "Gong", "Bewegungsmelder", "baus Lampe mit BW", "baus Lampe mit BW + Taster"};
	*/
	String sInstList[]={"", 
		"Antenne", "Ausschalter Kontroll", "Ausschalter Orientierungslicht", "Ausschalter", "baus Lampe mit BW + Taster", 
		"baus Lampe mit BW", "Bewegungsmelder", "CAT5", "Dimmer", "Fensterkontakt", 
		"Geschirrspüler", "Gong", "Haustüröffner", "Herdanschluss", "Jalousiemotorschalter", 
		"Klingeltaster", "Kreuzschalter", "Lautsprecher", "Leuchte allgemein","Leuchte DIN (1)",
		"Leuchte DIN (2)","Leuchte DIN (3)","Leuchte DIN (4)", "Motor", 	"Raumthermostat", 
		"Rollo", "Rolloschalter", "Serienschalter", "Sprechanlage", "Steckdose 2-fach",
	   "Steckdose", "Taster beleuchtet", "Taster", "Telefon", 	"Twin", 
		"Wandauslass", "Waschmaschine", "Wechselschalter"};


// props
	String sElevationName = T("|Elevation|");
	PropDouble dElevation(0, U(400), sElevationName);
	dElevation.setCategory(sCategoryInstallation);

	String sAlignments[] = {T("|Horizontal|"),T("|Vertical|")};
	String sAlignmentName =  T("|Alignment|");
	PropString sAlignment(6,sAlignments,sAlignmentName );
	sAlignment.setCategory(sCategoryInstallation);

	PropString s0(0,sInstList, sCategoryInstallation +" 1");	s0.setCategory(sCategoryInstallation);
	PropString s1(1,sInstList, sCategoryInstallation +" 2");	s1.setCategory(sCategoryInstallation);
	PropString s2(2,sInstList, sCategoryInstallation +" 3");	s2.setCategory(sCategoryInstallation);
	PropString s3(3,sInstList, sCategoryInstallation +" 4");	s3.setCategory(sCategoryInstallation);
	PropString s4(4,sInstList, sCategoryInstallation +" 5");	s4.setCategory(sCategoryInstallation);
	String sAllInsts[] = {s0,s1,s2,s3,s4};


	PropDouble dDiam(3,U(68), T("|Diameter|"));
	dDiam.setCategory(sCategoryInstallation);
	PropDouble dDepthInst(4,U(68), T("|Depth Installation|"));
	dDepthInst.setCategory(sCategoryInstallation);
	
	String sMillAlignments[] = {T("Bottom"),T("Both"),T("Top"),T("Kabelführung versetzen"), T("none")};
	PropString sMillAlignment(5,sMillAlignments,sAlignmentName +" ");
	sMillAlignment.setCategory(sCategoryWirechase);
	PropDouble dMillWidth(1,U(60), T("|Width|"));
	dMillWidth.setCategory(sCategoryWirechase);
	PropDouble dMillDepth(2,U(30), T("|Depth|"));
	dMillDepth.setCategory(sCategoryWirechase);
	
	String sShapes[] = {T("|Drill|"), T("|Slotted Hole|"), T("|Rectangular|")};
	String sShapeName=  T("|Shape|");
	PropString sShape(9,sShapes,sShapeName);	
	sShape.setCategory(sCategoryTooling);
	PropDouble dModelInstallationOffset(6,U(70), T("|Offset Installation|"));
	dModelInstallationOffset.setCategory(sCategoryInstallation);
	String sWPToolName =  T("|W+P Tool|");
	String sWPTools[] = {T("|Milling|"),T("|Drill|"), T("|None|")};
	PropString sWPTool(8,sWPTools,sWPToolName);
	sWPTool.setCategory(sCategoryTooling);
	PropInt nToolIndex(3,1,"   " +T("|Tool Index|"));
	nToolIndex.setCategory(sCategoryTooling);
	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nShowInZone(2,nArZn, T("Show in Zone"),5);

	double dPlanInstallationOffset = U(72);

	PropDouble dScale(5,2,  T("|Scale|"));
	PropInt nDigits(0,2,  T("|Digits|"));
	PropInt nColor(1,140,  T("|Color|"));
	PropString sDimStyle(7, _DimStyles,  T("Dimstyle"));

// on insert
	if (_bOnInsert){
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
	// get execute key to preset properties
		String sKey = _kExecuteKey;
		if (sKey.length()>0)
		{	
			setPropValuesFromCatalog(sKey);		
		}
		else
			showDialog();		

		_Element.append(getElement(T("Select element")));
		_Pt0 = getPoint(T("Select insertion point"));
		return;
	}

// declare standards
	if (_Element.length()<1)
	{
		eraseInstance();
		return;	
	}
	Element el = _Element[0];
	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();


// adjust color if needed
	if (nColor < 0 || nColor > 255) nColor.set(140);




	
// relocate _Pt0
	_Pt0.setZ(p0.Z());
	PLine plOL = el.plOutlineWall();
	Point3d ptMid;
	ptMid.setToAverage(plOL.vertexPoints(true));
	_Pt0 = plOL.closestPointTo(_Pt0);
	_Pt0.vis(8);

// ints
	int nShape=sShapes.find(sShape);
	int nOrient=sAlignments.find(sAlignment);
	int nWPTool=sWPTools.find(sWPTool);
	int nMillAlignment=sMillAlignments.find(sMillAlignment);


// on creation and certain events
	/*
	if (sWPToolName==_kNameLastChangedProp || _bOnDbCreated)
	{
		if(nShape!=0 && nWPTool==1)nShape=0;
		else if(nShape!=0 && nWPTool==1)nShape=0; 
		sShape.set(sShapes[nShape]);	
	}
	if (sShapeName==_kNameLastChangedProp)
	{
		if(nShape>0 && nWPTool==1)nWPTool=0;
		else if(nShape==0 && nWPTool==1)nWPTool=0; 		
		sWPTool.set(sWPTools[nWPTool]);	
	}
	*/
		
// tool coord sys
	Vector3d vxE=vx, vyE, vzE=vz;

// define installation vector and offset to zone 0
	double dOffsetZone0;
	int nSide=1;
	if (vz.dotProduct(_Pt0 - ptMid) < 0){
		vzE *=-1;
		vxE *=-1;
		dOffsetZone0 = el.dPosZOutlineBack() + el.zone(0).dH();
		nSide = -1;
	}
	else
		dOffsetZone0 = el.dPosZOutlineFront();

	if (nOrient==1)
	{
		vxE= vxE.crossProduct(vzE);
	}

	vyE= vxE.crossProduct(-vzE);



// control entity color
	if (nSide ==1)
		_ThisInst.setColor(3);
	else if (nSide==-1)
		_ThisInst.setColor(4);				

// Display
	Display dpPlan(nColor);
	dpPlan.addViewDirection(vy);
	dpPlan.dimStyle(sDimStyle);
	dpPlan.elemZone(el,0, 'I');	



// polylines for graphics
	PLine plPoly[0];
	PLine plPoly0[0];
	PLine plPoly1[0];
	PLine plPoly2[0];
	PLine plPoly3[0];

	PlaneProfile ppPoly[0];

	PLine pl00(vy);
	PlaneProfile pp00;
// collect polylines for each inst
	PLine plAll0[0], plAll1[0], plAll2[0], plAll3[0], plAll4[0];
	for (int i = 0; i < sAllInsts.length(); i++){
		plPoly.append(pl00);
		plPoly0.append(pl00);
		plPoly1.append(pl00);
		plPoly2.append(pl00);
		plPoly3.append(pl00);

		ppPoly.append(pp00);

		if ( sAllInsts[i] == sInstList[1]) {
		// Antenne
			Point3d plPoly_PT = Point3d( U(20), U(25), 0);					plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(-25), 0);		plPoly[i].addVertex( plPoly_PT0);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-40), 0, 0);	plPoly[i].addVertex( plPoly_PT1);
			Point3d plPoly_PT2 = plPoly_PT1 + Point3d( 0, U(25), 0);		plPoly[i].addVertex( plPoly_PT2);
		
			Point3d plPoly0_PT = Point3d( 0, U(-20), 0);					plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( 0, U(20), 0);	plPoly0[i].addVertex( plPoly0_PT0);

			Point3d plPoly1_PT = Point3d( U(15), U(25), 0);					plPoly1[i].addVertex( plPoly1_PT);
			Point3d plPoly1_PT0 = plPoly1_PT + Point3d( 0, U(-20), 0);		plPoly1[i].addVertex( plPoly1_PT0);
			Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(-30), 0, 0);		plPoly1[i].addVertex( plPoly1_PT1);
			Point3d plPoly1_PT2 = plPoly1_PT1 + Point3d( 0, U(20), 0);		plPoly1[i].addVertex( plPoly1_PT2);
		}
		else if ( sAllInsts[i] == sInstList[2]) {
		// Ausschalter Kontroll-Leuchte
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);

			Point3d plPoly0_PT = Point3d( U(-1.9116581), U(-3.352226), 0);					plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(12.489619), U(21.632655), 0);	plPoly0[i].addVertex( plPoly0_PT0);
			Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(4.330127), U(-2.5), 0);		plPoly0[i].addVertex( plPoly0_PT1);

			Point3d plPoly1_PT = Point3d( U(-11.568512), U(-4.623575), 0);				plPoly1[i].addVertex( plPoly1_PT);
			Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(11.313708), U(-11.313708), 0);		plPoly1[i].addVertex( plPoly1_PT0);

			Point3d plPoly2_PT = Point3d( U(-11.568512), U(-15.937284), 0);			plPoly2[i].addVertex( plPoly2_PT);
			Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(11.313708), U(11.313708), 0);		plPoly2[i].addVertex( plPoly2_PT0);

		}
		else if ( sAllInsts[i] == sInstList[3]) {
		// Ausschalter Kontroll-Orientierung
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);

			Point3d plPoly0_PT = Point3d( U(-1.9116581), U(-3.352226), 0);					plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(12.489619), U(21.632655), 0);	plPoly0[i].addVertex( plPoly0_PT0);
			Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(4.330127), U(-2.5), 0);		plPoly0[i].addVertex( plPoly0_PT1);

			Point3d plPoly1_PT = Point3d( U(-9.3915028), U(5.2639516), 0);					plPoly1[i].addVertex( plPoly1_PT);
			Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(1.6107334), 0, 0);				plPoly1[i].addVertex( plPoly1_PT0);
			Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(6.1946315), U(6.1946315), 0);	plPoly1[i].addVertex( plPoly1_PT1, 0.41421356);
			Point3d plPoly1_PT2 = plPoly1_PT1 + Point3d( 0, U(8.6107316), 0);				plPoly1[i].addVertex( plPoly1_PT2);
			Point3d plPoly1_PT3 = plPoly1_PT2 + Point3d( U(-6.1946315), U(6.1946315), 0);plPoly1[i].addVertex( plPoly1_PT3, 0.41421356);
			Point3d plPoly1_PT4 = plPoly1_PT3 + Point3d( U(-1.6107334), 0, 0);				plPoly1[i].addVertex( plPoly1_PT4);
			Point3d plPoly1_PT5 = plPoly1_PT4 + Point3d( U(-6.1946315), U(-6.1946315), 0);plPoly1[i].addVertex( plPoly1_PT5, 0.41421356);
			Point3d plPoly1_PT6 = plPoly1_PT5 + Point3d( 0, U(-8.6107316), 0);				plPoly1[i].addVertex( plPoly1_PT6);
			Point3d plPoly1_PT7 = plPoly1_PT6 + Point3d( U(6.1946315), U(-6.1946315), 0);plPoly1[i].addVertex( plPoly1_PT7, 0.41421356);

		}
		else if ( sAllInsts[i] == sInstList[4]) {
		// Ausschalter
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);

			Point3d plPoly0_PT = Point3d( U(-1.9116581), U(-3.352226), 0);					plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(12.489619), U(21.632655), 0);	plPoly0[i].addVertex( plPoly0_PT0);
			Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(4.330127), U(-2.5), 0);		plPoly0[i].addVertex( plPoly0_PT1);
		}

		else if ( sAllInsts[i] == sInstList[5]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[6]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[7]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[9]) {
		// Dimmer
			Point3d plPoly_PT = Point3d( U(-6.9282032), U(-4), 0);								plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(-21.632655), U(-12.489619), 0);		plPoly[i].addVertex( plPoly_PT0);
		
			Point3d plPoly0_PT =  Point3d( U(-6.9282032), U(-4), 0);								plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(13.856406), U(8), 0);				plPoly0[i].addVertex( plPoly0_PT0, 1);
			Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(-13.856406), U(-8), 0);			plPoly0[i].addVertex( plPoly0_PT1, 1);
		
			Point3d plPoly1_PT = Point3d( U(6.9282032), U(4), 0);								plPoly1[i].addVertex( plPoly1_PT);
			Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(21.632655), U(12.489619), 0);		plPoly1[i].addVertex( plPoly1_PT0);
		
			Point3d plPoly2_PT = Point3d( U(39.607156), U(22.867202), 0);						plPoly2[i].addVertex( plPoly2_PT);
			Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(-12.710494), U(-3.4951113), 0);	plPoly2[i].addVertex( plPoly2_PT0);
			Point3d plPoly2_PT1 = plPoly2_PT0 + Point3d( U(3.3283917), U(-5.7649434), 0);	plPoly2[i].addVertex( plPoly2_PT1);
			Point3d plPoly2_PT2 = plPoly2_PT1 + Point3d( U(9.3821019), U(9.2600547), 0);		plPoly2[i].addVertex( plPoly2_PT2);
		
			ppPoly[i] = PlaneProfile(plPoly2[i]);
		}
		else if ( sAllInsts[i] == sInstList[10]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[11]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[12]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[13]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[14]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[15]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[16]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[17]) {
		// Kreuzschalter
			Point3d plPoly_PT = Point3d( U(-6.9282032), U(-4), 0);						plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);			plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);		plPoly[i].addVertex( plPoly_PT1, 1);
		
			Point3d plPoly0_PT = Point3d( U(-4), U(-6.9282032), 0);								plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(-12.489619), U(-21.632655), 0);	plPoly0[i].addVertex( plPoly0_PT0);
			Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(-4.330127), U(2.5), 0);			plPoly0[i].addVertex( plPoly0_PT1);
		
			Point3d plPoly1_PT = Point3d( U(4), U(-6.9282032), 0);								plPoly1[i].addVertex( plPoly1_PT);
			Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(12.489619), U(-21.632655), 0);		plPoly1[i].addVertex( plPoly1_PT0);
			Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(4.330127), U(2.5), 0);				plPoly1[i].addVertex( plPoly1_PT1);
		
			Point3d plPoly2_PT = Point3d( U(-4), U(6.9282032), 0);								plPoly2[i].addVertex( plPoly2_PT);
			Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(-12.489619), U(21.632655), 0);		plPoly2[i].addVertex( plPoly2_PT0);
			Point3d plPoly2_PT1 = plPoly2_PT0 + Point3d( U(-4.330127), U(-2.5), 0);			plPoly2[i].addVertex( plPoly2_PT1);
		
			Point3d plPoly3_PT = Point3d( U(4), U(6.9282032), 0);								plPoly3[i].addVertex( plPoly3_PT);
			Point3d plPoly3_PT0 = plPoly3_PT + Point3d( U(12.489619), U(21.632655), 0);		plPoly3[i].addVertex( plPoly3_PT0);
			Point3d plPoly3_PT1 = plPoly3_PT0 + Point3d( U(4.330127), U(-2.5), 0);			plPoly3[i].addVertex( plPoly3_PT1);
		}// end kreuzschalter
		else if ( sAllInsts[i] == sInstList[18]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}
		else if ( sAllInsts[i] == sInstList[19] || sAllInsts[i] == sInstList[20] || 
				   sAllInsts[i] == sInstList[21] || sAllInsts[i] == sInstList[22] || sAllInsts[i] == sInstList[23]) {
		// Leuchte allgemein
			Point3d plPoly_PT = Point3d( 0, U(-30), 0);											plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(36.364137), 0);						plPoly[i].addVertex( plPoly_PT0);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(17.67767), U(17.67767), 0);			plPoly[i].addVertex( plPoly_PT1);
			Point3d plPoly_PT2 = plPoly_PT1 + Point3d( U(-35.355339), U(-35.355339), 0);		plPoly[i].addVertex( plPoly_PT2);
			Point3d plPoly_PT3 = plPoly_PT2 + Point3d( U(17.67767), U(17.67767), 0);			plPoly[i].addVertex( plPoly_PT3);
			Point3d plPoly_PT4 = plPoly_PT3 + Point3d( U(17.67767), U(-17.67767), 0);		plPoly[i].addVertex( plPoly_PT4);
			Point3d plPoly_PT5 = plPoly_PT4 + Point3d( U(-35.355339), U(35.355339), 0);		plPoly[i].addVertex( plPoly_PT5);
		}

		else if ( sAllInsts[i] == sInstList[24]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[25]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[26]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[27]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}

		else if ( sAllInsts[i] == sInstList[28]) {
		// Serienschalter
			Point3d plPoly_PT = Point3d( U(-6.9282032), U(-14.280429), 0);						plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);					plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);				plPoly[i].addVertex( plPoly_PT1, 1);
		
			Point3d plPoly0_PT = Point3d( U(4), U(-3.352226), 0);								plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(12.489619), U(21.632655), 0);		plPoly0[i].addVertex( plPoly0_PT0);
			Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(4.330127), U(-2.5), 0);			plPoly0[i].addVertex( plPoly0_PT1);
		
			Point3d plPoly1_PT = Point3d( U(-4), U(-3.352226), 0);								plPoly1[i].addVertex( plPoly1_PT);
			Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(-12.489619), U(21.632655), 0);		plPoly1[i].addVertex( plPoly1_PT0);
			Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(-4.330127), U(-2.5), 0);			plPoly1[i].addVertex( plPoly1_PT1);
		}

		else if ( sAllInsts[i] == sInstList[29]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[30]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}

		else if ( sAllInsts[i] == sInstList[31]) {
		// Steckdose
			Point3d plPoly_PT = Point3d( 0, U(20), 0);										plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(-13.5), 0);					plPoly[i].addVertex( plPoly_PT0);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-18), 0, 0);					plPoly[i].addVertex( plPoly_PT1);
			Point3d plPoly_PT2 = plPoly_PT1 + Point3d( U(36), 0, 0);						plPoly[i].addVertex( plPoly_PT2);
		
			Point3d plPoly0_PT = Point3d( U(-20.25), U(-13.75), 0);						plPoly0[i].addVertex( plPoly0_PT);
			Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(40.5), 0, 0);					plPoly0[i].addVertex( plPoly0_PT0, nSide);
		}

		else if ( sAllInsts[i] == sInstList[32]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}

		else if ( sAllInsts[i] == sInstList[33]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[34]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[35]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[36]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[37]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}


		else if ( sAllInsts[i] == sInstList[38]) {
//DUMMY
			Point3d plPoly_PT = Point3d( U(-12.839861), U(-14.280429), 0);			plPoly[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);		plPoly[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);	plPoly[i].addVertex( plPoly_PT1, 1);
		}



		// derivates from leuchte allgemein
		if ( sAllInsts[i] == sInstList[21]) {
		// leuchte 2
			Point3d plPoly_PT = Point3d( U(-17.67767), U(24.04195), 0);					plPoly1[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(4.278425), U(4.278425), 0);	plPoly1[i].addVertex( plPoly_PT0);
		}
		if ( sAllInsts[i] == sInstList[23]) {
		// leuchte 4
			Point3d plPoly_PT = Point3d(U(-2.5) , U(6.364137), 0);					plPoly1[i].addVertex( plPoly_PT);
			Point3d plPoly_PT0 = plPoly_PT + Point3d( U(5), 0, 0);					plPoly1[i].addVertex( plPoly_PT0, 1);
			Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-5), 0, 0);					plPoly1[i].addVertex( plPoly_PT1, 1);

			ppPoly[i] = PlaneProfile(plPoly1[i]);
		}
	}//next i






// some ints
	int nNumInst;
	for (int i = 0; i < sAllInsts.length(); i++)
		if ( sAllInsts[i] != "")
			nNumInst ++;

	
	// outmost zone
	int nZone;
	for (int i = 1; i < 6; i++)
		if (el.zone(nSide * i).dH() > 0)
			nZone = nSide * i;


// append grip for guideline
	if (_PtG.length() <= 0)
		_PtG.append(_Pt0 + vzE * U(100));

// relocate grip if insertion moved
   double dxE;
	dxE = vx.dotProduct(_Pt0 - _PtG[0]);
	if (_kNameLastChangedProp == "_Pt0")
		_PtG[0] = _Pt0 + vzE * U(100) - vx * dxE;


	


// define point of installation
	Point3d ptInst = _Pt0 - vz * dOffsetZone0 + vy * dElevation;
	ptInst.vis(2);


// collect beams & sheets
	Beam bm[0];
	bm= el.beam();
	Sheet sh[0];
	sh= el.sheet();	


// Display for elementview
	Display dpElement(nColor), dpModel(nColor);
	dpElement.addViewDirection(vz);
	if (nShowInZone < 0)
		dpElement.addViewDirection(-vz);	
	dpElement.dimStyle(sDimStyle);
	dpElement.elemZone(el,nShowInZone, 'Z');



// diplay drills
	
	Point3d ptDrill = ptInst + nSide * vzE * dOffsetZone0 - ((double)nNumInst-1)/2 * vxE * dModelInstallationOffset;

// drills
	if (nShape==0)
	{
		for ( int i = 1; i <= nNumInst; i++) {
	
			
			Body bdDose ( ptDrill, ptDrill - vzE * dDepthInst, dDiam/2);
			dpModel.draw(bdDose);
			Drill dr( ptDrill, ptDrill - vzE * dDepthInst, dDiam/2);
	
			dr.addMeToGenBeamsIntersect(bm);
			dr.addMeToGenBeamsIntersect(sh);
			
			if (sWPTool == sWPTools[0]){
				PLine plCirc(vzE);
				plCirc.createCircle(	ptDrill, vzE, 	dDiam/2);		
				ElemMill elMill(nZone,plCirc,dDepthInst,  nToolIndex, _kLeft,_kTurnWithCourse,_kNoOverShoot);
				el.addTool(elMill);
			}
			else if (sWPTool == sWPTools[1]){			
				ElemDrill elDrill(nZone,ptDrill,-vzE, dDepthInst,dDiam,nToolIndex);
				el.addTool(elDrill);			
			}
			
			// no nail areas
			for(int i = 1; i < 6; i++){
				if(el.zone(i*nSide).dH() > 0 && i != 0){
					Point3d ptPl [0];
					ptPl.append (ptDrill + dDiam/2 * vx + dDiam/2 * vy);
					ptPl.append (ptDrill + dDiam/2 * vx + dDiam/2 * -vy);
					ptPl.append (ptDrill + dDiam/2 * -vx + dDiam/2 * -vy);
					ptPl.append (ptDrill + dDiam/2 * -vx + dDiam/2 * vy);
					PLine pl1 (vz);
					for (int j = 0; j < 4; j++)
						pl1.addVertex(ptPl[j]);
					pl1.close();
					PlaneProfile pp (pl1);
					pp.shrink (U(-0.1 * dMillWidth));
					PLine pl2[] = pp.allRings();
				
					if (pl2.length() > 0 &&  sWPTool!= sWPTools[2])// th 19.01.2007, 01.08.2007
					{
						ElemNoNail elemNN (i*nSide, pl2[0]);
						el.addTool (elemNN);
					}
				}//end if
			}//end for	
		
			ptDrill.transformBy(vxE*dModelInstallationOffset);		
		}
	// publish dimpoints
		if (_Map.hasPoint3d("ptExtraDim1"))_Map.removeAt("ptExtraDim1",true);
		if (_Map.hasPoint3d("ptExtraDim2"))_Map.removeAt("ptExtraDim2",true);
		_Map.setPoint3d("ptExtraDim0",ptInst);	

	}
// slotted hole or rectangular		
	else if (nShape==1 || nShape==2)
	{
		Point3d ptRef = ptInst + nSide * vzE * dOffsetZone0;
		PLine plTool(vzE);
		double dY = dDiam;
		double dX = (nNumInst-1)*dModelInstallationOffset+dDiam;
		LineSeg seg (ptRef-.5*(vxE*dX-vyE*dY),ptRef+.5*(vxE*dX-vyE*dY));
		int nToolSide =  _kLeft;
		if(nShape==1)
		{
			plTool.addVertex(ptRef-.5*(-vyE*dY));		
			plTool.addVertex(ptRef-.5*(vxE*(dX-dY)-vyE*dY));
			plTool.addVertex(ptRef-.5*(vxE*(dX-dY)+vyE*dY),1);
			plTool.addVertex(ptRef+.5*(vxE*(dX-dY)-vyE*dY));
			plTool.addVertex(ptRef+.5*(vxE*(dX-dY)+vyE*dY),1);
			plTool.close();
		}
		else
		{
			plTool.createRectangle(seg,vxE,vyE);
			nToolSide =  _kRight;
		}	
		plTool.vis(1);		

		if (nWPTool!=2)
		{
			ElemMill elMill(nZone,plTool,dDepthInst,  0,nToolSide ,_kTurnWithCourse,_kNoOverShoot);
			el.addTool(elMill);
		}
		
		Body bd(plTool, vzE*dDepthInst*2,0);
		SolidSubtract sosu(bd,_kSubtract);
		sosu.addMeToGenBeamsIntersect(sh);
		
		PLine plNN;
		plNN.createRectangle(seg,vxE,vyE);
		if(plNN.area()>pow(dEps,2))
			for(int i = 1; i < 6; i++)
				if(el.zone(i*nZone).dH() > 0)		
					el.addTool(ElemNoNail(i*nSide, plNN));	
					
	// publish dimpoints
		_Map.setPoint3d("ptExtraDim0",ptInst);				
		_Map.setPoint3d("ptExtraDim1",seg.ptStart());	
		_Map.setPoint3d("ptExtraDim2",seg.ptEnd());	
	}


// define milling
	BeamCut bc0(ptInst, vy , vx, vzE, U(20000), dMillWidth, dMillDepth * 2, nMillAlignment-1, 0, 0);
	BeamCut bc1;
	if(nMillAlignment == 3){
		// add another grip
		if (_PtG.length() <= 1)
			_PtG.append(_Pt0 + vx * U(400));
		bc0.transformBy(-vy * U(20000) + vx * vx.dotProduct(_PtG[1] - _Pt0));

		bc1 = BeamCut(ptInst, vy , vx, vzE, U(20000), dMillWidth, dMillDepth * 2, -1, 0, 0);
	}

	
// add tools to beams
	if (nMillAlignment != 4) // none
		for (int i = 0; i < bm.length(); i++)
		{
			bm[i].addTool(bc0);
			if(nMillAlignment == 2)
				bm[i].addTool(bc1);
		}
	
// collect points on ptIns
	Point3d ptEnvelope[0];
	PLine plEnvelope= el.plEnvelope();
	plEnvelope.vis(5);

	Body bdCombine;
	for (int i=0; i<bm.length();i++)
	{
		if (bm[i].bIsDummy()) continue;
		Body bd = bm[i].realBody();
		//bd.vis(40);
		bdCombine.combine(bd); 	
	}
	PlaneProfile ppShadow=bdCombine.shadowProfile(Plane(p0,vz));
	if (ppShadow.area()>pow(dEps,2))
	{
		LineSeg segs[] = ppShadow.splitSegments(LineSeg(ptInst-vy*U(10000),ptInst+vy*U(10000)), true);
		for (int i=0;i<segs.length();i++)
		{
			ptEnvelope.append(segs[i].ptStart());
			ptEnvelope.append(segs[i].ptStart());
		}
	}
	else
		ptEnvelope = plEnvelope.intersectPoints(ptInst, vy);
	Line(ptInst, vy).orderPoints(ptEnvelope);


// define pline for tubes
	Point3d ptNN[0];// extremes for NoNails
	PLine pl(vz);
	// T("Bottom"),T("Both"),T("Top"),T("Kabelführung versetzen"), T("none")};
	if (nMillAlignment == 0 || nMillAlignment == 2){
		ptNN.append(ptInst);
		pl.addVertex(ptInst);
	}
	if (nMillAlignment == 1 || nMillAlignment == 2 )//|| nMillAlignment == 3)
		if (ptEnvelope.length() > 0){
			ptNN.append(ptEnvelope[ptEnvelope.length() -1]);
			pl.addVertex(ptEnvelope[ptEnvelope.length() -1]);
		}
	if (nMillAlignment !=2 && nMillAlignment != 4)
		if (ptEnvelope.length() > 0){
			ptNN.append(ptEnvelope[0]);			
		  	pl.addVertex(ptEnvelope[0]);
		}

	if (nMillAlignment == 3){													//offset tube duction
		for(int i = 0; i < ptNN.length(); i++)
			ptNN[i].transformBy(vx * vx.dotProduct(_PtG[1] - _Pt0));
		pl.transformBy(vx * vx.dotProduct(_PtG[1] - _Pt0));
		pl.addVertex(_Pt0 - vz * dOffsetZone0);
		pl.addVertex(ptInst);
		PLine plNN(vz);
		plNN.addVertex(_Pt0 - vz * dOffsetZone0 - vx * dMillWidth/2);
		plNN.addVertex(_Pt0 - vz * dOffsetZone0 + vx * dMillWidth/2);
		plNN.addVertex(ptInst - vz * dOffsetZone0 + vx * dMillWidth/2);
		plNN.addVertex(ptInst - vz * dOffsetZone0 - vx * dMillWidth/2);
		plNN.close();
		for(int i = 1; i < 6; i++)
			if(el.zone(i*nZone).dH() > 0)		
				el.addTool(ElemNoNail(i*nSide, plNN));			
	}

	
	dpElement.draw(pl);

	// text instheight
	  String sVText ;
	  sVText.formatUnit(dElevation,2,nDigits);
	  if (_PtG.length() <= 2)
		_PtG.append(ptInst + (vx + vy) * dDiam);
	  if (_PtG.length()>2){
		_PtG[2] = _PtG[2] - vz * vz.dotProduct(_PtG[2] - _Pt0);
		dpElement.draw(T("h=") + sVText,_PtG[2] ,vx,vy,1,1,_kDevice );
	  }


// Display planview

	// guideline
	  PLine plHilf(_Pt0, _PtG[0]);
	  dpPlan.draw(plHilf);

	// text instheight
	  String sHText ;
	  sHText.formatUnit(dElevation,2,nDigits);
	  Point3d ptTxt;
	  ptTxt = _PtG[0] + vxE * dPlanInstallationOffset;
	  dpPlan.draw(sHText,ptTxt ,nSide * vx,-vzE,-nSide,0);

	// draw blocks
	  Vector3d vxBlock = vx;
		double dScaleFactor = 1.6;
	  //Point3d ptBlock = _PtG[0];
	  if (sAlignment ==	 sAlignments[1])
		vxBlock = vzE;
	  //else
	  //	ptBlock.transformBy(- vxBlock * (nNumInst -1)/2 * dPlanInstallationOffset * dScaleFactor);

	// scale graphics
	  CoordSys csScale(_Pt0, vx * dScale, vzE * dScale, vy * dScale);
	  

	  for (int i = 0; i < sAllInsts.length(); i++){
		if ( sAllInsts[i] != ""){
			plPoly[i].transformBy(csScale);	
			plPoly0[i].transformBy(csScale);	
			plPoly1[i].transformBy(csScale);	
			plPoly2[i].transformBy(csScale);	
			plPoly3[i].transformBy(csScale);	

			ppPoly[i].transformBy(csScale);	

			Vector3d vXY = _PtG[0] - _Pt0;
			if (sAlignment == sAlignments[1])
				vXY = vXY + vxBlock * i * dPlanInstallationOffset + vzE * dPlanInstallationOffset/2 * dScale;
			else
				vXY = vXY + vxBlock * (((double)nNumInst -1)/2 - i)* dPlanInstallationOffset + vzE * dPlanInstallationOffset/2 * dScale;				
			plPoly[i].transformBy(vXY);
			plPoly0[i].transformBy(vXY);
			plPoly1[i].transformBy(vXY);
			plPoly2[i].transformBy(vXY);
			plPoly3[i].transformBy(vXY);

			ppPoly[i].transformBy(vXY);	

			//Block bl0(sAllInsts[i]);
			//dpPlan.draw(bl0,ptBlock, vxE,-vzE,vy);
			dpPlan.draw(plPoly[i]);
			dpPlan.draw(plPoly0[i]);
			dpPlan.draw(plPoly1[i]);
			dpPlan.draw(plPoly2[i]);
			dpPlan.draw(plPoly3[i]);


			dpPlan.draw(ppPoly[i],_kDrawFilled);
			//ptBlock.transformBy(vxBlock * dPlanInstallationOffset * dScaleFactor);
		}
	  }

// assigning
	assignToElementGroup(el,TRUE,0,'E');
	
// no nail areas
	if (nMillAlignment <3)
	{
		Point3d ptPl [0];
		ptPl.append (ptNN[0] + dMillWidth/2 * vx);
		ptPl.append (ptNN[1] + dMillWidth/2 * vx);// + (ptInst.Z() - _Pt0.Z()) * -vy);
		ptPl.append (ptNN[1]  + dMillWidth/2 * -vx);// + (ptInst.Z() - _Pt0.Z()) * -vy);
		ptPl.append (ptNN[0] + dMillWidth/2 * -vx);
		PLine pl1 (vz);
		for (int j = 0; j < 4; j++)
			pl1.addVertex(ptPl[j]);
		pl1.close();
	
		for(int i = 1; i < 6; i++)
		{
			if(el.zone(i * nSide).dH() > dEps && sWPTool!= sWPTools[2]){
				ElemNoNail elemNN (i*nSide, pl1);
				el.addTool (elemNN);
					
				ptPl[0].vis(3);
				ptPl[1].vis(2);
				ptPl[2].vis(3);
				ptPl[3].vis(4);
			}//end if
		}//end for
	}
	ptInst.vis(3);



	vxE.vis(_PtG[0],1);
	vyE.vis(_PtG[0],3);
	vzE.vis(_PtG[0],150);



// export
	HardWrComp hwComps[0];
	String sCompKey;
	for (int i=0;i<sAllInsts.length();i++)
	{
		String sArticle = sAllInsts[i];
		if (sArticle.length()<1)continue;
		sCompKey+=sArticle+"_"+_ThisInst.modelDescription();
		int nQty = 1;
		HardWrComp hw(sArticle ,nQty );	
		hw.setCategory(T("|Electrical|"));
		//hw.setManufacturer(sManufacturer);
		hw.setModel(sArticle);
		hw.setMaterial(_ThisInst.materialDescription());		
		hw.setDescription(sArticle);
		//hwNail.setDScaleX(dLength);
		//hwNail.setDScaleY(dRadius*2);
		hw.setDScaleZ(0);	
		hwComps.append(hw);			
	}
	_ThisInst.setHardWrComps(hwComps);
	setCompareKey(sCompKey);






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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P".@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0]*`%H`*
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
&*`"@`/_9
`


















#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End