#Version 8
#BeginDescription
/// Version 1.9   27.07.2010   th@hsbCAD.de
/// Anpassung für Lüfterziegel TSL

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 9
#KeyWords roofelement;saw;opening
#BeginContents
/// <summary Lang=de>
/// Dieses Tsl erzeugt erzeugt Sägelinien entlang einer Polylinienkontur in einem Element
/// </summary>


/// History
/// Version 1.9   27.07.2010   th@hsbCAD.de
/// Anpassung für Lüfterziegel TSL
/// Version 1.8   22.09.2009   th@hsbCAD.de
/// bugfix
/// Version 1.7   22.09.2009   th@hsbCAD.de
///    - Verbreiterung in Zone 1 ergänzt
/// Version 1.6   08.10.2007   th@hsbCAD.de
///    - Ausschnittsgröße Zone 1 um 10mm vergrößert
/// Version 1.5   28.03.2007   th@hsbCAD.de
///    - Ausschnittsgröße Zone -1 um 10mm vergrößert
/// Version 1.4   02.08.2005   th@hsb-systems.de
///    - neue Option 'Modus' wechselt die Projektion der Sägelinien zwischen
///      Dachflächenfensters oder Kamin
///    - neue Option 'Abstand Latten löschen' löscht alle Latten im Bereich der
///      Öffnung, wenn der eingegebene Wert >= 0 ist
///    - Plattenausschnitte werden berechnet
/// Version 1.3   11.10.2004   th@hsb-systems.de
///    - Sägelinien für Option 'Alle Zonen' verbessert
/// Version 1.2   14.09.2004   th@hsb-systems.de
///    - optionale Zone 3 ergänzt
/// Version 1.1   13.09.2004   th@hsb-systems.de
///    - Übersetzung
/// Version 1.0   13.09.2004   th@hsb-systems.de
///    - erzeugt Sägelinien entlang einer Polylinienkontur in einem Element



// basics and props
	U(1,"mm");

	String sArZoneMode[] = {T("All"), T("Zone") + " 1", T("Zone") + " 3", T("Zone") + " 6"};
	PropString sZoneMode(0, sArZoneMode, T("|Zones|"));
	String sArMode[] = {T("|Window|"), T("|Chimney|")};
	PropString sMode(3, sArMode, T("|Mode|"));
	PropString sTxt(1,"",T("|Text|"));
	String sArSide[] = {T("|Left|"), T("|Right|")};
	PropString sSide(2,sArSide,T("|Side|"));

	PropInt nColor(0, 170, T("|Color|"));

	
	PropDouble dDepth1(0, U(22), T("|Depth|") + " " + T("|Zone|") + "  1");
	PropDouble dDepth3(2, U(18), T("|Depth|") + " " + T("|Zone|") + "  3");
	PropDouble dDepth2(1, U(18), T("|Depth|") + " " + T("|Zone|") + " -1");

	PropDouble dOffsetEnlarge(4, 0, "Abstand von Traufseite zur Verbreiterung" + " " + T("|Zone|") + " 1");
	PropDouble dEnlarge(5, 0, "Verbreiterung" + " " + T("|Zone|") + " 1");
			
	PropDouble dDistErase(3, U(200), T("|Distance to erase Lath|"));
	
//on insert
	if(_bOnInsert) {
		showDialog();
		int nDone = FALSE;
		String sMsgTxt;
		while (!nDone) {//
			sMsgTxt = "\n" + T("|select polyline|");	
			PrEntity ssE(sMsgTxt,Entity());
   			if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++) {
					if (ents[i].typeName()  == "AcDbPolyline"){
						Point3d pGrips[0];
						PLine pl0;
						pGrips = ents[i].gripPoints();
						for (int j=0;j<pGrips.length();j++)
							pl0.addVertex(pGrips[j]);
						pl0.close();	
						_Map.setPLine("insertPoly", pl0, _kRelative);
						nDone=TRUE;
					}
				}
   			}
   			else // no proper selection
   				break; // out of infinite while
		}
		_Element.append(getElement());
		//return;
	}
// END _bOnInsert____________________________________________________________________________________________________________________


// check for valid color
	if (nColor > 255 || nColor < 0) nColor.set(170);

// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();


	_Pt0 = p0;
	
	assignToElementGroup(el,TRUE,0,'E');


