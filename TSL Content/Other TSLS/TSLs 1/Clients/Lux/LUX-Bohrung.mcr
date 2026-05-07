#Version 8
#BeginDescription
/// Version 1.37   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Zonenwahl in Putzebene nicht möglich
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 37
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Elementbohrung senkrecht zur XY-Ebene des Elements
/// </summary>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.37   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Zonenwahl in Putzebene nicht möglich
/// Version 1.36   04.02.2010   th@hsbCAD.de
/// Darstellung Wand / Decke unterschiedlich
/// Version 1.35   29.01.2010   th@hsbCAD.de
/// bei Deckenelementen wird die Darstellung der Bohrung auf die Unterkante der Deckenbbalken beschränkt
/// die Sichtbarkeit der Bohrungen wurde für die X- und Y-Richtung deaktiviert
/// Version 1.34   29.01.2010   th@hsbCAD.de
/// Volumenkörper werden nicht mehr gebohrt dargestellt. Die Bohrung wird als Voluemn dargestellt um Toleranzen
/// bei der Vermassung auszuschliessen
/// Version 1.33   22.10.2009   th@hsbCAD.de
/// bugfix Durchmesser bei Deckenbohrung
/// Version 1.32   01.10.2009   th@hsbCAD.de
/// Erweiterung für Deckenelemente
/// Version 1.31   02.07.2009   th@hsbCAD.de
/// Redundanzprüfung 'Bohrung in Sackloch' ergänzt
/// Version 1.30   28.05.2009   th@hsbCAD.de
/// Version 1.29   28.05.2009   th@hsbCAD.de
/// Zonenzuordnung nochmals korrigiert
/// Version 1.28   07.05.2009   th@hsbCAD.de
/// Fräsungen für Dunstabzugsöffnungen, Lüfter etc je Seite kombinert
/// Version 1.27   07.05.2009   th@hsbCAD.de
/// Zonenzuordnung korrigiert
/// Version 1.26   29.04.2009   AL
/// Bohrungen werden von der WBZ nicht mehr bearbeitet Z. 301 
/// Version 1.25   23.04.2009   th@hsbCAD.de
/// Bohrungen mit von den vordefinierten abweichenden Durchmessern werden einzelnd den Zonen zugeordent
/// Version 1.24   03.04.2009   th@hsbCAD.de
/// Sperrflächen ergänzt
/// Version 1.23   03.04.2009   th@hsbCAD.de
/// Die Bohrung bei Innenwänden erfolgt immer von der Seite der Sacklochbohrung
/// Version 1.22   03.04.2009   th@hsbCAD.de
/// Bohrtiefenbegrenzung
/// Version 1.21   02.04.2009   th@hsbCAD.de
/// Bohrtiefenbegrenzung vorbereitet
/// Version 1.20    07.01.2009   AL
///    - Index-Vorgabe von 0 auf 3 geä. --> Maschinenptimierung!
/// Version 1.19    05.12.2008   th@hsbCAD.de
///    - Korrektur Modus Platten
/// Version 1.18    27.08.2008   th@hsbCAD.de
/// Version 1.17    27.08.2008   th@hsbCAD.de
///    - Indexkorrektur
/// 
/// Version 1.16    14.08.2008    AL
///    - max. Bohrlänge an neue längere Bohrer angepasst!
/// Version 1.15    26.07.2007    th@hsbCAD.de
///    - automatische Sperrflächen ergänzt
/// Version 1.14    30.05.2007    AL
///    - max. Bohrtiefe bei 21er Bohrung von 200 auf 203 mm geä. Z.30
/// Version 1.13    26.10.2006    AL
///    - Anzahl der Zeilen in den Eigenschaften auf 4 erhöht, um "kleine Pfeile" zu verhindern
/// Version 1.12   02.08.2006   AL
///    - showDialog auf Vorgabe gestellt! Z.43
/// Version 1.11   13.03.2006   AL
///    - Fehler behoben; Fräsungen mit Tiefe = 0 werden wieder von 2 Seiten gebohrt! S.225
///    - Fehler behoben; Fräsungen mit Tiefe = 0 werden max. 60 mm ( dArCNCMillDepth[0] ) tief gefräst S.216
/// Version 1.10   09.01.2006   AL
///    - Bohrseite kann mit a.d.D oder geg. ausgewählt werden.
/// Version 1.9   12.09.2005   AL
///    - bei 10er + 18,4er IW's werden Bohrungen nur noch von einer Seite gebohrt.
///    - max- Bohrtiefe geä.
/// Version 1.8   14.07.2005   th@hsbCAD.de
///    - Zonenausrichtung für GKB-Wände erweitert
/// Version 1.7   04-07-2005   AL
///    CNC: Bohrungen/Fräsungen werden nicht vom WBZ hergestellt
/// Version 1.6   01.07.2005   th@hsb-systems.de
///    - Indexkorrektur für Satelittenfunktionen
/// Version 1.5   26-03-2004   th@hsb-systems.de
///    CNC: Bearbeitungstiefe auf Werkzeugmasse beschränkt. Hinweis beim Überschreiten der maximalen Werkzeugdaten.
/// Version 1.4   26-03-2004   th@hsb-systems.de
///    CNC: Bohrungsdurchmesser korrigiert
/// Version 1.3   23-03-2004   th@hsb-systems.de
///    Mehrfachbearbeitungen unterdrückt
/// Version 1.2   10-02-2004   Author th@hsb-systems.de
///      sinkhole operation done by millinghead if drilldiam not found
/// Version 1.1   10-02-2004   Author th@hsb-systems.de
/// elemdrill added
/// # Version 1.0   10-02-2004   Author as@hsb-cad.com


