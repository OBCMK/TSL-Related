#Version 7
#BeginDescription
erzeugt eine Zapfenverbindung mit geschnittenen halben Bohlen einer Blockwand
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  LOG-ZapfenHalbeBohle
// Description	:  creates a tenon between a half log and beam
// Author		: 	th@hsbCAD.de
// Date			:  20.03.2007
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	PropDouble dWidth(0, U(40), T("|Width|"));
	PropDouble dDepth(1, U(40), T("|Depth|"));
	PropDouble dOff1(2, U(0), T("|Offset side|") + " 1");
	PropDouble dOff2(3, U(0), T("|Offset side|") + " 2");	
	int nArShape[] = {_kNotRound,_kRound,_kRoundSmall};
	String sArShape[] = {T("|Square|"),T("|Round|"),T("|Rounded|")};
	PropString sShape(0, sArShape, T("Shape"));	


// assign
	Beam bm0 = _Beam[0],bm1 = _Beam[1];

// get element from bm1
	Element elTmp= bm1.element();
	ElementLog el = (ElementLog )elTmp;	
	if (!el.bIsValid()) 
	{
		eraseInstance();
		return;
	}
	
// get contact face
	Point3d ptRef = _Pt0;
	
	if (el.bCutHalfLogTop())
	{
		Point3d ptExtr[] = bm1.realBody().extremeVertices(_Z1);
		if (ptExtr.length() > 0)
		{
			ptRef = bm1.ptCen();
			ptRef.transformBy(-_Z1 * (abs(_Z1.dotProduct(ptExtr[0]-ptExtr[1])) - 0.5 * bm1.dD(_Z1)));
			Plane pn(ptRef,_Z1);
			ptRef = _L0.intersect(pn,0);			
		}
	}
	ptRef.vis(1);

// mortise height
	double dHeight = _H0 - dOff1 - dOff2;
	
// mortise ref
	Point3d ptRefMortise = ptRef;
	ptRefMortise.transformBy(_Z0 * 0.5 * (dOff1-dOff2));
	
// mortise
	Mortise ms(ptRefMortise, _Z0,_Y0,_Z1, dHeight , dWidth, dDepth,0,0,1,_kFemaleSide,nArShape[sArShape.find(sShape)]);
	bm1.addTool(ms);	
	
// cut	
	Cut ct(ptRef + _Z1 * dDepth,_Z1);
	bm0.addTool(ct,1);
	
// tenon
	Mortise ms0(ptRefMortise, _Z0,_Y0,_Z1, dHeight , dWidth, dDepth,0,0,1,_kMaleEnd,nArShape[sArShape.find(sShape)]);
	bm0.addTool(ms0);	
	
// Display
	Display dp(3);	
	PlaneProfile pp = bm0.realBody().getSlice(Plane(ptRef + _Z1 * 0.5 * dDepth,_Z1));
	dp.draw(pp);
	dp.draw(pp.extentInDir(_Y0));	
	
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"#<LG^L&&_OC^H_P`F@!CQ
ML@!."IZ,.E`#*`"@`H`*`"@#4B_U2?[H_E6$]RD.J0"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@"*Z_U0_P![_&K@!4JQ!0`4`%`!0`4`%`!0
M`Y/XO]UOY&F@*]4(*`"@`H`*`"@`H`=0`Y'9.AX/4'H:`';$D^Y\C?W2>#]#
M_C^=`$3*5)#`@CL:`$H`*`"@#4B_U2?[H_E6$_B*0ZI`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`(KK_`%0_WO\`&K@!4JQ!0`4`%`!0`4`%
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
1`"@`H`*`"@`H`*`"@`H`_]G.
`

#End
