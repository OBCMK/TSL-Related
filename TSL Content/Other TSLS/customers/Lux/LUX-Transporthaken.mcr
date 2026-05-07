#Version 8
#BeginDescription
/// Version 2.9   31.03.2010   AL
///   - bugfix bei 70er Obergurt
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen Transporthaken.
/// </summary>

/// <remark Lang=en>
/// Insert is semi automated by separate distribution tsl 
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>
/// Version 2.9   31.03.2010   AL
///   - bugfix bei 70er Obergurt
/// Version 2.8   19.08.2009   th@hsbCAD.de
///   - bugfix bei Elementneuberechnung
/// Version 2.7   29.01.2009   th@hsbCAD.de
///   - Darstellung Multiwand verbessert
/// Version 2.6   07.11.2008   th@hsbCAD.de
///   - Unterscheidung GH Transporthaken / Wandverschraubung
/// Version 2.5   07.11.2008   th@hsbCAD.de
///   - Datenexport Zeitvorgabe Vereinheitlichung GH
/// Version 2.4   07.11.2008   th@hsbCAD.de
///   - Datenexport Zeitvorgabe Sichtbarkeit unterdrückt
/// Version 2.3   06.11.2008   th@hsbCAD.de
///    - Datenexport Zeitvorgabe
/// Version 2.2   14.08.2008    AL
///    - Abzugsmaß für die Ermittlung der Sacklochtiefe von 73  auf 70 mm geä.. Dadurch wird bei 8er OG 10 mm angesenkt"
/// Version 2.1   05.12.2006    AL
///    - die Gewindehülsen werden bei OG-Höhe > 160 mm    90 mm angesenkt!! Z.184
/// Version 2.0   04.12.2006    th@hsbCAD.de
///    - die Senktiefe der Gewindehülsen wird beim Einfügen bei Bedarf automatisch
///      auf spezifische Vorgabewerte gesetzt
/// Version 1.9   11.11.2004    AL
///    - GH Bohrung von 25 auf 26 mm geä.
/// Version 1.8   27.09.2004    AL
///    - Sacklochtiefe von 10 auf 27 mm geä.
/// Version 1.7   17.09.2004    th@hsb-systems.de
///    - Position des TRH bei Neuberechnung korrigiert
/// Version 1.6   16.09.2004    th@hsb-systems.de
///    - CNC-Daten für Langloch werden übergeben
/// Version 1.5   09.09.2004    th@hsb-systems.de
///    - Ausrichtung auf Elementachse geändert
/// Version 1.4   03.09.2004    th@hsb-systems.de
///    - Visualisierung geändert
/// Version 1.3   12.08.2004    th@hsb-systems.de
///    - Abhängigkeit von Element hinzugefügt, neuberechnen ist nunn möglich
/// Version 1.2   30.06.2004    th@hsb-systems.de
///    Langloch ergänzt
/// Version 1.1   30.06.2004    th@hsb-systems.de
///    Sackloch ergänzt
/// Version 1.0   25.06.2004    th@hsb-systems.de
///    erzeugt Gewindehüle, Langloch oder freie Bohrung mit optionaler Darstellung eines Hakens

U(1,"mm");

setExecutionLoops(2);
PropDouble dDeltaZ (1, 0, T("Z-Offset"));



String sArType [] = { T("Gewindehülse"), T("Langloch"), T("Free") };
PropString sType(0,sArType, T("Type"));
String sArNY [] = { T("No"), T("Yes") };
PropString sAuto(1,sArNY , T("AutoSize"),1);
PropString sShowHook(2,sArNY , T("Show Hook"),1);
double dMinEdge = U(10);