// basics and props
	Unit(1,"mm");//Script uses mm
	double dEps = U(0.1);
	PropDouble dDiamSH(0,U(63),T("Diameter")+" "+T("Sink hole"));
	PropDouble dDepthSH(1,U(25),T("Depth")+" "+T("Sink hole"));
	PropDouble dDiam(2,U(16),T("Diameter"));
	PropDouble dDepth(3,U(0),T("Depth"));
	
	String sArSide[] = {T("Opposite Iconside"), T("Iconside")};
	PropString sSide(2,sArSide,T("Side"));
	int nArOnIcon[] = {-1,1};
	int nOnIcon= nArOnIcon[sArSide.find(sSide,0)];
	
	PropInt nToolIndex(0,3,T("Toolindex"));
	
	String arDrill[] = {T("All"), T("Beams"), T("Sheeting")};
	PropString strDrill(0,arDrill,T("Drill"),0);
	
	String arSTurn[]= {T("Against course"),T("With course")};
	int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString strTurn(1,arSTurn,T("Turning direction"));
	int nTurn = arNTurn[arSTurn.find(strTurn,0)];
	
	int nOShoot = _kNo;
	
	//declare values for holes which will be done by a drill, non matching diams will be millings
	double dArCNCDrillDiam[] = {U(6), U(16), U(21)}; 
	double dArCNCDrillDepth[] = {U(50), U(262), U(262)};
	double dArCNCMillDepth[] = {U(60), U(72)}; // Inthermo, OSB 
	double dCNCDiam;
	int bCNCasDrill = FALSE;
	double dTolerance= U(2);

	String sArCodeInterior[] = {"I","J","K","L"};

	// set plaster namme
	String sPlaster = "PUTZ";


// on insert
	if(_bOnInsert)
	{
	  _Element.append(getElement(T("Select an element")));
	  _Pt0 = getPoint(T("Select an insertion point"));
		showDialog(T("|_Default|")); 
	  return;
	}
// _____________________________________________________________________________________________

	setMarbleDiameter(U(2));

	if (_Element.length() == 0) { eraseInstance(); return; }
	
	// Define a coordinate system. Based on the element, through _Pt0
	//CoordSys csEl = _Element[0].coordSys(_Pt0);


	// Add this TSL tozone E0
	assignToElementGroup(_Element[0],TRUE,0,'Z');

