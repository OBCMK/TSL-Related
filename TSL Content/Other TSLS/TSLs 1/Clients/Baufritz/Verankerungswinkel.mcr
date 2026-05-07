#Version 8
#BeginDescription
/// Version 2.2  08.03.2010   th@hsbCAD.de
///    - neuer Typ '240' verfügbar




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 2
#KeyWords Baufritz; elements
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen Verankerungswiukel und optional einen zweiten Ständer
/// </summary>

/// <remark>
/// Baufritz design copyright applies
/// </remark>

/// <version  value="2.1" date="12may09"></version>

/// History DE
/// Version 2.2  08.03.2010   th@hsbCAD.de
///    - neuer Typ '240' verfügbar
/// Version 2.1  12.05.2009   th@hsbCAD.de
///    - neue Modelvariante 'schwerer Winkel' ergänzt
/// Version 2.0  05.02.2007   th@hsbCAD.de
///    - Ausrichtung Beschriftung geändert
/// Version 1.9  31.01.2007   th@hsbCAD.de
///    - Ausrichtung Beschriftung geändert
/// Version 1.8  01.08.2005   th@hsbCAD.de
///    - Farbe, Bemassungsstil und Textgröße ergänzt
///    - Position der Beschriftung über Griffe verschieblich
///    - Größe der Sperrfläche von Bearbeitungsgröße abhängig
///    - Untergurt erhält Ausfräsung
/// Version 1.7  07.03.2005   th@hsb-systems.de
///     - Parameter ergänzt
///     - Breite und Tife können auch später über die
///       Eigenschaften des TSL's verändertwerden
///     - HINWEIS: nicht kompatibel zu bereits eingefügten
///       TSL's der vorangegangenen Versionen
/// Version 1.6  17.08.2004   th@hsb-systems.de
///    - Parameterliste ergänzt
/// Version 1.5  10-05-2004   th@hsb-systems.de
///    Option Seite (Links, Mitte, <Rechts>) ergänzt
/// Version 1.4  10-05-2004   th@hsb-systems.de
///    Visualisierung nur in Zone 0
/// Version 1.3  03-03-2004   th@hsb-systems.de
///    erzeugt wahlweise zwei 50/50er Stützen oder eine 80er Stütze 
/// Version 1.2  21-01-2004   as@hsb-cad.com
/// Version 1.0  16-01-2004   as@hsb-cad.com
/// * Author: as@hsb-cad.com
/// 
/// How to use.
/// **************
/// This TSL requires a wall-element and an insert point
/// 
/// On insert:
/// 1. select the beam in the wall-element.
/// 2. set parameters in dialog.
/// 
/// The TSL created a no nailing zone to the wall-element, and adds text to zone Z0.
/// 
/// Parameters:
/// 
/// - Type : Use 190 or 200. Beamwidth is set to 190 or 200 mm.
/// - Mode : Change selected beam or copy selected beam, to an insertion point.
/// 
/// ***********



// basics and props
	U(1,"mm");//dArDepth
	double dArDepth[] = {U(120), U(190), U(200),U(240),U(290), U(300)};
	PropDouble dDepth(0,dArDepth,T("Type"),1);
	String sArModel[] = {"normal", "schwer"};
	PropString sModel(4,sArModel,"Ausführung");
	
	String sArType[] = { "48", "48/48", "50", "50/50", "80", "120", "220"};
	double dBB[] = {U(48),U(48),U(50),U(50), U(80), U(120), U(220)};
	PropString s0(0,sArType,T("Width"),0);
	String arSCopy[] = {T("Change"),T("Copy")};
	PropString pSCopy(1,arSCopy,T("Mode"),0);

	String sArSide[] = {T("Left"),T("Middle"), T("Right")};
	PropString sSide(2,sArSide,T("Side"),2);

	PropDouble dMillDepth(1, U(12), T("|Depth bottom mill|"));
	PropDouble dMillLength(2, U(250), T("|Length bottom mill|"));	
	PropDouble dMillLengthPlate(3, U(120), T("|Length bottom mill plate|"));
	//PropDouble dMillLengthHeader(8, U(300), T("|Length bottom mill header|"));
	PropDouble dDrillDepth(4, U(30), T("|Depth drill|"));
	PropDouble dDrillDiam(5, U(40), T("|Diameter drill|"));		
	PropDouble dDrillOff(6, U(40), T("|Offset drill|"));		
	PropDouble dDrillOffPlate(7, U(20), T("|Offset drill plate|"));		



	PropDouble dTxtH(8,U(70),T("Textheight"));
	PropString sDimStyle(3,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,1,T("Color"));
	
