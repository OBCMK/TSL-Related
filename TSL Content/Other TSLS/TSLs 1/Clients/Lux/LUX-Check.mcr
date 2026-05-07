#Version 7
#BeginDescription
Version 1.0   08.07.2005   th@hsbCAD.de
   - prüft Stababstand und visualisiert zu große Abstände
   - wird der Abstand auf ein gültiges Maß korrigiert, so entfernt sich das TSL
   - soll der Abstand erhalten beliben, kann das TSL gelöscht werden
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics
	U(1,"mm");
	PropDouble dDist(0,U(625), T("max. Distance"));
//on insert
	if (_bOnInsert){
		_Beam.append(getBeam());
		_Beam.append(getBeam());			
		return;
	
		
	}
	
	if (_Beam.length() != 2)
		return;
	
// declare standards
	Element el = _Beam[0].element();
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
		
	Point3d pt0,pt1;
	pt0 = _Beam[0].ptCen();
	pt1 = _Beam[1].ptCen();
	_Pt0 = (pt0 + pt1)/2;
	
	PLine pl(vz);
	pl.addVertex(pt0 + vy * 0.5 * _Beam[0].dL());
	pl.addVertex(pt0 - vy * 0.5 * _Beam[0].dL());
	pl.addVertex(pt1 - vy * 0.5 * _Beam[0].dL());
	pl.addVertex(pt1 + vy * 0.5 * _Beam[0].dL());	
	pl.close();
	pl.projectPointsToPlane(Plane(ptOrg,vz), vz);
	
	PlaneProfile pp(pl);
	Display dp(1);
	dp.draw(pp,_kDrawFilled);	

// debug display
	if (_bOnDebug){
		for (int k = 0; k < 2; k++){
			Beam bm[0];
			bm = el.beam();
			Sheet sh[0];
			sh = el.sheet(-1);

			dp.color(40+k);
			for (int i = 0; i < sh.length(); i++) 
				dp.draw(sh[i].realBody());
			dp.color(32);
			for (int i = 0; i < bm.length(); i++) 
				dp.draw(bm[i].realBody());
		}
	}
	
	
	if (abs(vx.dotProduct(pt0 - pt1)) <= dDist)
		eraseInstance();
	
	
	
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
0H`*`"@`H`*`"@`H`*`#_V0"@
`

#End