// test element type
	int nElementType;
	ElementRoof elRoof;
	if (_Element[0].bIsKindOf(ElementRoof()))
	{
		nElementType=1;	
		elRoof = (ElementRoof)_Element[0];
	}
	Element el = _Element[0];
	CoordSys cs = el.coordSys(_Pt0);
	
	// modifications for elementRoof
	if (elRoof.bIsValid())
	{
		double d = elRoof.dReferenceHeight();
	//cs.transformBy(-cs.vecZ()*elRoof.dReferenceHeight());		
	}
	
// detect plaster zone, first found is valid. 0 means no plaster detected
	int nPlasterZone;
	for (int i=5;i>-6;i--)
		if (el.zone(i).material().makeUpper()==sPlaster)
		{
			nPlasterZone=i;
			break;	
		}
			
	Vector3d vx,vy,vz;
	vx = cs.vecX();
	vy = cs.vecY();
	vz = cs.vecZ();	
		_Pt0 = cs.ptOrg();
	_Pt0.vis(6);
	
	Point3d ptIns = _Pt0;

// check wall type
	int bInterior;
	if (sArCodeInterior.find(el.code())>-1)
		bInterior=true;

// wenn GKB auf AW 
	double GKBd = U(0);
	if (el.zone(-2).dH() > 0){
		GKBd = el.zone(-2).dH(); 
 	 }

// Place ptIns on top of selected zone.
	int nZn = 0;
	int nZnG = 0;

// Zonen werden festgelegt
	if (nOnIcon > 0){ // von dieser Seite bohren
		nZn = 1;
		nZnG = -1;
		if (GKBd > 0) nZnG = -2;
		}
	else{			// geg. bohren
		nZn = -1;
		if (GKBd > 0) nZn = -2;
		nZnG = 1;
		}

// ints and doubles
	int nCNCDiam = dArCNCDrillDiam.find(dDiam);
	int bUseMill;
	double dMaxDrillLength;
	// no proper drill head found, use mill instead
	if (nCNCDiam<0)
		bUseMill=true;
	else
		dMaxDrillLength=dArCNCDrillDepth[nCNCDiam];
		
//Determine the complete thickness off the element, ignore plaster zones
	double dThicknessEl, dThicknessIconSide,dThicknessOtherSide;
	for (int i = -5;i<0;i++) 
	{
		if (el.zone(i).material().makeUpper()==sPlaster)continue;
		dThicknessOtherSide= dThicknessOtherSide+el.zone(i).dH();
	}
	for (int i = 1;i<6;i++) 
	{
		if (el.zone(i).material().makeUpper()==sPlaster)continue;	
		dThicknessIconSide= dThicknessIconSide+el.zone(i).dH();	
	}
	dThicknessEl = dThicknessOtherSide+dThicknessIconSide+el.zone(0).dH();

// set the depth by element
	if (dDepth <=0)
		dDepth.set(dThicknessEl);
	
		
// main tooling direction
	Point3d ptStartEnd[0];
	ptStartEnd.append(_Pt0 - vz*(vz.dotProduct(_Pt0-el.ptOrg())+dThicknessEl-dThicknessIconSide));//
	ptStartEnd[0].vis(1);
	Vector3d vzT = vz; vzT.vis(ptStartEnd[0]+vx * U(200),12);
	ptStartEnd.append(ptStartEnd[0]+ vzT*dThicknessEl);	
	ptStartEnd[1].vis(3);

// the sink point
	Point3d ptSinkStart = ptStartEnd[0];
	Vector3d vzSink = vzT;
	if(nZn>0)
	{
		ptSinkStart = ptStartEnd[1];
		vzSink*=-1;	
	}	
	
// determine through drill
	int bIsThrough;
	if(!(abs(dThicknessEl-dDepth)>dEps))	
		bIsThrough=true;		

	// the genbeams
		GenBeam gb[]=el.genBeam();	
		
