#Version 8
#BeginDescription
/// Version 1.4   03.02.2009   th@hsb-systems.de
///    - Sperrfläche veröffentlicht





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine HuS-Aufhängung, die Lage ist über Griff oder Eigenschaften definierbar
/// </summary>

/// <remark>
/// Huber & Sohn design copyright applies
/// </remark>

/// <version  value="1.5" date="03february09"></version>

/// History
/// Version 1.4   03.02.2009   th@hsb-systems.de
///    - Sperrfläche veröffentlicht
/// Version 1.3   14.09.2005   th@hsb-systems.de
///    - neue Eigenschaft 'Z Abstand 1' verschiebt die Lage 
///      der Ausfräsung 1 in Z-Richtung
/// Version 1.2   29.02.2005   th@hsb-systems.de
///    - Ausrichtung Fräslinien angepaßt
///    - TSL-Name wird nur bei Berechnungsfehlern angezeigt
/// Version 1.1   29.02.2005   th@hsb-systems.de
///    - Lage der Ausfräsungen abhängig von Neigung des Rähms
///    - Breiten und Höhen als Eigenschaft
///    - Z-Lage der Ausfräsung 2 über Eigenschaft verschieblich
///    - Sperrflächen über Fräsung 1 für die Zonen 1,2 und 3 ergänzt
/// Version 1.0   29.02.2005   th@hsb-systems.de
///    - erzeugt eine HuS-Aufhängung
///    - Lage über Griff oder Eigenschaften definierbar




// basics and props
	U(1,"mm");
	
	int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZn(0,nArZn, T("Zone"),4);
	PropInt nColor (1,171,T("Color"));
	//PropInt nCOPYINT(2,1,T("COPYINT"));

	String sDistName = T("Distance to Origin") + " " + T("(0=pick)");
	PropDouble dDist(0,U(0),sDistName);

	String sArSide[] = {T("Left"), T("Right")};
	PropString sSide(1,sArSide,T("Side"));


	PropDouble dWidth0(4,U(120),T("Width") + " 1");
	PropDouble dHeight0(5,U(120),T("Height") + " 1");
	PropDouble dDepth0(1,U(80),T("Depth") + " 1");
	PropDouble dOffset0(9,U(0),T("Z-Offset") + " 1");

	PropDouble dWidth1(6,U(250),T("Width") + " 2");
	PropDouble dHeight1(7,U(500),T("Height") + " 2");
	PropDouble dDepth1(2,U(9),T("Depth") + " 2");
	PropDouble dOffset1(8,U(0),T("Z-Offset") + " 2");

	PropInt nToolingIndex (2,101,T("Tooling Index"));

	PropDouble dMillOffset(3,U(39),T("Milling Offset"));

	//PropDouble dCOPYDOUBLE(3,U(1),T("COPYDOUBLE"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));

	//PropString sCOPYSTRING(1,"COPYSTRING",T("COPYSTRING"));



// bOnInsert
	if(_bOnInsert){
		showDialog();
		_Element.append(getElement());
		if (dDist == 0)
			_Pt0=getPoint(T("Select insertion point"));
		else{
			Element el = _Element[0];
			CoordSys cs;
			Vector3d vx;
			cs = el.coordSys();
			vx=cs.vecX();
			_Pt0 = cs.ptOrg() + vx * dDist;
		}
		return;
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d pt0;
	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// assigning
	assignToElementGroup(el,true,0,'E');


// relocate grip
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - pt0);
	_Pt0 = _Pt0 - vy * vy.dotProduct(_Pt0 - pt0);
	if(_kNameLastChangedProp == sDistName)
		_Pt0 = pt0+ vx * dDist;
	if(_kNameLastChangedProp == "_Pt0")
		dDist.set(vx.dotProduct(_Pt0-pt0));

// some ints
	int nSide = 1;
	if (sSide == sArSide[0])
		nSide = -1;

//Display
	Display dpModel(nColor);
	dpModel.dimStyle(sDimStyle);


// collect beams
	Beam bm[0];
	bm = el.beam();
	
// find topplate
	Beam bmInter[0];
	Point3d ptInter[0];
	Body bd0(_Pt0 - vz * 0.5 * el.zone(0).dH(), vy, vx, vz, U(10000), U(1), U(1), 0,0,0);
	//bd0.vis(2);
	// find intersecting bodies and append ptCen and the beam to an array
	for (int i = 0; i< bm.length(); i++){
		Body bdBm = bm[i].envelopeBody();
		int nIntersect = bdBm.intersectWith(bd0);
		if (bdBm.volume() > U(1)){
			ptInter.append(bdBm.ptCen());
			bmInter.append(bm[i]);

		}

	}

// sort intersecting pt's & bm's
	// sorting by z-height
	Beam bmTmp;
	Point3d ptTmp;
	for (int i = 0; i < ptInter.length(); i++){
		for (int j = 0; j < ptInter.length()-1; j++){
			if (ptInter[j].Z() > ptInter[j+1].Z()){
				bmTmp= bmInter[j+1];
				bmInter[j+1] = bmInter[j];
				bmInter[j] = bmTmp;

				ptTmp= ptInter[j+1];
				ptInter[j+1] = ptInter[j];
				ptInter[j] = ptTmp;
			}
		}
	}	

