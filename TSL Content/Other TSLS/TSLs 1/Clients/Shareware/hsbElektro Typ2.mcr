#Version 7
#BeginDescription
Version 2.0    27.10.2004   th@hsb-systems.de
  - erfordert hsbCAD Version 10,2004,6, 1 oder höher
  - Symboldarstellung wird ohne zusätzliche Blöcke generiert
   - Darstellung der Symbole auf dem Infolayer der Elemente
  - Texteigenschaften über Bemassungsstil einstellbar
Version 1.0    26.10.2004   th@hsb-systems.de
   erzeugt Elektroinstallationen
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
U(1,"mm");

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

	PropDouble dHeight(0, U(400), T("Height of Installation"));

	PropString s0(0,sInstList,T("Installation 1"));
	PropString s1(1,sInstList,T("Installation 2"));
	PropString s2(2,sInstList,T("Installation 3"));
	PropString s3(3,sInstList,T("Installation 4"));
	PropString s4(4,sInstList,T("Installation 5"));

	String sAllInsts[] = {s0,s1,s2,s3,s4};

	String sArMill[] = {T("Bottom"),T("Both"),T("Top"),T("Kabelführung versetzen"), T("none")};
	PropString sMill(5,sArMill,T("Milling"));
	PropDouble dMillWidth(1,U(60),T("Width of milling"));
	PropDouble dMillDepth(2,U(30),T("Depth of milling"));
	PropDouble dDiam(3,U(68),T("Diameter"));
	PropDouble dDepthInst(4,U(68),T("Tiefe Installation"));

	String sArOrient[] = {T("horizontal"),T("vertical")};
	PropString sOrient(6,sArOrient,T("Allignment"));

	double dInstOffset = U(72);

	PropDouble dScale(5,2,T("Scale"));
	PropInt nDigits(0,2,T("Digits"));
	PropInt nColor(1,140,T("Color"));
	PropString sDimStyle(7, _DimStyles, T("Dimstyle"));

// on insert
	if (_bOnInsert){
	//if (!_Map.hasInt("bTslInserted")){
		//reportMessage("\nsetting");
		//_Map.setInt("bTslInserted", TRUE);
		showDialog();
		_Element.append(getElement(T("Select element")));
		_Pt0 = getPoint(T("Select insertion point"));
	}

// declare standards
	Element el = _Element[0];
	/*if (!el.bIsValid()) {
		reportMessage("\n" + T("No element found, TSL will be removed"));
		eraseInstance();
		return;
	}*/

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
	_Pt0 = plOL.closestPointTo(_Pt0);
	_Pt0.vis(8);


// define installation vector and offset to zone 0
	Vector3d vzE = vz;
	double dOffsetZone0;
	int nSide=1;
	if (vz.dotProduct(_Pt0 - p0) < 0){
		vzE = - vzE;
		dOffsetZone0 = el.dPosZOutlineBack() + el.zone(0).dH();
		nSide = -1;
	}
	else
		dOffsetZone0 = el.dPosZOutlineFront();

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

	int nMillType;
	for (int i = 0; i < sArMill.length(); i++)
		if ( sArMill[i] == sMill)
			nMillType = i-1;
	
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
	Vector3d vxE = vx;
	if (dxE > 0)
		vxE = -vxE;
	vxE.vis(_PtG[0],21);
	if (_kNameLastChangedProp == "_Pt0")
		_PtG[0] = _Pt0 + vzE * U(100) - vx * dxE;


// define point of installation
	Point3d ptInst = _Pt0 - vz * dOffsetZone0 + vy * dHeight;
	ptInst.vis(2);


// collect beams & sheets
	Beam bm[0];
	bm= el.beam();
	Sheet sh[0];
	sh= el.sheet();	

// diplay drills
	Vector3d vyE = vy;
	if (sOrient == sArOrient[0])
		vyE = vx;
	Point3d ptDrill = ptInst + nSide * vzE * dOffsetZone0 - ((double)nNumInst-1)/2 * vyE * dInstOffset;
	for ( int i = 1; i <= nNumInst; i++) {		
		MetalPart mpDose ( ptDrill, ptDrill - vzE * dDepthInst, dDiam/2);
		Drill dr( ptDrill, ptDrill - vzE * dDepthInst, dDiam/2);
		ptDrill.transformBy(vyE * dInstOffset);
		dr.addMeToGenBeamsIntersect(bm);
		dr.addMeToGenBeamsIntersect(sh);
	}



