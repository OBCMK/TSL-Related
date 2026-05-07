#Version 7
#BeginDescription
Version 1.0    27.10.2004    th@hsb-systems.de
   - erzeugt vertikale Schwalbenschwanzfräsung in Zone -1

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


//props
	String sArNY[] = {T("No"), T("Yes")};
	PropInt nZoneIndex(0, -1, T("Zone"));
	PropDouble dDepth(0, U(10), T("Depth"));
	PropDouble dWidth(1, U(40), T("Width"));	
	PropInt nToolingIndex(1, 5, T("Tooling index"));
	PropInt nSide(2, _kRight, T("Side"));
	PropInt nTurningDirection(3, _kTurnAgainstCourse, T("Turning direction"));
	PropInt nOverShoot(4, _kOverShoot, T("Overshoot"));

	PropString sShowDetails(0,sArNY,T("Show Details"),0);
	PropInt nColor (1,34,T("Color"));
// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Beam.append(getBeam());
		showDialog();
		return;
	}	

// restrict color index
	if (nColor > 255 || nColor < 0) nColor.set(34);

// declare standards
	Element el = _Element[0];
	if (!el.bIsValid())	return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	_Pt0 = p0;

// assigning
	assignToElementGroup(el,TRUE, 0, 'E');


// delete me on reconstruction
	if (_bOnElementDeleted|| _bOnElementRecalc){
		eraseInstance();
		return;
	}

// dove mill poly
	PLine pl(vz);
	pl.addVertex(_Beam[0].ptCen() - vy * _Beam[0].dL() * 0.5);
	pl.addVertex(_Beam[0].ptCen() + vy * _Beam[0].dL() * 0.5);
	ElemMill elemMill(nZoneIndex, pl, dDepth, nToolingIndex, nSide, nTurningDirection, nOverShoot);
	el.addTool(elemMill);

// Display dove
   Display dp(nColor);
	dp.elemZone(el, 0, 'Z');	
	PLine plDove(vy);
	Point3d ptDove = _Beam[0].ptCen() - vz * (vz.dotProduct(_Beam[0].ptCen() - p0) + el.zone(0).dH());
	plDove.addVertex(ptDove);
	plDove.addVertex(ptDove - vx * 0.45 * dWidth);
	plDove.addVertex(ptDove - vx * 0.5 * dWidth - vz * dDepth);
	plDove.addVertex(ptDove + vx * 0.5 * dWidth - vz * dDepth);
	plDove.addVertex(ptDove + vx * 0.45 * dWidth);
	plDove.close();
	Body bdDove(plDove, vy * _Beam[0].dL(),0);
	if (sShowDetails == sArNY[1])
		dp.draw(bdDove);
	else{
		dp.addViewDirection(vy);
		//plDove.transformBy(-vy * 0.5 * _Beam[0].dL());
		dp.draw(plDove);
	}


// on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = el.beam();
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bmDebug.length(); i++)
			dpDebug.draw(bmDebug [i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(-1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[5].realBody());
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"2L#8*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`:TBKU-.UQ7(VN`/NC-/E%S$33.>^/I5<J)NQA.>M4(*`+U
M8FH4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0!&TR#OGZ4[,5T1M<'^$?G5<I/,1M([=6-5
M9"NQM,04``!/04@%P.Y'X4##('09^M`%VLC0*`"@`H`*`"@`H`*`"@`H`*`"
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
J)_6E$<AE42%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4``/_9
`

#End