// drill as drill
	if(!bUseMill && nElementType!=1)
	{

	// drill can be processed with one drill
		int bProcessAsOne;
		if (dDepth < dMaxDrillLength && dDepth<dThicknessEl)
			bProcessAsOne=true;
	
	// overwrite conditions for interior walls
		if (bInterior)
			bProcessAsOne=true;		
	

		
		if (nOnIcon==1 && (!bIsThrough || bInterior))
		{
			ptStartEnd.swap(0,1);	
			vzT*=-1;	
		}
			
	// calc the depth from each side
		double dThisDepth = dDepth, dOtherDepth;
		if (bIsThrough)// complete
		{
			dOtherDepth = dThicknessIconSide;
			dThisDepth = 	dThicknessEl - dOtherDepth-dTolerance;
			// the drill length is exceeded
			if (dThisDepth>dMaxDrillLength) 
			{
				dOtherDepth = dThicknessIconSide+dThisDepth-dMaxDrillLength;
				dThisDepth = dMaxDrillLength;
			}			
		}
	
	//
		if (bProcessAsOne && bIsThrough)
		{
			dThisDepth = dThicknessEl-dTolerance;
			dOtherDepth = 0;
		}
			
	// Display
		Display dp(-1);
		dp.color(el.zone(nZn).color());
		dp.draw(PLine( ptStartEnd[0]+vzT*(dThisDepth-1.5*dDiam)+vx*.5*dDiam,ptStartEnd[0]+vzT*dThisDepth,
			ptStartEnd[0]+vzT*(dThisDepth-1.5*dDiam)-vx*.5*dDiam));
		if (dOtherDepth>dEps)
		{
			dp.color(el.zone(nZnG).color());//ptStart+vzT*(dThisDepth-.5*dDiam))
			dp.draw(PLine(ptStartEnd[1]-vzT*(dOtherDepth-1.5*dDiam)+vx*.5*dDiam,ptStartEnd[1]-vzT*dOtherDepth ,
				ptStartEnd[1]-vzT*(dOtherDepth-1.5*dDiam)-vx*.5*dDiam));	
		}
		dp.color(7);

		
	// the tools
		Drill dr;
		if (bIsThrough)
			dr = Drill(ptStartEnd[0],ptStartEnd[1],dDiam/2);
		else
			dr = Drill(ptStartEnd[0],ptStartEnd[0]+vzT*dDepth,dDiam/2);
		
	// vary display for SF or ElRoof	
		if(nElementType==1) // elroof
		{
			Body bdDr=dr.cuttingBody();
			dp.draw(bdDr);			
		}
		else
		{
			dr.excludeMachineForCNC(_kAnyMachine);
			dr.addMeToGenBeamsIntersect(gb);
		}
		
	// varias for no nail	
		PLine plRec;
		double dScaleNN = .55;
		if (dThisDepth>0 && dDiam>0)
		{
			int nThisZone = nZn;
			if (nOnIcon==1 && !bInterior)	nThisZone=nZnG;			
			Point3d pt = ptStartEnd[0];
			ElemDrill elDrillThis(nThisZone , pt, vzT, dThisDepth, dDiam, nToolIndex);
			if (_bOnDebug)Body(pt,pt+vzT*dThisDepth,dDiam/2).vis(1);
			el.addTool(elDrillThis);		
			if (_bOnDebug) reportNotice("\nThisZone : " + nThisZone );
			if (!(dDepthSH>0 && dDiamSH>0))
			{
				plRec.createRectangle(LineSeg(pt-(vx+vy)*dScaleNN*dDiam,pt+(vx+vy)*dScaleNN*dDiam),vx,vy);
				ElemNoNail elNN(nZn,plRec);
				el.addTool(elNN);
			}
		}
		
		// test if a potential second drill interferes with a potential sink. don't perform drill if this is true
		int bOtherDrillInSink;
		Point3d ptSinkEnd, ptDrillEnd;
		ptSinkEnd = ptSinkStart+vzSink*dDepthSH;ptSinkEnd.vis(1);
		ptDrillEnd = ptStartEnd[1]-vzT*dOtherDepth;ptDrillEnd.vis(89);
		double dInterfere =vzSink.dotProduct(ptSinkEnd-ptDrillEnd)+dEps;
		if(dInterfere >0 && dDiamSH>dDiam)
			bOtherDrillInSink=true;		
		
		if (dOtherDepth>0 && dDiam>0)
		{
			int nThisZone = nZnG;
			if (nOnIcon==1)	nThisZone=nZn;
			if (_bOnDebug) reportNotice("\nThis other Zone : " + nThisZone );
			Point3d pt = ptStartEnd[1];
			ElemDrill elDrillOther(nThisZone , pt, -vzT, dOtherDepth, dDiam, nToolIndex);
			if(!bOtherDrillInSink)
				el.addTool(elDrillOther);
			if (_bOnDebug)Body(pt,pt-vzT*dOtherDepth,dDiam/2).vis(4);
			plRec.createRectangle(LineSeg(pt-(vx+vy)*dScaleNN*dDiam,pt+(vx+vy)*dScaleNN*dDiam),vx,vy);
			ElemNoNail elNN(nZnG,plRec);
			el.addTool(elNN);		
			
		}
	// the sink
		if (dDepthSH>0 && dDiamSH>0)
		{
			Point3d pt = ptSinkStart;
			
			Drill drSink(ptSinkStart,ptSinkStart+vzSink*dDepthSH,dDiamSH/2);
		// vary display for SF or ElRoof	
			if(nElementType==1) // elroof
			{
				Body bdDr=dr.cuttingBody();
				dp.draw(bdDr);			
			}
			else
			{
				drSink.excludeMachineForCNC(_kAnyMachine);				
				drSink.addMeToGenBeamsIntersect(gb);	
			}
			
			if (_bOnDebug) reportNotice("\noutmost sink: " + nZn);
			ElemDrill elDrillSink(nZn, ptSinkStart, vzSink, dDepthSH, dDiamSH, nToolIndex);
			el.addTool(elDrillSink);	
			
			plRec.createRectangle(LineSeg(pt-(vx+vy)*dScaleNN*dDiamSH,pt+(vx+vy)*dScaleNN*dDiamSH),vx,vy);
			ElemNoNail elNN(nZn,plRec);
			el.addTool(elNN);					
		}		
	}
