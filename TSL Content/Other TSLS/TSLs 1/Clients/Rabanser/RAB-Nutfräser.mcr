#Version 7
#BeginDescription
Version 1.2   31.01.2007   th@hsbCAD.de
   - Dialog ergänzt
Version 1.1   26.07.2006   th@hsbCAD.de
   - Korrektur Ausrichtung Nutfräser
Version 1.0   03.07.2006   th@hsbCAD.de
   - erzeugt eine Nutfräsung in einem Balken in Abhängigkeit einer Platte
   - die Länge der Nut kann manuell über Griffe verändert werden
   - Satellit zu "RAB-Füllung erzeugen"



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};
	PropDouble dGapDepth(0, U(3), T("Gap Depth"));
	PropDouble dGapWidth(1, U(5), T("Gap Width"));
	PropString sOverShoot(1,sArNY,T("Overshoot"));

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));	
	
//on insert
	if (_bOnInsert){
		showDialog();
		_Beam.append(getBeam(T("Select Beam")));
		_Sheet.append(getSheet(T("Select Sheet")));		
		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
	int nArOS[] = {_kNoOverShoot, _kOverShoot};
	int nOS = nArOS[sArNY.find(sOverShoot)];
	
// stop
	int bOk = FALSE;

	
// set standards
	Beam bm = _Beam[0];
	Sheet sh;
	if (_Sheet.length() < 1)
	{
		for (int i = 0; i < _Entity.length(); i++)
			if (_Entity[i].bIsKindOf(Sheet()))
			{
				Entity ent= _Entity[i];
				sh = (Sheet)ent;
				break;
			}	
	}
	else
		sh = _Sheet[0];	

	if (sh.bIsValid() && _Beam.length()>0)
			bOk =TRUE;
			
	if (!bOk)
	{
		eraseInstance();
		return;
	}
	
// add dependdency
	_Entity.append(bm);
	_Entity.append(sh);
	setDependencyOnEntity(bm);
	setDependencyOnEntity(sh);			
		
// collect vectors
	Vector3d vx,vy, vz;
	
	vx = bm.vecX();
	vz = sh.vecZ();
	vy = vx.crossProduct(vz);
	
	if (vy.dotProduct(sh.ptCen()-bm.ptCen())<0)
		vy = -vy;

// insertion point
	Plane pn(bm.ptCen() + bm.vecD(vy) * 0.5 * bm.dD(vy),bm.vecD(vy));
	Line ln(sh.ptCen(), vy);
	_Pt0 = ln.intersect(pn,0);
	//	_Pt0 =  - vz * vz.dotProduct(bm.ptCen() - sh.ptCen());
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);		
		
// get interference body
	Body bd = bm.envelopeBody();
	bd.intersectWith(sh.envelopeBody());
	bd.vis(3);

// get max intersecting points
	Point3d ptExtr[0];
	ptExtr = bd.extremeVertices(vx);
	if (bd.volume() > U(10) && ptExtr.length() > 1 && _bOnDbCreated)
	{
		_PtG.append(ptExtr[0]);
		_PtG.append(ptExtr[1]);		
	}
	
// relocate
	_PtG[0] = _PtG[0] - vy * vy.dotProduct(_PtG[0] - _Pt0) - vz *  vz.dotProduct(_PtG[0] - _Pt0);
	_PtG[1] = _PtG[1] - vy * vy.dotProduct(_PtG[1] - _Pt0) - vz *  vz.dotProduct(_PtG[1] - _Pt0);
			
// the tool
	double dLength, dWidth, dDepth;
	Vector3d vxDD = _PtG[1] - _PtG[0];
	dLength = vxDD.length();
	vxDD.normalize();
	dWidth = sh.dH() + dGapWidth;
	ptExtr = bd.extremeVertices(vy);
	if (ptExtr.length() > 1)
	{
		ptExtr[0].vis(0);
		dDepth = vy.dotProduct(_Pt0 - ptExtr[0]);
		if (dLength > 0 && dWidth > 0 && dDepth > 0)
		{
			Daddo dd(_PtG[0], vxDD, vz, -vy, dLength, dWidth, dDepth + dGapDepth,1,0,1);
			dd.cuttingBody().vis(1);
			dd.setOverShoot(nOS);
			bm.addTool(dd);
		}	
		else
		{
			eraseInstance();		
			return;
		}
	}