// some ints
	int nZoneMode;
	for (int i = 0; i < sArZoneMode.length(); i++)
		if (sArZoneMode[i] == sZoneMode)
			nZoneMode = i;
	int nSide;
	if (sArSide[0] == sSide)
			nSide = _kLeft;
	else
			nSide = _kRight;

	int nMode = sArMode.find(sMode,0);
	
	PLine pl0;
	Point3d ptPl0[0];
	if (_Map.hasPLine("insertPoly")){
		pl0 = _Map.getPLine("insertPoly");
		ptPl0 = pl0.vertexPoints(TRUE);
	}
	else{
		reportMessage("No valid object found for mode");
		return;
	}


	//enlarge for zone -1
	PLine pl_1[0];
	PlaneProfile pp_1(pl0);
	pp_1.shrink(-U(10));
	pl_1 = pp_1.allRings();

	PLine pl1(pl0);
	//pl1.addVertex(ptPl0[0]); 
	//pl1.addVertex(ptPl0[2]);
	PlaneProfile pp1(pl1);
	pp1.shrink(-U(10));

	
	PLine plAr1[] = pp_1.allRings();
	if (plAr1.length() > 0)
		pl1 = plAr1[0];
		
	Vector3d vxTxt, vyTxt;
	vxTxt = ptPl0[0] - ptPl0[2];
	vxTxt.normalize();
	vyTxt = vxTxt.crossProduct(vz);
	vyTxt.vis(_Pt0,2);

	//enlarge for zone 1 if selected
	PLine plEnlarge = pl1;
	if (dOffsetEnlarge>0 && dEnlarge>0)
	{
		// determine offset from eave
		Point3d pt[0], ptRef;
		pt = Line(p0,vx).orderPoints(ptPl0);
		double dWidth, dLength;
		if (pt.length()>0)
		{
			ptRef = (pt[0]+pt[pt.length()-1])/2;
			dWidth = abs(vx.dotProduct(pt[0]-pt[pt.length()-1]));
		}
		pt = Line(p0,vy).orderPoints(ptPl0);
		if (pt.length()>0)
		{
			dLength = abs(vy.dotProduct(pt[0]-pt[pt.length()-1]));
			ptRef = ptRef-vy*vy.dotProduct(ptRef-pt[0]);
			ptRef.transformBy(vy*dOffsetEnlarge);
		}
		ptRef.vis(3);	
		
		if (dWidth>0 && dLength>0 && dOffsetEnlarge<=dLength)
		{		
			PLine plRec(vz);
			double dX, dY;
			dX = (dWidth+dEnlarge)/2;
			dY = (dLength-dOffsetEnlarge+.5*dEnlarge);
			plRec.createRectangle(LineSeg(ptRef+vx*dX,ptRef-vx*dX+vy*dY),vx,vy);
			
			//PlaneProfile pp(pl0);
			pp1.unionWith(PlaneProfile(plRec));
	
			// get biggest ring
			PLine pl;
			PLine plRings[]=pp1.allRings();
			for (int r=0;r<plRings.length();r++)
				if (pl.area()<plRings[r].area())
					pl=plRings[r];
			plEnlarge = pl;
		}
		plEnlarge.vis(3);
			
		
	}


// get erase area
	if((_bOnElementConstructed || _bOnInsert) && dDistErase>=0){	
		PLine plErase;
		plErase = pl0;
		PlaneProfile ppErase(plErase);
		ppErase.shrink(-dDistErase);
		PLine plErasePP[0];
		plErasePP = ppErase.allRings();
		plErase = plErasePP[0];
		Body bdErase(plErase, vz * U(20000), 0);
		bdErase.vis(88);
		Sheet sh[0];
		sh = el.sheet(5);
		for (int i = 0; i < sh.length(); i++)
			if (sh[i].envelopeBody().hasIntersection(bdErase))
				sh[i].dbErase();
	}
	
	
// collect sheets
	Sheet sh1[0], sh2[0], sh3[0], sh4[0], sh_1[0];
	sh1 = el.sheet(1);
	sh2 = el.sheet(2);
	sh3 = el.sheet(3);
	sh4 = el.sheet(4);		
	sh_1 = el.sheet(-1);	

