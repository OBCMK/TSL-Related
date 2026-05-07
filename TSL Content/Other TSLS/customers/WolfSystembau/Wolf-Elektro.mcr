#Version 7
#BeginDescription
Version 1.0   18.04.2005   th@hsbCAD.de
   - Initialversion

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

	String sArType[] = {"E1", "E2s", "E3s", "E4s", "E5s", "E2w", "E3w", "E4w", "E5w"};
	int nArNumType[] = {1,2,3,4,5,2,3,4,5};

	PropString sType0(1, sArType, T("Installation") + " 1");

	String sArForm[] = {T("Round"), T("Square")};
	PropString sForm0(5, sArForm, T("Shape") + " 1");

	PropDouble dHeight0(0, U(300), T("Height") + " 1");

	PropDouble dDepth0(4, U(0), T("Depth") + " 1 " + T("(0 = complete)"));

	PropDouble dDiam0(8, U(70), T("Diameter") + " 1");

	PropDouble dWidth0(12, U(70), T("Width") + " 1 " + ("(only squared)"));

	String sArWire[] = {T("Bottom"), T("Top"), T("Both")};
	PropString sWire0(9, sArWire, T("Wirechase") + " 1");

	int nArNumWire[] = {0,1,2,3,4};
	PropInt nNumWire0(1, nArNumWire, T("Number of Wirechases") + " 1");

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("select insertion point"));
		showDialog();
		return;
	}	


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// direction of transform installation
	Vector3d vArType[] = {vx,-vy,-vy,-vy,-vy,-vx,-vx,-vx,-vx};

// get selected type
	int nType;
	for (int i = 0; i < sArType.length(); i++)	
		if (sArType[i] == sType0)
			nType = i;

// check side
	int nSide = 1;
	if (vz.dotProduct(_Pt0 - pt0) < 0)
		nSide = -1;	

// relocate _Pt0
	_Pt0.setZ(pt0.Z());
	Line lnX;
	lnX = Line(pt0 + vz * el.zone(nSide).dH(), vx);
	if (nSide == -1)
		lnX = Line(pt0 - vz * (el.zone(nSide).dH() + el.zone(0).dH()), vx);	

	_Pt0 = lnX.closestPointTo(_Pt0);

// noch zu definieren !!!
    // lage von _Pt0 darf nicht Elementlänge verlassen

	_Pt0.vis(2);
	pt0.vis(1);


// define insertion point
	Point3d ptIns = _Pt0  + vy * dHeight0;

// define grips
	if (_PtG.length() <= 0){
		_PtG.append(_Pt0 + nSide * vz * U(200));//text grundriss
		_PtG.append(ptIns + vy * U(200));//verzug
		_PtG.append(_Pt0 + vx * U(400));//bem
		_PtG.append(ptIns + vx * U(50));// text leitungen
	}


// reposition grips to same XY-plane of _Pt0
	for (int i = 1; i < _PtG.length(); i++)
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] - _Pt0);	
	for (int i = 0; i < _PtG.length(); i++)
		_PtG[i].vis(i);	


// schnittpunkt suchen mit elementkontur
	PLine plEnv = el.plEnvelope(el.zone(nSide).ptOrg());
	Point3d ptInt0[0];// at _Pt0
	Line lnY(_Pt0,-vy);
	ptInt0 = plEnv.intersectPoints(lnY);
	ptInt0 = lnY.orderPoints(ptInt0); 
	Point3d ptIntG0[0];// at _PtG[0]
	ptIntG0 = plEnv.intersectPoints(_PtG[1],vy);
	ptIntG0 = lnY.orderPoints(ptIntG0); 

	for (int i = 0; i < ptInt0.length(); i++)
		ptInt0[i].vis(6);

	for (int i = 0; i < ptIntG0.length(); i++)
		ptIntG0[i].vis(5);


// verzug links oder rechts von inst?
	int nSideOfGrip = 1;
	if (vx.dotProduct(_PtG[1] - _Pt0) < 0)
		nSideOfGrip = -1;

	Vector3d vGripInt = (nSideOfGrip * -vx) + vy;
	vGripInt.normalize();
	vGripInt.vis(_PtG[1],10);
	Point3d ptGripInt = lnY.intersect(Plane(_PtG[1],vGripInt),0);
	ptGripInt.vis(2);


// declare plines for wirechase
	PLine plWire(vz);
	
	if (sWire0 == sArWire[0] || sWire0 == sArWire[2])
		 plWire.addVertex(_Pt0);	
	plWire.addVertex(ptIns);
	if (sWire0 == sArWire[1] || sWire0 == sArWire[2]){
		if (ptGripInt.Z() > ptIns.Z())
			plWire.addVertex(ptGripInt);
		plWire.addVertex(_PtG[1]);
		plWire.addVertex(ptIntG0[0]);
	}


// Display
	Display dpElement(nColor);
	dpElement.dimStyle(sDimStyle);
	dpElement.draw(plWire);

// Circle or Square
	PLine plInst(vz);

	// round
	if (sForm0 == sArForm[0])
		plInst.createCircle(ptIns, vz, dDiam0/2);
	else{
		plInst.addVertex(ptIns - vx * dWidth0/2 - vy * dDiam0/2);
		plInst.addVertex(ptIns + vx * dWidth0/2 - vy * dDiam0/2);
		plInst.addVertex(ptIns + vx * dWidth0/2 + vy * dDiam0/2);
		plInst.addVertex(ptIns - vx * dWidth0/2 + vy * dDiam0/2);
		plInst.close();
	}		
	dpElement.draw(plInst);


	for (int i = 0; i < nArNumType[nType]-1; i++){
		if (nType > 4)
			plInst.transformBy(vArType[nType] * dWidth0);
		else
			plInst.transformBy(vArType[nType] * dDiam0);			
		dpElement.draw(plInst);	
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
M`%`#F^ZH_'_/Y4P&T@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!S
M?=7Z?U--@-I`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#F^ZOT_J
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
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`

#End
