#Version 7
#BeginDescription
Version 1.3   04.04.2006   th@hsbCAD.de
   - fixed gap in length of dovetail added
Version 1.2   04.04.2006   th@hsbCAD.de
   - female dovetail with angle 0
   - bugfix location
Version 1.1   12.09.2005   th@hsbCAD.de
   - 90° Mitre is now supported
   - manual insert between two logs enhanced
Version 1.0   22.08.2005   th@hsbCAD.de
   - creates a mitred dove connection between two logs of the same Z-elevation











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	setExecutionLoops(2);
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	PropDouble dXWidth(0, U(74), T("Dove Width"));
	PropDouble dGap(5, U(0), T("Dove Gap"));	
	PropDouble dYHeight(1, U(179), T("Dove Height"));
	PropDouble dZDepth(2, U(25), T("Dove Depth"));
	PropDouble dAlfa(3, U(3), T("Angle"));
	PropDouble dOffset(4, U(0), T("Dove Lateral Offset"));


				
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,4,T("Color"));


// bOnInsert
	if(_bOnInsert){
		_Beam.append(getBeam(T("Select Male Beam")));
		_Beam.append(getBeam(T("Select Female Beam")));
		_Pt0 = getPoint();
		showDialog();

		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(3);

// stop
	if (_Beam.length() < 2){
		eraseInstance();
		return;
	}
	
// declare standards
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];

	Vector3d vx, vy, vz, vx0, vx01, vx1;
	vx = _Beam[0].vecX();
	vx0 = _Beam[0].vecX();
	vx1 = _Beam[1].vecX();
	vx01 = _Beam[1].vecX();
		
// relocate _Pt0
	if (vx0.isParallelTo(vx1)){
		_Pt0 = _L0.closestPointTo(_Pt0);
		vz = vx0;
		if (vx0.dotProduct(bm0.ptCen() - _Pt0) > 0)
			vz = -vx0;
		vy = _Z0;
		vx = vy.crossProduct(vz);	
	}	
	else{
		//vy1 = bm1.vecD(vx0);	
		_Pt0 = _L0.intersect(Plane(bm1.ptCen(), bm1.vecD(vx0)),0);
		if (vx.dotProduct(bm0.ptCen() - _Pt0) > 0)
			vx0 = -vx0;
		if (vx01.dotProduct(bm1.ptCen() - _Pt0) > 0)
			vx1 = -vx1; 
		vx = vx0 + vx1;	
		vx.normalize();
		vy = vx1.crossProduct(vx0);
		vy.normalize();
		vz = vy.crossProduct(vx);		
	}
	
	
	_Pt0.setZ(_Beam[0].ptCen().Z());
	
	vy.vis(_Pt0,3);
	vx.vis(_Pt0,1);
	vz.vis(_Pt0,150);

//	stretch
	bm0.addTool(Cut(_Pt0 + vz * dZDepth , vz),_kStretchOnInsert);	
	bm1.addTool(Cut(_Pt0 , -vz),_kStretchOnInsert);

	
// Dovetail
	Dove dv(_Pt0 + vx * dOffset - vy * 0.5 * bm0.dD(vy), vx, -vy, vz, dXWidth, dYHeight, dZDepth, dAlfa,_kMaleEnd);
	bm0.addTool(dv);
	Dove dv1(_Pt0 + vx * dOffset - vy * 0.5 * bm0.dD(vy), vx, -vy, vz, dXWidth + dGap * 2, dYHeight, dZDepth + U(2), 0,_kFemaleEnd);
	bm1.addTool(dv1);

	_Pt0.vis(2);


// Display
	Display dp(nColor);
	Point3d ptDove = _Pt0 + vx * dOffset;
	ptDove.vis(2);
	PLine pl(vy);
	pl.addVertex(ptDove - 0.7 * vx * dXWidth);
	pl.addVertex(ptDove - 0.5 * vx * dXWidth);
	pl.addVertex(ptDove - 0.5 * vx * (dXWidth + U(10)) + vz * dZDepth);
	pl.addVertex(ptDove + 0.5 * vx * (dXWidth + U(10)) + vz * dZDepth);
	pl.addVertex(ptDove + 0.5 * vx * dXWidth);				
	pl.addVertex(ptDove + 0.7 * vx * dXWidth);
	dp.draw(pl);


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!*@T"@!*`"@!:`%!H`*`"@
M`H`*`"@`%`#J`$-`"4`+0!$ZX.:$)BQ.8W#"F(O@A@"#D&J)%H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*-9F@4P$H`*
M`"@!:`%%`!0`4`%`!0`4`+0`M`#:`"@`(R*0$1&#BJ))[67!V'H>E"!ENJ)"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"D1
M4&@E(`I@)0`4`%`"T`+0`4`%`!0`4`%`"@T`!H`2@!:`&.N1F@".F27X9/,3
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
7H`*`"@`H`*`"@`H`*`"@`H`*`"@`_]D`
`

#End
