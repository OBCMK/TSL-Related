#Version 7
#BeginDescription
Version 1.3   22.12.2005   th@hsbCAD.de
   - optionale Ausrichtung der Bohrung / Aufhängung erweitert
Version 1.2   10.06.2005   th@hsbCAD.de
   - kompatibel für Multiwände
Version 1.1   24.05.2005   th@hsbCAD.de
   - Bohrung lotrecht zu WKS wird komplett gebohrt
   - Bohrung wird in oberem berührende Stab ausgeführt, bei Verwendung von zusätzlichen
     Bearbeitungen am Stabende, sollte der Wert für hsbIntelliSelect auf einen entsprechend
     eingestellt werden
Version 1.0   24.05.2005   th@hsbCAD.de
   - fügt BF-Aufhängebohrung ein
   - die Seite kann über den Dialog oder über den griff beeinflußt werden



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
// basics and props
	U(1,"mm");
	String sArSide[] = {T("Left"),T("Right")};
	int nArSide[] = {-1,1};
	PropString sSide(1,sArSide,T("Side"),0);
	int nSide = nArSide[sArSide.find(sSide,0)];

	PropDouble dDiam(0,U(15),T("Diameter"));
	String sArDrillDir[] = {T("perpendicular to beam"), T("perpendicular to WCS")};
	PropString sDrillDir(2,sArDrillDir,T("Drill Direction"));
	PropDouble dXOff(1,U(10),T("X-Offset"));
	PropDouble dZOff(2,U(0),T("Z-Offset"));

	PropDouble dRange(3, U(5), T("hsbIntelliSelect"));

	String sArNY [] = { T("No"), T("Yes") };
	PropString sShowHook(3,sArNY , T("Show Hook"),1);
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));	
	
	setExecutionLoops(2);
// bOnInsert
	if(_bOnInsert){
		_Beam.append(getBeam());
		Vector3d vx;
		vx = _Beam[0].element().coordSys().vecZ();
		showDialog();
		_Pt0 = _Beam[0].ptCen() + nSide * vx * (0.5 * _Beam[0].dD(vx) + dXOff);			
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	if (_Beam.length() < 0){
		return;
	}
	Element el = _Beam[0].element();
	if (!el.bIsValid()){
		return;
	}

	assignToElementGroup(el,TRUE,0,'E');
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx = cs.vecX();
	vy = cs.vecY();
	vz = cs.vecZ();

	if (_kNameLastChangedProp == "_Pt0")
		if (vx.dotProduct(_Pt0 - _Beam[0].ptCen()) >= 0)
			sSide.set(sArSide[1]);
		else
			sSide.set(sArSide[0]);			
	_Pt0 = _Beam[0].ptCen() + nSide * vx * (0.5 * _Beam[0].dD(vx) + dXOff);
	
// find Zmin and Zmax of Zone 0 
	Beam bm[] = el.beam();
	Beam bmTop;
	Point3d ptExtreme[2];
	Point3d ptRefInt = _Pt0;
	ptExtreme[0] = ptOrg + vy * U(20000);
	ptExtreme[1] = ptOrg - vy * U(20000);			
	Body bdY(ptRefInt , vy, vx, vz, U(20000), dDiam,U(1000),0,0,0);
	for (int i = 0; i < bm.length(); i++){
		Body bdInt(bm[i].envelopeBody());
		if (bdInt.intersectWith(bdY) && _Beam[0].hasTConnection(bm[i], dRange,TRUE) ){
			setDependencyOnBeamLength(bm[i]);
			Point3d ptBdExtr[] = bdInt.extremeVertices(vy);
			if (ptBdExtr[1].Z() > ptExtreme[1].Z()){
				ptExtreme[1] = ptBdExtr[1];
				ptExtreme[0] = ptBdExtr[0];	
				bmTop = bm[i];					
			}
		}
		
		
	}

// delete if no top beam
	if (!bmTop.bIsValid()){
		eraseInstance();
		return;
	}
	
	// relocate
	ptExtreme[0] = ptExtreme[0] - vx.dotProduct(ptExtreme[0] -ptRefInt) * vx - vz.dotProduct(ptExtreme[0] -bmTop.ptCen()) * vz;
	ptExtreme[1] = ptExtreme[1] - vx.dotProduct(ptExtreme[1] -ptRefInt) * vx - vz.dotProduct(ptExtreme[1] -bmTop.ptCen()) * vz;
	ptExtreme[0].vis(3);
	ptExtreme[1].vis(4);	
	
// drill points		
	_Pt0 = ptExtreme[1] + vz * dZOff;
	Plane pn(bmTop.ptCen(), bmTop.vecD(vy));
	Line lnDr(_Pt0, vy);
	Point3d ptDr = Line (_Pt0, vy).intersect(pn, -0.5 * bmTop.dD(vy));		
	if (sDrillDir == sArDrillDir[1])
		ptDr = _Pt0 - vy * vy.dotProduct(_Pt0 - ptExtreme[0]);
	else
		_Pt0 = ptDr + bmTop.dD(vy) * bmTop.vecD(vy); 
vy.vis(_Pt0,2);
vz.vis(_Pt0,5);
	ptDr.vis(1);

//Drill
	Drill dr(_Pt0, ptDr, dDiam/2);
	bmTop.addTool(dr);
	
//draw hook in model
	if (sShowHook == sArNY[1]) {
		Vector3d vxH, vyH, vzH;
		vyH = ptDr -_Pt0;
		vyH.normalize();
		vzH = vz;
		vxH = vzH.crossProduct(vyH);
		MetalPart mp0 (_Pt0, _Pt0 - vyH * U(50), U(8));
		MetalPart mp1 (_Pt0 - vzH * U(8) - vyH * U(120), _Pt0 + vzH * U(8) - vyH * U(120), U(70));
		Drill drMp (_Pt0 - vzH * U(8) - vyH * U(120), _Pt0 + vzH * U(8) - vyH * U(120), U(62));
		mp1.addTool(drMp);
	}					
	else{
		//Display
		Display dp(nColor);
		PLine pl(bmTop.vecD(vy));
		pl.createCircle(_Pt0, bmTop.vecD(vy), dDiam * 0.8);
		dp.draw(pl);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
E&TQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V0H`
`




#End