// end drill as drill	

// mill each zone individually with it's given depth if the drill geometry intersects
	else if (bUseMill && nElementType!=1)
	{
		Display dp(7);
		
		// loop for regular drill and potential sinkhole
		double dThisDepth, dThisDiam;
		dThisDepth = dDepth;
		dThisDiam = dDiam;
		Vector3d vzThis;
		
		// loop diameter and sinkhole diameter
		for (int s=0;s<2;s++)
		{
			vzThis = vzT;
			if (dThisDepth<=0  || dThisDiam<=0 )continue;
			
			Point3d ptExtr[0];
			ptExtr.append(ptStartEnd[0]);
			ptExtr.append(ptStartEnd[0]+vzThis*dThisDepth );
			// swap ref and vec
			if (nOnIcon > 0)
			{
				vzThis*=-1;			
				ptExtr[0]=ptStartEnd[1];
				ptExtr[1]=ptExtr[0]+vzThis*dThisDepth ;
			}
			
			PLine (ptExtr[0],ptExtr[1]).vis(6);
			
			// collect required zones on each side and determine total drill depth
			int nThisSide =1;
			for (int j=0;j<2;j++)
			{
			
				int nOuterZone;
				double dTotalDepth;
				for (int i=1;i<6;i++)
				{
					int nThisZone = i*nThisSide;
					if(el.zone(nThisZone ).dH()<=0) break;
					nOuterZone=nThisZone;
					dTotalDepth	+=el.zone(nThisZone ).dH();
				}
				
				// test if the combined drill intersects with the given drill geo
				Vector3d vzZn = el.zone(nOuterZone).vecZ();
				Point3d ptExtrZn[0];
				ptExtrZn.append(el.zone(nOuterZone).ptOrg()+vzZn*(el.zone(nOuterZone).dH()-dTotalDepth));
				ptExtrZn.append(el.zone(nOuterZone).ptOrg()+vzZn*el.zone(nOuterZone).dH());

							
				double d1 = vzThis.dotProduct(ptExtrZn[1]-ptExtr[0]);
				double d2 = vzThis.dotProduct(ptExtrZn[0]-ptExtr[1]);
							
				// the combined does intersect, drill combined
				if ((d1<0 || d2<0) && dTotalDepth > 0) 
				{			
					Point3d ptDr0 = _Pt0 - vzZn*vzZn.dotProduct(_Pt0-ptExtrZn[1]);
					Point3d ptDr1 = ptDr0 - vzZn *dTotalDepth;
					ptDr0.vis(6);
					
					// vary display for SF or ElRoof	
					if(nElementType==1) // elroof
					{
						Body bdDr(ptDr0,ptDr1,dThisDiam /2);
						dp.draw(bdDr);
					}
					else
					{
						Drill dr(ptDr0,ptDr1,dThisDiam /2);
						dr.cuttingBody().vis(6);
						dr.excludeMachineForCNC(_kAnyMachine);
						dr.addMeToGenBeamsIntersect(gb);	
					}
							
					ElemDrill elDrill(nOuterZone, ptDr0,- vzZn, dTotalDepth, dThisDiam , nToolIndex);
					el.addTool(elDrill);
					if (_bOnDebug) reportNotice("\outmost: " + nOuterZone);
					// no nail
					PLine plRec;
					double dScaleNN=.55;
					plRec.createRectangle(LineSeg(ptDr0-(vx+vy)*dScaleNN*dThisDiam,ptDr0+(vx+vy)*dScaleNN*dThisDiam),vx,vy);
					ElemNoNail elNN(nOuterZone,plRec);
					el.addTool(elNN);				
				}
				nThisSide =-1;
			}			
			dThisDepth = dDepthSH;
			dThisDiam = dDiamSH;
		}
	}
	// simple drill, no CNC	
	else
	{
		if (nOnIcon==-1)
			ptStartEnd.swap(0,1);
		Vector3d vzDr = 	nOnIcon*vzT;
		
		Display dp(7);
		dp.addHideDirection(vx);
		dp.addHideDirection(vy);
		dp.addHideDirection(-vx);
		dp.addHideDirection(-vy);		
		Body bdDr; 		
	// correct location for roofelements
		if (nElementType==1)
		{
			ElementRoof elRoof = (ElementRoof) el;
			Point3d ptEnd = ptStartEnd[1];
			ptEnd.transformBy(vz*(vz.dotProduct(el.ptOrg()-ptEnd)+elRoof.dReferenceHeight()));
			bdDr=Body (ptStartEnd[1],ptEnd,dDiam/2);	
			if (dDiamSH>0 && dDepthSH>0)
				bdDr.addPart(Body(ptStartEnd[1],ptStartEnd[1]-vzDr*dDepthSH,dDiamSH/2));
			dp.draw(bdDr);
			
		}
		else
		{
			Drill dr(ptStartEnd[1],ptStartEnd[1]-vzDr*dDepth,dDiam/2);
			dr.addMeToGenBeamsIntersect(gb);
			if (dDiamSH>0 && dDepthSH>0)
			{
				Drill drSink(ptStartEnd[1],ptStartEnd[1]-vzDr*dDepthSH,dDiamSH/2);
				drSink.addMeToGenBeamsIntersect(gb);
			}			
		}
				
		if (_bOnElementDeleted)
		{
			eraseInstance();
			return;
		}
		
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!M9&X4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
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
<@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`#_V0"@
`






























#End