// on insert
	if (_bOnInsert){  
  		Beam bmIns = getBeam(T("Select a beam."));
		// find the element which the beam belongs to.
		Element elem = bmIns.element();
  		_Element.append(elem);
		Vector3d vz = _Element[0].coordSys().vecZ();
		// preset depth
  		for(int i = 0; i < dArDepth.length(); i++)
			if (bmIns.dD(vz) == dArDepth[i])
				dDepth.set(dArDepth[i]);


  		// show dialog to user only once.
  		// User is allowed to select beam after beam without showing the dialog box on each beam.
  		showDialogOnce();
  
		int nType;
  		for(int i = 0; i < sArType.length(); i++)
			if(sArType[i]==s0) 
				nType = i;

  		Beam bmCopy, bmCopy2;
  		if(pSCopy == arSCopy[1]){ //T("Copy")){
   			_Pt0 = getPoint(T("Select an insert point."));
    		bmCopy = bmIns.dbCopy();
			_Map.setEntity("Bm0", bmCopy);
    		// set dimensions of beam.
    		// set bm to predefined width
    		bmCopy.setD(bmCopy.vecY(),dBB[nType]);

	 		if (nType == 1 || nType == 3) {
				bmCopy2 = bmIns.dbCopy();
				bmCopy2.setD(bmCopy2.vecY(),dBB[nType]);
				_Map.setEntity("Bm1", bmCopy);
	 		}

    		// set bm height if depending on beamtype.
	 		double dMoveOffset = 0;
	 		if (nType == 0) dMoveOffset = dBB[nType] * 0.5;
    		if(dDepth == U(200)){
      			bmCopy.setD(bmCopy.vecZ(),dDepth);
      			bmCopy.transformBy(U(-5)*elem.vecZ());
      			double dDist = elem.vecX().dotProduct(_Pt0 - bmIns.ptCen()) + dMoveOffset;
      			bmCopy.transformBy(dDist*elem.vecX());
	 			if (nType == 1 || nType == 3) {
      				bmCopy2.setD(bmCopy2.vecZ(),dDepth);
      				bmCopy2.transformBy(U(-5)*elem.vecZ());
      				double dDist2 = elem.vecX().dotProduct(_Pt0 - bmIns.ptCen()) - dMoveOffset;
      				bmCopy2.transformBy(dDist2*elem.vecX());
				}
    		}
    		_Beam.append(bmCopy);
	 		if (nType == 1 || nType == 3) 
				_Beam.append(bmCopy2);
		}  
  		else{
   			// set dimensions of beam.
    		// set bm to predefined width
	 		double dMove, dCopy;
    		dMove = 0;
	 		if (sSide == sArSide[0]) dCopy = -dBB[nType];
	 		else if (sSide == sArSide[1]) {	dMove = 0.5 * dBB[nType]; dCopy = -0.5 * dBB[nType];}
	 		else dCopy = dBB[nType];
   			bmIns.setD(bmIns.vecY(),dBB[nType]);
			_Map.setEntity("Bm0", bmIns);
	 		if (nType == 1 || nType == 3) {
				bmCopy = bmIns.dbCopy();
	   			bmIns.transformBy(dMove * elem.vecX());
	   			bmCopy.transformBy(dCopy * elem.vecX());
				_Map.setEntity("Bm1", bmCopy);
	 		}
    		// set bm height if depending on beamtype.
    		if(dDepth== U(200)){
      			bmIns.setD(bmIns.vecZ(),dDepth);
      			bmIns.transformBy(U(-5)*elem.vecZ());
				if (nType == 0) {
      				bmCopy.setD(bmIns.vecZ(),dDepth);
      				bmCopy.transformBy(U(-5)*elem.vecZ());
				}
    		}
    		_Beam.append(bmIns);
	 		if (nType == 1 || nType == 3) 
				_Beam.append(bmCopy);
  		}
  		return;
	}// end on insert

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// invalid conditions
	if (_Element.length() == 0) { eraseInstance(); return; }
	if (_Beam.length() == 0) { eraseInstance(); return; }

//find selected type
	int nType;
	for(int i = 0; i < sArType.length(); i++)
		if(sArType[i]==s0) nType = i;

	int nModel = sArModel.find(sModel);

//find side
	int nSide;
	for(int i = 0; i < sArSide.length(); i++)
		if(sArSide[i] == sSide) 
			nSide = i-1;

