#Version 7
#BeginDescription
Version 1.2    17.12.2004    th@hsb-systems.de
   - Länge bei Beschreibung ergänzt
Version 1.1    08.11.2004    th@hsb-systems.de
   - Beschreibung geändert
Version 1.0    08.11.2004    th@hsb-systems.de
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
U(1,"mm");


// Props
	PropDouble dWidth(0, U(80), T("Width"));
	PropDouble dDepth(1, U(25), T("Depth"));

	PropDouble dDaddoWidth(2, U(20), T("Daddo Width"));
	PropDouble dDaddoDepth(3, U(21), T("Daddo Depth"));
	PropDouble dOffBot(4, U(50), T("Offset at start"));
	PropDouble dOffTop(5, U(0), T("Offset at end"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sOverShoot(0,sArNY, T("with Overshoot"),0);
	String sArRal[] = {"", "RAL 3003","RAL 3005","RAL 5000", "RAL 5002", "RAL 5010", "RAL 5013", "RAL 5020", "RAL 5022",
 						"RAL 5023", "RAL 6000", "RAL 6004", "RAL 6005", "RAL 6009", "RAL 7000", "RAL 7015", "RAL 7016",  
						"RAL 7035", "RAL 7036", "RAL 7037", "RAL 7038","RAL 7040","RAL 8001","RAL 8003","RAL 8004","RAL 8007",
						"RAL 8011",   "RAL 8014","RAL 8016","RAL 8017","RAL 9005","RAL 9006", "RAL 9007", "RAL 9010", "RAL 9016"};
	PropString sRAL(1, sArRal,T("RAL Color"));

	double dRadius = U(7);
	double dDichtung = U(10);

if (_bOnInsert){
	_Beam.append(getBeam(T("Select beam")));
	_Sheet.append(getSheet(T("Select sheet")));
	if (_Beam[0].vecX().isParallelTo(_ZW)){
		dDepth.set(U(25));
	}
	else{
		sOverShoot.set(sArNY[1]);
		dOffBot.set(U(0));
		dDepth.set(U(15));
	}
		

	_PtG.append(_Beam[0].ptCen() - 0.5 * _Beam[0].dL() * _Beam[0].vecX());
	_PtG.append(_Beam[0].ptCen() + 0.5 * _Beam[0].dL() * _Beam[0].vecX());
	showDialog();
}

// refernce points
	_Pt0 = _Beam[0].ptCen();
	Point3d ptSh = _Sheet[0].ptCen();

// define vectors
	Vector3d vx, vy, vz;
	vx = _Beam[0].vecX();
	vz = _Sheet[0].vecZ();
	vx.vis(_Pt0, 1);
	vz.vis(_Pt0, 150);

	// allign vy always towards sheet center
	Point3d ptTmp;
	// bring ptTmp to same vz plane
	double dDZ = vz.dotProduct(ptSh - _Pt0);
	ptTmp = ptSh - vz * dDZ;
	// bring ptTmp to same vx plane
	double dDX = vx.dotProduct(ptTmp  - _Pt0);
	ptTmp = ptTmp - vx * dDX;
	vy = ptTmp - _Pt0;
	vy.normalize();
	vy.vis(_Pt0,3);

// some ints
	int nOvershoot = _kNoOverShoot;
	if (sOverShoot == sArNY[1]) nOvershoot = _kOverShoot;

// project grips to sheet
	_PtG[0] = _PtG[0] - vz * (vz.dotProduct(_PtG[0] - ptSh) - 0.5 * _Sheet[0].dH());
	_PtG[1] = _PtG[1] - vz * (vz.dotProduct(_PtG[1] - ptSh) - 0.5 * _Sheet[0].dH());
	_PtG[0] = _PtG[0] - vy * (vy.dotProduct(_PtG[0] - _Pt0) - 0.5 * _Beam[0].dD(vy));
	_PtG[1] = _PtG[1] - vy * (vy.dotProduct(_PtG[1] - _Pt0) - 0.5 * _Beam[0].dD(vy));

// define points
	Point3d ptPl[0];
	ptPl.append(_PtG[0] + vz *dDichtung);
	ptPl.append(ptPl[0] + vz * (dDepth - dRadius));
	ptPl.append(ptPl[0] + vz * (dDepth) - vy * dRadius);
	ptPl.append(ptPl[0] + vz * (dDepth) - vy * (dWidth - dRadius));
	ptPl.append(ptPl[0] + vz * (dDepth - dRadius) - vy * (dWidth));
	ptPl.append(ptPl[0]  - vy * (dWidth));

	for (int i = 0; i < ptPl.length(); i++)
		ptPl[i].vis(i);


// create poly
	PLine pl(vx);
	for (int i = 0; i < ptPl.length(); i++)
		pl.addVertex(ptPl[i]);
	pl.close();


// set display
	Display dp(8);

// create Body
	double dLength;
	dLength = vx.dotProduct(_PtG[0] - _PtG[1]);
	Body bd(pl, vx * dLength, -1);
	dp.draw(bd);


// create daddo
	Point3d ptDad = _Pt0 - vx * 0.5 * _Beam[0].dL() + vy * 0.5 * _Beam[0].dD(vy) + vz * 0.5 * _Beam[0].dD(vz);
	// get daddo length, add beam width to make sure that on second end always with overshoot
	double dDaddoLength = _Beam[0].dL() - dOffTop - dOffBot +  _Beam[0].dD(vz);
	Daddo  dad0(ptDad  + vx * dOffBot, vx, vy, -vz, dDaddoLength , dDaddoWidth, dDaddoDepth, 1, -1,1);
	dad0.setOverShoot(nOvershoot );
	_Beam[0].addTool(dad0);

	Daddo  dad1(ptDad  + vx * dOffBot - vy * U(6), vx, vy, -vz, dDaddoLength , U(3), dDaddoDepth + U(4), 1, -1,1);
	dad1.setOverShoot(nOvershoot );
	_Beam[0].addTool(dad1);


// set dependcy
	setDependencyOnBeamLength(_Beam0);

// output
	setCompareKey(T("Deckleiste") + " " + dWidth + "x" + dDepth + dLength);
	model (T("Deckleiste") + " " + dLength + "x" + dWidth + "x" + dDepth);
	dxaout("HSBDESC2",sRAL);//Color
	material("Aluminium");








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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"4`&:`
M#-`!F@`H`6@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!#0`E`!0`4`%`"@T`+
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"&@!*`"@`H`*`"@`!H`=0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`(:`$H`*`"@`H`*`"@`H`4&@!:`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`0T`)0`4`%`"T`)0`4`%`!0`H-`"T`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"&@!*`
M"@`H`6@`H`*`$H`*`"@`S0`M`"T`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`AH`2@`H`*`%H`*`"@
M`H`2@`H`*`"@!0:`%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$-`"4`%`!0`M`!0`4`%`!0`E`!0`4
M`%``#0`Z@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@!#0`E`!0`4`+0`4`%`!0`4`%`!0`E`!0`4`%`"@T`
M+0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`(:`$H`*`"@!:`"@`H`*`"@`H`*`"@!*`"@`H`*`%!H`6@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!#0`
ME`!0`4`+0`4`%`!0`4`%`!0`4`%`!0`E`!0`4`&:`%H`6@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0T`)0`4`%`"T`%`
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
:,L*`"@`H`*`%H`*`$H`*`%H`*`"@`H``_]D*
`

#End