// Display
	Display dp(nColor);
	dp.draw(PLine(_PtG[0], _PtG[1]));	
	
		
	
									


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
M!0`4`%`$5RGF0,.^,CB@"FIW*#5$BT""@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-"I+"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`,]D\J9T'3J/I30F%,D*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`T*DL*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`J7JX9)/^`G_`#^=`,BJB`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#0J2PH`*`"@`H`*`"
M@`H`*`"@`H`*`"@!DJ>9$R>HXH`H(=R`TR6.IB"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`T*DL*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`*$J[+AU[-\PIH3$IDA0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`:%26%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`%6]3Y5D`Y4\_2@"&J("@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`T*DL*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`&R()(V4]QB@#/C)VX/!'!IHECJ8@H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`T*DL*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@"C.NRY/HXST[_P">::$QM,D*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-"I+
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`K7JYB#CJA_2@"`<C-40%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`&A4
MEA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(P#*5/0C!H`SDR,H>JG%-$L=3$
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`:%26%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`4KE=ER&[./U%-"8RF2
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`:%26%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`07:%H"1U7YA0!6!R`:
MHD*!!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M`2!UH`895'3FE<=C3I%!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"$`C!&
M0:`,\*8V:,]5/Z4T2Q:8@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`Z4`,,BCWI7'8/WK=%VCWHU+4&.$&>78FG8M0)%15^Z`*9221=J
M#$*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`8\L<?WV`]J`*4TBO,'0$`C!
M)'6F#6@4R`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`89%'?/
MTI7'8`9'^ZN!ZF@I0;'"#/+L33L:*!(J*OW0!3*22`NJ\$\^E`-I#=['[JX]
MS1J+F$()^\Q/MTIV$:%9F84`%`!0`4`%`!0`4`%`!0`4`%`!0`QY$C'SL!0!
M"UWG(B0M[G@4#2;(V:9_O2;1Z)Q3L4H=Q%C1>@Y]33L6HI"2KNC..HY%#"2N
MAJG<H-!SBT""@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&F11WS]*5QV$!D
M?[JX'J:"E!L40D_?8GZ4[%J!(J*O1106DD*75>II@VD-+D_=7\31J+F$()^\
MQ/L.*=A:@`!T&*8"T`%`%^LC,*`"@`H`*`"@`H`*`"@`H`:[H@R[`?6@"!KL
M'B)"_OT%`TFR-GFD^\^P>BT[%*'<:(D';)]33L4HI#Z904`%`!0!"ORLR>AX
MJ3"2LQU,@*`"@`H`*`"@`H`*`"@`H`*`"@`H`:9%'?/TI#L)N=_N+^-!2BV*
M(6;[[?@*=BU`D6-5Z#GUHL6DD*S*O4XI@VD-+D_=7\3Q0+F$(8_>8_0<4["U
M``#H,4P%H`*`"@`H`*`+]9&84`%`!0`4`%`!0`UG5!EF`'N:`(&O%Z1JSG\A
M0-*Y&9)I.K!!Z+U_.G8I0[C1&H.2-Q]3S3L4HI#Z904`%`!0`4`%`!0!%*-K
MJ_X&DS.HNHM!B%`!0`4`%`!0`4`%`!0`4`-+J.](=A`SM]Q/Q-!2BV*(6;[[
M_@*=BU`D6-%Z#GU-%BU%(5F"]2!3&W8:9"?NJ?J>*">83YCU;\!Q3L*[`*!T
M%%@%I@%`!0`4`%`!0`4`%`%^LC,*`"@`H`1F51EB`/<T`0-=ITC4N?;I0-*Y
M&TD[]Q&/;DT[%*#&")<Y;+'U8YIV*44A_2F4%`!0`4`%`!0`4`%`!0`4`-D7
M<A%(35T,0[E!H.<6@04`%`!0`4`%`"%U'4TAV&[V;[BY]Z!J+8HB=OOMCV%%
MC10'K$B]L_6G8I12'%@O4@4RKV&^9G[JD^YXH)YA#N/5L>PHL*[`*!T%.P"T
MP"@`H`*`"@`H`*`"@`H`*`"@"_61F(S!1EB`/4T`0/=QCA`7/L*`(VEG?IB,
M>W)IV+4&,$8SER7/JW-.Q2BD/Z4R@H`*`"@`H`*`"@`H`*`"@`H`*`"@!CR8
M;:.OKZ4$N5M"-/E8J?J*5K&,D/H)"@`H`0NJ]30,9YA;A%)I#4;CA$[??;'L
M*+&B@/6)%[9^M.Q2BD/)`ZD"F4,\S/W03^E!/,(=QZMCZ46%=@%`YQSZT[`+
M3`*`"@`H`*`"@`H`*`"@!&8+U_*DW80TR8ZJP^HI<P7'U0PH`*`'M-,_3;&/
MS-9V$H,9Y8)RY+GW-.Q2BAX``P!@4R@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@"NF7X]\DTD]#):CI%";6'8\T,<XZ"E@O4T&0WS"W"*32&HMBB.1OO-C
MV%%BU`>L*+VS]:=BU%(=D*.P%,K8:9!_"":">80ECU./I185V`4`YZGU-.PA
M:8PH`*`"@`H`*`"@`H`*`"@`H`*`&1_?8GKGBI$MR5]NWYNE!;M;4C080"FM
MB$.IC"@!]26%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`UD);<K;3W
MI":[#2DC`AG&/84"LV"PHO49/O18%%(DX`[`4RAAD'\(+?2@GF$RY[A?I185
MV&T=3R?4T["%IC"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`0@'K2``H!S180
MM,84`%`#ZDL*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`Z=:`&&0=L
MM]*!<R$W.?1?UHL3=B;1WY/O3L(=3&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`#ZDL*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M:9%[?-]*!<R&[G/HOZT69-V)M!ZY/UIV$.IC"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!]26%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`-,B]N3[4"YD-+.>@"_K19BNQ-N?O$M]:=A#J8!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`^I+"@`H`*`"
M@`H`*`"@`H`*`&F11WR?04"NA"S'H`OUHLQ78W;G[Q)^M.PAW2F`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`/J2PH`*`"@`H`*`"@!I=1QG)]!0*Z$WL>@Q]:+,7,QNW/WB33L(4#'2F
M`M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`#ZDL*`"@`H`:74<$\^@H$VD)O8]%Q]:+,7,)@G[Q
M)IV$``'08I@+0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#0V3A06/HHS2NA71+2-!"ZKU/
M/I0)M(;O8_=7'N:-1<PA!/WF)]NE.P@``Z#%,!:`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`;O!.%RQ]!S2NA71(L,S]@@]3U_+_&I<A7)%LTZR$N?R%226``HPH`'H*`*
M&"?O,?H.*TL::@`!T&*8"T`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`TNN<#DGL*5T*Z'I
M#+)SM"#_`&NOY?XU/,+F)EM$_P"6C%S^0I7)N3*JJ,*H`]A2`=0`4`%`%"M3
M0*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`&EP#C.3Z"E="N/6*9^B;1ZM_A4\PN8E6S7_EHY?V
MZ"E>Y-R=(TC&$4#Z4@'4`%`!0`4`%`!0!0K4T"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!K.J]3^%)NP
MKCECF?[L>T>K<5/,+F)DM!@>:Q8^@X%*[%<G2-(QA%`^E(0Z@`H`*`"@`H`*
M`"@`H`*`*%:F@4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`-+JO4TKH5QZQRO]V/:/5N/_KTN87,2+:9_UCD^PX%3
M=BN3I$D?W%`]^](0^@`H`*`"@`H`*`"@`H`*`"@`H`*`*%:F@4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(6"]3BE<5Q562
M3[B''JW`I.0N8D6T)_UDA^BU-V*Y/'#'%]Q0/>D(DH`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@"A6IH%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`"%@O4XI7%<5`\G^K0D>IX%+F%S$JVC'_62?@O^-3=BNR9(8X_
MN(`?7O2$24`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!0K4T"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!"0.IQ0`*'?\`U:%AZ]!4
M\Q-R5;5S_K),#T7_`!J;L5V31V\4?1!GU/-(1+0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`%"M30*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`$)`ZG%`"*6?_`%:%O?H/SJ>8FY,EK(W^L?:/1>M3=BNR9+>).0H)
M]3R:0B6@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`*%:F@4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(2!U.*`!2S_`.K0M[]OSJ>9
M$W)5MI&^^P4>@Y-+F8KDJ6T2\[=Q]6YJ1$U`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`4*U-`H`*`"@`H`*`"@`H`*`
M"@`H`0G'6@!`2QPBEC["IYD*Y(MM*_WF"#T')I<S)N3):Q*<D%CZMS4B)Z`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`H5J:!0`4`%`!0`4`%`!0`A..M`"!MS;4!8^U3S(5R5;>5OO$(/S/^
M%+F9-R5+6)3D@N?5CFI$3``#`&`*`%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`*+Q2QGE=X]5_PJE(
MJXP.IZ$55T.XZF,*`"@!"0.IQ0`@<,<*"Q]%&:7,A71(MO,W7"#\S4\Q-R5+
M2,'+Y<^]2(G`"C"@`>@H`6@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&/&C_?0'C&2*`(C
M:1?P[D^AZT`)]C3_`)Z2?G_]:G=A</L:?\])/S_^M1=A<>+6%3D1C\3FD!*`
M%&%``]!0`M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
(`4`%`!0`_]D`
`



#End
