#Version 7
#BeginDescription
Version 1.9   05.11.2004     th@hsb-systems.de
   - Fräsung ergänzt
Version 1.8   27.09.2004    AL
   - Sacklochtiefe von 10 auf 27 mm geä.
Version 1.7   17.09.2004    th@hsb-systems.de
   - Position des TRH bei Neuberechnung korrigiert
Version 1.6   16.09.2004    th@hsb-systems.de
   - CNC-Daten für Langloch werden übergeben
Version 1.5   09.09.2004    th@hsb-systems.de
   - Ausrichtung auf Elementachse geändert
Version 1.4   03.09.2004    th@hsb-systems.de
   - Visualisierung geändert
Version 1.3   12.08.2004    th@hsb-systems.de
   - Abhängigkeit von Element hinzugefügt, neuberechnen ist nunn möglich
Version 1.2   30.06.2004    th@hsb-systems.de
   Langloch ergänzt
Version 1.1   30.06.2004    th@hsb-systems.de
   Sackloch ergänzt
Version 1.0   25.06.2004    th@hsb-systems.de
   erzeugt Gewindehüle, Langloch oder freie Bohrung mit optionaler Darstellung eines Hakens








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

setExecutionLoops(2);
PropDouble dDeltaZ (1, 0, T("Z-Offset"));



String sArType [] = { T("Gewindehülse"), T("Langloch"), T("Free"),T("Mill") };
PropString sType(0,sArType, T("Type"));
String sArNY [] = { T("No"), T("Yes") };
PropString sAuto(1,sArNY , T("AutoSize"),0);
PropString sShowHook(2,sArNY , T("Show Hook"),1);
double dMinEdge = U(10);

double dArDM[] = { U(25), U(20), U(25)};
PropDouble dDM0 (0, U(25), T("Diameter") + "  " + T("(AutoSize = No)"));
PropDouble dDMLong (2, U(70), T("Langloch") + "  " + T("(AutoSize = No)"));
PropDouble dDMSink (3, U(63), T("Diameter Sinkhole") + "  (" + T("Gewindehülse") + "=" + T("Yes")+ ")");
PropDouble dDepthSink (4, U(27), T("Depth Sinkhole") + "  (" + T("Gewindehülse") + "=" + T("Yes") + ")");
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
	pMid = pMid - vz.dotProduct(pMid - (p0 - 0.5 * el.zone(0).dH() * vz) ) * vz;
	pMid.vis(5);

// relocate _Pt0
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - pMid);


// set display
	Display dp(77);

//find selected type
	int f = 0;
	for (int i = 0; i < sArType.length(); i++)
		if (sArType[i] == sType)
			f = i;

// set diameter if mode= auto
	if (sAuto == sArNY[1]) {
		dDM0.set(dArDM[f]);
	}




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
	
		ptTopZ[0].vis(2);
		if (bmTop.length() <= 0)
			return;
		_Beam.append(bmTop[0]);
		
	}


// check the beam
	if (_Beam.length() <= 0){
		PLine pl0(_ZW);
		pl0.createCircle(_Pt0,_ZW,dDM0/2);
		PlaneProfile pp0(pl0);
		PlaneProfile pp1 = pp0;
		pp1.shrink(dDM0/5);
		pp0.subtractProfile(pp1);
		dp.draw(pp0, _kDrawFilled);
		dp.textHeight(U(10));
		dp.draw(scriptName(), _Pt0, vx, -vz,0,-3);
		return;
	}

	Beam bm = _Beam[0];
	
// the vectors
	Vector3d vxBm,vyBm,vzBm;
	vxBm = bm.vecX();
	vyBm = bm.vecD(_ZW);
	vzBm = vxBm.crossProduct(vyBm);;


// beam width and valid range
	double dBmW = bm.dD(vzBm);
	double dMaxDelta = dBmW/2 - dMinEdge - 0.5 * dDM0;

// plane through beam axis
	Plane pn0(bm.ptCen(), vyBm);
	Line ln0(_Pt0,_ZW);


// relocate _pt0 in vy
	_Pt0 = ln0.intersect(pn0, 0.5 * bm.dD(_ZW));
	//to align hook to beam axis remove next comment
	//_Pt0 = _Pt0 - vzBm.dotProduct(_Pt0 - bm.ptCen()) * vzBm;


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
	if(f > 0 && f < 3){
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
	else if (f== 0){
		pl0.createCircle(_Pt0,vyBm,dDM0/2);
		Drill dr0 (_Pt0 , _Pt0 - vyBm * bm.dD(vyBm), dDM0/2);
		_Beam[0].addTool(dr0);
		//add sinkhole
		if ( dDepthSink > 0 && dDMSink > 0){
			Drill dr1 (_Pt0 - vyBm * bm.dD(vyBm),_Pt0 - vyBm * (bm.dD(vyBm) - dDepthSink), dDMSink/2);
			_Beam[0].addTool(dr1);
		}
	}
	// it's a mill operation
	else if (f==3) {
		double dDepth = U(10);
		CoordSys csRot1;
		csRot1.setToRotation(45, vxBm, _Pt0 - vyBm * (bm.dD(vyBm)-dDepth)- vzBm * (0.5 * bm.dD(vzBm)-dDepth -  dDepth));

		BeamCut bc(_Pt0, vyBm, vxBm, vzBm, U(1000), U(70), dDepth *2,0,0,0);
		bc.transformBy(-vzBm * 0.5 * bm.dD(vzBm));
		_Beam[0].addTool(bc);
		bc.transformBy(vzBm  * bm.dD(vzBm));
		_Beam[0].addTool(bc);
		BeamCut bc1(_Pt0 - vyBm * (bm.dD(vyBm) - dDepth), vzBm, vxBm, vyBm, U(1000), U(70), dDepth*2,0,0,-1);
		//_Beam[0].addTool(bc1);
		bc1.transformBy(csRot1);
		_Beam[0].addTool(bc1);
		csRot1.setToRotation(-90, vxBm, _Pt0 - vyBm * (bm.dD(vyBm)-dDepth)- vzBm * (0.5 * bm.dD(vzBm)-dDepth - dDepth));
		bc1.transformBy(csRot1);
		bc1.transformBy(vzBm * (bm.dD(vzBm) - 2* dDepth  - 2 * dDepth));
		_Beam[0].addTool(bc1);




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



if (el.bIsValid()) assignToElementGroup(el,TRUE,0,'E');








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
>#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`

#End