// intersecting beams have been found
	if (ptInter.length() > 0){
		Beam bmX = bmInter[bmInter.length()-1];
		ptInter[ptInter.length()-1].vis(1);
		LineBeamIntersect lbiL(_Pt0 - vx * 0.5 *dWidth0 - vz * 0.5 * el.zone(0).dH(), vy, bmX);
		Point3d ptXL = lbiL.pt1() - vy * dHeight0/2;
		LineBeamIntersect lbiR(_Pt0 + vx * 0.5 * dWidth0 - vz * 0.5 * el.zone(0).dH(), vy, bmX);
		Point3d ptXR = lbiR.pt1() - vy * dHeight0/2;
		ptXL.vis(3);
		ptXR.vis(4);
		Point3d ptX = (ptXL + ptXR) / 2;
		if (ptXL.Z() < ptXR.Z())
			ptX.setZ(ptXL.Z());
		else
			ptX.setZ(ptXR.Z());
		

		// POLY 1
		Point3d ptMill[0];
		ptMill.append(ptX - vx * dWidth0/2 - vy * dHeight0/2);
		ptMill.append(ptX - vx * dWidth0/2 + vy * dHeight0/2);
		ptMill.append(ptX + vx * dWidth0/2 + vy * dHeight0/2);
		ptMill.append(ptX + vx * dWidth0/2 - vy * dHeight0/2);

		// declare milling poly
		PLine plMill(vz);
		for (int i = 0; i < ptMill.length(); i++)
				plMill.addVertex(ptMill[i]);
		plMill.close();
		plMill.transformBy(vy * dOffset0);


		// the tool	
		ElemMill elemMill;
		ElemNoNail elemNN1(1,plMill);
		ElemNoNail elemNN2(2,plMill);
		ElemNoNail elemNN3(3,plMill);
		el.addTool(elemNN1);
		el.addTool(elemNN2);
		el.addTool(elemNN3);

		// publish nonail to other tsL's
		_Map.setPLine("plNoNail",plMill);

		PlaneProfile ppMill(plMill);
		while (ppMill.numRings()>0){
			elemMill = ElemMill(nZn, plMill, dDepth0, nToolingIndex, _kRight,_kTurnWithCourse, _kNoOverShoot);
			el.addTool(elemMill);	
			if (dDepth0 >= el.zone(0).dH())
				break;		
			ppMill.shrink(dMillOffset);
			PLine plPP[0];
			plPP = ppMill.allRings();
			if (ppMill.numRings() > 0)
				plMill = plPP[0];
		}


		// find max intersection with topplate
		Plane pnTop(bmX.ptCen(), bmX.vecD(vy));
		Point3d ptX1L, ptX1R;
		ptX1L = ptX + nSide * vx * dWidth0/2;
		ptX1R = ptX + nSide * vx * (dWidth0/2 + dWidth1);
		ptX1L  = Line(ptX1L, vy).intersect(pnTop, bmX.dD(vy) * 0.5);
		ptX1R  = Line(ptX1R, vy).intersect(pnTop, bmX.dD(vy) * 0.5);
		Point3d ptX1 = (ptX1L + ptX1R) / 2;
		if (ptX1L.Z() > ptX1R.Z())
			ptX1.setZ(ptX1L.Z() - 0.5 * dHeight1);
		else
			ptX1.setZ(ptX1R.Z()- 0.5 * dHeight1);
		// z-transformation
		ptX1.transformBy(vy * dOffset1);
		ptX1.vis(6);

		//POLY 2
		Point3d ptMill2[0];
		ptMill2.append(ptX1 + vx * dWidth1/2 - vy * dHeight1/2);
		ptMill2.append(ptX1 + vx * dWidth1/2 + vy * dHeight1/2);
		ptMill2.append(ptX1 - vx * dWidth1/2 + vy * dHeight1/2);
		ptMill2.append(ptX1 - vx * dWidth1/2 - vy * dHeight1/2);

		// declare milling poly
		PLine plMill2(vz);
		for (int i = 0; i < ptMill2.length(); i++)
				plMill2.addVertex(ptMill2[i]);
		plMill2.close();

		// the tool	
		ElemMill elemMill2;

		PlaneProfile ppMill2(plMill2);
		while (ppMill2.numRings()>0){
			elemMill2 = ElemMill(nZn, plMill2, dDepth1, nToolingIndex, _kLeft,_kTurnWithCourse, _kNoOverShoot);
			el.addTool(elemMill2);			
			if (dDepth1 >= el.zone(0).dH())
				break;
			ppMill2.shrink(dMillOffset);
			PLine plPP[0];
			plPP = ppMill2.allRings();
			if (ppMill2.numRings() > 0)
				plMill2 = plPP[0];
		}

	
		// Doka
		Body bdDoka(ptX, ptX + vy * (U(100) + bmX.dD(vy) + 0.5 * dHeight0), U(10));
		dpModel.draw(bdDoka);
		Drill drDoka(ptX, ptX + vy * (U(100) + bmX.dD(vy) + 0.5 * dHeight0), U(10));
		drDoka.excludeMachineForCNC(_kAnyMachine);
		bmX.addTool(drDoka);

		// relocate _Pt0
		_Pt0 = ptX;
	}
	else
		dpModel.draw(scriptName(), _Pt0, vx, vy, 0,0,_kDeviceX);


/* on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++)
			dpDebug.draw(bm[i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(2);
		dpDebug.color(168);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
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
6`H`*`"@`H`*`"@`H`*`"@`H`*`#_V0"@
`



#End