// define offset
	double dMoveOffset = 0;
		if (nType == 1 || nType == 3) 
			dMoveOffset = dBB[nType] * 0.5;
		if (sSide == sArSide[1]) dMoveOffset = 0;
		if (sSide == sArSide[2]) dMoveOffset = -dMoveOffset;

// declare entities
	Element el = _Element[0];
	CoordSys csEl = el.coordSys();
	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// collect all beams
	Beam bmAll[0];
	bmAll = el.beam();
	
//  collect beams from map
	Entity ent;
	Beam bm[0];
	if (_Map.hasEntity("Bm0")){
		ent = _Map.getEntity("Bm0");	
		bm.append((Beam)ent);´
	}
	if (_Map.hasEntity("Bm1")){
		ent = _Map.getEntity("Bm1");	
		bm.append((Beam)ent);´
	}


	for (int i = 0; i < bm.length(); i++){
		bm[i].setD(vx,dBB[nType]);
		bm[i].setD(vz,dDepth);
		bm[i].transformBy(vz * (vz.dotProduct(pt0 - bm[i].ptCen()) - 0.5 * bm[i].dD(vz)));
	
		Point3d ptRef = bm[i].ptCen() - 0.5 * vy * bm[i].dL() + vz * 0.5 * bm[i].dD(vz);
		
		// Beamcut of standard model		
		if (dMillLength != 0 && dMillDepth != 0 && nModel ==0)
		{
			BeamCut bc(ptRef, vy, vx, vz, dMillLength * 2, dBB[nType] ,dMillDepth*2 ,0,0,0);
			bc.addMeToGenBeamsIntersect(bmAll);
		}
	}

// Define display
	Display dp(nColor);
	dp.elemZone(el,0,'Z');
	dp.textHeight(dTxtH);
	dp.elemZone(el,0,'I');
	
// tooling heavy model
	if (nModel ==1)
	{
		// dim cross pline
		PLine plCr(vz);
		plCr.addVertex(_Pt0);	
		plCr.addVertex(_Pt0 +  (vx+vy) * U(5));
		plCr.addVertex(_Pt0 - (vx+vy) * U(5));
		plCr.addVertex(_Pt0);
		plCr.addVertex(_Pt0 + (vx-vy) * U(5));			
		plCr.addVertex(_Pt0 - (vx-vy) * U(5));	
		
		
		// the bottom rail toolings
		Beam bmHor[] = vy.filterBeamsPerpendicularSort(bmAll);
		Point3d ptRef = _Pt0+dDepth* 0.5 * csEl.vecZ();
		if (bmHor.length()>0)
		{
			
			BeamCut bcBot(ptRef,vx,vz,vy, dMillLengthPlate,dMillDepth, U(1000),0,-1,-1 );
			bcBot.cuttingBody().vis(7)		;	
			bcBot.addMeToGenBeamsIntersect(bmHor);

			Point3d ptDr = ptRef - vy * dDrillOffPlate;
			Drill dr(ptDr, ptDr - vz * dDrillDepth, dDrillDiam/2);
			dr.addMeToGenBeamsIntersect(bmHor);
			plCr.transformBy(ptDr - plCr.coordSys().ptOrg());
			dp.draw(plCr);
						
		}
		
		// the stud toolings
		if (bm.length()>0)
		{
			BeamCut bcStud(ptRef,vy,vz,vx, dMillLength,dMillDepth, dBB[nType]*bm.length()*1.1,1,-1,0 );
			bcStud.cuttingBody().vis(3)		;	
			bcStud.addMeToGenBeamsIntersect(bm);
			
			Point3d ptDr = ptRef + vy * dDrillOff;
			Drill dr(ptDr, ptDr - vz * dDrillDepth, dDrillDiam/2);
			dr.addMeToGenBeamsIntersect(bm);
			plCr.transformBy(ptDr - plCr.coordSys().ptOrg());
			dp.draw(plCr);
		}		
		vx.vis(_Pt0,1);
		vy.vis(_Pt0,3);
		vz.vis(_Pt0,150);				
;
			
		
	}	


// define origin and reference point
	_Pt0 = bm[0].ptCen()-bm[0].dL()*0.5* vy - dMoveOffset *  vx ;
	_Pt0.vis(2);



// assigning
	assignToElementGroup(_Element[0],TRUE,0,'E');

// display
	// First find a starting point.
	Point3d ptTextStart = _Pt0  + dDepth* 0.5 * csEl.vecZ()-el.dBeamHeight() *  vy ;
	ptTextStart.vis(3);
	// Define dimensions of poly line
	double dPlH = dMillLength + el.dBeamHeight();//U(370);
	double dPlW = U(100);
	// Create polyline
	PLine plText;
	plText.addVertex(ptTextStart-dPlW*0.5* vx );
	plText.addVertex(ptTextStart-dPlW*0.5* vx +dPlH* vy );
	plText.addVertex(ptTextStart+dPlW*0.5* vx +dPlH* vy );
	plText.addVertex(ptTextStart+dPlW*0.5* vx );
	plText.close();