// define milling
	BeamCut bc0(ptInst, vy , vx, vzE, U(20000), dMillWidth, dMillDepth * 2, nMillType, 0, 0);
	BeamCut bc1;
	if(nMillType == 2){
		// add another grip
		if (_PtG.length() <= 1)
			_PtG.append(_Pt0 + vx * U(400));
		bc0.transformBy(-vy * U(20000) + vx * vx.dotProduct(_PtG[1] - _Pt0));

		bc1 = BeamCut(ptInst, vy , vx, vzE, U(20000), dMillWidth, dMillDepth * 2, -1, 0, 0);
	}

	
// add tools to beams
	if (nMillType != 4) // none
		for (int i = 0; i < bm.length(); i++){
			bm[i].addTool(bc0);
			if(nMillType == 2)
				bm[i].addTool(bc1);
		}
	
// collect points on ptIns
	Point3d ptEnvelope[0];
	ptEnvelope = el.plEnvelope(ptInst).intersectPoints(ptInst, vy);
	Line(ptInst, vy).orderPoints(ptEnvelope);


// define pline for tubes
	PLine pl(vz);
	if (nMillType == -1 || nMillType == 1)
		pl.addVertex(ptInst);
	if (nMillType == 0 || nMillType == 1 || nMillType == 2)
		if (ptEnvelope.length() > 0)
			pl.addVertex(ptEnvelope[ptEnvelope.length() -1]);
	if (nMillType <= 0 || nMillType == 2)
		if (ptEnvelope.length() > 0)
		  pl.addVertex(ptEnvelope[0]);

	if (nMillType == 2){
		pl.transformBy(vx * vx.dotProduct(_PtG[1] - _Pt0));
		pl.addVertex(_Pt0 - vz * dOffsetZone0);
		pl.addVertex(ptInst);
	}


// Display for elementview
	Display dpElement(nColor);
	//dpElement.addViewDirection(vz);
	dpElement.dimStyle(sDimStyle);
	dpElement.elemZone(el,nZone, 'I');	
	dpElement.draw(pl);

	// text instheight
	  String sVText ;
	  sVText.formatUnit(dHeight,2,nDigits);
	  if (_PtG.length() <= 2)
		_PtG.append(ptInst + (vx + vy) * dDiam);
	  if (_PtG.length()>2){
		_PtG[2] = _PtG[2] - vz * vz.dotProduct(_PtG[2] - _Pt0);
		dpElement.draw(T("h=") + sVText,_PtG[2] ,vx,vy,1,1 );
	  }


// Display planview

	// guideline
	  PLine plHilf(_Pt0, _PtG[0]);
	  dpPlan.draw(plHilf);

	// text instheight
	  String sHText ;
	  sHText.formatUnit(dHeight,2,nDigits);
	  Point3d ptTxt;
	  ptTxt = _PtG[0] + vxE * dInstOffset;
	  dpPlan.draw(sHText,ptTxt ,nSide * vx,-vzE,-nSide,0);

	// draw blocks
	  Vector3d vxBlock = vx;
		double dScaleFactor = 1.6;
	  //Point3d ptBlock = _PtG[0];
	  if (sOrient ==	 sArOrient[1])
		vxBlock = vzE;
	  //else
	  //	ptBlock.transformBy(- vxBlock * (nNumInst -1)/2 * dInstOffset * dScaleFactor);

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
			if (sOrient == sArOrient[1])
				vXY = vXY + vxBlock * i * dInstOffset + vzE * dInstOffset/2 * dScale;
			else
				vXY = vXY + vxBlock * (((double)nNumInst -1)/2 - i)* dInstOffset + vzE * dInstOffset/2 * dScale;				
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
			//ptBlock.transformBy(vxBlock * dInstOffset * dScaleFactor);
		}
	  }