// declare tools
	SolidSubtract sosu,sosu_1;
	ElemSaw elemSaw1;
	ElemSaw elemSaw2;
	ElemSaw elemSaw3;
	if (nMode == 0){
		sosu = SolidSubtract(Body(pl0, vz * U(10000), 0));	
		elemSaw1 = ElemSaw (1, plEnlarge ,dDepth1, 1, nSide, _kTurnAgainstCourse, _kOverShoot);
		elemSaw2 = ElemSaw (3, pl0,dDepth2, 1, nSide, _kTurnAgainstCourse, _kOverShoot);		
		if (pl_1.length()>0)
		{
			elemSaw3 = ElemSaw (-1, pl_1[0],dDepth3, 1, nSide, _kTurnAgainstCourse, _kOverShoot);
			sosu_1 = SolidSubtract(Body(pl_1[0], vz * U(10000), 0));		
		}
	}
	else if (nMode == 1){
		sosu = SolidSubtract(Body(pl0, _ZW * U(10000), 0));	
		pl0.vis(0);
		PLine pl1, pl2, pl3;
		pl1 = plEnlarge;
		pl1.projectPointsToPlane(Plane(el.zone(1).ptOrg(), vz),-_ZW);
		pl1.vis(1);
		elemSaw1 = ElemSaw (1, pl1,dDepth1, 1, nSide, _kTurnAgainstCourse, _kOverShoot);		
		
		pl2 = pl0;
		pl2.projectPointsToPlane(Plane(el.zone(3).ptOrg(), vz),-_ZW);
		pl2.vis(2);	
		elemSaw2 = ElemSaw (3, pl2,dDepth2, 1, nSide, _kTurnAgainstCourse, _kOverShoot);
		
		if (pl_1.length()>0)	
		{
			pl3 = pl_1[0];
			pl3.projectPointsToPlane(Plane(el.zone(-1).ptOrg(), vz),-_ZW);	
			pl3.vis(5);
			elemSaw3 = ElemSaw (-1, pl3,dDepth3, 1, nSide, _kTurnAgainstCourse, _kOverShoot);	
		}	

		
		
	}	
	
	
	if (nZoneMode == 0){
		for(int i = 0; i < sh2.length(); i++)
			sh2[i].addTool(sosu);	
		for(int i = 0; i < sh4.length(); i++)
			sh4[i].addTool(sosu);			
	}
	if (nZoneMode <= 1) 
		for(int i = 0; i < sh1.length(); i++)
			sh1[i].addTool(sosu);
	if (nZoneMode == 0 || nZoneMode == 2) 
		for(int i = 0; i < sh3.length(); i++)
			sh3[i].addTool(sosu);
	if (nZoneMode == 0 || nZoneMode == 3) 
		for(int i = 0; i < sh_1.length(); i++)
			sh_1[i].addTool(sosu_1);		

	
	
	
	Display dp(nColor);
	
	if (nZoneMode == 0){
		dp.draw(plEnlarge);	
		dp.draw(pl1);
		dp.draw(sTxt, (ptPl0[0] + ptPl0[2]) /2, vxTxt, vyTxt, 0,1.2, _kDevice);
		if (el.zone(1).dH() > 0) el.addTool(elemSaw1);
		if (el.zone(3).dH() > 0) el.addTool(elemSaw2);
		if (el.zone(-1).dH() > 0) el.addTool(elemSaw3);
	}
	else if (nZoneMode == 1){
		if (el.zone(1).dH() > 0) el.addTool(elemSaw1);
		dp.elemZone(el,1,'I');
		dp.draw(sTxt, (ptPl0[0] + ptPl0[2]) /2, vxTxt, vyTxt, 0,1.2, _kDevice);
		dp.draw(plEnlarge);	
		dp.draw(pl1);
	}
	else if (nZoneMode == 2){
		if (el.zone(3).dH() > 0) el.addTool(elemSaw2);
		dp.elemZone(el,3,'I');
		dp.draw(sTxt, (ptPl0[0] + ptPl0[2]) /2, vxTxt, vyTxt, 0,1.2, _kDevice);
		dp.draw(plEnlarge);	
		dp.draw(pl1);
	}
	else if (nZoneMode == 3){
		if (el.zone(-1).dH() > 0) el.addTool(elemSaw3);
		dp.elemZone(el,-1,'I');
		dp.draw(sTxt, (ptPl0[0] + ptPl0[2]) /2, vxTxt, vyTxt, 0,1.2, _kDevice);
		dp.draw(plEnlarge);	
		dp.draw(pl1);
	}

	if(_bOnDebug){
		Beam bm[0];
		bm = el.beam();
		Sheet sh[0];
		sh = el.sheet(-1);
		dp.color(32);
		for (int i = 0; i < bm.length(); i++)	
			dp.draw(bm[i].realBody());
		dp.color(170);
		for (int i = 0; i < sh.length(); i++)	
			dp.draw(sh[i].realBody());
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"$X!/I0#T*S.S<D].0*A2Z=]^
MGX^?W_@3&;6_7OIIZ]OQ(RIQ6RJIFRK1>G;YD\*[5]SUYKEJSYGY"<N;8DK(
M04`%`!0`QHU/;\J:DR'!,88F'0YJN9&;IL:<J<$8-6E?7^OZ_$E1:U_/_/\`
MI]AI`/2M5.26NWW_`-/^NQM&<DM;V^_^F].J_(`@R`3Q[53K>[>Q:KKENUY?
MUU+*D8P#7&[MW8E)2%I#"@`H`*`$VCZ4[D\JZ#2G.<YIW)<+D;+@@9P?>KCM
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
IH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H``_]D*
`






#End
