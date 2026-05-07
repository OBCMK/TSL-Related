#Version 7
#BeginDescription
Version 1.0   10.004.2006   th@hsbCAD.de
DE erzeugt Markierungen an einem T-Stoss
EN creates marking at a t connection
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArSide[] = {T("contact face"), T("opposite contact face"), T("Side") + " 1", T("Side") + " 2"};
	PropString sSide(0, sArSide, T("Side"));
	PropString sTxt(1, "", T("Text"));
	String sArTextPosition[] = {T("bottom"), T("center"), T("top")};
	PropString sTextPosition(2, sArTextPosition, T("Text Position"),1);
	String sArTextAlignment[] = {T("left"), T("center"), T("right")};
	PropString sTextAlignment(3, sArTextAlignment, T("Text Alignment"),1);
	PropInt nDirection(0, 0, T("Hundegger Alignment"));
				
// bOnInsert
	if(_bOnInsert)
	{	
		showDialogOnce();
		_Beam.append(getBeam(T("Select male beam")));	
		_Beam.append(getBeam(T("Select female beam")));			
		return;
	}// end bOnINsert
	
// stop
	if (_Beam.length() < 2)
	{
		eraseInstance();
		return;
	}

// set dependency
	_Entity.append(_Beam[0]);
	_Entity.append(_Beam[1]);
	setDependencyOnEntity(_Entity[0]);
	setDependencyOnEntity(_Entity[1]);
		
// int
	int nSide = sArSide.find(sSide);
	int nTextPosition = 	sArTextPosition.find(sTextPosition) - 1;
	int nTextAlignment = sArTextAlignment.find(sTextAlignment) - 1;
	
// Beams
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];
	
// marking normal vector
	Vector3d vM;
	double dOff = 0;
	if (nSide == 1)
	{
		vM = _X0;
		dOff = bm1.dD(_X0);
	}
	else if(nSide == 2)
		vM = _Y1;
	else if(nSide == 3)
		vM = -_Y1;	
	else
		vM = -_X0;
		

	
// get points
	Point3d pt1 = Line(bm0.ptCen() - 0.5 * bm0.dD(_X1) * bm0.vecD(_X1),_X0).intersect(_Plf,dOff);
	Point3d pt2 = Line(bm0.ptCen() + 0.5 * bm0.dD(_X1) * bm0.vecD(_X1),_X0).intersect(_Plf,dOff);

// Display
	Display dp(3);
	dp.draw(PLine (pt1 - 0.5 * _Y1 * bm1.dD(_Y1),pt1 + 0.5 * _Y1  * bm1.dD(_Y1)) );
	dp.draw(PLine (pt2 - 0.5 * _Y1 * bm1.dD(_Y1),pt2 + 0.5 * _Y1  * bm1.dD(_Y1)) );	
	
	pt1.vis(1);
	pt2.vis(2);	


		
// marking
	Mark mrk( pt1, pt2, vM, sTxt);
	mrk.setTextPosition(nTextPosition,nTextAlignment,nDirection);
	bm1.addTool(mrk);
	
		
	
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
M"`%S`:0#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`A-``
M#F@!:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@!C-V%93E;1%)#:Q&%`#6;:*:0TB*K*"@`H`*`"@`H`*`"@"O(
M^X\=*T2L0W<95$BA?4XI7&:U42%`!0`4`%`!0`A.*`&]:`#H:`'T`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-8X^
MM1.7*-(97.4%`"$X%,9$3DYJBA*8!0`4`%`!0`4`%`$,K_PC\:N*ZDR?0BJR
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
-4`%`!0`4`%`!0`#_V5`#
`

#End
