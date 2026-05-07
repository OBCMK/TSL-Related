#Version 7
#BeginDescription
Version 1.3   06.09.2005 th@hsbCAD.de
   - neue Option 'Extra Werkzeugbreite' verbreitert die Ausfräsung entgegen der Elementrichtung
Version 1.2   02.08.2005   th@hsb-systems.de
   - neue Option 'Modus' steuert die Art der Einfräsung
   - neue Option 'Fuge' steuert das Fugenmaß am Zapfen/Ausblattungsgrund
Version 1.1   18.01.2005   th@hsb-systems.de
   - Seite der Ausfräsung korrigiert
Version 1.0   22.12.2004   th@hsb-systems.de
   - erzeugt seitliche Einfräsung von Füllhölzern, sowie Ausblattung auf Unterseite
   - Satellit von BF-Elementfüllholz



#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

// props
	PropDouble dMillSide(0, U(4), T("Depth Mill at Side"));
	PropDouble dMillWidth(1, U(100), T("Extra Width of Side Mill"));
	PropDouble dExtraToolWidth(3, U(0), T("Extra Tool Width"));
	PropDouble dGap(2, U(6), T("Gap"));
	
	String sArMode[] = {T("Type") + " 1", T("Type") + " 2"};
	PropString sMode(0, sArMode, T("Mode"));
//	PropDouble dMillBot(1, U(30), T("Depth Mill at Bottom"));
//	PropDouble dMillBotOffset(2, U(0), T("Offset Bottomm Mill"));


if (_bOnInsert){
	_Beam.append(getBeam());
	_Beam.append(getBeam());
	_PtG.append(getPoint(T("Select Point on outer side")));  
	showDialog();
}
// Vectors
	// adjust grip to axis
	_PtG[0] = _PtG[0] - _Z1.dotProduct(_PtG[0] - _Pt0) * _Z1;
	_PtG[0].vis(2);

	Vector3d vx, vy, vz;
	vx = _Z1;
	vy = -_X1; //assuming bm1.vecX() is the y dir
	vz = _X0.crossProduct(vy);
	vz.normalize();
	// check if vector points down
	Point3d ptZ = _Pt0 + vz * U(100);
	if (ptZ.Z() < _Pt0.Z()) vz = -vz;

	// adjust grip to same z
	_PtG[0] = _PtG[0] - vz.dotProduct(_PtG[0] - _Pt0) * vz;

	// flip vy if assumption was wrong
	Vector3d vT = _PtG[0] - _Pt0;
	if (vT.isCodirectionalTo(_X1))
		vy = _X1;

	// show vecs on debug
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

// Beams
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];
	
// doubles
	double dBm0W = abs(vy.dotProduct(_Pt1 - _Pt3));
	double dAngle = _X0.angleTo(vy);
	double dOffSet = dMillSide/tan(dAngle);

// ints
	int nMode = sArMode.find(sMode,0);
	
// ref points
	Point3d pt1, pt2;
	pt1 = _Pt0 + vx * (dMillSide +dGap) - vy * 0.5 * dBm0W + vz * (0.5 * bm0.dD(vz)-bm1.dD(vz));
	pt2 = _Pt0 + vx * (dMillSide + dGap) + vy * 0.5 * dBm0W + vz * (0.5 * bm0.dD(vz)-bm1.dD(vz));
	if (dAngle > 90) pt1.transformBy(vy * dOffSet);
	pt1 = pt1 - vy * dExtraToolWidth;
	pt1.vis(1);
	pt2.vis(1);

// stretch
	Cut ct(_Pt0 + vx * (dMillSide), vx);
	bm0.addTool(ct,1);

// beamcut for type 2
	if (nMode==1){
		Point3d ptBc2 = pt2 + vy * dMillWidth;
		ptBc2.vis(1);
		BeamCut bc2(ptBc2, vz, vx, vy, U(20000), dMillSide + dGap, 2 * abs(dMillWidth),0,-1,1);
		bm0.addTool(bc2);	
	}
// Beamcut at side
	double dTotalMillWidth =vy.dotProduct(pt2-pt1) + dMillWidth;
	BeamCut bc0(pt1, vz, vy, vx, 2 * bm1.dD(vz), dTotalMillWidth , dMillSide + dGap,0,1,-1);
	bm1.addTool(bc0);

	double dEOBm =  0.5 * bm1.dL() - vy.dotProduct(pt1- bm1.ptCen());
/* Beamcut at bottom
	BeamCut bc1(pt1, vx, vy, vz, 2 * bm1.dD(vx),dEOBm, dMillBot,0,1,1);
	bc1.transformBy(vy * dMillBotOffset);
	bm1.addTool(bc1);*/

// PLines for display
	// side pline
	PLine pl(vx);
	pl.addVertex(pt1);
	// show pline max to beam end
	double dOffsetPl = dTotalMillWidth;
	if (abs(dEOBm) < dTotalMillWidth)
		dOffsetPl = dEOBm;
	pl.addVertex(pt1 + vy * dOffsetPl + vz * bm1.dD(vz));

/*	// bot pline
	PLine pl2(vz);
	pl2.addVertex(pt1 + vy * dMillBotOffset);
	pl2.addVertex(pt1 + vy * dEOBm + vx * bm1.dD(vx));
	pl2.transformBy(vz * dMillBot - vx * dMillSide);
*/

// Display
	if (dMillSide > 0 ){//|| dMillBot > 0){
		Display dp(3), dp1(96);
		if (dMillSide > 0) dp.draw(pl);
		//if (dMillBot > 0) dp1.draw(pl2);
		//dp.draw(vy.angleTo(_X0),_PtG[0], _XW, _YW,0,0,_kDeviceX);
	else
		eraseInstance();
		return;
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
("@`H`*``_]D"
`




#End