// draw	
	if (_PtG.length() < 1)
		_PtG.append(ptTextStart + vy * (2 * dTxtH  + el.dBeamHeight()));
	dp.draw("Verankerungs-",_PtG[0], vx ,  vy ,0,4);
	
	if (nModel == 0)
		dp.draw("winkel",_PtG[0], vx ,  vy ,0,1);
	else if (nModel == 1)
		dp.draw("winkel, schwer",_PtG[0], vx ,  vy ,0,1);
	dp.draw(plText);
	if (_PtG.length() < 2)
		_PtG.append(ptTextStart + vy * (5 * dTxtH  + el.dBeamHeight()));
			
	//Point3d ptTextStart2 = bm[0].ptCen()+ dDepth * 0.5 * vz - dBB[nType]*0.5* vx ;
	dp.draw(T("Verankerungsständer"),_PtG[1] + vx * U(50), vy ,- vx ,1,-1);

// Add no nailing zone to zone 1.
	// Use startingpoint of text.
	// Define dimensions of polyline
	double dPlNoNailH = dMillLength + el.dBeamHeight();//U(350);
	double dPlNoNailW = U(120);
	// Create polyline
	PLine plNoNail;
	plNoNail.addVertex(ptTextStart-dPlNoNailW*0.5* vx );
	plNoNail.addVertex(ptTextStart-dPlNoNailW*0.5* vx +dPlNoNailH* vy );
	plNoNail.addVertex(ptTextStart+dPlNoNailW*0.5* vx +dPlNoNailH* vy );
	plNoNail.addVertex(ptTextStart+dPlNoNailW*0.5* vx );
	plNoNail.close();
	// Place no nailing zone on elementzone 1
	ElemNoNail noNail(1, plNoNail);
	el.addTool(noNail);

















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
M!0`4`%`!0`4`%`!0`4`20_>/TJ9%1):DH*``=:0!0`4`%`"T`)0`4`'3GTH`
MK5J9A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`$D(ZG\*F1426I*"@`%(`H`*`"@!?2@!*`"@!&^Z
M?H::`KUH9A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`$L/1OPJ9%1)*DH*``=Z0!0`4`%`"F@!*`"
M@!'.$)]J:W![%>M#,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`FB^X3[U$MRX[#Z0PH`!WI`%`!0
M`4`*:`$H`*`&R?ZMJ:W$]B"M"`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@":+[GXU$MRX[#Z0PH`
M.U(`H`*`"@!3UH`2@`H`9+]S\:J.XGL0U9`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!.G^K6LWN
M6MAU`PH`.U(`H`*`"@`/6@`H`*`&2_<_&JCN*6Q#5D!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$
MZ<(M9O<M;#J!A0`=J0!0`4`*.M`"4`%`!0!'-T7\:J),B*K)"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`+`^Z/H*S-!:`"@`[4@"@`H`4=:`$H`*`"@".;^$5<29$542%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`6<8X].*S-`H`*`#TI`%`!0`HH`2@`H`*`(IOO#Z5<29$=42%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`63U-9&@4P"@`-(`H`*`%H`2@`H`*`(93\^/05<=B);C*H04
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`"J,L!ZFA@BQ61H%,`H`#2`*`"@!?6@!*`"@`H`AE_UAK2.Q
M#W&4Q!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`.3[Z_6D]AK<GJ"PH`*`%/6D`E`!0`O:@!*`"@`H`
M@?EV^M:+8A[C:8@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`'A,KD&IN:JG=73&51D%`#T3<,FI;L:PAS*[&G&>.E49NU]!*!!0`4`%`!0`
M4`%`#XOOBE+8:W)J@L*`"D`'J:"E^H4$A0`O:@!*`"@`H`@?[[?6M%L0]QM,
M04`%`!0`4`+@XSCB@=GN)0(*`%((ZB@;36X8.,X-`6>XE`AVQL9Q2NBN278;
MTID[!0`4`%`!0`4`%`!0`4`21'J*F1M2?0:XPU-$35F(!DXIDI7=B5CM3`J%
MJS>3Y8V1$`3TJS!)O8>(_4U/,:JEW$:,CGK33)E3:&J,L!0R8J[L2>6OJ:5V
M:^SB-9,,`#UIID2A9V0[8HZFE=E^SBMP\M3TI78_9Q>PB#$N/2F]C&UI6)*D
MW<%T"@%&(HZTB)*S$[TRU\-Q:"(QN%`Y66B#-((QNKL.:8[QV"@3C970=Q2"
M.S(\JAQWJM6.\8,5""S8H80:;=B-_OFJ6QE/XF.B[TI%TNHW_EI^-/H1]OYD
MC8')&:E&TK+5B*X8XQ0T*-1-V&.,-Q5(RJ*S)!B->:G<U5H+40.&."*=K"51
M2T8K\(:2W*GI$2,87/<T,5-65Q-[#^'BG9$\\ET!V5E]Z$F@G*,D1U1B%`!0
M`4`%`!0`4`%`"J<,#29479W))1QGTI1-:JTN)&O>B3%2CU&NV6]A32(G*['Q
MC`SW-)LTIQLKB;&)Y:BZ%R2;U8\`@8)S2-$FE9ZD<8PY]J;V,J:M()#EL>E-
M"J.[L(I(/`R:&*+:>@XHS')Q2ND6X2D[L<J[>^:3=RXQY07_`%C?3_"A[$/X
M_N_0=2-)O06@R6X+UI,N?00TRH[!0-ZK06D8!V%,VLEN)S0*T0H"\;6%[BD*
M.S*[?>-:+8QE\3)(ON_C4R-J6WS(V^\?K5(QEN_4DB^[^-3(VI;#4.9,U3V,
MX.\[A+U%*(ZNXD?WQ3>Q-/XASG#@TEL54=I)BR]!1$JKL1CJ*HQ6Y)+]W\:B
M)O5V&J649QQ3=B(N25^@X2#N,4<I2JKJ#J"N1]:28YQ35T`D4#'-.S$JD4K:
MB-(""!FA(4JB:LB.J,0H`*`"@`H`*`"@"5?FCQ^%0]&=$?>A8&.U,"A:L)/E
MC8BJSG)5YCZ\U#W.B.L1I#CUJM#-J:[B@'&68C\:5^Q:B[7DV$?WB:&*GNV-
M<Y8TUL9S=Y,=%CGUI2-*5@.\G%&@-3;'*NWW)I-W+C'E!1\['VQ0]B+>^.%(
MJ8M!,=P%(<]Q.],K:(IH%!]`%`IJVHE!2LT+F@7()0$K)"]Z01V^96ZUJ<^Y
M)&1TJ9(VI26PK(,Y)P*$QRIJ]QRXV\=*3+C:VA'']ZJEL8T_B$D^^:%L*I\0
ML7WOPI2*I;B2??--;$U/B'!P1AJ5BU435F`V*W')HU8URQ>@LIX`HB%5Z6&H
MX`P:&B8325F.^3KQ2U+]S?\`K[AKOD8'2FD1.=]$,JC(*`"@`H`*`"@`H`*`
M"@!RMMI-7+C+E!FW&A*PI2YF-IDBAB.AI6*4FMAWF''04N4OVK$9BW6FE8B4
MG+<%8KTH:N$9..PA.3FF)N[N`)'2@$VMAWF-[4N4OVK$WMG-%D+VDKW)(SG<
M3[5+&I-NX^D-MO<*!)V`4AMWW"@+NU@H$%`VVQ30(2@?,PH$(YPA/M36X7:1
M7K0S"@`H`*`"@`H`*`%!P<T#3L[DA"OWYJ-4;M1F`55ZGFG=L2C&.XQFW&FE
M8RG+F8VF2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M$T0^4GU-1+<J(^D4%``.](:"@+6"@04`*:`$H*46PH)&R?ZMJ:W$]B"M"`H`
M*`'*NXXS2;L5&/,[",,'%""2L["4R0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!2".H-`VFMR6+[GXU$MRH[#Z15F%
M`@[4AJZ"@&%`--!0-1;`]:!"&F:0T0M(R&R'Y#S5+<<HM+4A`)Z59FDWL.\M
MJ5T7[.0T@CK3(::W'1#DFID:4EK<1SES36Q$W>3&TR0H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"4_-'^%1LSH?O0_
MKH.3B,>]#W)IH6D:3V`T"@M+B]J!1=Y`.E`I:RL)0:/17%Q00INX=S2%-;"=
MZ94?A#K0%E%#9?N?C3CN93;8*,)QUH>YI%6CH-_>9S3T)_>7N.(+)R.:6S*:
M<HZ[C8N].1-+J,;[Q^M-&<MWZB4R0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"6(\$5,C>D]+#EX4#TJ65%<J%H'O$
M*`EHA3TI$P#M3$_B$%!4]A:1FMP%,N8G>@I:1"@$^9#)NB_C51,)JPI)VY'6
MEU-VWRW0SS&]JKE1C[20OSXR2!2T*]^UV_Z^X(AP31(=):-C"<DFJ,6[NXE`
M@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@!\9PW-)FE-V9**@TF]-`H"#%H%-W8'H*0X.P=J8D_>N`H";3V"D2MP%,<
MG=AWH*<ERV"D0G9D<N,`=ZN(5&F-5RHQBFT*-1I6';UZ]ZFS-/:1W&.^[Z52
M5C*<^85'"C!S2:N5":BK,95&04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%@<`#T%9F@M`!0`4AV"@+!0%@%`6
M"@+!0&@4!H12_>'TJX[$2(ZHD*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`LGJ:R-`I@%`!2&PH$%
M`"B@!*`"@`H`AE.7^E:1V)EN,IDA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*HRP'J:&!8K(T"F`AI
MI7W$*H)Z=>P]:++S^[_@C=_R$Y]!^=%H]W]W_!%J.`.,G`]/>G:/=_=_P0U$
M`8@XQ2M'S^[_`((:B<^H_*B\>S^__@!J*%8^F!U..E/W>S^__@!J.P",*>1Z
MCK2]WS^__@!J5I/OFK5K?\'_`(`I;_=^0E-JS)$I`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#D^^OUI
M/8:W)Z@L*`$/452V?W?K^@APSD8Z]L5)3W'D``MP2.N.@_S^7\J"1A))R3DT
MA@"1R.H-`#MH*[^@].__`.KW_G3$-)SVP/04#$'!R*0$94R,Q7[PZCV]?\?S
MZ=-%L3+<C/!(SFJEN2)2`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'Q_?%)[#6Y-4%A0``9;J!QWJE\+
M]5^HNH[=@87CU]ZDI[B`D'(I"%(S@J.O;T-,!>%'/)_0?XT`-W'=DG)]Z``C
MC(Z?RH``N1DG`H`A:0AOE&T`_G]?7^7MS6B(ENQAY)XQ3ENQ"4@"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@!\7^L%*6PUN35!84``)!./2J^S\_Z_,%\0I&.G(/0U(`%)^@ZGTH`<'V\
M+T/7(ZT7$(PQTZ'I0,;2`>N$^\,Y_AS3V$(^<YSD=C0-;E7J:UCNC-B4@"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`DA^\?I4R*B2U)04`)W/TJOLKU?Z!'XB1,`?/]T]N_P"'^?6I
M$(^<XX`[8Z4#&T@'+_=[&F@%/R=.3US_`(4;"&4AB@\$=C3&MR(Q^4?WG7J!
MZ_7T_G]*UCN9$5(`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)(?O'Z5,BHDM24%``,#GJ<_E5/9>GZ
ML([_`-=A223DG)J`%!&-IZ>OI3`-A[\`?Y_&BP`6XPN0/YT``((VGIV/I0`F
MT[MN.:`!\!"!R<=:$"_S(%8;=IZ<D>Q_S_GUU6_W_D9C*0!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`2P]&_"ID5$DJ2@H`5?F!'?M[_Y_^MZ53Z+R!=Q*@!P``RWY?Y_S_.F`9W\'
M`(Z?Y_K^=`"'@X/:D`!<C)X'K3`?NW#:/P/<_P">WY>]`B)ON-]*%N5_DR`5
MLOZ_(R$J0"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`EA'RD^IJ)%1)*104`"@G@>M5+?Y+\D"V?]=2
M0],CEQU/^>_O^/O4B(SR<FD,*`),`\M][T]?\_K^M,0PG)H&)2`5U\Q"<X(Z
MG_/^>_J:I;BZ/^NI`6&"JC`[GN?\^G\\9K1;/^NJ(&4@"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`F
MB^Y^-1+<N.P^D,*``'Y0,#UJI[V^7W:`MK@.#D5`#L;^5&3W`_S_`)_*F`<+
MTY;]!_C0`A)W9SSGK2`4_,"1P1U'^?\`/]&`!<#+9'H/7_/K0`R5CLSG&#QB
MFMPZ,B;!&X8&>"/?_P"O^G3TK1;&8RD`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$\8P@]ZA[EK8=2
M&%`"X&T$=#53^)^H+;[@"D^P]34@+NQ]WCW]?\^G\Z`!AW7H?TH`3J<"D`O"
M>[>QX'^/^?I3`&Y&X=SS0!%+]T?6G$'M\_\`,BP=N>V<5IT^[]3,2D`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`$Z?ZM:S>Y:V'4#$/0TXJ[2\Q/8>H"_>!QC@8Z_Y_P`YI7ZL?30'
MSD>G;%#`;2`='][V[_Y_SS3`5L*/EY!_B_S_`)_`T"&4AB@X-,!)MJ`9&>^,
M]/K_`)!^E4EJ)O3YD#,6Y8YK3I\_\B!M2`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%A?NCZ5FS06@
M!"<#-./Q+U$]A<YZU)704'C!Z?RIB%VX)W'`'<=_I0`;L\#@4@$4XR#T-,`V
MG..N:`%R%^Z<GU_P_P`:`(I&VX!&5/4?Y[_YZ5412V7S_0C==IQG(['U%7T^
M_P#0@;2`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@"P.@^@K,T%H`.#U.*<=_D_R$P((.#2*?0=@+][
MD^F?Y_X=?I0(,[N&/T/I_P#6_E0`G0X-(`"Y&3P/6F`[<"-O(7Z_S_S_`/7!
M#2"#@TAD4@+,J@<U<12V0QN,+NSC\LU;V7]=60-I`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!:(YK
M(T$H`,$X`JX[_)_D)DBD'@<OV;_/\_\`]=(;(ZD`H`D4`K\W+=AZC_/3O^E,
M0PDD\T#$I`/`W#GC'&[^G^?Y=&(AG)5BHX'?(Y_S[5412Z>A%6CZ$B5(!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`3QMN3W%9M69:U0Z@8AZBJCL_3]4)BU!3'??'^U_/_`#_]?UI[
MB#(7IRWKZ?Y]?_UT`)UR32`4_,,_Q#K[_P">_P#^NF```#+?E_G_`#_.@!"<
MF@".3]XQ_O`?F/\`'^?UZVMB9;D1JY;_`'?D2)4@%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`^)MK\
M]#Q2DKH:=F35F6&"3QVYJUL_N_7]!,4+GV`ZDU)3>HN['"\>_<T"`\C</Q_S
M_G^5`"`$\`9-(!00AR.6_04]@!OF^8?C0`VD!&R[7+DX`/&#R?I_C_7BM([$
MSW^[\ACD%B0,>U5+<D;2`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M!WEO_<;\J=A<R[AY;_W&_*BP<R[AY;_W&_*BP<R[AY;_`-QORHL',NX>6WL/
MJPHL',OZ3#8?5?\`OH?XT6#F7])AL/JO_?0_QHL',OZ3#8?5?^^A_C18.9?T
MF&P^J_\`?0_QHL',OZ3#8?5?^^A_C18.9?TF&T?\]%_7_"@+OM^7^8;1_P`]
M%_7_``H"[[?E_F&T?\]%_7_"@+OM^7^8;1_ST7]?\*`N^WY?YAM'_/1?U_PH
M"[[?E_F&T?\`/1?U_P`*`N^WY?YDRD,N02<<<UDU9FB=UJ.7`;))X["J7POU
M7ZAU'.2W(Z#MZ?Y_S[R,92`<H.<@XQW-,!SD8.P84G\?QH8B.D,520P(&3Z4
MP'$!>>I]#V^O^?ZB@17=E+DE3GV/_P!:M%L1*]_Z_P`Q,IW5O^^O_K54MV3K
M_2_X(F4_NG\6_P#K4AZ_TO\`@AN'_/-?U_QH"S[_`)?Y!N'_`#S7]?\`&@+/
MO^7^0;A_SS7]?\:`L^_Y?Y!N'_/-?U_QH"S[_E_D&X?\\U_7_&@+/O\`E_D&
M\=D4'\_YT!;S#>?1?^^1_A1<.5?TV&\^B_\`?(_PHN'*OZ;#>?1?^^1_A1<.
M5?TV&\^B_P#?(_PHN'*OZ;#>?1?^^1_A1<.5?TV'F-VP/<`"BX<J#S'_`+[?
MG1<.5=@\Q_[[?G1<.5=@\Q_[[?G1<.5=@\Q_[[?G1<.5=@\Q_P"^WYT7#E78
M;2&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`21-AL=C4R6A462'[WX4?9^
M?Y?\.4OB'`X-2`XH%`8Y"GH._P#GW_2BPKC6)/T]!2&*IQ[CO0`;>>#QZTP#
M('"_B?\`/^?Y4`"G#?H:0%=UPV>H)ZUM'5HB6[&4MQ!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`6%._D=3BI:LEZO\`0TB[NX_A?1C^@_S^7UJ0`-S\W(/6@!",<>O2D`H'
M`+=/U-,`W<;2/E]/\_Y_2@!",'%`!R>E(:W(U<(=H.[)R6';Z?G_`(8ZUM'=
M&3U(:0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`2POCY#@!NIHGLOZZE0W_`*[$IV@X)'YU
ME9E70FY<@9R3V'-.S"Z'>9&ORLW/ICI_GN/\,4[,5T(\B[OF//TI68[H;YB>
MOZ46871(C(P^9@%S@$_Y_P#U=:=F*Z&F51E1D=L?XTK,<6KE85M'?[_R,Q*D
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`'#^E.73^NXX]7_`%V'(/,&PD#'(8]!]?Z>_P!:
M0A&.S*J.>A;O_P#6_G^>*`&4`/'[SY3]X#@^OM_A^7I@```HR_7J%_Q]/Z^W
M!H`:S%CD_H,4`/4[Q@_?'3W]O\/_`-5)E1W^_P#(:JD@MT4=ZI$C:0!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`2*OREFX7'XG_`#Z]/Y4Y;_=^0UL_ZZC6<D;1PHZ#_/?_
M`#TI"%_U@)_C`R??_P"O_3GZ@#0"QP.M`#LB/IR_KG@?3W]_R[&@`/[Q<_QC
MK[CU^OK^?J:`&4`2*NWEB,XX7U_S^?\`.DRH[_?^0.WF#=T(ZC\?\Y_/GFJ6
MS_KJB2.D`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$C#='N'48##^O^?Z@4Y;C6Q'2$/13]
M[)50?O?Y[T`.=@R?NQ@?Q<<_7Z'CCH#^&0"/:?0T7'ROL*JMN&`0<\'I2N/E
M?9DC#;EE'S9[=%^G^/;\B2X<K[,CY^8MGGN:`2:3O_6J$[5:V?\`7];$B5(!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`.5RC;@?P]:I\K=_T_X()M"[@&SEB/0G_/\`GTI6
MC_2_X(^:7<0N2<YQ["BT?Z7_``0YI=P5R&!SG!Z&BT?Z7_!#FEW$.,G&?Q-&
M@AQ?Y=H&!W]3_GT_KS1I_3_X`"*VT]/J#WIZ>?W_`/``0XSP#CZTM/Z?_``*
M=U:R`2I`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!P1B,A21["@5T@\M_[C?E
M3L',NX>6_P#<;\J+!S+N'EO_`'&_*BP<R[AY;_W&_*BP<R[AY;_W&_*BP<R[
MAY;=\#V)`HL',@V'U7_OH?XT6#F7])AL/JO_`'T/\:+!S+^DPV'U7_OH?XT6
M#F7])AL/JO\`WT/\:+!S+^DPV'U7_OH?XT6#F7])AM'=U_7_``H"_D&T?\]%
M_7_"@+OM^7^8;1_ST7]?\*`N^WY?YAM'_/1?U_PH"[[?E_F&T?\`/1?U_P`*
M`N^WY?YAM'_/1?U_PH"[[?E_F&$_O'\%_P#KT!K_`$_^`&$_O-_WS_\`7H#7
M^G_P`PG]YO\`OG_Z]`:_T_\`@!A/[S?]\_\`UZ`U_I_\`,)_>;_OG_Z]`:_T
M_P#@!A/[S?\`?/\`]>@-?Z?_```RG]UO^^O_`*U`:_TO^"&4_NM_WU_]:@-?
MZ7_!#*?W6_[Z_P#K4!K_`$O^"&4_NM_WU_\`6H#7^E_P0RG]UO\`OK_ZU`:_
MTO\`@AE/[K?]]?\`UJ`U_I?\$-P_YYK^O^-`6??\O\@W#_GFOZ_XT!9]_P`O
M\@W#_GFOZ_XT!9]_R_R#</\`GFOZ_P"-`6??\O\`(-P_YYK^O^-`6??\O\@W
M#LB_K_C0%O,-Y]%_[Y'^%%PY5_38;SZ+_P!\C_"BX<J_IL-Y]%_[Y'^%%PY5
M_38;SZ+_`-\C_"BX<J_IL-Y]%_[Y'^%%PY5_38>8WL/HHHN'*OZ;#S'_`+[?
MG1<.5=@\Q_[[?G1<.5=@\Q_[[?G1<.5=A"23DG)]Z0]A*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
3`*`"@`H`*`"@`H`*`"@`H`#_V0*`
`









#End