double dArDM[] = { U(26), U(20), U(25)};
PropDouble dDM0 (0, U(26), T("Diameter") + "  " + T("(AutoSize = No)"));
PropDouble dDMLong (2, U(70), T("Langloch") + "  " + T("(AutoSize = No)"));
PropDouble dDMSink (3, U(63), T("Diameter Sinkhole") + "  (" + T("Gewindehülse") + "=" + T("Yes")+ ")");
PropDouble dDepthSink (4, U(10), T("Depth Sinkhole") + "  (" + T("Gewindehülse") + "=" + T("Yes") + ")");
if (_bOnInsert){
	_Element.append(getElement());
	_Beam.append(getBeam());
	_Pt0 = getPoint();
	showDialog();
}

// declare standards
	if (_Element.length()<= 0) {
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

// get midpoint of element	and relocate to center of zone 0
	Point3d pOl[] = el.plOutlineWall().vertexPoints(TRUE);
	Point3d pMid;
	pMid.setToAverage(pOl);
	//pMid = pMid - vz.dotProduct(pMid - (p0 - 0.5 * el.zone(0).dH() * vz) ) * vz;
	pMid.vis(5);

// relocate _Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - pMid);


// set display
	Display dp(77);

//find selected type
	int f = sArType.find(sType,0);

// set diameter if mode= auto
	if (sAuto == sArNY[1])
		dDM0.set(dArDM[f]);

// on reclac
	
	if(_bOnElementConstructed || _bOnRecalc) {
	//collect top beams
		Beam bm[0], bmTop[0];	
		Point3d ptTopZ[0];
		bm = _Element[0].beam();
		// find intersecting points of intersecting beams
		for (int i = 0; i < bm.length(); i++){
			LineBeamIntersect lbi(_Pt0 + vy * U(20000), -vy, bm[i]);
			if (lbi.nNumPoints() > 0 && lbi.bHasContact()){
				bmTop.append(bm[i]);
				ptTopZ.append(lbi.pt1());
			}
		}

		// order beams and pointarray
		for (int i = 0; i < bmTop.length(); i++){
			for (int j = 0; j < bmTop.length()-1; j++){
				if (ptTopZ[j].Z() < ptTopZ[j+1].Z()){
					bmTop.swap(j, j+1);
					ptTopZ.swap(j, j+1);
				}
			}
		}
	
		
		if (bmTop.length() <= 0)
			return;
		ptTopZ[0].vis(2);	
		_Beam.append(bmTop[0]);
		
	}

// the vectors
		Vector3d vxBm=_Map.getVector3d("vx"),vyBm=_Map.getVector3d("vy"),vzBm=_Map.getVector3d("vz");

// check the beam
	if (_Beam.length() <= 0){
		PLine pl0(vy);
		pl0.createCircle(_Pt0,vy,dDM0/2);
		PlaneProfile pp0(pl0);
		PlaneProfile pp1 = pp0;
		pp1.shrink(dDM0/5);
		pp0.subtractProfile(pp1);
		dp.draw(pp0, _kDrawFilled);
		dp.textHeight(U(10));
		dp.draw(scriptName(), _Pt0, vx, -vz,0,-3);
	}
	else
	{
		Beam bm = _Beam[0];
		

		vxBm = bm.vecX();
		vyBm = bm.vecD(vy);
		vzBm = vxBm.crossProduct(vyBm);;
		_Map.setVector3d("vx",vxBm);
		_Map.setVector3d("vy",vyBm);
		_Map.setVector3d("vz",vzBm);
					
	// beam width and valid range
		double dBmW = bm.dD(vzBm);
		double dMaxDelta = dBmW/2 - dMinEdge - 0.5 * dDM0;
	
	// plane through beam axis
		Plane pn0(bm.ptCen(), vyBm);
		Line ln0(_Pt0,vy);
	
	
	// relocate _pt0 in vy
		_Pt0 = ln0.intersect(pn0, 0.5 * bm.dD(vy));


	// calculate max z-offset
		int nDir = 1;
		if (dDeltaZ < 0) nDir = -1;
		double dTryDelta = abs(vzBm.dotProduct(bm.ptCen() - (_Pt0 - vzBm * dDeltaZ)));
		if (dTryDelta > dMaxDelta)
			dDeltaZ.set(nDir * dMaxDelta);		
		_Pt0 = _Pt0 - vzBm * dDeltaZ;


	//draw pline in planview
		PLine pl0(vyBm);
		// it's a langloch or free
		if(f > 0){
			pl0.addVertex(_Pt0 - vxBm * (0.5 * (dDMLong - dDM0)) + vzBm * 0.5 * dDM0);
			pl0.addVertex(_Pt0 - vxBm * (0.5 * (dDMLong - dDM0)) - vzBm * 0.5 * dDM0,-1);
			pl0.addVertex(_Pt0 + vxBm * (0.5 * (dDMLong - dDM0)) - vzBm * 0.5 * dDM0);
			pl0.addVertex(_Pt0 + vxBm * (0.5 * (dDMLong - dDM0)) + vzBm * 0.5 * dDM0,-1);
	
			pl0.close();
			//Body bd0(pl0,vyBm * bm.dD(vyBm) ,-1);
			//SolidSubtract sosu(bd0,_kSubtract);
			//bm.addTool(sosu);
			BeamCut bcLong(_Pt0, vxBm, vyBm, vzBm, dDMLong, bm.dD(vyBm), dDM0,  0,-1,0);
			//bcLong.setDoSolid(FALSE);
			bm.addTool(bcLong);
	
		}
		// it's a drill
		else {
			//preset sink depth
			double dDepthSinkUI = dDepthSink;
			double dBmHeight = _Beam[0].dD(vyBm);
			if (_bOnDbCreated)
			{
				if (dBmHeight <= U(70))
					dDepthSink.set(U(10));
				else if(dBmHeight > U(70)  && dBmHeight <= U(160))
					dDepthSink.set(dBmHeight - U(70));
				else
					dDepthSink.set(U(90)); // > 161
				if (dDepthSinkUI != dDepthSink)
					reportMessage("\n" + scriptName() + "/ Element " + el.number() + ": Sacklochtiefe auf Vorgabewerte geändert!")	;
			}
			//reportMessage("\n" + dDepthSink + " Obergurthöehe:  " + dBmHeight )	;
			pl0.createCircle(_Pt0,vyBm,dDM0/2);
			Drill dr0 (_Pt0 , _Pt0 - vyBm * bm.dD(vyBm), dDM0/2);
			_Beam[0].addTool(dr0);
			//add sinkhole
			if ( dDepthSink > 0 && dDMSink > 0){
				Drill dr1 (_Pt0 - vyBm * bm.dD(vyBm),_Pt0 - vyBm * (bm.dD(vyBm) - dDepthSink), dDMSink/2);
				_Beam[0].addTool(dr1);
			}
		}
	}

	//PlaneProfile pp0(pl0);
	//dp.draw(pp0, _kDrawFilled);

//draw hook in model
	if (sShowHook == sArNY[1]) {
		MetalPart mp0 (_Pt0, _Pt0 + vyBm * U(50), U(8));
		MetalPart mp1 (_Pt0 - vzBm * U(8) + vyBm * U(120), _Pt0 + vzBm * U(8) + vyBm * U(120), U(70));
		Drill drMp (_Pt0 - vzBm * U(8) + vyBm * U(120), _Pt0 + vzBm * U(8) + vyBm * U(120), U(62));
		mp1.addTool(drMp);
	}


//Datenexport Zeitvorgabe
	if (el.bIsValid()) 
	{
		assignToElementGroup(el,TRUE,0,'E');
		if (f==0)
		{
			Map mapItem;
			mapItem.setInt("Quantity",1);
			ElemItem item(0,"Threaded Sleeve Lifting Device",_Pt0,el.vecX(),mapItem );
			item.setShow(_kNo);
			el.addTool(item);
			exportWithElementDxa(el);
		}
	}

// dxaout
	dxaout("Quantity", 1);
	dxaout("Group", el.elementGroup());
	dxaout("Name",  "Transporthaken");	
	dxaout("Diameter",  dDM0);	


vyBm.vis(_Pt0,1);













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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
`



















#End