// assigning
	assignToElementGroup(el,TRUE,0,'E');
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P""@`H`*`"@`H`*`"@`H`*`
M'Q]ZB141]06%`!0`U_NFFMP9'5$A5(EA3$%`!0`4`%`!0`4`%`!0`4`*OWA2
MEL-;DM9&@4`%`!0!"?O&K1(4T)A5$A0`4`%`!0`4`%`!0`4`%`!0!*.E8FI%
M6QD%`!0`4`%`!0`4`%`!0`^/O42*B/J"PH`*`&O]TTUN#(ZHD*I$L*8@H`*`
M"@`H`*`"@`H`*`"@!1U%)[#6Y+61H%`!0`4`0G[QJT2%-"851(4`%`!0`4`%
M`!0`4`%`!0`4`2CH*R>YJMB*M3(*`"@`H`*`"@`H`*`"@!\?>HD5$?4%A0`4
M`-?[IIK<&1U1(52)84Q!0`4`%`!0`4`%`!0`4`%`"CJ*3V&MR6LC0*`"@`H`
MA/WC5HD*:$PJB0H`*`"@`H`*`"@`H`*`"@`H`E'05D]S5;$5:F04`%`!0`4`
M%`!0`4`%`#X^]1(J(^H+"@`H`:_W330,CJB0JD2PIB"@`H`*`"@`H`*`"@`H
M`*`%'44GL-;DM9&@4`%`!0!"?O&K1(4T)A5$A0`4`%`!0`4`%`!0`4`%`!0!
M*.@K)FJ(JU,@H`*`"@`H`*`"@`H`*`'Q]ZB941]06%`!0`A^Z:$!%5DA5(EA
M3$%`!0`4`%`!0`4`%`!0`4`*.HI/8:W):R-`H`*`"@"$_>-6B0IH3"J)"@`H
M`*`"@`H`*`"@`H`*`"@"4=!63W-5L15J9!0`4`%`!0`4`%`!0`4`.CZFHD5$
MDJ"PH`*`$/W30@(JLD*I$L*8@H`*`"@`H`*`"@`H`*`"@!1U%)[#6Y+61H%`
M!0`4`0G[QJT2%-"851(4`%`!0`4`%`!0`4`%`!0`4`2CH*R>YJMB*M3(*`"@
M`H`*`"@`H`*`"@!R=34R*B25F6%`!0`A^Z:$!%5DA5(EA3$%`!0`4`%`!0`4
M`%`!0`4`*.HI/8:W):R-`H`*`"@"$_>-6B0IH3"J)"@`H`*`"@`H`*`"@`H`
M*`"@"4=!63W-5L15J9!0`4`%`!0`4`%`!0`4`.3K4RV*CN25F6%`!0`A^Z:$
M!%5DA5(EA3$%`!0`4`%`!0`4`%`!0`4`*.HI/8:W):R-`H`*`"@"%OO&K1(4
MT)A5$A0`4`%`!0`4`%`!0`4`%`!0!*.@K)[FJV(JU,@H`*`"@`H`*`"@`H`*
M`')UJ9;%1W)*S+"@`H`0_=-"`BJR0JD2PIB"@`H`*`"@`H`*`"@`H`*`%'44
MGL-;DM9&@4`%`!0!$_WC5+8EB50@JB0H`*`"@`H`*`"@`H`*`"@`H`E7[HK)
M[FBV(JU,PH`*`"@`H`*`"@`H`*`')UJ9;%1)*S+"@`H`0_=-"`BJR0JD2PIB
M"@`H`*`"@`H`*`"@`H`*`%'44GL-;DM9&@4`%`!0!$_WC5+8EB50@JB0H`*`
M"@`H`*`"@`H`*`"@`H`E'05D]S5;$5:F04`%`!0`4`%`!0`4`%`#D^]4RV*C
MN25F6%`!0`A^Z:$!%5DA31+"J$%`!0`4`%`!0`4`%`!0`4`*.HI/8:W):R-`
MH`*`"@")_O&J6Q+$JA!5$A0`4`%`!0`4`%`!0`4`%`!0!*OW163W-%L15J9A
M0`4`%`!0`4`%`!0`4`.3K4RV*CN25F6%`!0`A^Z:$!%5DA30F%42%`!0`4`%
M`!0`4`%`!0`4`*.HI/8:W):R-`H`*`"@")_O&J6Q+$JA!5$A0`4`%`!0`4`%
M`!0`4`%`!0!*OW163W-%L15J9A0`4`%`!0`4`%`!0`4`.3[U3+8J.Y)6984`
M%`"'[IH0$562%-"851(4`%`!0`4`%`!0`4`%`!0`4`35B:A0`4`%`$3_`'C5
M+8EB50@JB0H`*`"@`H`*`"@`H`*`"@`H`D7[HK)[FBV(ZU,PH`*`"@`H`*`"
M@`H`*`')UJ9;%1W)*S+"@`H`0_=-"`BJR0IH3"J)"@`H`*`"@`H`*`"@`H`*
M`"@":L34*`"@`H`B?[QJEL2Q*H051(4`%`!0`4`%`!0`4`%`!0`4`2+]T5E+
M<T6Q'6IF%`!0`4`%`!0`4`%`!0`Y.M3+8J.Y)6984`%`"'D4`159(4T)A5$A
M0`4`%`!0`4`%`!0`4`%`!0!-6)J%`!0`4`1/]XU2V)8E4(*HD*`"@`H`*`"@
M`H`*`"@`H`*`)%^Z*REN:+8CK4S"@`H`*`"@`H`*`"@`H`<G6IEL5'<DK,L*
M`"@`H`AJR0IH3"J)"@`H`*`"@`H`*`"@`H`*`"@":L34*`"@`H`B?[QJEL2Q
M*H051(4`%`!0`4`%`!0`4`%`!0`4`2)]T5G+<TCL1UH9A0`4`%`!0`4`%`!0
M`4`.3[U3+8J.Y)6984`%`!0!#5DA30F%42%`!0`4`%`!0`4`%`!0`4`%`$U8
MFH4`%`!0!$_WC5+8EB50@JB0H`*`"@`H`*`"@`H`*`"@`H`D3[HK.6YI'8CK
M0S"@`H`*`"@`H`*`"@`H`<GWJF6Q4=R2LRPH`*`"@"&K)"FA,*HD*`"@`H`*
M`"@`H`*`"@`H`*`)JQ-0H`*`"@")_O&J6Q+$JA!5$A0`4`%`!0`4`%`!0`4`
M%`!0!(GW16<MS2.Q'6AF%`!0`4`%`!0`4`%`!0`Y/O5,MBH[DE9EA0`4`%`$
M-62%-"851(4`%`!0`4`%`!0`4`%`!0`4`35B:A0`4`%`$3_>-4MB6)5""J)"
M@`H`*`"@`H`*`"@`H`*`"@"1/NBLY;FD=B.M#,*`"@`H`*`"@`H`*`"@!4^\
M*F6PX[DM9F@4`%`!0!#5DA30F%42%`!0`4`%`!0`4`%`!0`4`%`$U8FH4`%`
M!0!$_P!XU2)8E,059(4`%`!0`4`%`!0`4`%`!0`4`2)]T5G+<TCL1UH9A0`4
M`%`!0`4`%`!0`4`*GWA4RV''<EK,T"@`H`*`(:LD*:$PJB0H`*`"@`H`*`"@
M`H`*`"@`H`FK$U"@`H`*`(Y/O52$QM,059`4`%`!0`4`%`!0`4`%`!0`4`2)
M]VLY;FD=B.M#,*`"@`H`*`"@`H`*`"@!4^\*4MAQW):R-`H`*`"@"&K)"FA,
M*HD*`"@`H`*`"@`H`*`"@!0"<X!..:`$H`FK$U"@`H`*`(Y/O52$QM,059`4
M`%`!0`4`%`!0`4`%`!0`4`2)]T5G+<TCL1UH9A0`4`%`!0`4`%`!0`4`*GWA
M2EL..Y+61H%`!0`4`0U9(4T)A5$A0`4`%`!0`](F<$CH/6@`,4@&=IH`GCM@
M4RQR3Z'I0`&T'8F@"1?+B4*>/UH`=L1P#@$4`0.R9PJ#`[FE9#NQI`QD=*AJ
MQ:=Q*D84`1R?>JD)C:8@JR`H`*`"@`H`*`"@`H`*`"@`H`D3[M9RW-([$=:&
M84`%`!0`4`%`!0`4`%`"K]X4I;#6Y+61H%`!0`4`0U9(4T)A5$EF.U)7+DC/
M:@`:UY&"0.^>:`)8D2)>>#ZG@F@!QC5CN.#QU/-`##*(SM'S8_"@"175TW>G
M6@"NTK$\'`]!0!+%(3&V>2M`%?K0!+$VV*3VH`BH`4?ZL_4?UJ9;%1W$K,L*
M`(Y/O52$QM,059`4`%`!0`4`%`!0`4`%`!0`4`2)]VLY;FD=B.M#,*`"@`H`
M*`"@`H`*`"@!5^\*4MAK<EK(T"@`H`*`(:LD*:$QT2[Y%7&<GFJ)-*@!"<`G
MTH`ILQ9B3U-`$D4FV-AZ#(H`BH`D0GRY.>3C_/Y4;`1T`/3[C`_Q$"@!G2@!
MRL$&TG!8X^@]:`$V'M@CU!XHN%@)XP.GKZUG)W-$K"5(PH`CD^]5(3&TQ!5D
M!0`4`%`!0`4`%`!0`4`%`!0!(GW:SEN7'8CK0@*`"@`H`*`"@`H`*`"@!5^\
M*4MAK<EK(T"@`H`*`(3]XU:)"FA,5&V.&]#5$EHS`'MCL<T`.\P,,#/(P*`(
M*`'J=H]2>"`1G'T]^U`"%&'8X]<4`-,@7"C/!SN!'^';ZT`&Z,\@D>V/Y<_U
M_.@"-G)/H!T%`#C,YY."?7'^?UH`C)R<GK0!*.@K)[FJ%I`%`!0!')]ZJ0F-
MIB"K("@`H`*`"@`H`*`"@`H`*`"@!Z=*SEN7'896A`4`%`!0`4`%`!0`4`%`
M"K]X4I;#6Y+61H%`!0`4`0G[QJT2%-"851(H=E&`Q`].U`"[SW5?^^10`XS$
M_P`*Y]>?\:`&$ECD]:`$H`*`"@`H`*`"@"4=!63W-4+2`*`"@".3[U4A,;3$
M%60%`!0`4`%`!0`4`%`!0`4`%`$B?=K.6Y<=B.M"`H`*`"@`H`*`"@`H`*`%
M7[PI/8:W):R-`H`*`"@"$_>-6B0IH3"J)"@`H`*`"@`H`*`"@`H`*`"@"4=!
M63W-4+2`*`"@".3[U4A,;3$%60%`!0`4`%`!0`4`%`!0`4`%`$B?=K.6Y<=B
M.M"`H`*`"@`H`*`"@`H`*`%7[PI2V&MR6LC0*`"@`H`A/WC5HD*:$PJB0H`*
M`"@`H`*`"@`H`*`"@`H`E'05D]S5"T@"@`H`CD^]5(3&TQ!5D!0`4`%`!0`4
M`%`!0`4`%`!0`].E9RW+CL,K0@*`"@`H`*`"@`H`*`"@!5^\*3V&MR6LC0*`
M"@`H`A/WC5HD*:$PJB0H`*`"@`H`*`"@`H`*`"@`H`E'05D]S5;"T@"@`H`C
MD^]5(3&TQ!5D!0`4`%`!0`4`%`!0`4`%`!0`].E9RW+CL,K0@*`"@`H`*`"@
M`H`*`"@!1U%)[#6Y+61H%`!0`4`0G[QJT2%-"851(4`%`!0`4`%`!0`4`%`!
M0`4`2CH*R>YJMA:0!0`4`1R?>JD)C:8@JR`H`*`"@`H`*`"@`H`*`"@`H`>G
M2LY;EQV&5H0%`!0`4`%`!0`4`%`!0`HZBD]AK<EK(T"@`H`*`(3]XU:)"FA,
M*HD*`"@`H`*`"@`H`*`"@`H`*`)1T%9/<U6PM(`H`*`(Y.M4A,;3$%60%`!0
M`4`%`!0`4`%`!0`4`%`#TZ5G+<N.PRM"`H`*`"@`H`*`"@`H`*`%'44GL-;D
MM9&@4`%`!0!"?O&K1(4T)A5$A0`4`%`!0`4`%`!0`4`%`!0!*.@K)[FJV%I`
M%`!0`R3M5(3&4Q!5D!0`4`%`!0`4`%`!0`4`%`!0`].E9RW+CL,K0@*`"@`H
M`*`"@`H`*`"@!1U%)[#6Y+61H%`!0`4`0G[QJT2%-"851(4`%`!0`4`%`!0`
M4`%`!0`4`2CH*R>YJMA:0!0`4`,D[52$QE,059`4`%`!0`4`%`!0`4`%`!0`
M4`/3@5G+<N(RM"`H`*`"@`H`*`"@`H`*`%'44GL-;DM9&@4`%`!0!"?O&K1(
M4T)A5$A0`4`%`!0`4`%`!0`4`%`!0!*.@K)[FJV%I`%`!0`R3M5(3&4Q!5D!
M0`4`%`!0`47`7!I70[,,4N8?*+@4N9CL&*5V%@H&%`#:T,PH`*`"@`H`*`"@
M`H`*`%'44GL-;DM9&@4`%`!0!$W#&K1+$IB"J)"@`H`*`"@`H`*`"@`H`*`"
M@"1?NBLGN:+8=2&%`!0`R3M5(3&4Q!BJNB;"XI<P6#%',/E%P*5V.R"D`4#"
M@`H`,T`)D4"#=18+ADT[`)5D!0`4`%`!0`4`%`!0`4`*.HI/8:W):R-`H`*`
M"@")_O&J6Q+$JA!5$A0`4`%`!0`4`%`!0`4`%`!0!*OW163W-%L+2&%`!0`R
M3M5(3&4Q#ATI#"@`H`,B@!-U%A!NIV`3)H`*`"@`H`*`"@`JR`H`*`"@`H`*
M`"@`H`*`%'44GL-;DM9&@4`%`!0!$_WC5+8EB50@JB0H`*`"@`H`*`#!I70[
M,7%+F"P8HYA\HN!2NQV04AA0`N32`-QHL%Q=XHL%QKD'&*:0F-I@&30`9-`!
M0`4`%`!0`4`%`!0`4`%`!0`59`4`%`!0`4`%`!0`4`%`"CJ*3V&MR6LC0*`"
M@`H`B?[QJEL2Q*H055R1<&E=#LPQ2YA\H8I<S"PN!1=CL%(84`%`!0`9%`";
MJ+"#=3L`F30`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%60%`!0`4`%
M`!0`4`%`!0`HZBD]AK<EK(T"@`H`*`(G^\:I;$L0=:8#J0PH`*`#-`"9%`@W
M46"X9-.P"9-`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"4"#</6G8+B;Q
M18+@"S?=4GZ<T[$N208?N5'XCC^M.PN83"]WS]!G^>*+(+O^OZ8^@84`%`!0
M`4`%%PL+@TKH=F&*7,/E%P*7,QV#%*X6%R:0PW&BP7%W46"X;A18=QC<M31+
M$I@+NHL`F30`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`)D>M`A-XIV"
MXF_VHL*XN).Z[?<\?SJN4GG0F#W=1^.?Y9HL'-ZA\GJQ_#'^-&@:B;E'1,_4
M_P"&*86??^OQ#>W;`^@_KUHN'*A"S-]XD_4T@22V$H&%`$V#2NAV8N*7,%@Q
M1S#Y1<"E=CL@I`%`PH`*`#-`"9%`@W46"X9-.P"9-`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`"4"#</6G8+B;Q18+@"S?=4GZ<T[$N208?N5'XCC^M.P
MN83"]WS]!G^>*+(+O^OZ8F4'8GZG'^?SIAK_`%_7Z!O]%4?AG^>:`MY_U\@\
MQ^S$>PXHN'*AM(84`%`!0`4`%`!0`4`6*S-`H`*`#(H`3-%A!NIV`3)H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$R/6@0F\4[!<3?[46%<7$G=2/<
MC'\ZKE)YT)@]W4?CG^6:+!S>H?(.I8_AC]?_`*U`:_U_7ZB;E'1,_4_X8IA9
M]_Z_$-Y[`#Z`?_KHN'*A"S-]XD_4T@22V$H&%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`3Y-18L3)H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`2@0;AZT[!<3
M>*+!<`6;[JD_3FG8ER2##]R%^I_R:=A<PF!WDS]`?ZXHL%WV_K\1/D]&/OG'
M^/\`.@-1=X_A11^O\Z86\_Z^0GF/V;'TX_E1<.5#:0PH`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@":H+"@`H`*`"@`H`*`"@`H`*`"@`H`3(]:!"
M;Q3L%Q-_M185Q<2=U(]R,?SJN4GG0F#W=1^.?Y9HL'-ZA\@ZEC^&/U_^M0&O
M]?U^HFY1T3/U/^&*86??^OQ#>>P`^@'_`.NBX<J$+,WWB3]32!)+8%&Y@,@>
MYH&!Z^M`"4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M35!84`%`!0`4`%`!0(3</6G8+B;Q18+@"S?=4GZ<T[$N208?N0OU/^33L+F$
MP.\F?H#_`%Q18+OM_7XB?(.S'WSC_&F&H;_15'X9_GF@+>?]?(/,?LV/IQ_*
MBX<J&TAA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`35!8F0.]`A-PIV"XF_P!J+"N+B3^Z1[GBGRD\Z$P>[J/Q
MS_*G8.;U#Y!U+'\,?K_]:@-?Z_K]1-RCHF?J?\,4PL^_]?B&\]@!]`/_`-=%
MPY4(69OO$GZFD"26PE`PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`?@=Y,_0'^N*+"N^W]?B)\
M@[,??./\:8:AO]%4?AG^>:`MY_U\@\Q^S8^G'\J+ARH;2&%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
<0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#_V0!0
`

#End
